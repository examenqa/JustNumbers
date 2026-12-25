import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/core/loan_calculator.dart';
import 'package:justnumbers/core/money.dart';

void main() {
  group('Money', () {
    test('parses exact minor units', () {
      expect(Money.parse('1,234.5').minor, 123450);
      expect(Money.parse('0.01').minor, 1);
      expect(Money.parse('-10').minor, -1000);
    });

    test('rejects more than two decimal places', () {
      expect(() => Money.parse('1.001'), throwsFormatException);
    });
  });

  group('LoanCalculator', () {
    test('calculates a known reducing-balance EMI', () {
      final emi = LoanCalculator.reducingBalanceEmi(
        principalMinor: 50000000,
        annualRatePercent: 9.5,
        months: 60,
      );
      expect(emi, closeTo(1050100, 100));
    });

    test('reverse rate recovers the original estimate', () {
      final emi = LoanCalculator.reducingBalanceEmi(
        principalMinor: 80000000,
        annualRatePercent: 8.25,
        months: 120,
      );
      final rate = LoanCalculator.estimateAnnualRate(
        principalMinor: 80000000,
        emiMinor: emi,
        months: 120,
      );
      expect(rate, closeTo(8.25, 0.01));
    });

    test('amortization closes exactly at zero', () {
      final rows = LoanCalculator.schedule(
        principalMinor: 25000000,
        annualRatePercent: 10,
        months: 36,
      );
      expect(rows, hasLength(36));
      expect(rows.last.closingMinor, 0);
      expect(
        rows.fold<int>(0, (sum, row) => sum + row.principalMinor),
        25000000,
      );
    });

    test('zero-rate duration and EMI use exact branches', () {
      expect(
        LoanCalculator.reducingBalanceEmi(
          principalMinor: 120000,
          annualRatePercent: 0,
          months: 12,
        ),
        10000,
      );
      expect(
        LoanCalculator.estimateDuration(
          principalMinor: 120000,
          emiMinor: 10000,
          annualRatePercent: 0,
        ),
        12,
      );
    });
  });
}
