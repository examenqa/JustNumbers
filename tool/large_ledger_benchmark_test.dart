// Opt-in synthetic workload: flutter test --no-pub tool/large_ledger_benchmark_test.dart
// --dart-define=BENCHMARK_OUTPUT=.docs/performance-baseline.json
// Never opens the user's database. JIT/debug timings are comparative, not UI fps.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/core/planning.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/sync_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('large synthetic encrypted ledger benchmark', () async {
    const output = String.fromEnvironment(
      'BENCHMARK_OUTPUT',
      defaultValue: '.docs/performance-current.json',
    );
    const sizes = String.fromEnvironment(
      'LEDGER_SIZES',
      defaultValue: '10000,100000',
    );
    final results = <Map<String, Object?>>[];
    for (final count in sizes.split(',').map(int.parse)) {
      if (count < 1 || count > 100000) {
        throw ArgumentError('Use 1–100000 entries.');
      }
      final folder = await Directory.systemTemp.createTemp(
        'justnumbers-benchmark-',
      );
      final db = AppDatabase.secure(
        List.filled(32, 17),
        file: File('${folder.path}/bench.sqlite'),
      );
      final today = DateTime(2026, 9, 19);
      final app = AppController(db, clock: () => today);
      final timings = <String, Object?>{'entries': count};
      Future<T> measure<T>(String label, Future<T> Function() action) async {
        final watch = Stopwatch()..start();
        try {
          return await action();
        } finally {
          timings['${label}Ms'] = watch.elapsedMicroseconds / 1000;
          // ignore: avoid_print
          print('$count $label: ${watch.elapsedMilliseconds} ms');
        }
      }

      try {
        await db.setSetting('device_id', 'benchmark');
        await db.setSetting('ledger_id', 'benchmark-ledger');
        await db.seedDefaults();
        for (var i = 0; i < 20; i++) {
          await db.addAccount(
            name: 'Bank $i',
            type: 'bank',
            openingBalanceMinor: 100000,
          );
        }
        final accounts = await db.getActiveAccounts();
        final categories = await db.getVisibleCategories('expense');
        await db.addEntry(
          kind: 'expense',
          occurredAt: today,
          amountMinor: 100,
          accountId: accounts.first.id,
          categoryId: categories.first.id,
          description: 'Sample',
        );
        final sample = (await db.getEntries()).single;
        await db.trustDevice(
          deviceId: 'peer',
          ledgerId: 'benchmark-ledger',
          displayName: 'Synthetic peer',
          deviceType: 'test',
          signingPublicKey: base64Encode(List.filled(32, 1)),
          exchangePublicKey: base64Encode(List.filled(32, 2)),
        );
        await measure('seed', () async {
          for (var offset = 1; offset < count; offset += 500) {
            final end = (offset + 500).clamp(0, count);
            final rows = [
              for (var i = offset; i < end; i++)
                sample.copyWith(
                  id: 'benchmark-$i',
                  description: 'Household transaction $i',
                  accountId: accounts[i % accounts.length].id,
                  categoryId: Value(categories[i % categories.length].id),
                  occurredAt: today.subtract(Duration(days: i % 730)),
                  amountMinor: 100 + i % 10000,
                ),
            ];
            await db.batch((batch) {
              batch.insertAll(
                db.ledgerEntries,
                rows.map((e) => e.toCompanion(false)),
              );
              batch.insertAll(
                db.syncJournalEntries,
                rows.indexed.map(
                  (pair) => SyncJournalEntriesCompanion.insert(
                    localSequence: offset + pair.$1 + 1000,
                    lamport: offset + pair.$1 + 1000,
                    recordType: 'transaction',
                    recordId: pair.$2.id,
                    operation: 'upsert',
                    recordSchemaVersion: 4,
                    versionVectorJson: sample.versionVectorJson,
                    contentHash: sample.contentHash,
                    changedFieldsJson: '[]',
                    payloadJson: jsonEncode(pair.$2.toJson()),
                    createdAt: today,
                  ),
                ),
              );
            });
          }
        });
        await measure('controllerReload', app.reload);
        expect(app.error, isNull);
        // Historical comparison only. This deliberately full reference list is
        // not an app screen path or Deliverable A acceptance fixture.
        final legacyEntries = await db.getEntries();
        expect(legacyEntries.length, count);
        await measure('dashboard20Reads', () async {
          for (var i = 0; i < 20; i++) {
            expect(app.facts.accountBalances.length, 20);
          }
        });
        await measure('categoryBudgets', () async {
          for (final category in categories) {
            PlanningMath.spent(legacyEntries, category.id, today, asOf: today);
          }
        });
        await measure('categoryBudgetsOnePass', () async {
          PlanningMath.spentByCategory(legacyEntries, today, asOf: today);
        });
        await measure('search', () async {
          final found = legacyEntries
              .where(
                (e) => e.description.toLowerCase().contains('transaction 999'),
              )
              .length;
          expect(found, greaterThan(0));
        });
        await measure('snapshot', () async {
          final snapshot = await db.exportSnapshot();
          timings['snapshotBytes'] = utf8.encode(jsonEncode(snapshot)).length;
        });
        await measure('syncBatch', () async {
          final batch = await SyncEngine(db).createBatch('peer');
          timings['syncBatchBytes'] = utf8
              .encode(jsonEncode(batch.toJson()))
              .length;
          timings['syncChanges'] = batch.changes.length;
        });
        final backup = EncryptedBackupService(
          database: db,
          encryptionKey: List.filled(32, 33),
          ledgerId: 'benchmark-ledger',
        );
        try {
          await measure('backup', () async {
            try {
              timings['backupBytes'] = utf8
                  .encode(await backup.encodeBackup())
                  .length;
              timings['backupStatus'] = 'ok';
            } on FormatException catch (error) {
              timings['backupStatus'] = error.message;
            }
          });
        } finally {
          await backup.close();
        }
        timings['rssBytes'] = ProcessInfo.currentRss;
        timings['maxRssBytes'] = ProcessInfo.maxRss;
        timings['databaseBytes'] = await File('${folder.path}/bench.sqlite')
            .length();
        results.add(timings);
      } finally {
        await app.closeDatabase();
        app.dispose();
        await folder.delete(recursive: true);
      }
    }
    await File(output).writeAsString(
      '${const JsonEncoder.withIndent('  ').convert({
        'generatedAtUtc': DateTime.now().toUtc().toIso8601String(),
        'mode': 'Flutter test JIT; SQLCipher background isolate on temporary disk',
        'limitations': ['Synthetic batched rows bypass per-entry validation/journaling costs.', 'Journal payloads are sized realistically but hashes are fixture values; not an import/replay benchmark.', 'Not physical-device frame-rate, cold-start or power-loss measurements.'],
        'results': results,
      })}\n',
    );
  }, timeout: const Timeout(Duration(minutes: 8)));
}
