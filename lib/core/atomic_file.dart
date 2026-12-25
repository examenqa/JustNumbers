import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Recoverable sibling rotation, serialized per absolute path in this process.
/// The old complete file survives until the new file has been renamed into place.
abstract final class AtomicFile {
  static final Map<String, Future<void>> _pending = {};

  static Future<T> _serial<T>(File file, Future<T> Function() action) async {
    final path = file.absolute.path;
    final previous = _pending[path] ?? Future<void>.value();
    final done = Completer<void>();
    _pending[path] = done.future;
    await previous;
    try {
      return await action();
    } finally {
      done.complete();
      if (identical(_pending[path], done.future)) _pending.remove(path);
    }
  }

  static Future<String?> read(
    File file, {
    void Function(String)? validate,
    int? maxBytes,
  }) => _serial(file, () async {
    Future<String> readContent(File source) async {
      if (maxBytes == null) return source.readAsString();
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in source.openRead()) {
        if (bytes.length + chunk.length > maxBytes) {
          throw const FormatException('File exceeds its supported size.');
        }
        bytes.add(chunk);
      }
      return utf8.decode(bytes.takeBytes());
    }

    if (!await file.exists()) {
      final previous = File('${file.path}.previous');
      if (!await previous.exists()) return null;
      final content = await readContent(previous);
      validate?.call(content);
      await previous.rename(file.path);
      return content;
    }
    final content = await readContent(file);
    validate?.call(content);
    return content;
  });

  static Future<void> write(
    File file,
    String content, {
    void Function()? beforeCommit,
  }) => _serial(file, () async {
    beforeCommit?.call();
    await file.parent.create(recursive: true);
    final previous = File('${file.path}.previous');
    final temporary = File('${file.path}.part');
    if (!await file.exists() && await previous.exists()) {
      await previous.rename(file.path);
    }
    await temporary.writeAsString(content, flush: true);
    try {
      beforeCommit?.call();
    } catch (_) {
      await temporary.delete();
      rethrow;
    }
    if (await previous.exists()) await previous.delete();
    if (await file.exists()) await file.rename(previous.path);
    try {
      beforeCommit?.call();
      await temporary.rename(file.path);
    } catch (_) {
      if (!await file.exists() && await previous.exists()) {
        await previous.rename(file.path);
      }
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
    if (await previous.exists()) await previous.delete();
  });
}
