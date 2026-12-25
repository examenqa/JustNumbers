import 'dart:math';

final class AmortizationRow {
  const AmortizationRow({
    required this.number,
    required this.openingMinor,
    required this.emiMinor,
    required this.principalMinor,
    required this.interestMinor,
    required this.closingMinor,
  });

  final int number;
  final int openingMinor;
  final int emiMinor;
  final int principalMinor;
  final int interestMinor;
  final int closingMinor;
}

abstract final class LoanCalculator {
  static void validate(
    int principalMinor,
    double annualRatePercent,
    int months,
  ) {
    if (principalMinor <= 0 ||
        principalMinor > 900000000000000 ||
        !annualRatePercent.isFinite ||
        annualRatePercent < 0 ||
        annualRatePercent > 100 ||
        months < 1 ||
        months > 1200) {
      throw ArgumentError(
        'Use a positive principal, a rate from 0 to 100%, and 1–1200 months.',
      );
    }
  }

  static int reducingBalanceEmi({
    required int principalMinor,
    required double annualRatePercent,
    required int months,
  }) {
    validate(principalMinor, annualRatePercent, months);
    if (principalMinor <= 0 || months <= 0 || annualRatePercent < 0) {
      throw ArgumentError('Principal and duration must be positive.');
    }
    if (annualRatePercent == 0) return (principalMinor / months).round();
    final rate = annualRatePercent / 1200;
    final factor = pow(1 + rate, months).toDouble();
    return (principalMinor * rate * factor / (factor - 1)).round();
  }

  static int flatRateEmi({
    required int principalMinor,
    required double annualRatePercent,
    required int months,
  }) {
    validate(principalMinor, annualRatePercent, months);
    if (principalMinor <= 0 || months <= 0 || annualRatePercent < 0) {
      throw ArgumentError('Principal and duration must be positive.');
    }
    final interest = principalMinor * annualRatePercent / 100 * months / 12;
    return ((principalMinor + interest) / months).round();
  }

  static double estimateAnnualRate({
    required int principalMinor,
    required int emiMinor,
    required int months,
  }) {
    validate(principalMinor, 0, months);
    if (principalMinor <= 0 || emiMinor <= 0 || months <= 0) {
      throw ArgumentError('Values must be positive.');
    }
    if (emiMinor * months < principalMinor) {
      throw ArgumentError('EMI is too low to repay the principal.');
    }
    if (emiMinor * months == principalMinor) return 0;
    if (emiMinor >
        reducingBalanceEmi(
          principalMinor: principalMinor,
          annualRatePercent: 100,
          months: months,
        )) {
      throw ArgumentError('The implied rate exceeds the supported 100%.');
    }
    var low = 0.0;
    var high = 100.0;
    for (var i = 0; i < 120; i++) {
      final mid = (low + high) / 2;
      final candidate = reducingBalanceEmi(
        principalMinor: principalMinor,
        annualRatePercent: mid,
        months: months,
      );
      if (candidate < emiMinor) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return (low + high) / 2;
  }

  static int estimateDuration({
    required int principalMinor,
    required int emiMinor,
    required double annualRatePercent,
  }) {
    validate(principalMinor, annualRatePercent, 1);
    if (principalMinor <= 0 || emiMinor <= 0 || annualRatePercent < 0) {
      throw ArgumentError('Values must be positive.');
    }
    if (annualRatePercent == 0) return (principalMinor / emiMinor).ceil();
    final monthlyRate = annualRatePercent / 1200;
    if (emiMinor <= principalMinor * monthlyRate) {
      throw ArgumentError('EMI must exceed the first month interest.');
    }
    final duration =
        log(emiMinor / (emiMinor - principalMinor * monthlyRate)) /
        log(1 + monthlyRate);
    return duration.ceil();
  }

  static List<AmortizationRow> schedule({
    required int principalMinor,
    required double annualRatePercent,
    required int months,
    int? emiMinor,
    String interestMethod = 'reducing',
  }) {
    validate(principalMinor, annualRatePercent, months);
    if (interestMethod == 'flat') {
      final interest = (principalMinor * annualRatePercent * months / 1200)
          .round();
      // Cumulative integer allocation preserves both totals exactly, including
      // small principals and fractional-minor-unit monthly interest.
      return List.generate(months, (index) {
        final interestPart =
            (interest * (index + 1)) ~/ months - (interest * index) ~/ months;
        final principalBefore = (principalMinor * index) ~/ months;
        final principalAfter = (principalMinor * (index + 1)) ~/ months;
        final principalPart = principalAfter - principalBefore;
        return AmortizationRow(
          number: index + 1,
          openingMinor: principalMinor - principalBefore,
          emiMinor: principalPart + interestPart,
          principalMinor: principalPart,
          interestMinor: interestPart,
          closingMinor: principalMinor - principalAfter,
        );
      });
    }
    if (interestMethod != 'reducing') {
      throw ArgumentError('Unknown interest method.');
    }
    final emi =
        emiMinor ??
        reducingBalanceEmi(
          principalMinor: principalMinor,
          annualRatePercent: annualRatePercent,
          months: months,
        );
    final rate = annualRatePercent / 1200;
    var balance = principalMinor;
    final rows = <AmortizationRow>[];
    for (var number = 1; number <= months && balance > 0; number++) {
      final opening = balance;
      final interest = (opening * rate).round();
      final principalPart = number == months
          ? opening
          : min(opening, emi - interest);
      if (principalPart <= 0) {
        throw ArgumentError('EMI does not cover accrued interest.');
      }
      balance = opening - principalPart;
      rows.add(
        AmortizationRow(
          number: number,
          openingMinor: opening,
          emiMinor: principalPart + interest,
          principalMinor: principalPart,
          interestMinor: interest,
          closingMinor: balance,
        ),
      );
    }
    return rows;
  }
}
