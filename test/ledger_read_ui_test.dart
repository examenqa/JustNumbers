import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/latest_ledger_request.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/data/ledger_read_models.dart';
import 'package:justnumbers/data/ledger_reader.dart';
import 'package:justnumbers/data/database.dart' show LedgerEntry;
import 'package:justnumbers/presentation/pages/home_transactions.dart'
    show FactCard;

import 'support/production_app_harness.dart';

class ObservedReader implements LedgerReader {
  ObservedReader(this.delegate);
  final LedgerReader delegate;
  EntryPage? lastPage;
  int pageRequests = 0;
  Completer<void>? gate;
  bool fail = false;
  bool failSnapshot = false;
  int reportRequests = 0;
  int budgetRequests = 0;
  int exportRequests = 0;
  @override
  Future<ReportSummary> reportSummary(ReportRange range, DateTime asOf) async {
    reportRequests++;
    final result = await delegate.reportSummary(range, asOf);
    final waiting = gate;
    gate = null;
    await waiting?.future;
    if (fail) throw StateError('Synthetic report failure');
    return result;
  }

  @override
  Future<Map<String, int>> budgetSpending(DateTime month, DateTime asOf) async {
    budgetRequests++;
    final result = await delegate.budgetSpending(month, asOf);
    final waiting = gate;
    gate = null;
    await waiting?.future;
    if (fail) throw StateError('Synthetic budget failure');
    return result;
  }

  @override
  Future<List<LedgerEntry>> legacyReportRows(ReportRange range, DateTime asOf) {
    exportRequests++;
    return delegate.legacyReportRows(range, asOf);
  }

  @override
  Future<ReloadSnapshot> reloadSnapshot(DateTime asOf) async {
    final result = await delegate.reloadSnapshot(asOf);
    if (failSnapshot) throw StateError('Synthetic snapshot failure');
    return result;
  }

