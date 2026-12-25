import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'models.dart';

/// One subscription for the entire connection. Bounds bytes before decoding,
/// including messages that never terminate with a newline. StreamIterator
/// supplies backpressure when several frames arrive together.
final class FramedConnection {
  FramedConnection(
    this.socket, {
    this.maxFrameBytes = 16 * 1024 * 1024,
    this.timeout = const Duration(seconds: 30),
  }) {
    _frames = StreamIterator(_decode());
  }
  final Socket socket;
  int maxFrameBytes;
  final Duration timeout;
  late final StreamIterator<String> _frames;
  bool _closed = false;
  bool _reading = false;

  Stream<String> _decode() async* {
    final buffer = BytesBuilder(copy: false);
    await for (final chunk in socket) {
      var start = 0;
      for (var i = 0; i <= chunk.length; i++) {
        if (i < chunk.length && chunk[i] != 10) continue;
        if (buffer.length + i - start > maxFrameBytes) {
          throw const FormatException(
            'Network message exceeds the size limit.',
          );
        }
        buffer.add(Uint8List.sublistView(chunk, start, i));
        if (i < chunk.length) {
          yield utf8.decode(buffer.takeBytes());
          start = i + 1;
        }
      }
    }
    if (buffer.isNotEmpty) {
      throw const FormatException('Incomplete network message.');
    }
  }

  Future<Map<String, dynamic>> read() async {
    if (_closed || _reading) {
      throw StateError('Connection is closed or already reading.');
    }
    _reading = true;
    try {
      if (!await _frames.moveNext().timeout(timeout)) {
        throw const SocketException('The other device disconnected.');
      }
      final value = jsonDecode(_frames.current);
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Expected a network object.');
      }
      return value;
    } catch (_) {
      await close();
      rethrow;
    } finally {
      _reading = false;
    }
  }

  Future<void> send(Map<String, Object?> message) async {
    if (_closed) throw StateError('Connection is closed.');
    final bytes = utf8.encode(canonicalJson(message));
    if (bytes.length > maxFrameBytes) {
      throw const FormatException('Network message exceeds the size limit.');
    }
    socket.add(bytes);
    socket.add(const [10]);
    await socket.flush().timeout(timeout);
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    socket.destroy();
    await _frames.cancel();
  }
}
