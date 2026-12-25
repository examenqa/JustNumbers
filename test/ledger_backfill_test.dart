import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/sync/models.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'support/legacy_baseline_fixture.dart';
import 'support/recording_query_executor.dart';

void main() {
  late AppDatabase db;
  late sqlite.Database native;
  late RecordingQueries queries;
  setUp(() async {
    native = sqlite.sqlite3.openInMemory();
    createLegacyBaselineFixture(native);
    queries = RecordingQueries();
    db = AppDatabase.forTesting(
      NativeDatabase.opened(
        native,
        closeUnderlyingOnClose: false,
      ).interceptWith(queries),
    );
    await addLegacyPlanning(db);
  });
  tearDown(() async {
    await db.close();
    native.close();
  });

  Future<int> journalCount() async =>
      (await db
              .customSelect('SELECT COUNT(*) AS n FROM sync_journal_entries')
              .getSingle())
          .read<int>('n');

  for (final type in ['category', 'transaction']) {
    for (final fault in ['missing_journal', 'corrupt_payload']) {
      test(
        'startup rejects $type $fault before legacy category repair',
        () async {
          registerLedgerReadFunctions(native);
          await db.customStatement("UPDATE categories SET name='Groceries'");
          await db.backfillSyncBaseline();
          final id = '$type-000000';
          if (fault == 'missing_journal') {
            await db.customStatement(
              'DELETE FROM sync_journal_entries WHERE record_type=? AND record_id=?',
              [type, id],
            );
          } else {
            await db.customStatement(
              type == 'category'
                  ? 'UPDATE categories SET sort_order=999 WHERE id=?'
                  : 'UPDATE ledger_entries SET amount_minor=999 WHERE id=?',
              [id],
            );
          }
          final record = await db.readSyncRecord(type, id);
          final sequence = await db.getSetting('sync_sequence');
          final lamport = await db.getSetting('sync_lamport');
          final journals = await journalCount();
          final controller = AppController(
            db,
            clock: () => DateTime(2026, 9, 18),
          );
          try {
            await controller.initialize();
            expect(controller.error, contains('sync history is incomplete'));
            expect(controller.snapshot, isNull);
            expect(await db.readSyncRecord(type, id), record);
            expect(await journalCount(), journals);
            expect(await db.getSetting('sync_sequence'), sequence);
            expect(await db.getSetting('sync_lamport'), lamport);
          } finally {
            await controller.closeDatabase();
            controller.dispose();
          }
        },
      );
    }
  }

  test('real v1 migration creates empty baseline metadata and preserves values', () async {
    expect((await db.getActiveAccounts()).single.openingBalanceMinor, 10000);
    expect((await db.getEntries()).single.amountMinor, 100);
    expect((await db.getEntries()).single.loanPrincipalMinor, isNull);
    expect(await journalCount(), 0);
    for (final table in legacyTableTypes.values) {
      final n =
          (await db
                  .customSelect(
                    "SELECT COUNT(*) AS n FROM $table WHERE content_hash='' AND version_vector_json='{}'",
                  )
                  .getSingle())
              .read<int>('n');
      expect(n, 1, reason: table);
    }
  });

  test('pre-v4 imported payload authenticates before nullable defaults and timestamp normalization', () async {
    await db.backfillSyncBaseline();
    final payload = Map<String, Object?>.from(
      (await db.readSyncRecord('transaction', 'transaction-000000'))!,
    );
    final priorHash = payload.remove('contentHash') as String;
    payload.remove('loanPrincipalMinor');
    payload.remove('loanInterestMinor');
    final vector = VersionVector.fromJson(payload['versionVectorJson'])
        .increment('remote-device');
    payload['versionVectorJson'] = vector.encode();
    payload['description'] = 'Old-schema remote edit';
    payload['modifiedByDevice'] = 'remote-device';
    payload['modifiedAt'] = DateTime.utc(
      2026,
      1,
      2,
      0,
      0,
      0,
      123,
    ).millisecondsSinceEpoch;
    payload['revision'] = 2;
    final hash = crypto.sha256
        .convert(utf8.encode(canonicalJson(payload)))
        .toString();
    payload['contentHash'] = hash;
    await db.transaction(
      () => db.applyIncomingChange(
        SyncChange(
          sequence: 99,
          lamport: 99,
          recordType: 'transaction',
          recordId: 'transaction-000000',
          operation: 'upsert',
          schemaVersion: 2,
          vector: vector,
          baseHash: priorHash,
          contentHash: hash,
          changedFields: {'description'},
          payload: payload,
        ),
        sourceDeviceId: 'remote-device',
      ),
    );
    final sequence = await db.getSetting('sync_sequence');
    await db.backfillSyncBaseline();
    expect(await db.getSetting('sync_sequence'), sequence);
    expect(
      (await db.readSyncRecord(
        'transaction',
        'transaction-000000',
      ))!['contentHash'],
      hash,
    );
    await (db.delete(
      db.syncJournalEntries,
    )..where((j) => j.contentHash.equals(hash))).go();
    // The old baseline still exists, but is not evidence for the current version.
    await expectLater(
      db.backfillSyncBaseline(),
      throwsA(
        isA<BaselineIntegrityException>().having(
          (e) => e.code,
          'code',
          'missing_journal',
        ),
      ),
    );
  });

  test('empty hash with history and malformed vectors stop instead of being repaired', () async {
    await db.backfillSyncBaseline();
    final account = (await db.readSyncRecord('account', 'account-000000'))!;
    await db.customStatement("UPDATE accounts SET content_hash=''");
    await expectLater(
      db.backfillSyncBaseline(),
      throwsA(isA<BaselineIntegrityException>()),
    );
    await db.customStatement(
      'UPDATE accounts SET content_hash=?,version_vector_json=?',
      [account['contentHash'], '{"device":1.5}'],
    );
    await expectLater(
      db.backfillSyncBaseline(),
      throwsA(isA<BaselineIntegrityException>()),
    );
  });

  for (final type in legacyTableTypes.keys) {
    for (final position in [0, 50, 100]) {
      test(
        '$type missing journal at $position survives interruption and reopen',
        () async {
          await db.close();
          native.close();
          native = sqlite.sqlite3.openInMemory();
          createLegacyBaselineFixture(
            native,
            entryCount: 201,
            relatedCount: 201,
          );
          db = AppDatabase.forTesting(
            NativeDatabase.opened(native, closeUnderlyingOnClose: false),
          );
          await addLegacyPlanning(db, count: 201);
          await db.backfillSyncBaseline();
          final id = '$type-${position.toString().padLeft(6, '0')}';
          await (db.delete(db.syncJournalEntries)..where(
                (j) => j.recordType.equals(type) & j.recordId.equals(id),
              ))
              .go();
          final sequence = await db.getSetting('sync_sequence');
          for (var attempt = 0; attempt < 2; attempt++) {
            await expectLater(
              db.backfillSyncBaseline(),
              throwsA(
                isA<BaselineIntegrityException>().having(
                  (e) => e.recordId,
                  'recordId',
                  id,
                ),
              ),
            );
            expect(await journalCount(), 1406);
            expect(await db.getSetting('sync_sequence'), sequence);
            await db.close();
            db = AppDatabase.forTesting(
              NativeDatabase.opened(native, closeUnderlyingOnClose: false),
            );
          }
        },
      );
    }
    test(
      '$type tombstone baseline survives restart and corrupt payloads fail closed',
      () async {
        final table = legacyTableTypes[type]!;
        await db.customStatement('UPDATE $table SET deleted_at=?', [
          1770000000,
        ]);
        await db.backfillSyncBaseline();
        final before = await db.readSyncRecord(type, '$type-000000');
        await db.close();
        db = AppDatabase.forTesting(
          NativeDatabase.opened(
            native,
            closeUnderlyingOnClose: false,
          ).interceptWith(queries),
        );
        await db.backfillSyncBaseline();
        expect(await db.readSyncRecord(type, '$type-000000'), before);
        await db.customStatement('UPDATE $table SET modified_by_device=?', [
          'tampered',
        ]);
        await expectLater(
          db.backfillSyncBaseline(),
          throwsA(isA<BaselineIntegrityException>()),
        );
      },
    );
    test(
      '$type missing baseline is created once and repeated preparation is a no-op',
      () async {
        await db.backfillSyncBaseline();
        final payload = await db.readSyncRecord(type, '$type-000000');
        expect(payload!['contentHash'], isNotEmpty);
        final matches =
            await (db.select(db.syncJournalEntries)..where(
                  (j) =>
                      j.recordType.equals(type) &
                      j.recordId.equals('$type-000000'),
                ))
                .get();
        expect(matches, hasLength(1));
        expect(matches.single.contentHash, payload['contentHash']);
        final sequence = await db.getSetting('sync_sequence');
        final lamport = await db.getSetting('sync_lamport');
        final count = await journalCount();
        await db.backfillSyncBaseline();
        expect(await db.readSyncRecord(type, '$type-000000'), payload);
        expect(await db.getSetting('sync_sequence'), sequence);
        expect(await db.getSetting('sync_lamport'), lamport);
        expect(await journalCount(), count);
      },
    );

    test(
      '$type valid hash without its journal stops preparation on every retry',
      () async {
        await db.backfillSyncBaseline();
        // Fault injection only; not a historical fixture generation method.
        await (db.delete(
          db.syncJournalEntries,
        )..where((j) => j.recordType.equals(type))).go();
        final before = await db.readSyncRecord(type, '$type-000000');
        final sequence = await db.getSetting('sync_sequence');
        for (var attempt = 0; attempt < 2; attempt++) {
          await expectLater(
            db.backfillSyncBaseline(),
            throwsA(
              isA<BaselineIntegrityException>()
                  .having((e) => e.code, 'code', 'missing_journal')
                  .having((e) => e.recordType, 'recordType', type),
            ),
          );
          expect(await db.readSyncRecord(type, '$type-000000'), before);
          expect(await db.getSetting('sync_sequence'), sequence);
        }
      },
    );
  }

  test(
    'supported v1 migration reaches the same column schema as a fresh database',
    () async {
      final fresh = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        for (final table in [
          ...legacyTableTypes.values,
          'app_settings',
          'sync_journal_entries',
        ]) {
          Future<Map<String, List<Object?>>> columns(
            AppDatabase target,
          ) async => {
            for (final row
                in await target.customSelect('PRAGMA table_info($table)').get())
              row.read<String>('name'): [
                row.data['type'],
                row.data['notnull'],
                row.data['dflt_value'],
                row.data['pk'],
              ],
          };
          expect(await columns(db), await columns(fresh), reason: table);
        }
      } finally {
        await fresh.close();
      }
    },
  );

  test('controller serializes initialization and drains lock-triggered cancellation', () async {
    await db.close();
    native.close();
    native = sqlite.sqlite3.openInMemory();
    createLegacyBaselineFixture(native, entryCount: 201, relatedCount: 201);
    db = AppDatabase.forTesting(
      NativeDatabase.opened(native, closeUnderlyingOnClose: false),
    );
    final controller = AppController(db);
    Future<void>? closing;
    var sawPreparation = false;
    controller.addListener(() {
      sawPreparation |= controller.preparing;
      if (controller.preparationCompleted >= 100 && closing == null) {
        closing = controller.closeDatabase();
      }
    });
    final first = controller.initialize();
    final second = controller.initialize();
    expect(identical(first, second), isTrue);
    await first;
    await closing;
    expect(sawPreparation, isTrue);
    expect(closing, isNotNull);
    expect(controller.hasLoaded, isFalse);
    expect(controller.accounts, isEmpty);
    controller.dispose();
    db = AppDatabase.forTesting(
      NativeDatabase.opened(native, closeUnderlyingOnClose: false),
    );
    expect(
      (await db.readSyncRecord('account', 'account-000099'))!['contentHash'],
      isNotEmpty,
    );
    expect(
      (await db.readSyncRecord('account', 'account-000100'))!['contentHash'],
      isEmpty,
    );
    await db.backfillSyncBaseline();
  });

  test('legacy category repair during initialization does not hydrate full history', () async {
    await db.close();
    native.close();
    native = sqlite.sqlite3.openInMemory();
    createLegacyBaselineFixture(native, entryCount: 201);
    db = AppDatabase.forTesting(
      NativeDatabase.opened(
        native,
        closeUnderlyingOnClose: false,
      ).interceptWith(queries),
    );
    await db.customStatement("UPDATE categories SET name='Groceries'");
    queries.enabled = true;
    queries.onSelect = (r) {
      if (r.columns.contains('occurred_at')) {
        expect(r.rowCount, lessThanOrEqualTo(100), reason: r.sql);
      }
    };
    await db.seedDefaults();
    await db.backfillSyncBaseline();
    final category = (await db.getVisibleCategories('expense'))
        .singleWhere((c) => c.name == 'Groceries');
    final count =
        (await db
                .customSelect(
                  'SELECT COUNT(*) AS n FROM ledger_entries WHERE category_id=?',
                  variables: [Variable<String>(category.id)],
                )
                .getSingle())
            .read<int>('n');
    expect(count, 201);
  });

  test('matching journals use an indexed lookup rather than scanning history per record', () async {
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT * FROM sync_journal_entries '
          'WHERE record_type=? AND record_id=? AND content_hash=? ORDER BY local_sequence DESC LIMIT 1',
          variables: [
            const Variable('transaction'),
            const Variable('id'),
            const Variable('hash'),
          ],
        )
        .get();
    final details = plan.map((r) => r.read<String>('detail')).join('\n');
    expect(details, contains('SEARCH'), reason: details);
    expect(details, isNot(contains('SCAN')), reason: details);
  });

  for (final stage in ['before_hash', 'before_journal', 'before_commit']) {
    test(
      '$stage fault rolls back vector hash journal and allocated counters',
      () async {
        final original = await db.readSyncRecord('account', 'account-000000');
        var injected = false;
        queries.beforeWrite = (sql, args) {
          if (!injected &&
              ((stage == 'before_hash' && sql.contains('SET content_hash')) ||
                  (stage == 'before_journal' &&
                      sql.startsWith('INSERT INTO "sync_journal_entries"')))) {
            injected = true;
            throw StateError('Injected batch failure');
          }
        };
        if (stage == 'before_commit') {
          queries.beforeCommit = () {
            injected = true;
            throw StateError('Injected commit failure');
          };
        }
        await expectLater(db.backfillSyncBaseline(), throwsStateError);
        expect(injected, isTrue);
        expect(await db.readSyncRecord('account', 'account-000000'), original);
        expect(await db.getSetting('sync_sequence'), isNull);
        expect(await db.getSetting('sync_lamport'), isNull);
        expect(await journalCount(), 0);
        queries.beforeWrite = null;
        queries.beforeCommit = null;
        await db.backfillSyncBaseline();
        expect(await journalCount(), 7);
        expect(await db.getSetting('sync_sequence'), '7');
      },
    );
  }

  test('cancel after a committed batch and reopen resumes without duplicate sequences', () async {
    await db.close();
    native.close();
    native = sqlite.sqlite3.openInMemory();
    createLegacyBaselineFixture(native, entryCount: 201, relatedCount: 201);
    db = AppDatabase.forTesting(
      NativeDatabase.opened(
        native,
        closeUnderlyingOnClose: false,
      ).interceptWith(queries),
    );
    await addLegacyPlanning(db, count: 201);
    var completed = 0;
    await expectLater(
      db.backfillSyncBaseline(
        isCancelled: () => completed >= 100,
        onProgress: (n) => completed = n,
      ),
      throwsStateError,
    );
    expect(await journalCount(), 100);
    expect(await db.getSetting('sync_sequence'), '100');
    await db.close();
    db = AppDatabase.forTesting(
      NativeDatabase.opened(
        native,
        closeUnderlyingOnClose: false,
      ).interceptWith(queries),
    );
    queries.enabled = true;
    queries.onSelect = (r) =>
        expect(r.rowCount, lessThanOrEqualTo(100), reason: r.sql);
    await db.backfillSyncBaseline();
    expect(await journalCount(), 1407);
    expect(await db.getSetting('sync_sequence'), '1407');
    await db.backfillSyncBaseline();
    expect(await journalCount(), 1407);
    expect(await db.getSetting('sync_sequence'), '1407');
  });
}
