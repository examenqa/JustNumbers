import 'database.dart';
import '../core/planning.dart';

enum ReportRange { thisMonth, lastMonth, thisYear, all }

typedef ReloadSnapshot = ({
  List<Account> accounts,
  List<Category> categories,
  List<RecurringTemplate> recurring,
  List<Loan> loans,
  List<PlanningItem> planning,
  HomeSummary home,
  Map<String, LoanPaymentTotals> loanPayments,
  CashEstimate estimate,
});

typedef LoanPaymentTotals = ({int principalMinor, int cashMinor});

final class DashboardFacts {
  const DashboardFacts({
    required this.combinedBalanceMinor,
    required this.incomeThisMonthMinor,
    required this.expensesThisMonthMinor,
    required this.accountBalances,
  });
  final int combinedBalanceMinor;
  final int incomeThisMonthMinor;
  final int expensesThisMonthMinor;
  final Map<String, int> accountBalances;
  int get differenceMinor => incomeThisMonthMinor - expensesThisMonthMinor;
}

typedef HomeSummary = ({
  DashboardFacts facts,
  List<LedgerEntry> recent,
  int totalEntries,
  int pendingEntries,
});
typedef ReportSummary = ({
  int entryCount,
  int incomeMinor,
  int expenseMinor,
  Map<String, int> expensesByDisplayName,
});

typedef EntryPage = ({
  List<LedgerEntry> rows,
  int matchedCount,
  int totalCount,
  int page,
  int generation,
});
