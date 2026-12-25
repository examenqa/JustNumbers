import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/crypto_service.dart';
import 'package:justnumbers/sync/pairing_service.dart';

void main() {
  test(
    'F14 rejected pairing preserves the identity of a goal-only ledger',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final unavailable = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      final port = unavailable.port;
      await unavailable.close();
      try {
        await db.setSetting('ledger_id', 'original');
        await db.savePlanningItem(
          kind: 'goal',
          name: 'Existing goal',
          amountMinor: 10000,
        );
        final identity = await DeviceIdentityStore(
          MemorySecretStore(),
        ).loadOrCreate('remote');
        final offer = await SyncCryptography.createPairingOffer(
          identity: identity,
          ledgerId: 'different-ledger',
          deviceName: 'Remote',
          deviceType: 'windows',
          host: '127.0.0.1',
          port: port,
        );
        await expectLater(
          PairingService(db, DeviceIdentityStore(MemorySecretStore())).join(
            offer.offer.encode(),
            deviceName: 'Local',
            deviceType: 'windows',
          ),
          throwsA(anyOf(isA<SocketException>(), isA<StateError>())),
        );
        expect(await db.ensureLedgerId(), 'original');
        expect((await db.getPlanningItems()).single.name, 'Existing goal');
      } finally {
        await db.close();
      }
    },
  );
}
