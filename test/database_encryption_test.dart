import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory temporary;
  late DatabaseEncryptionService service;
  final key = List<int>.generate(32, (index) => index + 1);

  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('justnumbers-cipher-');
    service = DatabaseEncryptionService(documentsDirectory: temporary);
  });

  tearDown(() async {
    if (await temporary.exists()) await temporary.delete(recursive: true);
  });

  test(
    'new database is SQLCipher encrypted and accepts only the correct key',
    () async {
      await service.prepareEncryptedDatabase(key);
      expect(await service.isEncryptedAtRest(), isTrue);
      await service.verifyKey(key);
      await expectLater(
        service.verifyKey(List<int>.filled(32, 9)),
        throwsA(anything),
      );

      final header = await (await service.databaseFile()).openRead(0, 16).first;
      expect(String.fromCharCodes(header), isNot('SQLite format 3\u0000'));
    },
  );

  test(
    'plaintext migration preserves data and removes plaintext rollback',
    () async {
      final file = await service.databaseFile();
      final plaintext = sqlite3.open(file.path);
      plaintext.execute('CREATE TABLE records(value TEXT NOT NULL)');
      plaintext.userVersion = 17;
      plaintext.execute('INSERT INTO records(value) VALUES (?)', [
        'PLAINTEXT-MIGRATION-MARKER',
      ]);
      plaintext.close();

      await service.prepareEncryptedDatabase(key);
      expect(await service.isEncryptedAtRest(), isTrue);
      final encrypted = sqlite3.open(file.path);
      try {
        DatabaseEncryptionService.configureConnection(encrypted, key);
        expect(
          encrypted.select('SELECT value FROM records').single['value'],
          'PLAINTEXT-MIGRATION-MARKER',
        );
      } finally {
        encrypted.close();
      }
      expect(File('${file.path}.plaintext-rollback').existsSync(), isFalse);
      expect(File('${file.path}.encrypted-part').existsSync(), isFalse);
      expect(
        file.readAsBytesSync().containsSlice(
          'PLAINTEXT-MIGRATION-MARKER'.codeUnits,
        ),
        isFalse,
      );
    },
  );

  test(
    'wrong-key failures do not create or append a file named NONE',
    () async {
      final diagnostic = File('NONE');
      final before = await diagnostic.exists()
          ? await diagnostic.readAsBytes()
          : null;
      await service.prepareEncryptedDatabase(key);
      for (var attempt = 0; attempt < 3; attempt++) {
        await expectLater(
          service.verifyKey(List.filled(32, 99)),
          throwsA(anything),
        );
      }
      if (before == null) {
        expect(await diagnostic.exists(), isFalse);
      } else {
        expect(await diagnostic.readAsBytes(), before);
      }
      // An existing diagnostic belongs to the user; do not delete it.
    },
  );
}

extension on List<int> {
  bool containsSlice(List<int> needle) {
    for (var start = 0; start <= length - needle.length; start++) {
      var matches = true;
      for (var offset = 0; offset < needle.length; offset++) {
        if (this[start + offset] != needle[offset]) {
          matches = false;
          break;
        }
      }
      if (matches) return true;
    }
    return false;
  }
}
