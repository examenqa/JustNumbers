import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/models.dart';

void main() {
  Future<DeviceIdentity> identity(String id) =>
      DeviceIdentityStore(MemorySecretStore()).loadOrCreate(id);

  Future<TrustedPeerKeys> peer(DeviceIdentity value, String ledger) async =>
      TrustedPeerKeys(
        deviceId: value.deviceId,
        ledgerId: ledger,
        signingPublicKey: await value.signingPublicKey,
        exchangePublicKey: await value.exchangePublicKey,
      );

  test(
    'encrypted sync file authenticates and decrypts only for recipient',
    () async {
      final alice = await identity('alice');
      final bob = await identity('bob');
      final envelope = await SyncCryptography.encryptSyncFile(
        sender: alice,
        recipient: await peer(bob, 'ledger'),
        ledgerId: 'ledger',
        payload: {'amount': 1250, 'memo': 'private'},
        sessionId: 'session-123456789',
      );
      final clear = await SyncCryptography.decryptSyncFile(
        recipient: bob,
        sender: await peer(alice, 'ledger'),
        expectedLedgerId: 'ledger',
        envelope: Map<String, dynamic>.from(envelope),
      );
      expect(clear, {'amount': 1250, 'memo': 'private'});
    },
  );

  test('tampering and wrong recipient are rejected', () async {
    final alice = await identity('alice');
    final bob = await identity('bob');
    final mallory = await identity('mallory');
    final envelope = await SyncCryptography.encryptSyncFile(
      sender: alice,
      recipient: await peer(bob, 'ledger'),
      ledgerId: 'ledger',
      payload: {'amount': 1250},
      sessionId: 'session-123456789',
    );
    final tampered = Map<String, dynamic>.from(envelope);
    final bytes = base64Decode(tampered['ciphertext'] as String);
    bytes[0] ^= 1;
    tampered['ciphertext'] = base64Encode(bytes);
    await expectLater(
      SyncCryptography.decryptSyncFile(
        recipient: bob,
        sender: await peer(alice, 'ledger'),
        expectedLedgerId: 'ledger',
        envelope: tampered,
      ),
      throwsA(anything),
    );
    await expectLater(
      SyncCryptography.decryptSyncFile(
        recipient: mallory,
        sender: await peer(alice, 'ledger'),
        expectedLedgerId: 'ledger',
        envelope: Map<String, dynamic>.from(envelope),
      ),
      throwsA(anything),
    );
  });

  test('pairing QR expires and verification codes match both sides', () async {
    final alice = await identity('alice');
    final bob = await identity('bob');
    final now = DateTime.utc(2026, 8, 1);
    final a = await SyncCryptography.createPairingOffer(
      identity: alice,
      ledgerId: 'ledger',
      deviceName: 'Alice PC',
      deviceType: 'windows',
      host: '192.168.1.2',
      port: 4242,
      now: now,
    );
    final b = await SyncCryptography.createPairingOffer(
      identity: bob,
      ledgerId: 'ledger',
      deviceName: 'Bob phone',
      deviceType: 'android',
      host: '192.168.1.3',
      port: 4243,
      now: now,
    );
    final transcript = {'a': a.offer.toJson(), 'b': b.offer.toJson()};
    final aCode = await SyncCryptography.verificationCode(
      localEphemeralKeyPair: a.ephemeralKeyPair,
      remoteEphemeralPublicKey: b.offer.ephemeralPublicKey,
      transcript: transcript,
    );
    final bCode = await SyncCryptography.verificationCode(
      localEphemeralKeyPair: b.ephemeralKeyPair,
      remoteEphemeralPublicKey: a.offer.ephemeralPublicKey,
      transcript: transcript,
    );
    expect(aCode, bCode);
    expect(aCode, hasLength(6));
    expect(
      () => PairingOffer.decode(
        a.offer.encode(),
        now: now.add(const Duration(minutes: 4)),
      ),
      throwsFormatException,
    );
  });
}
