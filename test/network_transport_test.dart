import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/framed_connection.dart';
import 'package:justnumbers/sync/local_sync_service.dart';
import 'package:justnumbers/security/security_controller.dart';

import 'support/production_app_harness.dart';
import 'package:justnumbers/application/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'production lock awaits network shutdown before closing storage',
    () async {
      final harness = await ProductionAppHarness.create();
      final app = harness.app;
      final sync = LocalSyncService(
        database: app.database,
        identityStore: DeviceIdentityStore(MemorySecretStore()),
        isSessionActive: () => harness.security.state == SecurityState.unlocked,
        backupService: EncryptedBackupService(
          database: app.database,
          encryptionKey: List.filled(32, 1),
          ledgerId: 'fixture-ledger',
        ),
      );
      app.addSessionCloser(sync.close);
      final shutdownEntered = Completer<void>();
      final allowShutdown = Completer<void>();
      app.addSessionCloser(() async {
        shutdownEntered.complete();
        await allowShutdown.future;
        // Storage must still be available while a registered operation drains.
        await app.database.getActiveAccounts();
      });
      FramedConnection? pending;
      try {
        await sync.start(
          deviceName: 'Fixture',
          bindAddress: InternetAddress.loopbackIPv4,
          discovery: false,
        );
        pending = FramedConnection(
          await Socket.connect('127.0.0.1', sync.port),
        );
        await pending.read();
        final disconnected = expectLater(pending.read(), throwsA(anything));
        final locking = harness.security.lock();
        await shutdownEntered.future;
        expect(harness.security.state, SecurityState.locked);
        expect(harness.security.appController, isNull);
        var secondCloseFinished = false;
        final secondClose = app.closeDatabase().then(
          (_) => secondCloseFinished = true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(secondCloseFinished, isFalse);
        allowShutdown.complete();
        await locking.timeout(const Duration(seconds: 3));
        await secondClose;
        await disconnected;
        await expectLater(app.database.getActiveAccounts(), throwsA(anything));
      } finally {
        if (!allowShutdown.isCompleted) allowShutdown.complete();
        await pending?.close();
        await sync.close();
        await harness.dispose();
      }
    },
  );

  group('bounded framing', () {
    late ServerSocket server;
    late Socket sender;
    late FramedConnection reader;
    setUp(() async {
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final accepted = server.first;
      sender = await Socket.connect('127.0.0.1', server.port);
      reader = FramedConnection(
        await accepted,
        maxFrameBytes: 100,
        timeout: const Duration(milliseconds: 200),
      );
    });
    tearDown(() async {
      sender.destroy();
      await reader.close();
      await server.close();
    });
    test(
      'fragmented UTF-8 and coalesced frames survive a single reader',
      () async {
        final content = utf8.encode('{"name":"₹ café"}\n{"second":true}\n');
        final first = reader.read();
        for (final byte in content) {
          sender.add([byte]);
        }
        await sender.flush();
        expect((await first)['name'], '₹ café');
        expect((await reader.read())['second'], isTrue);
      },
    );
    test('newline-free input is bounded before decoding', () async {
      final rejected = expectLater(reader.read(), throwsFormatException);
      sender.add(List.filled(101, 65));
      await sender.flush();
      await rejected;
    });
    test('truncated input fails instead of hanging', () async {
      final rejected = expectLater(reader.read(), throwsA(anything));
      sender.write('{"partial":');
      await sender.flush();
      await sender.close();
      await rejected;
    });
    test('stalled read times out and closes the connection', () async {
      await expectLater(reader.read(), throwsA(isA<TimeoutException>()));
      await expectLater(reader.read(), throwsStateError);
    });
    test('malformed UTF-8 is rejected', () async {
      final rejected = expectLater(reader.read(), throwsFormatException);
      sender.add([0xff, 10]);
      await sender.flush();
      await rejected;
    });
  });

  group('real local sync endpoints', () {
    late Directory dir;
    late AppDatabase a, b;
    late LocalSyncService client, server;
    late DeviceIdentityStore aKeys, bKeys;
    late AppController aView, bView;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('justnumbers-phase3-lan-');
      a = AppDatabase.forTesting(NativeDatabase.memory());
      b = AppDatabase.forTesting(NativeDatabase.memory());
      aView = AppController(a);
      bView = AppController(b);
      aKeys = DeviceIdentityStore(MemorySecretStore());
      bKeys = DeviceIdentityStore(MemorySecretStore());
      final alice = await aKeys.loadOrCreate('a');
      final bob = await bKeys.loadOrCreate('b');
      for (final pair in [(a, 'a', bob), (b, 'b', alice)]) {
        await pair.$1.setSetting('device_id', pair.$2);
        await pair.$1.setSetting('ledger_id', 'ledger');
        await pair.$1.trustDevice(
          deviceId: pair.$3.deviceId,
          ledgerId: 'ledger',
          displayName: pair.$3.deviceId,
          deviceType: 'windows',
          signingPublicKey: base64Encode(await pair.$3.signingPublicKey),
          exchangePublicKey: base64Encode(await pair.$3.exchangePublicKey),
        );
      }
      LocalSyncService make(AppDatabase db, DeviceIdentityStore keys) =>
          LocalSyncService(
            database: db,
            identityStore: keys,
            ioTimeout: const Duration(seconds: 2),
            onApplied: identical(db, a) ? aView.reload : bView.reload,
            backupService: EncryptedBackupService(
              database: db,
              encryptionKey: List.filled(32, 1),
              ledgerId: 'ledger',
              backupDirectory: dir,
            ),
          );
      client = make(a, aKeys);
      server = make(b, bKeys);
      await server.start(
        deviceName: 'B',
        bindAddress: InternetAddress.loopbackIPv4,
        discovery: false,
      );
    });
    tearDown(() async {
      await client.close();
      await server.close();
      await aView.closeDatabase();
      await bView.closeDatabase();
      aView.dispose();
      bView.dispose();
      await dir.delete(recursive: true);
    });
    NearbySyncDevice peer(int port) => NearbySyncDevice(
      deviceId: 'b',
      displayName: 'B',
      address: InternetAddress.loopbackIPv4,
      port: port,
      lastSeen: DateTime.now().toUtc(),
    );
    Future<void> seed() async {
      await a.addAccount(
        name: 'A private',
        type: 'cash',
        openingBalanceMinor: 100,
      );
      await b.addAccount(
        name: 'B private',
        type: 'cash',
        openingBalanceMinor: 200,
      );
    }

    test(
      'real client and server transfer both ways and repeated sync is idempotent',
      () async {
        await seed();
        expect(
          (await client.syncWith(peer(server.port))).applied,
          greaterThan(0),
        );
        await client.syncWith(peer(server.port));
        await client.syncWith(peer(server.port));
        expect(
          (await a.getActiveAccounts()).map((r) => r.name),
          containsAll(['A private', 'B private']),
        );
        expect(await b.getActiveAccounts(), hasLength(2));
        expect(aView.accounts, hasLength(2));
        expect(bView.accounts, hasLength(2));
        expect(await dir.list().toList(), isNotEmpty);
      },
    );
    test(
      'fragmentation through a TCP relay preserves authenticated transfers',
      () async {
        await seed();
        final proxy = await Relay.start(server.port, fragment: true);
        try {
          await client.syncWith(peer(proxy.port));
          expect(await a.getActiveAccounts(), hasLength(2));
          expect(await b.getActiveAccounts(), hasLength(2));
        } finally {
          await proxy.close();
        }
      },
    );
    test(
      'lost response after remote commit retries without duplicate records',
      () async {
        await seed();
        final proxy = await Relay.start(server.port, dropResponse: true);
        try {
          await expectLater(
            client.syncWith(peer(proxy.port)),
            throwsA(anything),
          );
        } finally {
          await proxy.close();
        }
        expect(await b.getActiveAccounts(), hasLength(2));
        await client.syncWith(peer(server.port));
        expect(await a.getActiveAccounts(), hasLength(2));
        expect(await b.getActiveAccounts(), hasLength(2));
      },
    );
    test('revoked server and revoked client cannot synchronize', () async {
      await seed();
      await b.revokeDevice('a');
      await expectLater(client.syncWith(peer(server.port)), throwsA(anything));
      expect(await b.getActiveAccounts(), hasLength(1));
      await a.revokeDevice('b');
      await expectLater(client.syncWith(peer(server.port)), throwsStateError);
      expect(await a.getActiveAccounts(), hasLength(1));
    });
    test(
      'malformed handshake does not break the server for subsequent clients',
      () async {
        final bad = FramedConnection(
          await Socket.connect('127.0.0.1', server.port),
        );
        await bad.read();
        await bad.send({'kind': 'not-a-handshake'});
        await expectLater(bad.read(), throwsA(anything));
        await bad.close();
        await seed();
        await client.syncWith(peer(server.port));
        expect(await b.getActiveAccounts(), hasLength(2));
      },
    );
    test('closing server destroys active inbound sockets', () async {
      final pending = FramedConnection(
        await Socket.connect('127.0.0.1', server.port),
      );
      await pending.read();
      final ended = expectLater(pending.read(), throwsA(anything));
      await server.close().timeout(const Duration(seconds: 2));
      await ended;
      await pending.close();
      expect(await b.getActiveAccounts(), isEmpty);
    });
    test(
      'closing client cancels an outbound handshake before database shutdown',
      () async {
        final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        final accepted = silent.first;
        final rejected = expectLater(
          client.syncWith(peer(silent.port)),
          throwsA(anything),
        );
        final socket = await accepted;
        await client.close().timeout(const Duration(seconds: 2));
        await rejected;
        socket.destroy();
        await silent.close();
        expect(await a.getActiveAccounts(), isEmpty);
      },
    );
  });
}

