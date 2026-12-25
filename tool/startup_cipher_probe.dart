// Supplementary measurement of the actual pre-controller encrypted-file gate.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:path/path.dart' as p;

Future<void> profileCipher(String label, int size, String environment) async {
  if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(label) ||
      !{10000, 100000}.contains(size)) {
    throw ArgumentError('Explicit synthetic label and size required');
  }
  final source = File(
    p.absolute('build/ledger-read-fixtures/ledger-$size.sqlite'),
  );
  final manifest =
      jsonDecode(await File('${source.path}.json').readAsString()) as Map;
  Future<String> hash(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();
  final before = await hash(source);
  if (before != manifest['fileSha256']) {
    throw StateError('Accepted fixture hash differs');
  }
  final directory = Directory(
    p.absolute('build/startup-integrity-fixtures/$label'),
  );
  final output = File(p.absolute('.docs/startup-integrity/$label.json'));
  for (final target in [directory.path, output.path, source.path]) {
    var cursor = target;
    while (true) {
      if (FileSystemEntity.typeSync(cursor, followLinks: false) ==
          FileSystemEntityType.link) {
        throw StateError('Linked path refused');
      }
      final parent = p.dirname(cursor);
      if (parent == cursor) break;
      cursor = parent;
    }
  }
  if (directory.existsSync() || output.existsSync()) {
    throw StateError('Run exists');
  }
  await directory.create(recursive: true);
  final copy = await source.copy(p.join(directory.path, 'justnumbers.sqlite'));
  final start = ProcessInfo.currentRss;
  var peak = start, samples = 1;
  final timer = Timer.periodic(const Duration(milliseconds: 5), (_) {
    samples++;
    final rss = ProcessInfo.currentRss;
    if (rss > peak) peak = rss;
  });
  final watch = Stopwatch()..start();
  try {
    await DatabaseEncryptionService(documentsDirectory: directory)
        .prepareEncryptedDatabase(List<int>.filled(32, 73));
  } finally {
    watch.stop();
    timer.cancel();
  }
  final end = ProcessInfo.currentRss;
  if (before != await hash(source)) throw StateError('Accepted source changed');
  await output.parent.create(recursive: true);
  await output.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert({'label': label, 'size': size, 'mode': 'cipher', 'environment': environment, 'processId': pid, 'acceptedSourceSha256': before, 'workingCopy': copy.path, 'workingCopySha256': await hash(copy), 'elapsedMs': watch.elapsedMicroseconds / 1000, 'startingRssBytes': start, 'peakRssBytes': peak > end ? peak : end, 'endingRssBytes': end, 'samples': samples, 'sampleIntervalMs': 5, 'correctnessPassed': true, 'note': 'Actual prepareEncryptedDatabase on a valid encrypted copy, including full cipher_integrity_check. Native verification is synchronous and can prevent 5ms timer samples; RSS peak is especially incomplete here. KDF/UI/restore recovery excluded.'})}\n',
    flush: true,
  );
}
