import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/core/planning.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/presentation/app.dart';
import 'package:justnumbers/presentation/pages/planning_page.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 9, 18);
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.seedDefaults();
    await db.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 100000,
    );
  });
  tearDown(() => db.close());

  test(
    'plans persist, correct, soft delete and restore without changing money',
    () async {
      await db.savePlanningItem(
        kind: 'goal',
        name: 'Emergency fund',
        amountMinor: 600000,
        savedMinor: 100000,
        monthlyContributionMinor: 50000,
        targetDate: DateTime(2027, 6, 30),
      );
      var goal = (await db.getPlanningItems()).single;
      expect(
        PlanningMath.monthsToGoal(
          goal.amountMinor,
          goal.savedMinor,
          goal.monthlyContributionMinor,
        ),
        10,
      );
      expect(PlanningMath.requiredMonthly(goal, now), 50000);
      await db.savePlanningItem(
        id: goal.id,
        kind: 'goal',
        name: goal.name,
        amountMinor: 600000,
        savedMinor: 150000,
      );
      goal = (await db.getPlanningItems()).single;
      expect(goal.revision, 2);
      final snapshot = await db.exportSnapshot();
      await db.deletePlanningItem(goal);
      expect(await db.getPlanningItems(), isEmpty);
      expect(
        (await db.select(db.syncJournalEntries).get()).last.operation,
        'delete',
      );
      await db.replaceFromSnapshot(snapshot);
      expect((await db.getPlanningItems()).single.savedMinor, 150000);
      expect(await db.getEntries(), isEmpty);
      expect((await db.getActiveAccounts()).single.openingBalanceMinor, 100000);
    },
  );

  test('budgets validate category, money and duplicate limits', () async {
    final category = (await db.getVisibleCategories('expense')).first;
    await db.savePlanningItem(
      kind: 'budget',
      name: category.name,
      amountMinor: 10000,
      categoryId: category.id,
    );
    await expectLater(
      db.savePlanningItem(
        kind: 'budget',
        name: category.name,
        amountMinor: 10000,
        categoryId: category.id,
      ),
      throwsFormatException,
    );
    await expectLater(
      db.savePlanningItem(kind: 'goal', name: 'Bad', amountMinor: 0),
      throwsFormatException,
    );
    await expectLater(
      db.savePlanningItem(
        kind: 'goal',
        name: 'Bad',
        amountMinor: 1,
        savedMinor: -1,
      ),
      throwsFormatException,
    );
    await expectLater(
      db.savePlanningItem(
        kind: 'budget',
        name: 'Bad',
        amountMinor: 1,
        categoryId: 'missing',
      ),
      throwsFormatException,
    );
    expect(await db.getPlanningItems(), hasLength(1));
  });

  test(
    'actual budget spending excludes pending skipped transfers and future dates',
    () async {
      final account = (await db.getActiveAccounts()).single;
      final category = (await db.getVisibleCategories('expense')).first;
      for (final status in ['cleared', 'pending', 'skipped']) {
        await db.addEntry(
          kind: 'expense',
          occurredAt: now,
          amountMinor: 2500,
          accountId: account.id,
          categoryId: category.id,
          description: status,
          status: status,
        );
      }
      await db.addEntry(
        kind: 'expense',
        occurredAt: DateTime(2026, 9, 30),
        amountMinor: 9999,
        accountId: account.id,
        categoryId: category.id,
        description: 'Future',
      );
      expect(
        PlanningMath.spent(await db.getEntries(), category.id, now, asOf: now),
        2500,
      );
    },
  );

  test(
    'estimates use three full months, include zero months and ignore future/pending',
    () async {
      final account = (await db.getActiveAccounts()).single;
      await db.addEntry(
        kind: 'income',
        occurredAt: DateTime(2026, 8, 1),
        amountMinor: 90000,
        accountId: account.id,
        description: 'Recorded',
      );
      await db.addEntry(
        kind: 'expense',
        occurredAt: DateTime(2026, 7, 1),
        amountMinor: 30000,
        accountId: account.id,
        description: 'Recorded',
      );
      await db.addEntry(
        kind: 'expense',
        occurredAt: now,
        amountMinor: 10000,
        accountId: account.id,
        description: 'Current month',
      );
      await db.addEntry(
        kind: 'income',
        occurredAt: DateTime(2027),
        amountMinor: 900000,
        accountId: account.id,
        description: 'Future',
      );
      await db.addEntry(
        kind: 'expense',
        occurredAt: DateTime(2026, 8, 1),
        amountMinor: 990000,
        accountId: account.id,
        description: 'Unconfirmed',
        status: 'pending',
      );
      final estimate = PlanningMath.history(
        await db.getActiveAccounts(),
        await db.getEntries(),
        now,
      );
      expect(estimate.balanceMinor, 150000);
      expect(estimate.incomeMinor, 30000);
      expect(estimate.expenseMinor, 10000);
      expect(estimate.afterMonths(6), 270000);
      expect(estimate.afterMonths(6, income: 0, expense: 50000), -150000);
    },
  );

  test(
    'goal month-end counting handles past dates leap years and completion',
    () {
      expect(PlanningMath.contributionsUntil(now, DateTime(2026, 9, 20)), 0);
      expect(PlanningMath.contributionsUntil(now, DateTime(2026, 9, 30)), 1);
      expect(PlanningMath.contributionsUntil(now, DateTime(2026, 8, 31)), 0);
      expect(
        PlanningMath.contributionsUntil(
          DateTime(2028, 2, 1),
          DateTime(2028, 2, 29),
        ),
        1,
      );
      expect(PlanningMath.monthsToGoal(100, 100, 0), 0);
      expect(PlanningMath.monthsToGoal(100, 0, 0), isNull);
      expect(PlanningMath.monthsToGoal(100, 0, 30), 4);
      expect(PlanningMath.goalDate(now, 4), DateTime(2026, 12, 31));
    },
  );

  test(
    'schema 2 upgrades in place and old backups remain restorable',
    () async {
      final native = sqlite.sqlite3.openInMemory();
      final old = AppDatabase.forTesting(
        NativeDatabase.opened(native, closeUnderlyingOnClose: false),
      );
      await old.addAccount(
        name: 'Existing',
        type: 'bank',
        openingBalanceMinor: 12345,
      );
      final snapshot = await old.exportSnapshot();
      snapshot['schemaVersion'] = 2;
      snapshot.remove('planning');
      await old.customStatement('DROP TABLE planning_items');
      await old.customStatement(
        'ALTER TABLE ledger_entries DROP COLUMN loan_principal_minor',
      );
      await old.customStatement(
        'ALTER TABLE ledger_entries DROP COLUMN loan_interest_minor',
      );
      await old.customStatement('PRAGMA user_version = 2');
      await old.close();
      final upgraded = AppDatabase.forTesting(NativeDatabase.opened(native));
      try {
        expect(await upgraded.getPlanningItems(), isEmpty);
        expect(
          (await upgraded.getActiveAccounts()).single.openingBalanceMinor,
          12345,
        );
        await upgraded.savePlanningItem(
          kind: 'goal',
          name: 'New',
          amountMinor: 10,
        );
        await upgraded.replaceFromSnapshot(snapshot);
        expect(await upgraded.getPlanningItems(), isEmpty);
        expect((await upgraded.getActiveAccounts()).single.name, 'Existing');
      } finally {
        await upgraded.close();
      }
    },
  );

  testWidgets(
    'mobile planning creates and edits a goal and explores estimates',
    (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = AppController(db, clock: () => now);
      await controller.reload();
      await tester.pumpWidget(
        MaterialApp(
          theme: buildJustNumbersTheme(),
          home: Scaffold(
            body: AnimatedBuilder(
              animation: controller,
              builder: (_, _) => PlanningPage(controller: controller),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add goal'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Goal name'),
        'Holiday',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Target amount'),
        '10000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Planned monthly contribution'),
        '1000',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Holiday'), findsOneWidget);
      expect(await db.getPlanningItems(), hasLength(1));
      await tester.tap(find.byTooltip('Edit goal'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Already saved'),
        '10000',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Target reached'), findsOneWidget);
      await tester.tap(find.text('Estimations'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No completed-month history'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Monthly income'),
        '50000',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Monthly expenses'),
        '30000',
      );
      await tester.pumpAndSettle();
      expect(find.text('Estimated balance after 6 months'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
