import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/core/atomic_file.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/security/security_store.dart';
import 'support/production_app_harness.dart';

void main() {
  late Directory directory;
  late AppDatabase db;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'justnumbers-restore-safety-',
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.addAccount(
      name: 'Bank',
      type: 'checking',
      openingBalanceMinor: 10000,
    );
  });
  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  test(
    'atomic file crash boundaries retain a complete committed document',
    () async {
      final file = File('${directory.path}/document');
      await AtomicFile.write(file, 'old');
      await File('${file.path}.part').writeAsString('incomplete');
      expect(await AtomicFile.read(file), 'old');
      await file.rename('${file.path}.previous');
      expect(await AtomicFile.read(file), 'old');
      await file.rename('${file.path}.previous');
      await file.writeAsString('new');
      expect(await AtomicFile.read(file), 'new');
      await AtomicFile.write(file, 'next');
      expect(await AtomicFile.read(file), 'next');
      expect(await File('${file.path}.previous').exists(), isFalse);
      expect(await File('${file.path}.part').exists(), isFalse);
    },
  );

  test(
    'security config writes serialize and damaged main fails closed',
    () async {
      final store = FileSecurityConfigStore(directory: directory);
      await Future.wait(
        List.generate(
          20,
          (i) => store.write(testSecurityConfig()..autoLockSeconds = i),
        ),
      );
      expect((await store.read())!.autoLockSeconds, 19);
      final file = File('${directory.path}/security.json');
      await file.copy('${file.path}.previous');
      await file.writeAsString('{ damaged');
      await expectLater(store.read(), throwsFormatException);
      expect(await File('${file.path}.previous').exists(), isTrue);
    },
  );

  test('invalid sibling config is not promoted', () async {
    final file = File('${directory.path}/security.json.previous');
    await file.writeAsString('{ invalid');
    await expectLater(
      FileSecurityConfigStore(directory: directory).read(),
      throwsFormatException,
    );
    expect(await File('${directory.path}/security.json').exists(), isFalse);
    expect(await file.exists(), isTrue);
  });

  test(
    'restore retains revocations checkpoints replay protection and local identity',
    () async {
      final device = await db.ensureDevice();
      final ledger = await db.ensureLedgerId();
      await db.trustDevice(
        deviceId: 'revoked-peer',
        ledgerId: ledger,
        displayName: 'Peer',
        deviceType: 'windows',
        signingPublicKey: base64Encode(List.filled(32, 1)),
        exchangePublicKey: base64Encode(List.filled(32, 2)),
      );
      final snapshot = await db.exportSnapshot();
      await db.revokeDevice('revoked-peer');
      await db.markSessionProcessed('replay-guard', 'revoked-peer');
      await db.updateCheckpoint(
        peerDeviceId: 'revoked-peer',
        localSequence: 500,
        remoteSequence: 600,
        remoteLamport: 700,
      );
      await db.setSetting('device_name', 'Keep local name');
      await db.addAccount(
        name: 'After backup',
        type: 'cash',
        openingBalanceMinor: 0,
      );
      final extra = (await db.getActiveAccounts()).firstWhere(
        (a) => a.name == 'After backup',
      );
      final sequence = int.parse((await db.getSetting('sync_sequence'))!);
      final lamport = int.parse((await db.getSetting('sync_lamport'))!);
      await db.replaceFromSnapshot(snapshot);
      expect(await db.ensureDevice(), device);
      expect(await db.ensureLedgerId(), ledger);
      expect(await db.getSetting('device_name'), 'Keep local name');
      expect(
        (await db.getTrustedDevices()).where(
          (peer) => peer.trustStatus == 'trusted',
        ),
        isEmpty,
      );
      expect(
        (await db.select(db.trustedDevices).get()).single.trustStatus,
        'revoked',
      );
      expect(await db.hasProcessedSession('replay-guard'), isTrue);
      expect((await db.checkpointFor('revoked-peer'))!.remoteSequence, 600);
      expect((await db.checkpointFor('revoked-peer'))!.localSequence, 500);
      expect(
        int.parse((await db.getSetting('sync_sequence'))!),
        greaterThan(sequence),
      );
      expect(
        int.parse((await db.getSetting('sync_lamport'))!),
        greaterThan(lamport),
      );
      expect(
        (await db.readSyncRecord('account', extra.id))!['deletedAt'],
        isNotNull,
      );
      expect((await db.getActiveAccounts()).single.name, 'Bank');
    },
  );

  test(
    'missing and duplicate snapshot sections are rejected without changes',
    () async {
      final original = await db.exportSnapshot();
      final missing = Map<String, Object?>.from(original)..remove('accounts');
      await expectLater(db.replaceFromSnapshot(missing), throwsFormatException);
      final duplicate = Map<String, Object?>.from(original);
      duplicate['accounts'] = [
        ...original['accounts'] as List,
        ...original['accounts'] as List,
      ];
      await expectLater(
        db.replaceFromSnapshot(duplicate),
        throwsFormatException,
      );
      expect((await db.getActiveAccounts()).single.name, 'Bank');
    },
  );

  test(
    'malformed later record rolls back an entire restore transaction',
    () async {
      final original = await db.exportSnapshot();
      final accounts = original['accounts'] as List;
      (accounts.first as Map)['name'] = 'Would have changed';
      // Typed JSON remains valid but Drift rejects an overlong account name.
      final bad = Map<String, Object?>.from(accounts.first as Map)
        ..['id'] = 'invalid-account'
        ..['name'] = 'x' * 81;
      accounts.add(bad);
      final sequence = await db.getSetting('sync_sequence');
      await expectLater(db.replaceFromSnapshot(original), throwsA(anything));
      expect((await db.getActiveAccounts()).single.name, 'Bank');
      expect(await db.getSetting('sync_sequence'), sequence);
    },
  );

  test(
    'changed preview is rejected and matching restore saves an authenticated safety copy',
    () async {
      final service = EncryptedBackupService(
        database: db,
        encryptionKey: List.filled(32, 5),
        ledgerId: 'ledger',
        backupDirectory: directory,
      );
      final path = '${directory.path}/chosen.jnbak';
      await service.writeBackup(path);
      final preview = await service.validatePath(path);
      await db.addAccount(
        name: 'New bank',
        type: 'cash',
        openingBalanceMinor: 0,
      );
      await service.writeBackup(path);
      await expectLater(service.restore(preview), throwsStateError);
      final checked = await service.validatePath(path);
      await db.addAccount(
        name: 'Current-only bank',
        type: 'cash',
        openingBalanceMinor: 0,
      );
      final safety = await service.restore(checked);
      expect((await service.validatePath(safety)).accountCount, 3);
      expect(await db.getActiveAccounts(), hasLength(2));
    },
  );

  test('a session that locks while waiting cannot export or restore', () async {
    final service = EncryptedBackupService(
      database: db,
      encryptionKey: List.filled(32, 5),
      ledgerId: 'ledger',
      isSessionActive: () => false,
    );
    await expectLater(
      service.writeBackup('${directory.path}/locked.jnbak'),
      throwsStateError,
    );
    expect(await File('${directory.path}/locked.jnbak').exists(), isFalse);
  });
}
