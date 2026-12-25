import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/core/money.dart';

import 'support/production_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);
  for (final scale in [1.0, 2.0]) {
    testWidgets('populated mobile loan installments fit at text scale $scale', (
      tester,
    ) async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      await fixture.app.database.addLoan(
        name: 'Loan',
        lender: 'Bank',
        principalMinor: 100000,
        startDate: DateTime(2026, 1),
        annualRatePercent: 0,
        months: 10,
        emiMinor: 10000,
        dueDay: 5,
        interestMethod: 'reducing',
      );
      await fixture.app.reload();
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await fixture.mount(tester, size: const Size(390, 844));
      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Loans'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View installments'));
      await tester.tap(find.text('View installments'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Overdue'), findsWidgets);
      expect(tester.takeException(), isNull);
      await fixture.security.lock();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'production repayment dialog records the lender interest allocation',
    (tester) async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      final db = fixture.app.database;
      await db.addLoan(
        name: 'Test loan',
        lender: 'Bank',
        principalMinor: 100000,
        startDate: DateTime(2026, 1),
        annualRatePercent: 12,
        months: 12,
        emiMinor: 10000,
        dueDay: 5,
        interestMethod: 'reducing',
      );
      await fixture.app.reload();
      await fixture.mount(tester, size: const Size(1440, 1100));
      await tester.tap(find.text('Loans'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Record EMI'));
      await tester.pumpAndSettle();
      await tester.enterText(textField('Interest paid (optional)'), '5');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      final entry = (await fixture.app.database.getEntries()).single;
      expect(entry.loanInterestMinor, 500);
      expect(entry.loanPrincipalMinor, 9500);
      expect(fixture.app.loans.single.outstandingMinor, 90500);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('production Reports excludes future and pending expenses', (
    tester,
  ) async {
    final fixture = await ProductionAppHarness.create(withAccount: true);
    final bank = fixture.app.accounts.single.id;
    await fixture.app.database.addEntry(
      kind: 'income',
      occurredAt: DateTime(2026, 9, 18),
      amountMinor: 12345,
      accountId: bank,
      description: 'Posted',
    );
    await fixture.app.database.addEntry(
      kind: 'expense',
      occurredAt: DateTime(2026, 9, 19),
      amountMinor: 10000,
      accountId: bank,
      description: 'Future',
    );
    await fixture.app.database.addEntry(
      kind: 'expense',
      occurredAt: DateTime(2026, 9, 18),
      amountMinor: 10000,
      accountId: bank,
      description: 'Unconfirmed',
      status: 'pending',
    );
    await fixture.app.reload();
    await fixture.mount(tester);
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text(const Money(12345).format()), findsNWidgets(2));
    expect(find.text('No expense data'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
