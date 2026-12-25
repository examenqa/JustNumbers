import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/framed_connection.dart';
import 'package:justnumbers/sync/models.dart';
import 'package:justnumbers/sync/pairing_service.dart';

void main() {
  late AppDatabase a, b;
  late PairingService host, join;
  late DeviceIdentityStore aKeys, bKeys;
  late DateTime now;
  setUp(() async {
    now = DateTime.now().toUtc();
    a = AppDatabase.forTesting(NativeDatabase.memory());
    b = AppDatabase.forTesting(NativeDatabase.memory());
    await a.setSetting('device_id', 'a');
    await b.setSetting('device_id', 'b');
    await a.setSetting('ledger_id', 'ledger-a');
    await b.setSetting('ledger_id', 'ledger-b');
    aKeys = DeviceIdentityStore(MemorySecretStore());
    bKeys = DeviceIdentityStore(MemorySecretStore());
    host = PairingService(a, aKeys, clock: () => now);
    join = PairingService(b, bKeys, clock: () => now);
  });
  tearDown(() async {
    await host.close();
    await join.close();
    await a.close();
    await b.close();
  });
  Future<PairingHostSession> start() => host.host(
    deviceName: 'Host',
    deviceType: 'windows',
    bindAddress: InternetAddress.loopbackIPv4,
    advertisedAddress: '127.0.0.1',
  );

  for (final hostFirst in [true, false]) {
    test(
      'both real pairing endpoints approve in ${hostFirst ? 'host' : 'joiner'} order',
      () async {
        final offer = await start();
        final session = await join.join(
          offer.offer.encode(),
          deviceName: 'Phone',
          deviceType: 'android',
        );
        final candidate = await offer.candidate;
        expect(candidate.verificationCode, session.candidate.verificationCode);
        expect(await b.ensureLedgerId(), 'ledger-b');
        expect(await a.getTrustedDevices(), isEmpty);
        expect(() => candidate.signingPublicKey[0] = 0, throwsUnsupportedError);
        if (hostFirst) {
          await Future.wait([offer.confirm(true), session.confirm(true)]);
        } else {
          await Future.wait([session.confirm(true), offer.confirm(true)]);
        }
        expect(await b.ensureLedgerId(), 'ledger-a');
        expect((await a.getTrustedDevices()).single.deviceId, 'b');
        expect((await b.getTrustedDevices()).single.deviceId, 'a');
        await expectLater(session.confirm(true), throwsStateError);
      },
    );
  }

  test('decline and disconnect preserve ledger and trust', () async {
    final offer = await start();
    final session = await join.join(
      offer.offer.encode(),
      deviceName: 'Phone',
      deviceType: 'android',
    );
    await offer.candidate;
    final failed = expectLater(offer.completed, throwsA(anything));
    await session.confirm(false);
    await failed;
    expect(await b.ensureLedgerId(), 'ledger-b');
    expect(await a.getTrustedDevices(), isEmpty);
    expect(await b.getTrustedDevices(), isEmpty);
  });

  test('F14 a goal-only ledger cannot adopt a foreign ledger', () async {
    await b.savePlanningItem(
      kind: 'goal',
      name: 'Keep my goal',
      amountMinor: 1000,
    );
    final offer = await start();
    await expectLater(
      join.join(
        offer.offer.encode(),
        deviceName: 'Phone',
        deviceType: 'android',
      ),
      throwsStateError,
    );
    expect(await b.ensureLedgerId(), 'ledger-b');
  });

  test('data added while confirmation is open prevents adoption', () async {
    final offer = await start();
    final session = await join.join(
      offer.offer.encode(),
      deviceName: 'Phone',
      deviceType: 'android',
    );
    await offer.candidate;
    await b.savePlanningItem(
      kind: 'goal',
      name: 'Added while pairing',
      amountMinor: 1000,
    );
    await Future.wait([
      offer.confirm(true),
      expectLater(session.confirm(true), throwsStateError),
    ]);
    expect(await b.ensureLedgerId(), 'ledger-b');
    expect(await b.getTrustedDevices(), isEmpty);
  });

  test(
    'expiry after displaying codes refuses approval on both endpoints',
    () async {
      final offer = await start();
      final session = await join.join(
        offer.offer.encode(),
        deviceName: 'Phone',
        deviceType: 'android',
      );
      await offer.candidate;
      now = now.add(const Duration(minutes: 4));
      await expectLater(offer.confirm(true), throwsStateError);
      await expectLater(session.confirm(true), throwsStateError);
      expect(await a.getTrustedDevices(), isEmpty);
      expect(await b.ensureLedgerId(), 'ledger-b');
    },
  );

  test(
    'revocation while approval is open cannot be undone by pairing',
    () async {
      final offer = await start();
      final session = await join.join(
        offer.offer.encode(),
        deviceName: 'Phone',
        deviceType: 'android',
      );
      final candidate = await offer.candidate;
      await host.trust(candidate);
      await a.revokeDevice('b');
      await Future.wait([
        expectLater(offer.confirm(true), throwsA(anything)),
        expectLater(session.confirm(true), throwsA(anything)),
      ]);
      expect((await a.getTrustedDevice('b'))!.trustStatus, 'revoked');
      expect(await b.ensureLedgerId(), 'ledger-b');
    },
  );

  test('F06 signed replacement candidate after display is rejected', () async {
    final offer = await start();
    final socket = await Socket.connect('127.0.0.1', offer.offer.port);
    final connection = FramedConnection(socket);
    try {
      final first = await responseFor(
        offer.offer,
        await bKeys.loadOrCreate('b'),
      );
      await connection.send(first);
      final shown = await offer.candidate;
      final other = await responseFor(
        offer.offer,
        await DeviceIdentityStore(MemorySecretStore()).loadOrCreate('attacker'),
      );
      final rejected = expectLater(offer.completed, throwsFormatException);
      await connection.send(other);
      await rejected;
      expect(shown.deviceId, 'b');
      await expectLater(offer.confirm(true), throwsStateError);
      expect(await a.getTrustedDevices(), isEmpty);
    } finally {
      await connection.close();
    }
  });

  for (final mutation in [
    'wrong-hash',
    'unsigned',
    'out-of-order',
    'oversize',
  ]) {
    test('pairing rejects $mutation messages without creating trust', () async {
      final offer = await start();
      final connection = FramedConnection(
        await Socket.connect('127.0.0.1', offer.offer.port),
      );
      try {
        final rejected = expectLater(offer.completed, throwsA(anything));
        if (mutation == 'out-of-order') {
          await connection.send({'kind': 'pair-confirm-v2', 'accepted': true});
        } else if (mutation == 'oversize') {
          connection.socket.add(List.filled(16385, 65));
          await connection.socket.flush();
        } else {
          final identity = await bKeys.loadOrCreate('b');
          final response = await responseFor(offer.offer, identity);
          await connection.send(response);
          await offer.candidate;
          final unsigned = <String, Object?>{
            'kind': 'pair-confirm-v2',
            'accepted': true,
            'deviceId': 'b',
            'transcriptHash': 'wrong',
          };
          if (mutation == 'wrong-hash') {
            final signature = await Ed25519().sign(
              utf8.encode(canonicalJson(unsigned)),
              keyPair: identity.signingKeyPair,
            );
            unsigned['signature'] = base64Encode(signature.bytes);
          }
          await connection.send(unsigned);
        }
        await rejected;
        expect(await a.getTrustedDevices(), isEmpty);
      } finally {
        await connection.close();
      }
    });
  }

  test(
    'closing services cancels pending pairing and preserves identity',
    () async {
      final offer = await start();
      final session = await join.join(
        offer.offer.encode(),
        deviceName: 'Phone',
        deviceType: 'android',
      );
      await offer.candidate;
      await host.close();
      await join.close();
      await expectLater(offer.confirm(true), throwsStateError);
      await expectLater(session.confirm(true), throwsStateError);
      expect(await b.ensureLedgerId(), 'ledger-b');
      expect(await a.getTrustedDevices(), isEmpty);
    },
  );
}

Future<Map<String, Object?>> responseFor(
  PairingOffer offer,
  DeviceIdentity identity,
) async {
  final ephemeral = await X25519().newKeyPair();
  final unsigned = <String, Object?>{
    'kind': 'pair-response',
    'protocolVersion': 2,
    'ledgerId': offer.ledgerId,
    'deviceId': identity.deviceId,
    'deviceName': 'Candidate',
    'deviceType': 'windows',
    'signingPublicKey': base64Encode(await identity.signingPublicKey),
    'exchangePublicKey': base64Encode(await identity.exchangePublicKey),
    'ephemeralPublicKey': base64Encode(
      (await ephemeral.extractPublicKey()).bytes,
    ),
    'nonce': base64Encode(List.filled(16, 1)),
  };
  final signature = await Ed25519().sign(
    utf8.encode(canonicalJson({'offer': offer.toJson(), 'response': unsigned})),
    keyPair: identity.signingKeyPair,
  );
  return {...unsigned, 'signature': base64Encode(signature.bytes)};
}