  @override
  Future<EntryPage> entriesPage({
    String query = '',
    String kind = 'all',
    int page = 0,
    int generation = 0,
  }) async {
    pageRequests++;
    final result = await delegate.entriesPage(
      query: query,
      kind: kind,
      page: page,
      generation: generation,
    );
    final waiting = gate;
    gate = null;
    final shouldFail = fail;
    await waiting?.future;
    if (shouldFail) throw StateError('Synthetic query failure');
    lastPage = result;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder get search => find.byWidgetPredicate(
  (w) =>
      w is TextField &&
      w.decoration?.hintText == 'Search descriptions, accounts, categories',
);

Future<Set<String>> seed(ProductionAppHarness fixture, int count) async {
  for (var i = 0; i < count; i++) {
    await fixture.app.database.addEntry(
      kind: i.isEven ? 'income' : 'expense',
      occurredAt: DateTime(2026, 9, 18).subtract(Duration(minutes: i)),
      amountMinor: 100,
      accountId: fixture.app.accounts.single.id,
      description: 'Paged item ${i.toString().padLeft(3, '0')}',
    );
  }
  await fixture.app.reload();
  return (await fixture.app.database.getEntries()).map((e) => e.id).toSet();
}

void main() {
  setUpAll(loadTestFonts);
  testWidgets(
    'report range wins over a delayed summary and rendering never reads export rows',
    (tester) async {
      late ObservedReader reader;
      final f = await ProductionAppHarness.create(
        withAccount: true,
        readerFactory: (r) => reader = ObservedReader(r),
      );
      for (final (date, amount) in [
        (DateTime(2026, 9, 1), 300),
        (DateTime(2026, 8, 1), 700),
      ]) {
        await f.app.database.addEntry(
          kind: 'expense',
          occurredAt: date,
          amountMinor: amount,
          accountId: f.app.accounts.single.id,
          description: 'Report example',
        );
      }
      await f.app.reload();
      await f.mount(tester);
      final gate = reader.gate = Completer<void>();
      await tester.tap(find.text('Reports'));
      for (var i = 0; i < 10 && reader.gate != null; i++) {
        await tester.pump(const Duration(milliseconds: 1));
      }
      expect(reader.reportRequests, 1);
      expect(reader.gate, isNull);
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Last month').last);
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is FactCard && w.label == 'Expenses',
          ),
          matching: find.text(Money(700).format()),
        ),
        findsOneWidget,
      );
      expect(reader.exportRequests, 0);
      await tester.tap(find.text('Export CSV'));
      await tester.pumpAndSettle();
      expect(reader.exportRequests, 0);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(reader.exportRequests, 0);
    },
  );

  testWidgets('budget month uses summaries and estimate overrides survive refresh', (
    tester,
  ) async {
    late ObservedReader reader;
    final f = await ProductionAppHarness.create(
      withAccount: true,
      readerFactory: (r) => reader = ObservedReader(r),
    );
    final category = f.app.categories.firstWhere((c) => c.kind == 'expense');
    await f.app.database.savePlanningItem(
      kind: 'budget',
      name: 'Monthly limit',
      amountMinor: 1000,
      categoryId: category.id,
    );
    for (final (date, amount) in [
      (DateTime(2026, 9, 1), 300),
      (DateTime(2026, 8, 1), 700),
    ]) {
      await f.app.database.addEntry(
        kind: 'expense',
        occurredAt: date,
        amountMinor: amount,
        accountId: f.app.accounts.single.id,
        categoryId: category.id,
        description: 'Budget example',
      );
    }
    await f.app.reload();
    await f.mount(tester);
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    expect(reader.budgetRequests, 1);
    expect(
      find.text(
        '${Money(300).format()} spent of ${Money(1000).format()} planned across budgeted categories',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(reader.budgetRequests, 2);
    expect(
      find.text(
        '${Money(700).format()} spent of ${Money(1000).format()} planned across budgeted categories',
      ),
      findsOneWidget,
    );
    final gate = reader.gate = Completer<void>();
    await tester.tap(find.byTooltip('Next month'));
    for (var i = 0; i < 10 && reader.gate != null; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(reader.gate, isNull);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.text(
        '${Money(700).format()} spent of ${Money(1000).format()} planned across budgeted categories',
      ),
      findsOneWidget,
    );
    reader.fail = true;
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Budget spending could not be loaded'), findsOneWidget);
    reader.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Budget spending could not be loaded'), findsNothing);
    await tester.tap(find.text('Estimations'));
    await tester.pumpAndSettle();
    final field = find.byType(TextField).first;
    await tester.enterText(field, '1234');
    await f.app.reload();
    await tester.pumpAndSettle();
    expect(find.text('1234'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'account rename invalidates a name search without clearing the field',
    (tester) async {
      late ObservedReader reader;
      final f = await ProductionAppHarness.create(
        withAccount: true,
        readerFactory: (r) => reader = ObservedReader(r),
      );
      await seed(f, 1);
      await f.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      await tester.enterText(search, 'Fixture bank');
      await tester.pumpAndSettle();
      expect(find.text('Paged item 000'), findsOneWidget);
      await f.app.updateAccount(
        account: f.app.accounts.single,
        name: 'Renamed bank',
        type: 'bank',
        openingBalance: const Money(100000),
        included: true,
      );
      await tester.pumpAndSettle();
      expect(reader.lastPage!.generation, f.app.generation);
      expect(find.text('No matching entries'), findsOneWidget);
      expect(find.text('Fixture bank'), findsOneWidget);
    },
  );

  testWidgets(
    'pending page disables navigation and active-form lock drains it',
    (tester) async {
      late ObservedReader reader;
      final f = await ProductionAppHarness.create(
        withAccount: true,
        readerFactory: (r) => reader = ObservedReader(r),
      );
      await seed(f, 51);
      await f.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      final gate = reader.gate = Completer<void>();
      await tester.tap(find.byTooltip('Next transaction page'));
      for (var i = 0; i < 10 && reader.gate != null; i++) {
        await tester.pump(const Duration(milliseconds: 1));
      }
      expect(reader.gate, isNull);
      for (final label in [
        'Previous transaction page',
        'Next transaction page',
      ]) {
        expect(
          tester
              .widget<IconButton>(
                find.byWidgetPredicate(
                  (w) => w is IconButton && w.tooltip == label,
                ),
              )
              .onPressed,
          isNull,
        );
      }
      await tester.tap(find.text('Add entry'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsOneWidget);
      final closing = f.security.lock();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Paged item 000'), findsNothing);
      gate.complete();
      await closing;
      await tester.pumpAndSettle();
      expect(f.app.snapshot, isNull);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'failed refresh retains the active search and retry restores freshness',
    (tester) async {
      late ObservedReader reader;
      final f = await ProductionAppHarness.create(
        withAccount: true,
        readerFactory: (r) => reader = ObservedReader(r),
      );
      await seed(f, 1);
      await f.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      await tester.enterText(search, 'Paged');
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();
      reader.failSnapshot = true;
      await f.app.reload();
      await tester.pumpAndSettle();
      expect(find.text('Could not refresh your ledger'), findsOneWidget);
      expect(find.text('Paged'), findsOneWidget);
      reader.failSnapshot = false;
      await tester.tap(find.text('Retry refresh'));
      await tester.pumpAndSettle();
      expect(find.text('Could not refresh your ledger'), findsNothing);
      expect(find.text('Paged'), findsOneWidget);
      expect(find.text('Paged item 000'), findsOneWidget);
    },
  );
  testWidgets(
    'real 51-row pages preserve IDs counts navigation filters and deletion clamp',
    (tester) async {
      late ObservedReader reader;
      final f = await ProductionAppHarness.create(
        withAccount: true,
        readerFactory: (r) => reader = ObservedReader(r),
      );
      final ids = await seed(f, 51);
      final first = await reader.delegate.entriesPage(
        generation: f.app.generation,
      );
      final second = await reader.delegate.entriesPage(
        page: 1,
        generation: f.app.generation,
      );
      expect(first.rows, hasLength(50));
      expect(second.rows, hasLength(1));
      final firstIds = first.rows.map((e) => e.id).toSet();
      final secondIds = second.rows.map((e) => e.id).toSet();
      expect(firstIds.intersection(secondIds), isEmpty);
      expect(firstIds.union(secondIds), unorderedEquals(ids));
      expect((first.page, second.page), (0, 1));
      expect((first.matchedCount, second.matchedCount), (51, 51));
      expect((first.totalCount, second.totalCount), (51, 51));
      expect(first.generation, f.app.generation);
      expect(second.generation, f.app.generation);
      final state = LatestLedgerRequest<EntryPage>();
      await state.load(
        () =>
            reader.delegate.entriesPage(page: 1, generation: f.app.generation),
      );
      expect(state.value!.rows.single.id, second.rows.single.id);
      expect(
        (state.value!.page, state.value!.totalCount, state.value!.matchedCount),
        (1, 51, 51),
      );
      state.dispose();
      await f.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      expect(reader.pageRequests, 1);
      expect(reader.lastPage!.rows, hasLength(50));
      expect(find.text(first.rows.first.description), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) =>
                    w is IconButton && w.tooltip == 'Previous transaction page',
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byTooltip('Next transaction page'));
      await tester.pumpAndSettle();
      expect(reader.lastPage!.page, 1);
      expect(find.text(second.rows.single.description), findsOneWidget);
      expect(find.text(first.rows.first.description), findsNothing);
      expect(find.text('Page 2 of 2'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Next transaction page',
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byTooltip('Previous transaction page'));
      await tester.pumpAndSettle();
      expect(find.text(first.rows.first.description), findsOneWidget);
      await tester.tap(find.byTooltip('Next transaction page'));
      await tester.pumpAndSettle();
      await tester.enterText(search, 'item 00');
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();
      expect((reader.lastPage!.page, reader.lastPage!.matchedCount), (0, 10));
      await tester.enterText(search, '');
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Next transaction page'));
      await tester.pumpAndSettle();
      await f.app.deleteEntry(second.rows.single.id);
      await tester.pumpAndSettle();
      expect(
        (
          reader.lastPage!.page,
          reader.lastPage!.matchedCount,
          reader.lastPage!.totalCount,
        ),
        (0, 50, 50),
      );
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Income').last);
      await tester.pumpAndSettle();
      expect((reader.lastPage!.page, reader.lastPage!.matchedCount), (0, 25));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'query failure is distinct from empty results and retry recovers',
    (tester) async {
      late ObservedReader reader;
      final f = await ProductionAppHarness.create(
        withAccount: true,
        readerFactory: (r) => reader = ObservedReader(r),
      );
      await seed(f, 1);
      reader.fail = true;
      await f.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      expect(find.text('Transactions could not be loaded'), findsOneWidget);
      expect(find.text('Your ledger is empty'), findsNothing);
      reader.fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Paged item 000'), findsOneWidget);
      await tester.enterText(search, 'no matches');
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();
      expect(find.text('No matching entries'), findsOneWidget);
    },
  );

  for (final oldFails in [false, true]) {
    testWidgets(
      'debounce rejects old ${oldFails ? 'failure' : 'rows'} before the new query starts',
      (tester) async {
        late ObservedReader reader;
        final f = await ProductionAppHarness.create(
          withAccount: true,
          readerFactory: (r) => reader = ObservedReader(r),
        );
        await seed(f, 1);
        await f.mount(tester);
        await tester.tap(find.text('Transactions'));
        await tester.pumpAndSettle();
        final gate = reader.gate = Completer<void>();
        reader.fail = oldFails;
        await tester.enterText(search, 'Paged');
        await tester.pump(const Duration(milliseconds: 220));
        for (var i = 0; i < 10 && reader.gate != null; i++) {
          await tester.pump(const Duration(milliseconds: 1));
        }
        expect(
          reader.gate,
          isNull,
          reason: 'Actual database answer must reach the delay gate',
        );
        await tester.enterText(search, 'no matches');
        reader.fail = false;
        gate.complete();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Paged item 000'), findsNothing);
        expect(find.text('Transactions could not be loaded'), findsNothing);
        await tester.pump(const Duration(milliseconds: 220));
        await tester.pumpAndSettle();
        expect(find.text('No matching entries'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
