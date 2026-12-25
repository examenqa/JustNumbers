import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/models.dart';
import 'package:justnumbers/sync/sync_engine.dart';

void main() {
  test('invalid QR and revoked destination are rejected', () async {
    expect(
      () => PairingOffer.decode('{"kind":"other"}'),
      throwsFormatException,
    );
    final identity = await DeviceIdentityStore(
      MemorySecretStore(),
    ).loadOrCreate('source');
    await expectLater(
      SyncCryptography.encryptSyncFile(
        sender: identity,
        recipient: TrustedPeerKeys(
          deviceId: 'revoked',
          ledgerId: 'ledger',
          signingPublicKey: List<int>.filled(32, 1),
          exchangePublicKey: List<int>.filled(32, 2),
          revoked: true,
        ),
        ledgerId: 'ledger',
        payload: const {},
      ),
      throwsStateError,
    );
  });

  test('verification code changes when the transcript changes', () async {
    final a = await DeviceIdentityStore(MemorySecretStore()).loadOrCreate('a');
    final b = await DeviceIdentityStore(MemorySecretStore()).loadOrCreate('b');
    final offerA = await SyncCryptography.createPairingOffer(
      identity: a,
      ledgerId: 'ledger',
      deviceName: 'A',
      deviceType: 'windows',
      host: '127.0.0.1',
      port: 1234,
    );
    final offerB = await SyncCryptography.createPairingOffer(
      identity: b,
      ledgerId: 'ledger',
      deviceName: 'B',
      deviceType: 'android',
      host: '127.0.0.1',
      port: 1235,
    );
    final first = await SyncCryptography.verificationCode(
      localEphemeralKeyPair: offerA.ephemeralKeyPair,
      remoteEphemeralPublicKey: offerB.offer.ephemeralPublicKey,
      transcript: const {'deviceName': 'B'},
    );
    final changed = await SyncCryptography.verificationCode(
      localEphemeralKeyPair: offerB.ephemeralKeyPair,
      remoteEphemeralPublicKey: offerA.offer.ephemeralPublicKey,
      transcript: const {'deviceName': 'Mallory'},
    );
    expect(first, isNot(changed));
  });

  test('incremental acknowledgement and tombstone propagation', () async {
    final a = AppDatabase.forTesting(NativeDatabase.memory());
    final b = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async {
      await a.close();
      await b.close();
    });
    await a.setSetting('device_id', 'a');
    await b.setSetting('device_id', 'b');
    await a.setSetting('ledger_id', 'ledger');
    await b.setSetting('ledger_id', 'ledger');
    for (final values in [(a, 'b'), (b, 'a')]) {
      await values.$1.trustDevice(
        deviceId: values.$2,
        ledgerId: 'ledger',
        displayName: values.$2,
        deviceType: 'test',
        signingPublicKey: base64Encode(List<int>.filled(32, 1)),
        exchangePublicKey: base64Encode(List<int>.filled(32, 2)),
      );
    }
    await a.addAccount(name: 'Cash', type: 'cash', openingBalanceMinor: 0);
    final first = await SyncEngine(a).createBatch('b');
    await SyncEngine(
      b,
    ).applyBatch(first, sessionId: 'acceptance-first-123', method: 'test');
    final acknowledgement = await SyncEngine(b).createBatch('a');
    await SyncEngine(a).applyBatch(
      acknowledgement,
      sessionId: 'acceptance-ack-12345',
      method: 'test',
    );
    await a.addEntry(
      kind: 'income',
      occurredAt: DateTime.utc(2026, 8, 1),
      amountMinor: 100,
      accountId: (await a.getActiveAccounts()).single.id,
      description: 'Incremental',
    );
    final incremental = await SyncEngine(a).createBatch('b');
    expect(incremental.changes, hasLength(1));
    expect(incremental.changes.single.recordType, 'transaction');
    await SyncEngine(b).applyBatch(
      incremental,
      sessionId: 'acceptance-second-12',
      method: 'test',
    );
    final entry = (await a.getEntries()).single;
    await a.softDeleteEntry(entry.id);
    final deletion = await SyncEngine(a).createBatch('b');
    await SyncEngine(
      b,
    ).applyBatch(deletion, sessionId: 'acceptance-delete-12', method: 'test');
    expect(await b.getEntries(), isEmpty);
    final tombstone = await (b.select(
      b.ledgerEntries,
    )..where((row) => row.id.equals(entry.id))).getSingle();
    expect(tombstone.deletedAt, isNotNull);
  });

  test('unsupported schema is rejected before mutation', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    await database.setSetting('device_id', 'destination');
    await database.setSetting('ledger_id', 'ledger');
    await database.trustDevice(
      deviceId: 'source',
      ledgerId: 'ledger',
      displayName: 'Source',
      deviceType: 'test',
      signingPublicKey: base64Encode(List<int>.filled(32, 1)),
      exchangePublicKey: base64Encode(List<int>.filled(32, 2)),
    );
    await expectLater(
      SyncEngine(database).applyBatch(
        const SyncBatch(
          protocolVersion: 1,
          schemaVersion: 999,
          ledgerId: 'ledger',
          sourceDeviceId: 'source',
          destinationDeviceId: 'destination',
          checkpoint: 0,
          acknowledgedRemoteSequence: 0,
          maxSequence: 0,
          changes: [],
        ),
        sessionId: 'schema-mismatch-123',
        method: 'test',
      ),
      throwsFormatException,
    );
    expect(await database.getActiveAccounts(), isEmpty);
  });
}
