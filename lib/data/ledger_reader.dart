import 'ledger_read_models.dart';
import 'database.dart';
import '../core/planning.dart';

abstract interface class LedgerReader {
  Future<ReloadSnapshot> reloadSnapshot(DateTime asOf);
  Future<Map<String, LoanPaymentTotals>> loanPaymentTotals(DateTime asOf);
  Future<List<Loan>> reconciledLoans(DateTime asOf);
  Future<HomeSummary> homeSummary(DateTime asOf);
  Future<CashEstimate> estimate(DateTime asOf);
  Future<ReportSummary> reportSummary(ReportRange range, DateTime asOf);
  Future<Map<String, int>> budgetSpending(DateTime month, DateTime asOf);
  Future<List<LedgerEntry>> legacyReportRows(ReportRange range, DateTime asOf);
  Future<EntryPage> entriesPage({
    String query = '',
    String kind = 'all',
    int page = 0,
    int generation = 0,
  });
}
