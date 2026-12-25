// Desired-behavior regressions: failures remain visible until the product is fixed.

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/presentation/pages/loan_dialogs.dart';
import 'package:justnumbers/sync/sync_engine.dart';

import '../support/production_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  test(
    'F16 seeded categories are unique and include household expenses',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        await db.seedDefaults();
        final income = await db.getVisibleCategories('income');
        final expense = await db.getVisibleCategories('expense');
        expect(income.where((c) => c.name == 'Salary'), hasLength(1));
        expect(expense.any((c) => c.name == 'Travel'), isTrue);
        expect(expense.any((c) => c.name == 'Subscriptions'), isTrue);
      } finally {
        await db.close();
      }
    },
  );

  test(
    'F09 deleting an EMI payment restores both bank and loan balances',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        await db.addAccount(
          name: 'Bank',
          type: 'bank',
          openingBalanceMinor: 1000000,
        );
        final account = (await db.getActiveAccounts()).single;
        await db.addLoan(
          name: 'Loan',
          lender: 'Test',
          principalMinor: 100000,
          startDate: DateTime(2026, 1),
          annualRatePercent: 12,
          months: 12,
          emiMinor: 10000,
          dueDay: 5,
          interestMethod: 'reducing',
        );
        final controller = AppController(db);
        final loan = (await db.getLoans()).single;
        await controller.recordLoanPayment(
          loan: loan,
          payment: const Money(10000),
          accountId: account.id,
          paidAt: DateTime(2026, 9, 5),
        );
        final payment = (await db.getEntries()).single;
        await controller.deleteEntry(payment.id);
        expect(await db.getEntries(), isEmpty);
        expect((await db.getLoans()).single.outstandingMinor, 100000);
        expect(controller.facts.combinedBalanceMinor, 1000000);
      } finally {
        await db.close();
      }
    },
  );

  testWidgets(
    'F11 flat-rate calculator displays the contractual repayment total',
    (tester) async {
      final fixture = await ProductionAppHarness.create();
      await fixture.mount(tester, size: const Size(1000, 1200));
      await tester.tap(find.text('Loans'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EMI calculator').first);
      await tester.pumpAndSettle();
      await tester.enterText(textField('Principal'), '600000');
      await tester.enterText(textField('Annual interest rate'), '12');
      await tester.enterText(textField('Duration'), '60');
      await tester.tap(find.text('Flat rate'));
      await tester.tap(find.text('Calculate EMI'));
      await tester.pumpAndSettle();
      expect(find.text(const Money(96000000).format()), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('F17 first EMI cannot be due before the loan starts', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      final future = DateTime.now().add(const Duration(days: 365));
      await db.addLoan(
        name: 'Future',
        lender: '',
        principalMinor: 10000,
        startDate: future,
        annualRatePercent: 0,
        months: 10,
        emiMinor: 1000,
        dueDay: 5,
        interestMethod: 'reducing',
      );
      final loan = (await db.getLoans()).single;
      expect(nextLoanDueDate(loan).isBefore(loan.startDate), isFalse);
    } finally {
      await db.close();
    }
  });

  testWidgets(
    'F08 saving an account refreshes the production page without navigation',
    (tester) async {
      final fixture = await ProductionAppHarness.create();
      await fixture.mount(tester);
      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add account').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        textField('Account name'),
        'New regression account',
      );
      await tester.enterText(textField('Opening balance'), '100');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Add account'),
        ),
      );
      await tester.pumpAndSettle();
      expect(fixture.app.accounts.single.name, 'New regression account');
      expect(find.text('New regression account'), findsOneWidget);
    },
  );

  testWidgets('F22 mobile Loans toolbar has no layout overflow', (
    tester,
  ) async {
    final fixture = await ProductionAppHarness.create();
    await fixture.mount(tester, size: const Size(360, 640));
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test(
    'F10 offline recurring occurrences merge into one transaction',
    () async {
      final a = AppDatabase.forTesting(NativeDatabase.memory());
      final b = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        for (final pair in [(a, 'a', 'b'), (b, 'b', 'a')]) {
          await pair.$1.setSetting('device_id', pair.$2);
          await pair.$1.setSetting('ledger_id', 'ledger');
          await pair.$1.trustDevice(
            deviceId: pair.$3,
            ledgerId: 'ledger',
            displayName: pair.$3,
            deviceType: 'windows',
            signingPublicKey: base64Encode(List.filled(32, 1)),
            exchangePublicKey: base64Encode(List.filled(32, 2)),
          );
        }
        await a.addAccount(name: 'Bank', type: 'bank', openingBalanceMinor: 0);
        final account = (await a.getActiveAccounts()).single;
        final due = DateTime(2026, 1, 31);
        await a.addRecurringTemplate(
          kind: 'expense',
          name: 'Monthly bill',
          amountMinor: 1000,
          accountId: account.id,
          startDate: due,
          frequency: 'monthly',
        );
        final initial = await SyncEngine(a).createBatch('b');
        await SyncEngine(
          b,
        ).applyBatch(initial, sessionId: 'seed-series', method: 'test');
        await SyncEngine(a).acknowledgeExport('b', initial, method: 'test');
        await a.materializeDueRecurring(through: due);
        await b.materializeDueRecurring(through: due);
        await SyncEngine(b).applyBatch(
          await SyncEngine(a).createBatch('b'),
          sessionId: 'duplicate-occurrences',
          method: 'test',
        );
        expect(await b.getEntries(), hasLength(1));
        expect(
          (await b.getEntries()).map((e) => e.occurredAt).toSet(),
          hasLength(1),
        );
      } finally {
        await a.close();
        await b.close();
      }
    },
  );

  test(
    'F18 monthly recurrence preserves its original month-end anchor',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        await db.addAccount(name: 'Bank', type: 'bank', openingBalanceMinor: 0);
        await db.addRecurringTemplate(
          kind: 'expense',
          name: 'Month end',
          amountMinor: 1000,
          accountId: (await db.getActiveAccounts()).single.id,
          startDate: DateTime(2026, 1, 31),
          frequency: 'monthly',
        );
        await db.materializeDueRecurring(through: DateTime(2026, 3, 31));
        expect(
          (await db.getEntries()).map((e) => e.occurredAt).toSet(),
          contains(DateTime(2026, 3, 31)),
        );
        expect(
          (await db.getRecurring()).single.nextDueDate,
          DateTime(2026, 4, 30),
        );
      } finally {
        await db.close();
      }
    },
  );
}
