import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as hashes;
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/core/atomic_file.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/security_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late SecurityController source;
  late SetupResult setup;
  late String backupPath;
  final controllers = <SecurityController>[];

  SecurityController installation(String name) {
    final controller = SecurityController(
      configStore: FileSecurityConfigStore(
        directory: Directory('${root.path}/$name/config'),
      ),
      secretStore: MemorySecuritySecretStore(),
      encryption: DatabaseEncryptionService(
        documentsDirectory: Directory('${root.path}/$name/data'),
      ),
    );
    controllers.add(controller);
    return controller;
  }

  setUpAll(() async {
    root = await Directory.systemTemp.createTemp('justnumbers-phase2-');
    source = installation('source');
    await source.initialize();
    setup = await source.setup(
      credentialType: CredentialType.pin,
      credential: '735190',
      recoveryConfirmed: false,
      autoLockSeconds: 300,
    );
    backupPath = '${root.path}/recoverable.jnbak';
  });
  tearDownAll(() async {
    for (final controller in controllers) {
      if (controller.appController != null) await controller.lock();
      controller.dispose();
    }
    await root.delete(recursive: true);
  });

  test(
    'F01 setup presents a recovery key before exposing the ledger',
    () async {
      expect(source.state, SecurityState.confirmRecovery);
      expect(source.pendingRecoveryKey, setup.recoveryKey);
      expect(source.config!.recoveryConfirmed, isFalse);
      expect(
        await source.appController!.database.ensureLedgerId(),
        source.config!.ledgerId,
      );
      await source.finishRecoveryConfirmation(confirmed: true);
      expect(source.state, SecurityState.unlocked);
      expect(source.pendingRecoveryKey, isNull);
      expect((await source.configStore.read())!.recoveryConfirmed, isTrue);
    },
  );

  test(
    'F03 fresh install restores using only backup and recovery key',
    () async {
      final db = source.appController!.database;
      await db.addAccount(
        name: 'Private restored bank',
        type: 'checking',
        openingBalanceMinor: 12345,
      );
      await db.savePlanningItem(
        kind: 'goal',
        name: 'Private restored goal',
        amountMinor: 50000,
      );
      await db.trustDevice(
        deviceId: 'old-peer',
        ledgerId: await db.ensureLedgerId(),
        displayName: 'Old device',
        deviceType: 'windows',
        signingPublicKey: base64Encode(List.filled(32, 1)),
        exchangePublicKey: base64Encode(List.filled(32, 2)),
      );
      await EncryptedBackupService(
        database: db,
        encryptionKey: source.sessionBackupKey!,
        ledgerId: source.config!.ledgerId,
        recoveryConfig: source.config,
      ).writeBackup(backupPath);
      final contents = await File(backupPath).readAsString();
      expect(contents, contains(EncryptedBackupService.recoverableFormat));
      expect(contents, isNot(contains('Private restored')));
      expect(contents, isNot(contains(setup.recoveryKey)));
      final fresh = installation('fresh');
      await fresh.initialize();
      final result = await fresh.restoreFreshInstallation(
        path: backupPath,
        recoveryKey: setup.recoveryKey,
        credentialType: CredentialType.pin,
        credential: '826491',
      );
      expect(fresh.state, SecurityState.confirmRecovery);
      expect(result.recoveryKey, isNot(setup.recoveryKey));
      final restored = fresh.appController!.database;
      expect(
        (await restored.getActiveAccounts()).single.name,
        'Private restored bank',
      );
      expect(
        (await restored.getPlanningItems()).single.name,
        'Private restored goal',
      );
      expect(await restored.ensureDevice(), isNot(await db.ensureDevice()));
      expect(await restored.getTrustedDevices(), isEmpty);
      expect(await restored.ensureLedgerId(), await db.ensureLedgerId());
      expect(await fresh.encryption.isEncryptedAtRest(), isTrue);
      await fresh.finishRecoveryConfirmation(confirmed: true);
      await fresh.lock();
      expect((await fresh.unlock('735190')).success, isFalse);
      expect((await fresh.unlock('826491')).success, isTrue);
      await fresh.lock();
      expect(
        (await fresh.unlockWithRecovery(result.recoveryKey)).success,
        isTrue,
      );
    },
  );

  test(
    'wrong recovery key and tampered header leave fresh installation untouched',
    () async {
      final fresh = installation('rejected');
      await fresh.initialize();
      await expectLater(
        fresh.restoreFreshInstallation(
          path: backupPath,
          recoveryKey: 'WRONG',
          credentialType: CredentialType.pin,
          credential: '826491',
        ),
        throwsFormatException,
      );
      final envelope =
          jsonDecode(await File(backupPath).readAsString())
              as Map<String, dynamic>;
      envelope['ledgerId'] = 'tampered-ledger';
      final path = '${root.path}/tampered.jnbak';
      await File(path).writeAsString(jsonEncode(envelope));
      await expectLater(
        fresh.restoreFreshInstallation(
          path: path,
          recoveryKey: setup.recoveryKey,
          credentialType: CredentialType.pin,
          credential: '826491',
        ),
        throwsFormatException,
      );
      expect(await fresh.configStore.read(), isNull);
      expect(await (await fresh.encryption.databaseFile()).exists(), isFalse);
    },
  );

  test(
    'recovery derivation rejects oversized resource parameters before work',
    () async {
      final envelope =
          jsonDecode(await File(backupPath).readAsString())
              as Map<String, dynamic>;
      ((envelope['recovery'] as Map)['kdf'] as Map)['memoryKiB'] = 1 << 30;
      final path = '${root.path}/oversized-kdf.jnbak';
      await File(path).writeAsString(jsonEncode(envelope));
      await expectLater(
        EncryptedBackupService.recoverFromPath(path, setup.recoveryKey),
        throwsFormatException,
      );
    },
  );

  test(
    'interrupted fresh restore resumes after config save and is idempotent',
    () async {
      final resumed = installation('interrupted');
      // A crash after wrapper persistence, before database creation.
      await resumed.configStore.write(source.config!);
      final dbFile = await resumed.encryption.databaseFile();
      final pending = File('${dbFile.path}.restore-pending.jnbak');
      await AtomicFile.write(pending, await File(backupPath).readAsString());
      await resumed.initialize();
      expect(resumed.state, SecurityState.locked);
      expect((await resumed.unlock('735190')).success, isTrue);
      final db = resumed.appController!.database;
      expect(
        (await db.getActiveAccounts()).single.name,
        'Private restored bank',
      );
      final sequence = await db.getSetting('sync_sequence');
      final device = await db.ensureDevice();
      final marker = await db.getSetting('completed_restore_id');
      expect(
        marker,
        hashes.sha256.convert(await File(backupPath).readAsBytes()).toString(),
      );
      expect(await pending.exists(), isFalse);
      await resumed.lock();
      // A crash after import commit, before deleting the staging file.
      await AtomicFile.write(pending, await File(backupPath).readAsString());
      expect((await resumed.unlock('735190')).success, isTrue);
      expect(
        await resumed.appController!.database.getSetting('sync_sequence'),
        sequence,
      );
      expect(await resumed.appController!.database.ensureDevice(), device);
      expect(await pending.exists(), isFalse);
    },
  );

  test(
    'existing installation cannot be overwritten by fresh restore',
    () async {
      await expectLater(
        source.restoreFreshInstallation(
          path: backupPath,
          recoveryKey: setup.recoveryKey,
          credentialType: CredentialType.pin,
          credential: '826491',
        ),
        throwsStateError,
      );
      expect(
        (await source.appController!.database.getActiveAccounts()).single.name,
        'Private restored bank',
      );
    },
  );

  test(
    'an orphan encrypted database fails closed instead of offering setup',
    () async {
      final orphan = installation('orphan');
      await orphan.encryption.prepareEncryptedDatabase(List.filled(32, 7));
      await orphan.initialize();
      expect(orphan.state, SecurityState.error);
      await expectLater(
        orphan.setup(
          credentialType: CredentialType.pin,
          credential: '826491',
          recoveryConfirmed: false,
          autoLockSeconds: 300,
        ),
        throwsStateError,
      );
      await orphan.encryption.verifyKey(List.filled(32, 7));
      expect(await orphan.configStore.read(), isNull);
    },
  );

  test(
    'old backup remains readable locally but cannot claim independent recovery',
    () async {
      final legacy = EncryptedBackupService(
        database: source.appController!.database,
        encryptionKey: source.sessionBackupKey!,
        ledgerId: source.config!.ledgerId,
      );
      final path = '${root.path}/legacy.jnbak';
      await legacy.writeBackup(path);
      expect((await legacy.validatePath(path)).accountCount, 1);
      await expectLater(
        EncryptedBackupService.recoverFromPath(path, setup.recoveryKey),
        throwsFormatException,
      );
    },
  );
}
