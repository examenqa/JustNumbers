import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/models.dart';
import 'package:justnumbers/sync/sync_engine.dart';
import 'package:justnumbers/sync/sync_file_service.dart';
import 'package:justnumbers/security/security_crypto.dart';
import 'package:justnumbers/security/security_store.dart';

void main() {
  late Directory dir;
  late AppDatabase a, b;
  late DeviceIdentity alice, bob;
  late SyncFileService receiver;
  late TrustedPeerKeys bobKeys;
  late bool unlocked;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('justnumbers-sync-file-');
    a = AppDatabase.forTesting(NativeDatabase.memory());
    b = AppDatabase.forTesting(NativeDatabase.memory());
    alice = await DeviceIdentityStore(MemorySecretStore()).loadOrCreate('a');
    final identityStore = DeviceIdentityStore(MemorySecretStore());
    bob = await identityStore.loadOrCreate('b');
    for (final pair in [(a, 'a', bob), (b, 'b', alice)]) {
      await pair.$1.setSetting('device_id', pair.$2);
      await pair.$1.setSetting('ledger_id', 'ledger');
      await pair.$1.trustDevice(
        deviceId: pair.$3.deviceId,
        ledgerId: 'ledger',
        displayName: 'Peer',
        deviceType: 'test',
        signingPublicKey: base64Encode(await pair.$3.signingPublicKey),
        exchangePublicKey: base64Encode(await pair.$3.exchangePublicKey),
      );
    }
    bobKeys = TrustedPeerKeys(
      deviceId: 'b',
      ledgerId: 'ledger',
      signingPublicKey: await bob.signingPublicKey,
      exchangePublicKey: await bob.exchangePublicKey,
    );
    unlocked = true;
    receiver = SyncFileService(
      database: b,
      identityStore: identityStore,
      engine: SyncEngine(b),
      isSessionActive: () => unlocked,
      backupService: EncryptedBackupService(
        database: b,
        encryptionKey: List.filled(32, 1),
        ledgerId: 'ledger',
        backupDirectory: dir,
      ),
    );
    await a.addAccount(
      name: 'From file',
      type: 'cash',
      openingBalanceMinor: 500,
    );
  });
  tearDown(() async {
    await a.close();
    await b.close();
    await dir.delete(recursive: true);
  });
  Future<String> write({bool spoof = false}) async {
    final payload = (await SyncEngine(a).createBatch('b')).toJson();
    if (spoof) payload['sourceDeviceId'] = 'another-trusted-device';
    final envelope = await SyncCryptography.encryptSyncFile(
      sender: alice,
      recipient: bobKeys,
      ledgerId: 'ledger',
      payload: payload,
    );
    final path = '${dir.path}/transfer.finance-sync';
    await File(path).writeAsString(canonicalJson(envelope));
    return path;
  }

  test(
    'actual file import authenticates, backs up, applies once and rejects replay',
    () async {
      final path = await write();
      final result = await receiver.importPath(path);
      expect(result.result.applied, 1);
      expect(result.safetyBackupPath, isNotNull);
      expect((await b.getActiveAccounts()).single.name, 'From file');
      await expectLater(receiver.importPath(path), throwsFormatException);
      expect(await b.getActiveAccounts(), hasLength(1));
    },
  );
  test(
    'authenticated envelope cannot impersonate another batch sender',
    () async {
      await expectLater(
        receiver.importPath(await write(spoof: true)),
        throwsFormatException,
      );
      expect(await b.getActiveAccounts(), isEmpty);
    },
  );
  test('revoked sender and locked session reject file imports', () async {
    final path = await write();
    await b.revokeDevice('a');
    await expectLater(receiver.importPath(path), throwsStateError);
    unlocked = false;
    await expectLater(receiver.importPath(path), throwsStateError);
    expect(await b.getActiveAccounts(), isEmpty);
  });
  test('oversized file is rejected before decoding', () async {
    final file = await File(
      '${dir.path}/large.finance-sync',
    ).open(mode: FileMode.write);
    await file.truncate(SyncFileService.maxFileBytes + 1);
    await file.close();
    await expectLater(
      receiver.importPath('${dir.path}/large.finance-sync'),
      throwsFormatException,
    );
    expect(await b.getActiveAccounts(), isEmpty);
  });
  test(
    'production backup follows adopted ledger, not old local key-domain ID',
    () async {
      final crypto = SecurityCrypto();
      final ledgerKey = crypto.randomBytes(32);
      final recoveryKey = crypto.generateRecoveryKey();
      final kdf = crypto.newKdfParameters(memoryKiB: 512);
      final wrappingKey = await crypto.deriveWrappingKey(
        crypto.normalizeRecoveryKey(recoveryKey),
        kdf,
      );
      final wrapper = await crypto.wrapLedgerKey(ledgerKey, wrappingKey);
      crypto.clear(wrappingKey);
      final service = EncryptedBackupService(
        database: b,
        encryptionKey: EncryptedBackupService.backupKey(ledgerKey),
        ledgerId: 'pre-pairing-local-id',
        useDatabaseLedgerId: true,
        recoveryConfig: SecurityConfig(
          ledgerId: 'pre-pairing-local-id',
          credentialType: CredentialType.pin,
          primaryKdf: kdf,
          primaryWrapper: wrapper,
          recoveryKdf: kdf,
          recoveryWrapper: wrapper,
          recoveryConfirmed: true,
        ),
      );
      final path = '${dir.path}/adopted.jnbak';
      await service.writeBackup(path);
      expect(
        (jsonDecode(await File(path).readAsString()) as Map)['ledgerId'],
        'ledger',
      );
      expect((await service.validatePath(path)).accountCount, 0);
      final recovered = await EncryptedBackupService.recoverFromPath(
        path,
        recoveryKey,
      );
      expect(recovered.ledgerId, 'ledger');
      expect(recovered.ledgerKey, ledgerKey);
      recovered.clear();
      crypto.clear(ledgerKey);
    },
  );
  test(
    'concurrent first-use identities resolve to the same durable keys',
    () async {
      final store = MemorySecretStore();
      final results = await Future.wait(
        List.generate(
          12,
          (_) => DeviceIdentityStore(store).loadOrCreate('one-device'),
        ),
      );
      final publicKeys = await Future.wait(
        results.map((identity) => identity.signingPublicKey),
      );
      expect(publicKeys.map(base64Encode).toSet(), hasLength(1));
      expect(
        base64Encode(
          await (await DeviceIdentityStore(
            store,
          ).loadOrCreate('one-device')).signingPublicKey,
        ),
        base64Encode(publicKeys.first),
      );
    },
  );
}
