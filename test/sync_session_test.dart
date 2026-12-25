import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/security_store.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/local_addresses.dart';
import 'package:justnumbers/sync/local_sync_service.dart';
import 'package:justnumbers/sync/pairing_service.dart';
import 'package:justnumbers/sync/sync_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a Wi-Fi address is preferred over VPN and virtual adapters', () {
    expect(
      rankLocalAddresses([
        (adapter: 'NordLynx', address: '10.5.0.2'),
        (adapter: 'vEthernet (WSL)', address: '172.28.0.1'),
        (adapter: 'Ethernet 3', address: '169.254.10.1'),
        (adapter: 'Wi-Fi', address: '192.168.1.20'),
        (adapter: 'Ethernet', address: '10.0.0.8'),
      ]),
      ['192.168.1.20', '10.0.0.8', '10.5.0.2', '172.28.0.1'],
    );
    expect(discoveryTargets(['192.168.1.20', '192.168.1.21']), [
      '255.255.255.255',
      '192.168.1.255',
    ]);
  });

  test('automatic sync waits longer when nothing has changed', () {
    final last = DateTime(2026);
    bool due(Duration after, {bool failed = false, bool pending = false}) =>
        AutoSyncPolicy.isDue(
          now: last.add(after),
          lastAttempt: last,
          lastFailed: failed,
          hasPending: pending,
        );
    expect(due(const Duration(seconds: 20), pending: true), isTrue);
    expect(due(const Duration(seconds: 20)), isFalse);
    expect(due(const Duration(minutes: 11)), isTrue);
    expect(
      due(const Duration(seconds: 20), pending: true, failed: true),
      isFalse,
    );
  });

  test('pairing falls back to another address of the same device', () async {
    final a = AppDatabase.forTesting(NativeDatabase.memory());
    final b = AppDatabase.forTesting(NativeDatabase.memory());
    final host = PairingService(a, DeviceIdentityStore(MemorySecretStore()));
    final join = PairingService(b, DeviceIdentityStore(MemorySecretStore()));
    addTearDown(() async {
      await host.close();
      await join.close();
      await a.close();
      await b.close();
    });
    final offered = await host.host(
      deviceName: 'PC',
      deviceType: 'windows',
      bindAddress: InternetAddress.loopbackIPv4,
      advertisedAddress: '127.0.0.2',
      alternateAddresses: ['127.0.0.1'],
    );
    final joined = await join.join(
      offered.offer.encode(),
      deviceName: 'Phone',
      deviceType: 'android',
    );
    expect(
      (await offered.candidate).verificationCode,
      joined.candidate.verificationCode,
    );
    await Future.wait([offered.confirm(true), joined.confirm(true)]);
    expect(await b.getTrustedDevices(), hasLength(1));
  });

  test('two open ledgers exchange changes and stop when locked', () async {
    final root = await Directory.systemTemp.createTemp('justnumbers-session-');
    addTearDown(() => root.delete(recursive: true));
    final keys = [
      for (var i = 0; i < 2; i++) DeviceIdentityStore(MemorySecretStore()),
    ];
    final securities = <SecurityController>[];
    final sessions = <SyncSession>[];
    addTearDown(() async {
      for (final security in securities) {
        if (security.appController != null) await security.lock();
        security.dispose();
      }
    });
    for (var i = 0; i < 2; i++) {
      final security = SecurityController(
        configStore: FileSecurityConfigStore(
          directory: Directory('${root.path}/$i/config'),
        ),
        secretStore: MemorySecuritySecretStore(),
        encryption: DatabaseEncryptionService(
          documentsDirectory: Directory('${root.path}/$i/data'),
        ),
      );
      securities.add(security);
      await security.initialize();
      await security.setup(
        credentialType: CredentialType.pin,
        credential: '735190',
        recoveryConfirmed: false,
        autoLockSeconds: 300,
      );
      await security.finishRecoveryConfirmation(confirmed: true);
      await security.appController!.database.setSetting('ledger_id', 'shared');
      final session = SyncSession(
        controller: security.appController!,
        security: security,
        identityStore: keys[i],
        bindAddress: InternetAddress.loopbackIPv4,
        backupDirectory: Directory('${root.path}/$i/backups'),
        discovery: false,
      );
      sessions.add(session);
    }
    final [AppController a, AppController b] = [
      for (final security in securities) security.appController!,
    ];
    final ids = [
      await a.database.ensureDevice(),
      await b.database.ensureDevice(),
    ];

    await sessions[0].resume();
    expect(sessions[0].local, isNull, reason: 'nothing is paired yet');

    for (final (app, other) in [(a, 1), (b, 0)]) {
      final identity = await keys[other].loadOrCreate(ids[other]);
      await app.database.trustDevice(
        deviceId: ids[other],
        ledgerId: 'shared',
        displayName: 'Device $other',
        deviceType: 'windows',
        signingPublicKey: base64Encode(await identity.signingPublicKey),
        exchangePublicKey: base64Encode(await identity.exchangePublicKey),
      );
    }
    await sessions[0].paired();
    expect(sessions[0].automatic, isTrue);
    await sessions[1].setAutomatic(true);
    await b.addAccount(
      name: 'From B',
      type: 'cash',
      openingBalance: const Money(500),
    );

    sessions[0].nearby = [
      NearbySyncDevice(
        deviceId: ids[1],
        displayName: 'Device 1',
        address: InternetAddress.loopbackIPv4,
        port: sessions[1].local!.port,
        lastSeen: DateTime.now().toUtc(),
      ),
    ];
    await sessions[0].syncAutomatically();
    expect(sessions[0].notice, startsWith('Automatic sync with Device 1'));
    expect(a.accounts.single.name, 'From B');

    final notice = sessions[0].notice = 'unchanged';
    await sessions[0].syncAutomatically();
    expect(sessions[0].notice, notice, reason: 'too soon to repeat');

    await securities[0].lock();
    expect(sessions[0].isActive(), isFalse);
    expect(sessions[0].local, isNull);
  });
}
