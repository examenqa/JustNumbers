import 'package:drift/drift.dart';

import '../core/planning.dart';

import 'database.dart';
import 'ledger_read_models.dart';
import 'ledger_read_sql.dart';
import 'ledger_reader.dart';

final class SqlLedgerReader implements LedgerReader {
  SqlLedgerReader(this.database);
  final AppDatabase database;

  @override
  Future<ReloadSnapshot> reloadSnapshot(DateTime asOf) =>
      database.transaction(() async {
        final accounts = List<Account>.unmodifiable(
          await database.getActiveAccounts(),
        );
        final categories = List<Category>.unmodifiable([
          ...await database.getVisibleCategories('income'),
          ...await database.getVisibleCategories('expense'),
        ]);
        final recurring = List<RecurringTemplate>.unmodifiable(
          await database.getRecurring(),
        );
        final planning = List<PlanningItem>.unmodifiable(
          await database.getPlanningItems(),
        );
        final balances = await _balances(asOf, accounts: accounts);
        final payments = await loanPaymentTotals(asOf);
        final loans = await _reconciledLoans(payments);
        final home = await _home(asOf, balances);
        final estimate = await _estimate(asOf, balances.combined);
        return (
          accounts: accounts,
          categories: categories,
          recurring: recurring,
          planning: planning,
          loans: loans,
          home: home,
          loanPayments: payments,
          estimate: estimate,
        );
      });
  @override
  Future<Map<String, LoanPaymentTotals>> loanPaymentTotals(
    DateTime asOf,
  ) async {
    final rows = await database
        .customSelect(
          '''
SELECT e.loan_payment_id, SUM(coalesce(e.loan_principal_minor,0)) AS principal,
  SUM(e.amount_minor) AS cash FROM ledger_entries e
WHERE ${LedgerReadSql.posted} AND e.loan_payment_id IS NOT NULL
GROUP BY e.loan_payment_id
''',
          variables: [Variable<DateTime>(_postedEnd(asOf))],
        )
        .get();
    return Map<String, LoanPaymentTotals>.unmodifiable({
      for (final row in rows)
        row.read<String>('loan_payment_id'): (
          principalMinor: row.read<int>('principal'),
          cashMinor: row.read<int>('cash'),
        ),
    });
  }

  @override
  Future<List<Loan>> reconciledLoans(DateTime asOf) =>
      database.transaction(() async {
        return _reconciledLoans(await loanPaymentTotals(asOf));
      });

  Future<List<Loan>> _reconciledLoans(
    Map<String, LoanPaymentTotals> totals,
  ) async {
    final rows =
        await (database.select(database.loans)
              ..where((l) => l.deletedAt.isNull())
              ..orderBy([(l) => OrderingTerm.asc(l.dueDay)]))
            .get();
    if (rows.isEmpty) return const <Loan>[];
    return List<Loan>.unmodifiable(
      rows.map((loan) {
        final balance = _checked(
          BigInt.from(loan.outstandingMinor) -
              BigInt.from(totals[loan.id]?.principalMinor ?? 0),
        );
        return loan.copyWith(
          outstandingMinor: balance,
          status: balance < 0
              ? 'overpaid'
              : balance == 0
              ? 'paid'
              : 'active',
        );
      }),
    );
  }

  @override
  Future<HomeSummary> homeSummary(DateTime asOf) =>
      database.transaction(() async {
        final balances = await _balances(asOf);
        return _home(asOf, balances);
      });

  Future<HomeSummary> _home(
    DateTime asOf,
    ({Map<String, int> byAccount, int combined}) balances,
  ) async {
    final report = await _reportTotals(ReportRange.thisMonth, asOf);
    final counts = await database
        .customSelect(
          'SELECT COUNT(*) AS total, '
          "COALESCE(SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END),0) AS pending "
          'FROM ledger_entries WHERE deleted_at IS NULL',
        )
        .getSingle();
    final recent = await database
        .customSelect(
          'SELECT * FROM ledger_entries '
          'WHERE deleted_at IS NULL ORDER BY occurred_at DESC,id DESC LIMIT 7',
        )
        .get();
    return (
      facts: DashboardFacts(
        combinedBalanceMinor: balances.combined,
        incomeThisMonthMinor: report.read<int>('income'),
        expensesThisMonthMinor: report.read<int>('expense'),
        accountBalances: balances.byAccount,
      ),
      recent: List<LedgerEntry>.unmodifiable(
        recent.map((r) => database.ledgerEntries.map(r.data)),
      ),
      totalEntries: counts.read<int>('total'),
      pendingEntries: counts.read<int>('pending'),
    );
  }

