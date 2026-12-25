import 'dart:math';

import '../data/database.dart';
import 'posting_policy.dart';

enum InstallmentStatus {
  paid,
  partial,
  overdue,
  dueToday,
  upcoming,
  notTracked,
  settled,
}

final class LoanInstallment {
  const LoanInstallment({
    required this.number,
    required this.dueDate,
    required this.amountMinor,
    required this.paidMinor,
    required this.status,
  });
  final int number;
  final DateTime dueDate;
  final int amountMinor;
  final int paidMinor;
  final InstallmentStatus status;
  int get remainingMinor => amountMinor - paidMinor;
  bool get isUnpaid =>
      status != InstallmentStatus.paid &&
      status != InstallmentStatus.notTracked &&
      status != InstallmentStatus.settled;
}

/// A cash-payment schedule, separate from outstanding principal. Recorded EMI
/// cash is assigned oldest-first, including partial/advance payments. Deletion,
/// backup restore and sync therefore recalculate the same schedule from entries.
final class LoanSchedule {
  factory LoanSchedule(
    Loan loan,
    Iterable<LedgerEntry> entries, {
    required DateTime asOf,
  }) {
    final posted = PostingPolicy.postedThrough(asOf);
    var principal = BigInt.zero;
    var cash = BigInt.zero;
    for (final entry in entries) {
      if (entry.loanPaymentId == loan.id && posted(entry)) {
        principal += BigInt.from(entry.loanPrincipalMinor ?? 0);
        cash += BigInt.from(entry.amountMinor);
      }
    }
    final maximum = BigInt.from(9223372036854775807);
    if (principal > maximum || cash > maximum) {
      throw const FormatException(
        'Loan payment total exceeds supported integer range.',
      );
    }
    return LoanSchedule.fromTotals(
      loan,
      principalPaidMinor: principal.toInt(),
      cashPaidMinor: cash.toInt(),
      asOf: asOf,
    );
  }

  LoanSchedule.fromTotals(
    Loan loan, {
    required int principalPaidMinor,
    required int cashPaidMinor,
    required DateTime asOf,
  }) {
    final openingPrincipal =
        BigInt.from(loan.outstandingMinor) + BigInt.from(principalPaidMinor);
    historyIncomplete = openingPrincipal < BigInt.from(loan.principalMinor);
    // Use a stable UTC creation day so synced devices do not disagree about
    // which historical installments were outside this ledger's tracking.
    final trackingDay = PostingPolicy.day(loan.createdAt.toUtc());
    final today = PostingPolicy.day(asOf);
    final start = PostingPolicy.day(loan.startDate);
    DateTime dueIn(int month) => DateTime(
      start.year,
      month,
      min(loan.dueDay, DateTime(start.year, month + 1, 0).day),
    );
    final firstMonth = dueIn(start.month).isBefore(start)
        ? start.month + 1
        : start.month;
    var credit = cashPaidMinor;
    installments = List.generate(loan.months, (index) {
      final due = dueIn(firstMonth + index);
      final unknown = historyIncomplete && due.isBefore(trackingDay);
      final paid = unknown ? 0 : min(credit, loan.emiMinor);
      credit -= paid;
      final status = unknown
          ? InstallmentStatus.notTracked
          : loan.outstandingMinor <= 0
          ? InstallmentStatus.settled
          : paid == loan.emiMinor
          ? InstallmentStatus.paid
          : due.isBefore(today)
          ? InstallmentStatus.overdue
          : due == today
          ? InstallmentStatus.dueToday
          : paid > 0
          ? InstallmentStatus.partial
          : InstallmentStatus.upcoming;
      return LoanInstallment(
        number: index + 1,
        dueDate: due,
        amountMinor: loan.emiMinor,
        paidMinor: paid,
        status: status,
      );
    });
  }

  late final bool historyIncomplete;
  late final List<LoanInstallment> installments;
  LoanInstallment? get nextUnpaid =>
      installments.where((item) => item.isUnpaid).firstOrNull;
  int get overdueMinor => installments
      .where((item) => item.status == InstallmentStatus.overdue)
      .fold(0, (sum, item) => sum + item.remainingMinor);
  int get overdueCount => installments
      .where((item) => item.status == InstallmentStatus.overdue)
      .length;
}
