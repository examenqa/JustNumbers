import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/local_sync_service.dart';
import 'package:justnumbers/sync/models.dart';
import 'package:justnumbers/sync/sync_engine.dart';

TrustedPeerKeys keys(
  DeviceIdentity identity,
  List<int> signing,
  List<int> exchange,
) => TrustedPeerKeys(
  deviceId: identity.deviceId,
  ledgerId: 'ledger',
  signingPublicKey: signing,
  exchangePublicKey: exchange,
);

/// A loopback-only protocol peer. One framed reader spans both handshake and
/// payload. Exercises the actual application's syncWith(), not Dart stream APIs.
/// Full app-server/discovery/device coverage remains a Phase 3 acceptance gate.
void main() {
  test(
    'F05 LAN client completes authenticated handshake and imports response',
    () async {
      final a = AppDatabase.forTesting(NativeDatabase.memory());
      final b = AppDatabase.forTesting(NativeDatabase.memory());
      final identities = DeviceIdentityStore(MemorySecretStore());
      final alice = await identities.loadOrCreate('a');
      final bob = await DeviceIdentityStore(
        MemorySecretStore(),
      ).loadOrCreate('b');
      final aliceKeys = keys(
        alice,
        await alice.signingPublicKey,
        await alice.exchangePublicKey,
      );
      final bobKeys = keys(
        bob,
        await bob.signingPublicKey,
        await bob.exchangePublicKey,
      );
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      Socket? accepted;
      final served = Completer<Object?>();
      final local = LocalSyncService(
        database: a,
        identityStore: identities,
        backupService: EncryptedBackupService(
          database: a,
          encryptionKey: List.filled(32, 1),
          ledgerId: 'ledger',
        ),
      );
      try {
        for (final pair in [(a, 'a', bobKeys), (b, 'b', aliceKeys)]) {
          await pair.$1.setSetting('device_id', pair.$2);
          await pair.$1.setSetting('ledger_id', 'ledger');
          await pair.$1.trustDevice(
            deviceId: pair.$3.deviceId,
            ledgerId: 'ledger',
            displayName: pair.$3.deviceId,
            deviceType: 'windows',
            signingPublicKey: base64Encode(pair.$3.signingPublicKey),
            exchangePublicKey: base64Encode(pair.$3.exchangePublicKey),
          );
        }
        // Model an incremental sync; prevents filesystem safety-backup creation.
        await a.recordSyncHistory(
          peerDeviceId: 'b',
          method: 'test',
          direction: 'import',
          status: 'success',
          changeCount: 0,
          conflictCount: 0,
        );
        await a.addAccount(
          name: 'From A',
          type: 'cash',
          openingBalanceMinor: 100,
        );
        await b.addAccount(
          name: 'From B',
          type: 'cash',
          openingBalanceMinor: 200,
        );
        server.listen((socket) {
          accepted = socket;
          _serve(socket, b, bob, aliceKeys).then(
            (_) => served.complete(null),
            onError: (Object error, StackTrace stack) => served.complete(error),
          );
        });
        final result = await local
            .syncWith(
              NearbySyncDevice(
                deviceId: 'b',
                displayName: 'B',
                address: InternetAddress.loopbackIPv4,
                port: server.port,
                lastSeen: DateTime.now().toUtc(),
              ),
            )
            .timeout(const Duration(seconds: 8));
        expect(await served.future.timeout(const Duration(seconds: 2)), isNull);
        expect(result.applied, greaterThan(0));
        expect(
          (await a.getActiveAccounts()).map((x) => x.name),
          containsAll(['From A', 'From B']),
        );
        expect(
          (await b.getActiveAccounts()).map((x) => x.name),
          containsAll(['From A', 'From B']),
        );
      } finally {
        accepted?.destroy();
        await server.close();
        if (accepted != null) {
          await served.future.timeout(
            const Duration(seconds: 2),
            onTimeout: () =>
                TimeoutException('Loopback peer teardown timed out'),
          );
        }
        await local.close();
        await a.close();
        await b.close();
      }
    },
    timeout: const Timeout(Duration(seconds: 15)),
  );
}

