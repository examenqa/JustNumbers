import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:justnumbers/security/security_store.dart';
import 'package:justnumbers/sync/sync_engine.dart';
import 'support/production_app_harness.dart';

void main() {
  test(
    'F02 security configuration recovers from its sibling previous file',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'justnumbers-review-config-',
      );
      try {
        final store = FileSecurityConfigStore(directory: dir);
        await store.write(testSecurityConfig());
        await File(
          '${dir.path}/security.json',
        ).rename('${dir.path}/security.json.previous');
        expect((await store.read())?.ledgerId, 'fixture-ledger');
        expect(File('${dir.path}/security.json').existsSync(), isTrue);
      } finally {
        await dir.delete(recursive: true);
      }
    },
  );

  test(
    'F15 wrong-key preparation rejects through its returned Future',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'justnumbers-regression-key-',
      );
      try {
        final encryption = DatabaseEncryptionService(documentsDirectory: dir);
        await encryption.prepareEncryptedDatabase(List.filled(32, 1));
        final returned = Completer<bool>();
        final leaked = <Object>[];
        runZonedGuarded(() async {
          try {
            await encryption.prepareEncryptedDatabase(List.filled(32, 2));
            returned.complete(false);
          } catch (_) {
            returned.complete(true);
          }
        }, (error, stack) => leaked.add(error));
        final rejected = await returned.future.timeout(
          const Duration(seconds: 5),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(
          rejected,
          isTrue,
          reason: 'Verification must be awaited by the caller.',
        );
        expect(
          leaked,
          isEmpty,
          reason: 'No detached verification error may escape.',
        );
      } finally {
        await dir.delete(recursive: true);
      }
    },
  );

  test('F04 edits after restore converge to the new value on a peer', () async {
    final a = AppDatabase.forTesting(NativeDatabase.memory());
    final b = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      for (final pair in [(a, 'a', 'b'), (b, 'b', 'a')]) {
        await pair.$1.setSetting('device_id', pair.$2);
        await pair.$1.setSetting('ledger_id', 'ledger');
        await pair.$1.trustDevice(
          deviceId: pair.$3,
          ledgerId: 'ledger',
          displayName: pair.$3,
          deviceType: 'windows',
          signingPublicKey: base64Encode(List.filled(32, 1)),
          exchangePublicKey: base64Encode(List.filled(32, 2)),
        );
      }
      await a.addAccount(
        name: 'Original',
        type: 'bank',
        openingBalanceMinor: 0,
      );
      final account = (await a.getActiveAccounts()).single;
      final snapshot = await a.exportSnapshot();
      await a.updateAccount(
        id: account.id,
        name: 'Before restore',
        type: 'bank',
        openingBalanceMinor: 0,
        included: true,
      );
      await SyncEngine(b).applyBatch(
        await SyncEngine(a).createBatch('b'),
        sessionId: 'before-restore',
        method: 'test',
      );
      await a.replaceFromSnapshot(snapshot);
      await a.updateAccount(
        id: account.id,
        name: 'After restore',
        type: 'bank',
        openingBalanceMinor: 0,
        included: true,
      );
      final result = await SyncEngine(b).applyBatch(
        await SyncEngine(a).createBatch('b'),
        sessionId: 'after-restore',
        method: 'test',
      );
      expect(result.applied, greaterThan(0));
      expect((await b.getActiveAccounts()).single.name, 'After restore');
      expect((await a.getActiveAccounts()).single.name, 'After restore');
    } finally {
      await a.close();
      await b.close();
    }
  });
}
