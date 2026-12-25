import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/data/database.dart';

void main() {
  late AppDatabase database;
  late Directory temporary;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    await database.seedDefaults();
    await database.addAccount(
      name: 'Everyday',
      type: 'checking',
      openingBalanceMinor: 250000,
    );
    temporary = await Directory.systemTemp.createTemp('justnumbers-backup-');
  });

  tearDown(() async {
    await database.close();
    if (await temporary.exists()) await temporary.delete(recursive: true);
  });

  test('backup is encrypted, authenticated, and ledger-bound', () async {
    await database.savePlanningItem(
      kind: 'goal',
      name: 'Private goal',
      amountMinor: 50000,
    );
    final key = List<int>.generate(32, (index) => 255 - index);
    final service = EncryptedBackupService(
      database: database,
      encryptionKey: key,
      ledgerId: 'ledger-a',
    );
    final path = '${temporary.path}${Platform.pathSeparator}ledger.jnbak';
    await service.writeBackup(path);

    final encoded = await File(path).readAsString();
    expect(encoded, contains('justnumbers-encrypted-backup-v2'));
    expect(encoded, isNot(contains('accounts')));
    expect(encoded, isNot(contains('Private goal')));
    final preview = await service.validatePath(path);
    expect(preview.accountCount, greaterThan(0));
    await database.deletePlanningItem(
      (await database.getPlanningItems()).single,
    );
    await database.replaceFromSnapshot(preview.snapshot);
    expect((await database.getPlanningItems()).single.name, 'Private goal');

    final wrongKey = EncryptedBackupService(
      database: database,
      encryptionKey: List<int>.filled(32, 4),
      ledgerId: 'ledger-a',
    );
    await expectLater(wrongKey.validatePath(path), throwsFormatException);

    final wrongLedger = EncryptedBackupService(
      database: database,
      encryptionKey: key,
      ledgerId: 'ledger-b',
    );
    await expectLater(wrongLedger.validatePath(path), throwsFormatException);
  });

  test('tampering is rejected before snapshot restore', () async {
    final service = EncryptedBackupService(
      database: database,
      encryptionKey: List<int>.filled(32, 8),
      ledgerId: 'ledger-a',
    );
    final path = '${temporary.path}${Platform.pathSeparator}tampered.jnbak';
    await service.writeBackup(path);
    final bytes = await File(path).readAsBytes();
    bytes[bytes.length - 12] ^= 1;
    await File(path).writeAsBytes(bytes, flush: true);
    await expectLater(service.validatePath(path), throwsA(anything));
  });
}