  @override
  Future<CashEstimate> estimate(DateTime asOf) =>
      database.transaction(() async {
        final balances = await _balances(asOf);
        return _estimate(asOf, balances.combined);
      });

  Future<CashEstimate> _estimate(DateTime asOf, int combined) async {
    final row = await database
        .customSelect(
          '''
SELECT COUNT(*) AS samples,
  COALESCE(SUM(CASE WHEN e.kind='income' THEN e.amount_minor ELSE 0 END),0) AS income,
  COALESCE(SUM(CASE WHEN e.kind='expense' THEN e.amount_minor ELSE 0 END),0) AS expense
FROM ledger_entries e INNER JOIN accounts a ON a.id=e.account_id
  AND a.deleted_at IS NULL AND a.status='active' AND a.included=1
WHERE ${LedgerReadSql.posted} AND e.kind<>'transfer'
  AND e.occurred_at >= ? AND e.occurred_at < ?
''',
          variables: [
            Variable<DateTime>(_postedEnd(asOf)),
            Variable<DateTime>(DateTime(asOf.year, asOf.month - 3)),
            Variable<DateTime>(DateTime(asOf.year, asOf.month)),
          ],
        )
        .getSingle();
    return PlanningMath.historyFromTotals(
      balanceMinor: combined,
      incomeMinor: row.read<int>('income'),
      expenseMinor: row.read<int>('expense'),
      samples: row.read<int>('samples'),
    );
  }

  @override
  Future<ReportSummary> reportSummary(ReportRange range, DateTime asOf) =>
      database.transaction(() async {
        final totals = await _reportTotals(range, asOf);
        final filter = _reportFilter(range, asOf);
        final groups = await database.customSelect('''
SELECT coalesce(c.name,'Uncategorised') AS label, SUM(e.amount_minor) AS amount
FROM ledger_entries e ${LedgerReadSql.reportCategories}
WHERE ${filter.where} AND e.kind='expense' GROUP BY coalesce(c.name,'Uncategorised')
''', variables: filter.variables).get();
        return (
          entryCount: totals.read<int>('n'),
          incomeMinor: totals.read<int>('income'),
          expenseMinor: totals.read<int>('expense'),
          expensesByDisplayName: Map<String, int>.unmodifiable({
            for (final row in groups)
              row.read<String>('label'): row.read<int>('amount'),
          }),
        );
      });
  @override
  Future<Map<String, int>> budgetSpending(DateTime month, DateTime asOf) async {
    final rows = await database
        .customSelect(
          '''
SELECT e.category_id, SUM(e.amount_minor) AS amount FROM ledger_entries e
WHERE ${LedgerReadSql.posted} AND e.kind='expense' AND e.category_id IS NOT NULL
  AND e.occurred_at >= ? AND e.occurred_at < ? GROUP BY e.category_id
''',
          variables: [
            Variable<DateTime>(_postedEnd(asOf)),
            Variable<DateTime>(DateTime(month.year, month.month)),
            Variable<DateTime>(DateTime(month.year, month.month + 1)),
          ],
        )
        .get();
    return Map<String, int>.unmodifiable({
      for (final row in rows)
        row.read<String>('category_id'): row.read<int>('amount'),
    });
  }

  @override
  Future<List<LedgerEntry>> legacyReportRows(
    ReportRange range,
    DateTime asOf,
  ) async {
    // Explicit export only. Normal report rendering consumes reportSummary.
    final filter = _reportFilter(range, asOf);
    final rows = await database
        .customSelect(
          'SELECT e.* FROM ledger_entries e '
          'WHERE ${filter.where} ORDER BY e.occurred_at DESC,e.id DESC',
          variables: filter.variables,
        )
        .get();
    return List<LedgerEntry>.unmodifiable(
      rows.map((r) => database.ledgerEntries.map(r.data)),
    );
  }

  static DateTime _postedEnd(DateTime asOf) =>
      DateTime(asOf.year, asOf.month, asOf.day + 1);

