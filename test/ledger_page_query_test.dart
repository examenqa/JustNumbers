import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';

import 'support/ledger_read_fixture.dart';

void main() {
  late ReadFixture f;
  setUp(() async => f = await createReadFixture());
  tearDown(() => f.db.close());

  for (final size in [0, 1, 50, 51, 101]) {
    test(
      '$size entries have complete stable pages with counts and clamping',
      () async {
        for (var i = 0; i < size; i++) {
          await addReadEntry(f, 'Row $i');
        }
        // Independent small-fixture oracle, never used by a production reader.
        final expected = await f.db.getEntries();
        expected.sort((a, b) => b.id.compareTo(a.id));
        final ids = <String>[];
        final pageCount = size == 0 ? 1 : (size + 49) ~/ 50;
        for (var page = 0; page < pageCount; page++) {
          final result = await f.reader.entriesPage(page: page, generation: 7);
          expect(
            result.rows.length,
            size - page * 50 > 50 ? 50 : size - page * 50,
          );
          expect(result.page, page);
          expect(result.totalCount, size);
          expect(result.matchedCount, size);
          expect(result.generation, 7);
          ids.addAll(result.rows.map((e) => e.id));
          expect(() => result.rows.clear(), throwsUnsupportedError);
        }
        expect(ids, expected.map((e) => e.id));
        expect(ids.toSet(), hasLength(size));
        expect((await f.reader.entriesPage(page: 999)).page, pageCount - 1);
      },
    );
  }

  test('literal and Unicode search retains Dart substring semantics', () async {
    for (final text in [
      'Rate 20%',
      'literal_under',
      r'file\name',
      'CAFÉ purchase',
      '東京 café',
      'two  spaces',
      "quote' OR 1=1 --",
    ]) {
      await addReadEntry(f, text);
    }
    for (final check in <(String, int)>[
      ('%', 1),
      ('_', 1),
      (r'\', 1),
      ('東京', 1),
      ('  ', 1),
      ("' OR 1=1 --", 1),
      ('absent', 0),
      ('', 7),
      ('café', 7),
    ]) {
      final result = await f.reader.entriesPage(query: check.$1);
      expect(result.matchedCount, check.$2, reason: check.$1);
      expect(result.totalCount, 7);
      expect(result.rows, hasLength(check.$2));
    }
    // Rename the source account so the descriptions, not its label, match café.
    await (f.db.update(f.db.accounts)..where((a) => a.id.equals(f.accountId)))
        .write(const AccountsCompanion(name: Value('Other bank')));
    expect((await f.reader.entriesPage(query: 'CAFÉ')).matchedCount, 2);
  });

  test('search uses category names and archived account fallbacks', () async {
    final category = (await f.db.getVisibleCategories('expense')).first;
    await addReadEntry(f, 'purchase', categoryId: category.id);
    expect((await f.reader.entriesPage(query: category.name)).matchedCount, 1);
    await (f.db.update(f.db.categories)..where((c) => c.id.equals(category.id)))
        .write(const CategoriesCompanion(hidden: Value(true)));
    // Hiding stops offering a category; existing entries keep its name.
    expect((await f.reader.entriesPage(query: category.name)).matchedCount, 1);
    expect(
      (await f.reader.entriesPage(query: 'uncategorised')).matchedCount,
      0,
    );
    await (f.db.update(f.db.accounts)..where((a) => a.id.equals(f.accountId)))
        .write(const AccountsCompanion(status: Value('archived')));
    expect((await f.reader.entriesPage(query: 'CAFÉ')).matchedCount, 0);
    expect(
      (await f.reader.entriesPage(query: 'archived account')).matchedCount,
      1,
    );
    await (f.db.update(
      f.db.categories,
    )..where((c) => c.id.equals(category.id))).write(
      CategoriesCompanion(
        hidden: const Value(false),
        deletedAt: Value(DateTime(2026)),
      ),
    );
    expect(
      (await f.reader.entriesPage(query: 'uncategorised')).matchedCount,
      1,
    );
  });

  test(
    'kind filtering counts matches independently and tombstones are absent',
    () async {
      await addReadEntry(f, 'one', kind: 'income');
      await addReadEntry(f, 'two');
      final result = await f.reader.entriesPage(kind: 'income');
      expect(result.rows.single.description, 'one');
      expect(result.matchedCount, 1);
      expect(result.totalCount, 2);
      await f.db.softDeleteEntry(result.rows.single.id);
      expect((await f.reader.entriesPage(kind: 'income')).matchedCount, 0);
      expect((await f.reader.entriesPage()).totalCount, 1);
    },
  );

  test('invalid pages and kinds are rejected before a database read', () async {
    await expectLater(f.reader.entriesPage(page: -1), throwsArgumentError);
    await expectLater(
      f.reader.entriesPage(kind: "expense'"),
      throwsArgumentError,
    );
  });

  test(
    'date order uses persisted epoch values and the Drift table mapper',
    () async {
      await addReadEntry(
        f,
        'local midnight',
        date: DateTime(2026, 9, 1, 0, 0, 0, 123),
      );
      await addReadEntry(
        f,
        'UTC midnight',
        date: DateTime.utc(2026, 9, 1, 0, 0, 0, 987),
      );
      final persisted = await f.db.getEntries();
      final page = await f.reader.entriesPage();
      expect(page.rows.map((e) => e.id), persisted.map((e) => e.id));
      for (final entry in page.rows) {
        final original = persisted.singleWhere((e) => e.id == entry.id);
        expect(entry.toJson(), original.toJson());
        expect(entry.occurredAt.isUtc, isFalse);
        expect(entry.occurredAt.millisecond, 0);
      }
    },
  );

  test('page ordering does not sort the complete eligible history', () async {
    final plan = await f.db
        .customSelect(
          'EXPLAIN QUERY PLAN '
          'SELECT e.* FROM ledger_entries e WHERE e.deleted_at IS NULL '
          'ORDER BY e.occurred_at DESC,e.id DESC LIMIT 50 OFFSET 100',
        )
        .get();
    final details = plan.map((r) => r.read<String>('detail')).join('\n');
    expect(details, isNot(contains('USE TEMP B-TREE')), reason: details);
  });

  test(
    'encrypted background connection registers Unicode search after reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp('jn-paged-read-');
      final file = File('${directory.path}/synthetic.sqlite');
      final key = List<int>.generate(32, (i) => i);
      var db = AppDatabase.secure(key, file: file);
      try {
        await db.addAccount(
          name: '東京 CAFÉ',
          type: 'bank',
          openingBalanceMinor: 0,
        );
        final account = (await db.getActiveAccounts()).single;
        await db.addEntry(
          kind: 'income',
          occurredAt: DateTime(2026, 9, 18),
          amountMinor: 100,
          accountId: account.id,
          description: 'Sample',
        );
        await db.close();
        db = AppDatabase.secure(key, file: file);
        final result = await SqlLedgerReader(db).entriesPage(query: 'café');
        expect(result.rows.single.description, 'Sample');
        expect(result.matchedCount, 1);
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