/// Raw loopback relay to exercise real endpoints across transport boundaries.
class Relay {
  Relay(this.server, this.target, this.fragment, this.dropResponse);
  final ServerSocket server;
  final int target;
  final bool fragment, dropResponse;
  final sockets = <Socket>[];
  final tasks = <Future<void>>[];
  int get port => server.port;
  static Future<Relay> start(
    int target, {
    bool fragment = false,
    bool dropResponse = false,
  }) async {
    final relay = Relay(
      await ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
      target,
      fragment,
      dropResponse,
    );
    relay.server.listen((socket) {
      relay.tasks.add(relay.connect(socket));
    });
    return relay;
  }

  Future<void> connect(Socket downstream) async {
    sockets.add(downstream);
    try {
      final upstream = await Socket.connect('127.0.0.1', target);
      sockets.add(upstream);
      await Future.wait([
        pump(downstream, upstream, false),
        pump(upstream, downstream, true),
      ]);
    } catch (_) {
      downstream.destroy();
    }
  }

  Future<void> pump(Socket from, Socket to, bool response) async {
    var lines = 0;
    try {
      await for (final chunk in from) {
        for (var start = 0; start < chunk.length;) {
          if (dropResponse && response && lines >= 1) {
            from.destroy();
            to.destroy();
            return;
          }
          final end = fragment || (dropResponse && response)
              ? start + 1
              : chunk.length;
          final bytes = chunk.sublist(start, end);
          lines += bytes.where((b) => b == 10).length;
          to.add(bytes);
          start = end;
          if (fragment && start % 17 == 0) await to.flush();
        }
        await to.flush();
      }
    } catch (_) {
      /* Connection failure is an intentional test case. */
    } finally {
      from.destroy();
      to.destroy();
    }
  }

  Future<void> close() async {
    await server.close();
    for (final socket in sockets) {
      socket.destroy();
    }
    await Future.wait(tasks);
  }
}
