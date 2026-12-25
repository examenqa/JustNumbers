import 'dart:async';

import 'package:drift/drift.dart' hide Column, isNull, isNotNull;
import 'package:drift/native.dart';

import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/ledger_read_models.dart';
import 'package:justnumbers/data/ledger_reader.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';
import 'package:justnumbers/presentation/app.dart';

import 'support/ledger_read_fixture.dart';
import 'support/recording_query_executor.dart';

// Delays actual SQLite answers, never invents financial results.
class DelayedReader implements LedgerReader {
  DelayedReader(this.delegate);
  final LedgerReader delegate;
  Completer<void>? gate;
  Completer<void>? captured;
  bool fail = false;
  @override
  Future<ReloadSnapshot> reloadSnapshot(DateTime asOf) async {
    final result = await delegate.reloadSnapshot(asOf);
    captured?.complete();
    captured = null;
    final waiting = gate;
    gate = null;
    await waiting?.future;
    if (fail) throw StateError('snapshot query failed');
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'snapshot reuses loan and balance aggregates without full history rows',
    () async {
      final queries = RecordingQueries();
      final db = AppDatabase.forTesting(
        NativeDatabase.memory().interceptWith(queries),
      );
      addTearDown(db.close);
      await db.seedDefaults();
      await db.addAccount(
        name: 'Bank',
        type: 'bank',
        openingBalanceMinor: 10000,
      );
      final account = (await db.getActiveAccounts()).single;
      for (var i = 0; i < 101; i++) {
        await db.addEntry(
          kind: 'expense',
          description: 'Row $i',
          amountMinor: 1,
          accountId: account.id,
          occurredAt: DateTime(2026, 9, 18),
        );
      }
      queries.enabled = true;
      final s = await SqlLedgerReader(db).reloadSnapshot(DateTime(2026, 9, 18));
      expect(s.home.totalEntries, 101);
      expect(s.home.recent, hasLength(7));
      expect(s.home.facts.combinedBalanceMinor, 9899);
      expect(
        queries.selects.where((r) => r.columns.contains('movement')),
        hasLength(1),
      );
      // Empty grouped results have no columns in Drift; observe the emitted query.
      expect(
        queries.selects.where(
          (r) => r.sql.contains('GROUP BY e.loan_payment_id'),
        ),
        hasLength(1),
      );
      for (final row in queries.selects.where(
        (r) => r.columns.contains('occurred_at'),
      )) {
        expect(row.rowCount, lessThanOrEqualTo(7), reason: row.sql);
      }
    },
  );
  testWidgets('resuming the mounted app refreshes calendar-derived totals', (
    tester,
  ) async {
    final f = await tester.runAsync(createReadFixture);
    var now = DateTime(2026, 9, 30, 23, 59);
    final app = AppController(f!.db, clock: () => now);
    await tester.runAsync(() async {
      await addReadEntry(f, 'Tomorrow', amount: 300, date: DateTime(2026, 10));
      await app.initialize();
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(app.closeDatabase);
      app.dispose();
    });
    await tester.pumpWidget(JustNumbersApp(controller: app));
    await tester.pumpAndSettle();
    final before = app.generation;
    now = DateTime(2026, 10, 1);
    await tester.runAsync(() async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      // The generation changes synchronously when the resume observer runs.
      expect(app.generation, before + 1);
      await app.reload();
    });
    await tester.pumpAndSettle();
    expect(app.facts.expensesThisMonthMinor, 300);
  });
  test('snapshot agrees across all summaries and is immutable', () async {
    final f = await createReadFixture();
    addTearDown(f.db.close);
    await addReadEntry(f, 'Expense', amount: 300);
    await addReadEntry(f, 'Income', kind: 'income', amount: 1000);
    final s = await f.reader.reloadSnapshot(DateTime(2026, 9, 18));
    expect(s.home.facts.combinedBalanceMinor, 10700);
    expect(s.home.facts.incomeThisMonthMinor, 1000);
    expect(s.home.facts.expensesThisMonthMinor, 300);
    expect(s.home.totalEntries, 2);
    expect(s.estimate.balanceMinor, 10700);
    expect(s.accounts.single.id, f.accountId);
    expect(() => s.accounts.clear(), throwsUnsupportedError);
    expect(() => s.categories.clear(), throwsUnsupportedError);
    expect(() => s.recurring.clear(), throwsUnsupportedError);
    expect(() => s.planning.clear(), throwsUnsupportedError);
    expect(() => s.loans.clear(), throwsUnsupportedError);
  });
  test(
    'refresh invalidates immediately and publishes only newest generation',
    () async {
      final f = await createReadFixture();
      final reader = DelayedReader(f.reader);
      final app = AppController(
        f.db,
        reader: reader,
        clock: () => DateTime(2026, 9, 18),
      );
      addTearDown(() async {
        await app.closeDatabase();
        app.dispose();
      });
      await app.reload();
      final previous = app.snapshot;
      final oldGeneration = app.generation;
      final captured = reader.captured = Completer<void>();
      final gate = reader.gate = Completer<void>();
      final old = app.reload();
      expect(app.generation, oldGeneration + 1);
      await captured.future;
      await addReadEntry(f, 'New expense', amount: 300);
      final newer = app.reload();
      var sawStale = false;
      app.addListener(() {
        if (app.snapshot != previous && app.snapshot?.home.totalEntries == 0) {
          sawStale = true;
        }
      });
      gate.complete();
      await Future.wait([old, newer]);
      expect(sawStale, isFalse);
      expect(app.snapshot!.home.totalEntries, 1);
      expect(app.facts.combinedBalanceMinor, 9700);
      reader.fail = true;
      final good = app.snapshot;
      await app.reload();
      expect(identical(app.snapshot, good), isTrue);
      expect(app.error, contains('snapshot query failed'));
      reader.fail = false;
      await app.reload();
      expect(app.error, isNull);
    },
  );
  test(
    'lock drains an in-flight read and rejects its result and new work',
    () async {
      final f = await createReadFixture();
      final app = AppController(f.db);
      addTearDown(app.dispose);
      await app.reload();
      final gate = Completer<void>();
      final started = Completer<void>();
      final read = app.readLedger((reader) async {
        final page = await reader.entriesPage();
        started.complete();
        await gate.future;
        return page;
      });
      final rejected = expectLater(read, throwsStateError);
      await started.future;
      var drained = false;
      final close = app.closeDatabase().then((_) => drained = true);
      expect(app.snapshot, isNull);
      expect(app.accounts, isEmpty);
      await expectLater(
        app.readLedger((r) => r.entriesPage()),
        throwsStateError,
      );
      expect(drained, isFalse);
      gate.complete();
      await rejected;
      await close;
      expect(drained, isTrue);
      expect(app.snapshot, isNull);
    },
  );
  test(
    'calendar refresh posts tomorrow entries and updates month totals',
    () async {
      final f = await createReadFixture();
      var now = DateTime(2026, 9, 30, 23, 59);
      await addReadEntry(f, 'Tomorrow', amount: 300, date: DateTime(2026, 10));
      final app = AppController(f.db, clock: () => now);
      addTearDown(() async {
        await app.closeDatabase();
        app.dispose();
      });
      await app.initialize();
      expect(app.facts.combinedBalanceMinor, 10000);
      final generation = app.generation;
      await app.refreshForCalendarChange();
      expect(app.generation, generation);
      now = DateTime(2026, 10, 1);
      await app.refreshForCalendarChange();
      expect(app.generation, generation + 1);
      expect(app.facts.combinedBalanceMinor, 9700);
      expect(app.facts.expensesThisMonthMinor, 300);
      await app.closeDatabase();
      now = DateTime(2026, 10, 2);
      final closedGeneration = app.generation;
      await app.refreshForCalendarChange();
      expect(app.generation, closedGeneration);
      expect(app.snapshot, isNull);
    },
  );
}