Future<void> _serve(
  Socket socket,
  AppDatabase db,
  DeviceIdentity identity,
  TrustedPeerKeys clientKeys,
) async {
  final lines = StreamIterator(
    socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter()),
  );
  Future<Map<String, dynamic>> read() async {
    if (!await lines.moveNext().timeout(const Duration(seconds: 5))) {
      throw const FormatException(
        'Peer disconnected before completing the protocol.',
      );
    }
    return jsonDecode(lines.current) as Map<String, dynamic>;
  }

  try {
    final ephemeral = await X25519().newKeyPair();
    final nonce = SecretKeyData.random(length: 24).bytes;
    final challenge = <String, Object?>{
      'kind': 'justnumbers-session-challenge-v1',
      'protocolVersion': 1,
      'deviceId': identity.deviceId,
      'sessionId': 'loopback-handshake',
      'nonce': base64Encode(nonce),
      'ephemeralPublicKey': base64Encode(
        (await ephemeral.extractPublicKey()).bytes,
      ),
      'expiresAt': DateTime.now()
          .toUtc()
          .add(const Duration(seconds: 30))
          .toIso8601String(),
    };
    final signature = await Ed25519().sign(
      utf8.encode(canonicalJson(challenge)),
      keyPair: identity.signingKeyPair,
    );
    socket.writeln(
      canonicalJson({...challenge, 'signature': base64Encode(signature.bytes)}),
    );
    await socket.flush();
    final hello = await read();
    final helloSignature = base64Decode(hello.remove('signature') as String);
    final transcript = utf8.encode(
      canonicalJson({'challenge': challenge, 'hello': hello}),
    );
    expect(
      await Ed25519().verify(
        transcript,
        signature: Signature(
          helloSignature,
          publicKey: SimplePublicKey(
            clientKeys.signingPublicKey,
            type: KeyPairType.ed25519,
          ),
        ),
      ),
      isTrue,
    );
    final shared = await X25519().sharedSecretKey(
      keyPair: ephemeral,
      remotePublicKey: SimplePublicKey(
        base64Decode(hello['ephemeralPublicKey'] as String),
        type: KeyPairType.x25519,
      ),
    );
    final key = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: shared,
      nonce: nonce,
      info: utf8.encode('justnumbers-local-session-v1'),
    );
    final sealed = await read();
    final cipher = AesGcm.with256bits();
    final request =
        jsonDecode(
              utf8.decode(
                await cipher.decrypt(
                  SecretBox(
                    base64Decode(sealed['ciphertext'] as String),
                    nonce: base64Decode(sealed['nonce'] as String),
                    mac: Mac(base64Decode(sealed['tag'] as String)),
                  ),
                  secretKey: key,
                  aad: transcript,
                ),
              ),
            )
            as Map<String, dynamic>;
    final clear = await SyncCryptography.decryptSyncFile(
      recipient: identity,
      sender: clientKeys,
      expectedLedgerId: 'ledger',
      envelope: request,
    );
    await SyncEngine(db).applyBatch(
      SyncBatch.fromJson(Map<String, dynamic>.from(clear)),
      sessionId: request['sessionId'] as String,
      method: 'test',
    );
    final response = await SyncCryptography.encryptSyncFile(
      sender: identity,
      recipient: clientKeys,
      ledgerId: 'ledger',
      payload: (await SyncEngine(db).createBatch(clientKeys.deviceId)).toJson(),
    );
    final box = await cipher.encrypt(
      utf8.encode(canonicalJson(response)),
      secretKey: key,
      aad: transcript,
    );
    socket.writeln(
      canonicalJson({
        'kind': 'justnumbers-session-sealed-v1',
        'nonce': base64Encode(box.nonce),
        'ciphertext': base64Encode(box.cipherText),
        'tag': base64Encode(box.mac.bytes),
      }),
    );
    await socket.flush();
  } finally {
    await lines.cancel();
    socket.destroy();
  }
}
