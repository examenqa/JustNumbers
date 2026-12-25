import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/core/planning.dart';
import 'package:justnumbers/core/report_csv.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_models.dart';

import 'support/ledger_read_fixture.dart';

void main() {
  late ReadFixture f;
  final now = DateTime(2026, 9, 18, 12);
  setUp(() async => f = await createReadFixture());
  tearDown(() => f.db.close());

  test(
    'explicit CSV rows match the selected summary and neutralize text formulas',
    () async {
      await addReadEntry(f, '=1+1', kind: 'income', amount: 1000);
      await addReadEntry(f, '@SUM(1,1)', amount: 300);
      await addReadEntry(f, 'Pending', amount: 900, status: 'pending');
      await addReadEntry(f, 'Future', amount: 700, date: DateTime(2026, 9, 19));
      await addReadEntry(
        f,
        'Previous period',
        amount: 500,
        date: DateTime(2026, 8, 1),
      );
      final summary = await f.reader.reportSummary(ReportRange.thisMonth, now);
      final rows = await f.reader.legacyReportRows(ReportRange.thisMonth, now);
      expect(summary.entryCount, 2);
      expect(rows, hasLength(2));
      expect(
        rows.map((e) => e.description),
        unorderedEquals(['=1+1', '@SUM(1,1)']),
      );
      final csv = ReportCsv.encode(
        rows,
        accountName: (_) => '+1+1',
        categoryName: (_) => '-1+1',
      );
      expect(csv, contains('"\'=1+1"'));
      expect(csv, contains('"\'@SUM(1,1)"'));
      expect(csv, contains('"\'+1+1"'));
      expect(csv, contains('"\'-1+1"'));
      expect(csv, contains('-3.00'));
      expect(csv, isNot(contains('Pending')));
      expect(csv, isNot(contains('Future')));
    },
  );

  test('empty ledger has opening balances and zero summaries', () async {
    final home = await f.reader.homeSummary(now);
    expect(home.facts.combinedBalanceMinor, 10000);
    expect(home.facts.incomeThisMonthMinor, 0);
    expect(home.facts.expensesThisMonthMinor, 0);
    expect(home.totalEntries, 0);
    expect(home.pendingEntries, 0);
    expect(home.recent, isEmpty);
    final report = await f.reader.reportSummary(ReportRange.all, now);
    expect(
      (report.entryCount, report.incomeMinor, report.expenseMinor),
      (0, 0, 0),
    );
    expect(report.expensesByDisplayName, isEmpty);
  });

  test(
    'posted summaries exclude pending future and deleted but recent does not',
    () async {
      await addReadEntry(f, 'income', kind: 'income', amount: 1000);
      await addReadEntry(f, 'expense', amount: 300);
      await addReadEntry(f, 'pending', amount: 900, status: 'pending');
      await addReadEntry(f, 'future', amount: 700, date: DateTime(2026, 9, 19));
      final home = await f.reader.homeSummary(now);
      expect(home.facts.combinedBalanceMinor, 10700);
      expect(home.facts.incomeThisMonthMinor, 1000);
      expect(home.facts.expensesThisMonthMinor, 300);
      expect((home.totalEntries, home.pendingEntries), (4, 1));
      expect(home.recent.first.description, 'future');
      final report = await f.reader.reportSummary(ReportRange.thisMonth, now);
      expect(
        (report.entryCount, report.incomeMinor, report.expenseMinor),
        (2, 1000, 300),
      );
      expect(report.expensesByDisplayName, {'Uncategorised': 300});
      final exported = await f.reader.legacyReportRows(
        ReportRange.thisMonth,
        now,
      );
      expect(
        exported.map((e) => e.description),
        unorderedEquals(['income', 'expense']),
      );
      await f.db.softDeleteEntry(
        exported.singleWhere((e) => e.kind == 'expense').id,
      );
      expect(
        (await f.reader.homeSummary(now)).facts.combinedBalanceMinor,
        11000,
      );
    },
  );

  test(
    'transfers and excluded archived balances preserve existing facts',
    () async {
      await f.db.addAccount(
        name: 'Destination',
        type: 'cash',
        openingBalanceMinor: 0,
      );
      final destination = (await f.db.getActiveAccounts()).singleWhere(
        (a) => a.id != f.accountId,
      );
      await addReadEntry(f, 'income', kind: 'income', amount: 1000);
      await addReadEntry(f, 'expense', amount: 300);
      await f.db.addEntry(
        kind: 'transfer',
        occurredAt: now,
        amountMinor: 200,
        accountId: f.accountId,
        destinationAccountId: destination.id,
        description: 'move',
      );
      final home = await f.reader.homeSummary(now);
      expect(home.facts.accountBalances, {
        f.accountId: 10500,
        destination.id: 200,
      });
      expect(home.facts.combinedBalanceMinor, 10700);
      await (f.db.update(f.db.accounts)
            ..where((a) => a.id.equals(destination.id)))
          .write(const AccountsCompanion(included: Value(false)));
      expect(
        (await f.reader.homeSummary(now)).facts.combinedBalanceMinor,
        10500,
      );
      await (f.db.update(f.db.accounts)..where((a) => a.id.equals(f.accountId)))
          .write(const AccountsCompanion(status: Value('archived')));
      final archived = await f.reader.homeSummary(now);
      expect(archived.facts.accountBalances[f.accountId], 500);
      expect(archived.facts.combinedBalanceMinor, 0);
      expect(
        (await f.reader.reportSummary(ReportRange.all, now)).entryCount,
        2,
      );
    },
  );

  test(
    'reports merge display names while budgets retain distinct category IDs',
    () async {
      final categories = (await f.db.getVisibleCategories('expense'))
          .take(3)
          .toList();
      for (final category in categories) {
        await (f.db.update(f.db.categories)
              ..where((c) => c.id.equals(category.id)))
            .write(const CategoriesCompanion(name: Value('Same name')));
      }
      await addReadEntry(f, 'a', amount: 100, categoryId: categories[0].id);
      await addReadEntry(f, 'b', amount: 200, categoryId: categories[1].id);
      await addReadEntry(f, 'c', amount: 300, categoryId: categories[2].id);
      await (f.db.update(f.db.categories)
            ..where((c) => c.id.equals(categories[2].id)))
          .write(const CategoriesCompanion(hidden: Value(true)));
      final report = await f.reader.reportSummary(ReportRange.all, now);
      // A hidden category still labels the entries that use it.
      expect(report.expensesByDisplayName, {'Same name': 600});
      expect(await f.reader.budgetSpending(now, now), {
        categories[0].id: 100,
        categories[1].id: 200,
        categories[2].id: 300,
      });
      expect(
        () => report.expensesByDisplayName.clear(),
        throwsUnsupportedError,
      );
    },
  );

  test(
    'local leap-day month year and posted cutoffs match persisted records',
    () async {
      for (final date in [
        DateTime(2023, 12, 31, 23, 59, 59),
        DateTime(2024, 1, 1),
        DateTime(2024, 2, 29, 23, 59, 59),
        DateTime(2024, 3, 1),
        DateTime(2024, 3, 2),
      ]) {
        await addReadEntry(f, date.toString(), amount: 100, date: date);
      }
      final asOf = DateTime(2024, 3, 1, 10);
      for (final value in [
        (ReportRange.thisMonth, 1),
        (ReportRange.lastMonth, 1),
        (ReportRange.thisYear, 3),
        (ReportRange.all, 4),
      ]) {
        final result = await f.reader.reportSummary(value.$1, asOf);
        expect(result.entryCount, value.$2);
        expect(result.expenseMinor, value.$2 * 100);
        expect(
          await f.reader.legacyReportRows(value.$1, asOf),
          hasLength(value.$2),
        );
      }
      final controller = AppController(f.db, clock: () => asOf);
      await controller.reload();
      final home = await f.reader.homeSummary(asOf);
      expect(
        home.facts.combinedBalanceMinor,
        controller.facts.combinedBalanceMinor,
      );
      expect(
        home.facts.expensesThisMonthMinor,
        controller.facts.expensesThisMonthMinor,
      );
      controller.dispose();
    },
  );

  test(
    'estimate averages three complete months from included accounts only',
    () async {
      await addReadEntry(
        f,
        'June income',
        kind: 'income',
        amount: 1001,
        date: DateTime(2026, 6, 1),
      );
      await addReadEntry(
        f,
        'August expense',
        amount: 301,
        date: DateTime(2026, 8, 31, 23, 59, 59),
      );
      await addReadEntry(
        f,
        'May income',
        kind: 'income',
        amount: 900,
        date: DateTime(2026, 5, 31),
      );
      await addReadEntry(
        f,
        'September income',
        kind: 'income',
        amount: 100,
        date: now,
      );
      await addReadEntry(
        f,
        'pending',
        amount: 800,
        date: DateTime(2026, 8, 1),
        status: 'pending',
      );
      final estimate = await f.reader.estimate(now);
      expect(
        (
          estimate.balanceMinor,
          estimate.incomeMinor,
          estimate.expenseMinor,
          estimate.samples,
        ),
        (11700, 334, 100, 2),
      );
      await (f.db.update(f.db.accounts)..where((a) => a.id.equals(f.accountId)))
          .write(const AccountsCompanion(included: Value(false)));
      final excluded = await f.reader.estimate(now);
      expect(
        (
          excluded.balanceMinor,
          excluded.incomeMinor,
          excluded.expenseMinor,
          excluded.samples,
        ),
        (0, 0, 0, 0),
      );
    },
  );

  test('nearest-third average remains exact above double precision', () {
    final result = PlanningMath.historyFromTotals(
      balanceMinor: 0,
      incomeMinor: 9007199254740995,
      expenseMinor: 2,
      samples: 1,
    );
    expect(result.incomeMinor, 3002399751580332);
    expect(result.expenseMinor, 1);
  });

  test(
    'integer SUM overflow is surfaced, not rounded or returned as zero',
    () async {
      await addReadEntry(f, 'large', kind: 'income');
      await addReadEntry(f, 'one', kind: 'income', amount: 1);
      await (f.db.update(
        f.db.ledgerEntries,
      )..where((e) => e.description.equals('large'))).write(
        const LedgerEntriesCompanion(amountMinor: Value(9223372036854775807)),
      );
      await expectLater(
        f.reader.reportSummary(ReportRange.all, now),
        throwsA(isA<Exception>()),
      );
      await expectLater(f.reader.homeSummary(now), throwsA(isA<Exception>()));
    },
  );

  test(
    'opening plus movement and combined balances reject integer overflow',
    () async {
      await (f.db.update(
        f.db.accounts,
      )..where((a) => a.id.equals(f.accountId))).write(
        const AccountsCompanion(
          openingBalanceMinor: Value(9223372036854775807),
        ),
      );
      await addReadEntry(f, 'one', kind: 'income', amount: 1);
      await expectLater(f.reader.homeSummary(now), throwsA(isA<Exception>()));
    },
  );

  test(
    'home fetches only seven recent records but counts the full ledger',
    () async {
      for (var i = 0; i < 10; i++) {
        await addReadEntry(f, 'Row $i', date: DateTime(2026, 9, i + 1));
      }
      final home = await f.reader.homeSummary(now);
      expect(home.recent.map((e) => e.description), [
        'Row 9',
        'Row 8',
        'Row 7',
        'Row 6',
        'Row 5',
        'Row 4',
        'Row 3',
      ]);
      expect(home.totalEntries, 10);
      expect(() => home.recent.clear(), throwsUnsupportedError);
    },
  );
}
