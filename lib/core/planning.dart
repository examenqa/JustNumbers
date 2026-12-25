import '../data/database.dart';
import 'posting_policy.dart';

/// Projections deliberately use integer money and no assumed investment return.
final class PlanningMath {
  static CashEstimate historyFromTotals({
    required int balanceMinor,
    required int incomeMinor,
    required int expenseMinor,
    required int samples,
  }) => CashEstimate(
    balanceMinor,
    (incomeMinor ~/ 3) + (incomeMinor % 3 >= 2 ? 1 : 0),
    (expenseMinor ~/ 3) + (expenseMinor % 3 >= 2 ? 1 : 0),
    samples,
  );
  static DateTime day(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static int spent(
    List<LedgerEntry> entries,
    String categoryId,
    DateTime month, {
    required DateTime asOf,
  }) => spentByCategory(entries, month, asOf: asOf)[categoryId] ?? 0;

  static Map<String, int> spentByCategory(
    List<LedgerEntry> entries,
    DateTime month, {
    required DateTime asOf,
  }) {
    final posted = PostingPolicy.postedThrough(asOf);
    final inMonth = PostingPolicy.inMonth(month);
    final totals = <String, int>{};
    for (final entry in entries) {
      final category = entry.categoryId;
      if (entry.kind == 'expense' &&
          category != null &&
          posted(entry) &&
          inMonth(entry.occurredAt)) {
        totals.update(
          category,
          (value) => value + entry.amountMinor,
          ifAbsent: () => entry.amountMinor,
        );
      }
    }
    return totals;
  }

  static int? monthsToGoal(int target, int saved, int monthly) {
    final remaining = target - saved;
    if (remaining <= 0) return 0;
    if (monthly <= 0) return null;
    return (remaining + monthly - 1) ~/ monthly;
  }

  /// Contributions occur at each month end, including the current month only
  /// when its month end is on or before the target date.
  static int contributionsUntil(DateTime now, DateTime target) {
    if (day(target).isBefore(day(now))) return 0;
    final months = (target.year - now.year) * 12 + target.month - now.month;
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    return months + (target.day == lastDay ? 1 : 0);
  }

  static int? requiredMonthly(PlanningItem goal, DateTime now) {
    if (goal.amountMinor <= goal.savedMinor) return 0;
    if (goal.targetDate == null) return null;
    final count = contributionsUntil(now, goal.targetDate!);
    if (count <= 0) return null;
    return (goal.amountMinor - goal.savedMinor + count - 1) ~/ count;
  }

  static DateTime goalDate(DateTime now, int contributions) =>
      contributions == 0
      ? day(now)
      : DateTime(now.year, now.month + contributions, 0);

  static CashEstimate history(
    List<Account> accounts,
    List<LedgerEntry> entries,
    DateTime now,
  ) {
    final included = accounts.where((a) => a.included).map((a) => a.id).toSet();
    var balance = accounts
        .where((a) => a.included)
        .fold(0, (sum, a) => sum + a.openingBalanceMinor);
    final start = DateTime(now.year, now.month - 3);
    final end = DateTime(now.year, now.month);
    var income = 0;
    var expense = 0;
    var samples = 0;
    final posted = PostingPolicy.postedThrough(now);
    for (final entry in entries) {
      if (!posted(entry)) {
        continue;
      }
      final source = included.contains(entry.accountId);
      if (source) {
        balance += entry.kind == 'income'
            ? entry.amountMinor
            : -entry.amountMinor;
      }
      if (entry.kind == 'transfer' &&
          included.contains(entry.destinationAccountId)) {
        balance += entry.amountMinor;
      }
      if (!source ||
          entry.kind == 'transfer' ||
          entry.occurredAt.isBefore(start) ||
          !entry.occurredAt.isBefore(end)) {
        continue;
      }
      samples++;
      if (entry.kind == 'income') income += entry.amountMinor;
      if (entry.kind == 'expense') expense += entry.amountMinor;
    }
    return historyFromTotals(
      balanceMinor: balance,
      incomeMinor: income,
      expenseMinor: expense,
      samples: samples,
    );
  }
}

final class CashEstimate {
  const CashEstimate(
    this.balanceMinor,
    this.incomeMinor,
    this.expenseMinor,
    this.samples,
  );
  final int balanceMinor;
  final int incomeMinor;
  final int expenseMinor;
  final int samples;
  int afterMonths(int months, {int? income, int? expense}) =>
      balanceMinor +
      months * ((income ?? incomeMinor) - (expense ?? expenseMinor));
}
