import 'package:justnumbers/application/file_picker_gateway.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../core/atomic_file.dart';

typedef ExportPicker =
    Future<String?> Function({
      required String title,
      required String fileName,
      required String extension,
      Uint8List? bytes,
    });

/// Mobile providers write bytes themselves; desktop pickers only return a path.
/// A native provider cannot be recalled after it has received the export bytes.
final class FileExportService {
  const FileExportService({this.picker, this.nativeWritesBytes});
  final ExportPicker? picker;
  final bool? nativeWritesBytes;

  static Future<String?> _pick({
    required String title,
    required String fileName,
    required String extension,
    Uint8List? bytes,
  }) => FilePickerGateway.platform.saveFile(
    dialogTitle: title,
    fileName: fileName,
    type: FileType.custom,
    allowedExtensions: [extension],
    bytes: bytes,
  );

  Future<String?> saveText({
    required String title,
    required String fileName,
    required String extension,
    required String content,
    bool Function()? isSessionActive,
  }) async {
    void check() {
      if (isSessionActive != null && !isSessionActive()) {
        throw StateError(
          'Export cancelled because the unlocked session ended.',
        );
      }
    }

    check();
    final mobile = nativeWritesBytes ?? (Platform.isAndroid || Platform.isIOS);
    final bytes = Uint8List.fromList(utf8.encode(content));
    try {
      final selected = await (picker ?? _pick)(
        title: title,
        fileName: fileName,
        extension: extension,
        bytes: mobile ? bytes : null,
      );
      if (selected == null) return null;
      check();
      if (mobile) {
        return selected; // May be a content URI, not a filesystem path.
      }
      final path = selected.toLowerCase().endsWith('.$extension')
          ? selected
          : '$selected.$extension';
      await AtomicFile.write(File(path), content, beforeCommit: check);
      check();
      return path;
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }
}