  static ({String where, List<Variable<Object>> variables}) _reportFilter(
    ReportRange range,
    DateTime asOf,
  ) {
    var where = "${LedgerReadSql.posted} AND e.kind<>'transfer'";
    final variables = <Variable<Object>>[Variable<DateTime>(_postedEnd(asOf))];
    if (range != ReportRange.all) {
      final start = switch (range) {
        ReportRange.lastMonth => DateTime(asOf.year, asOf.month - 1),
        ReportRange.thisYear => DateTime(asOf.year),
        _ => DateTime(asOf.year, asOf.month),
      };
      final end = switch (range) {
        ReportRange.lastMonth => DateTime(asOf.year, asOf.month),
        ReportRange.thisYear => DateTime(asOf.year + 1),
        _ => DateTime(asOf.year, asOf.month + 1),
      };
      where += ' AND e.occurred_at >= ? AND e.occurred_at < ?';
      variables.addAll([Variable<DateTime>(start), Variable<DateTime>(end)]);
    }
    return (where: where, variables: variables);
  }

  Future<QueryRow> _reportTotals(ReportRange range, DateTime asOf) {
    final filter = _reportFilter(range, asOf);
    return database.customSelect('''
SELECT COUNT(*) AS n,
  COALESCE(SUM(CASE WHEN e.kind='income' THEN e.amount_minor ELSE 0 END),0) AS income,
  COALESCE(SUM(CASE WHEN e.kind='expense' THEN e.amount_minor ELSE 0 END),0) AS expense
FROM ledger_entries e WHERE ${filter.where}
''', variables: filter.variables).getSingle();
  }

  Future<({Map<String, int> byAccount, int combined})> _balances(
    DateTime asOf, {
    List<Account>? accounts,
  }) async {
    accounts ??= await database.getActiveAccounts();
    final result = {for (final a in accounts) a.id: a.openingBalanceMinor};
    final end = Variable<DateTime>(_postedEnd(asOf));
    final rows = await database
        .customSelect(LedgerReadSql.movement, variables: [end, end])
        .get();
    for (final row in rows) {
      final id = row.read<String>('account_id');
      result[id] = _checked(
        BigInt.from(result[id] ?? 0) + BigInt.from(row.read<int>('movement')),
      );
    }
    var combined = BigInt.zero;
    for (final account in accounts.where((a) => a.included)) {
      combined += BigInt.from(result[account.id]!);
    }
    return (
      byAccount: Map<String, int>.unmodifiable(result),
      combined: _checked(combined),
    );
  }

  static int _checked(BigInt amount) {
    if (amount < BigInt.from(-9223372036854775808) ||
        amount > BigInt.from(9223372036854775807)) {
      throw const FormatException(
        'Financial total exceeds supported integer range.',
      );
    }
    return amount.toInt();
  }

  @override
  Future<EntryPage> entriesPage({
    String query = '',
    String kind = 'all',
    int page = 0,
    int generation = 0,
  }) async {
    if (page < 0 ||
        !const {'all', 'income', 'expense', 'transfer'}.contains(kind)) {
      throw ArgumentError('Invalid transaction page or kind.');
    }
    final normalized = query.toLowerCase();
    final variables = [
      Variable<String>(kind),
      Variable<String>(kind),
      for (var i = 0; i < 4; i++) Variable<String>(normalized),
    ];
    return database.transaction(() async {
      final total =
          (await database
                  .customSelect(
                    'SELECT COUNT(*) AS n FROM ledger_entries WHERE deleted_at IS NULL',
                  )
                  .getSingle())
              .read<int>('n');
      final matched =
          (await database
                  .customSelect(
                    'SELECT COUNT(*) AS n ${LedgerReadSql.pageSource}',
                    variables: variables,
                  )
                  .getSingle())
              .read<int>('n');
      final lastPage = matched == 0 ? 0 : (matched - 1) ~/ 50;
      final clampedPage = page > lastPage ? lastPage : page;
      final result = await database
          .customSelect(
            'SELECT e.* ${LedgerReadSql.pageSource} '
            'ORDER BY e.occurred_at DESC,e.id DESC LIMIT 50 OFFSET ?',
            variables: [...variables, Variable<int>(clampedPage * 50)],
          )
          .get();
      return (
        rows: List<LedgerEntry>.unmodifiable(
          result.map((row) => database.ledgerEntries.map(row.data)),
        ),
        matchedCount: matched,
        totalCount: total,
        page: clampedPage,
        generation: generation,
      );
    });
  }
}
