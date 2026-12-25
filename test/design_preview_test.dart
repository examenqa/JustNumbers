import 'dart:io';
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/presentation/app.dart';

import 'support/controller_test_host.dart';

final previewNow = DateTime(2026, 8, 2, 12);

Future<AppController> seededController() async {
  final database = AppDatabase.forTesting(
    NativeDatabase.memory(setup: registerLedgerReadFunctions),
  );
  final controller = AppController(database, clock: () => previewNow);
  await controller.initialize();

  await controller.addAccount(
    name: 'Axis Bank Savings',
    type: 'bank',
    openingBalance: Money.parse('562430.32'),
  );
  await controller.addAccount(
    name: 'HDFC Bank Savings',
    type: 'bank',
    openingBalance: Money.parse('315820.00'),
  );
  await controller.addAccount(
    name: 'ICICI Bank Savings',
    type: 'bank',
    openingBalance: Money.parse('205400.00'),
  );
  await controller.addAccount(
    name: 'Cash',
    type: 'cash',
    openingBalance: Money.parse('10000.00'),
  );
  await controller.addAccount(
    name: 'SBI Credit Card',
    type: 'credit',
    openingBalance: Money.parse('-98999.68'),
  );

  final incomeCategory = controller.categories
      .firstWhere((category) => category.kind == 'income')
      .id;
  final expenseCategory = controller.categories
      .firstWhere((category) => category.kind == 'expense')
      .id;
  final accounts = controller.accounts;
  final now = controller.currentTime;

  await controller.addEntry(
    kind: 'income',
    amount: Money.parse('120000.00'),
    accountId: accounts[0].id,
    categoryId: incomeCategory,
    description: 'Salary — August 2026',
    occurredAt: now,
  );
  await controller.addEntry(
    kind: 'expense',
    amount: Money.parse('1245.30'),
    accountId: accounts[1].id,
    categoryId: expenseCategory,
    description: 'Reliance Fresh',
    occurredAt: now.subtract(const Duration(days: 1)),
  );
  await controller.addEntry(
    kind: 'expense',
    amount: Money.parse('456.80'),
    accountId: accounts[1].id,
    categoryId: expenseCategory,
    description: 'Swiggy',
    occurredAt: now.subtract(const Duration(days: 2)),
  );
  await controller.addEntry(
    kind: 'expense',
    amount: Money.parse('2350.00'),
    accountId: accounts[2].id,
    categoryId: expenseCategory,
    description: 'Electricity bill',
    occurredAt: now.subtract(const Duration(days: 3)),
  );
  await controller.addEntry(
    kind: 'expense',
    amount: Money.parse('649.00'),
    accountId: accounts[4].id,
    categoryId: expenseCategory,
    description: 'Netflix',
    occurredAt: now.subtract(const Duration(days: 4)),
  );
  await controller.addEntry(
    kind: 'income',
    amount: Money.parse('256.00'),
    accountId: accounts[0].id,
    categoryId: incomeCategory,
    description: 'Interest credited',
    occurredAt: now.subtract(const Duration(days: 5)),
  );
  await controller.addEntry(
    kind: 'expense',
    amount: Money.parse('1899.00'),
    accountId: accounts[1].id,
    categoryId: expenseCategory,
    description: 'Amazon India',
    occurredAt: now.subtract(const Duration(days: 6)),
  );
  return controller;
}

Future<AppController> emptyController() async {
  final database = AppDatabase.forTesting(
    NativeDatabase.memory(setup: registerLedgerReadFunctions),
  );
  final controller = AppController(database, clock: () => previewNow);
  await controller.initialize();
  return controller;
}

void main() {
  setUpAll(() async {
    final fontFile = File('C:/Windows/Fonts/segoeui.ttf');
    if (fontFile.existsSync()) {
      final bytes = await fontFile.readAsBytes();
      await (FontLoader(
        'Segoe UI',
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
    final flutterRoot =
        Platform.environment['FLUTTER_ROOT'] ??
        '${Platform.environment['USERPROFILE']}/develop/flutter';
    final materialIconsFile = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/'
      'MaterialIcons-Regular.otf',
    );
    if (materialIconsFile.existsSync()) {
      final bytes = await materialIconsFile.readAsBytes();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  testWidgets('cabinet ledger home at 1440x1024', (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your ledger at a glance'), findsOneWidget);
    expect(find.text('COMBINED BALANCE'), findsOneWidget);
    expect(find.text('Recent transactions'), findsOneWidget);
    expect(find.text('Add entry'), findsNothing);
    expect(find.text('Lock now'), findsOneWidget);
    if (Platform.isWindows) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home-1440x1024.png'),
      );
    }
  });

  testWidgets('cabinet ledger home at 1280x800', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your ledger at a glance'), findsOneWidget);
    if (Platform.isWindows) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home-1280x800.png'),
      );
    }
  });

  testWidgets('empty dashboard fits the reported window without scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await emptyController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.maxScrollExtent, 0);
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.text('No accounts'), findsOneWidget);
    if (Platform.isWindows) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home-empty-1266x682.png'),
      );
    }
  });

  testWidgets('compact shell exposes every destination through the drawer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    expect(find.text('Sync'), findsOneWidget);
    if (Platform.isWindows) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/navigation-720x900.png'),
      );
    }
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Your accounts'), findsOneWidget);
  });

  testWidgets('loans fit the reported desktop window without page scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await emptyController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();

    final pageScroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(PageBody),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(pageScroll.position.maxScrollExtent, 0);
  });

  testWidgets('transaction action explains the account prerequisite', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await emptyController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();

    expect(find.text('Add entry'), findsOneWidget);
    await tester.tap(find.text('Add entry'));
    await tester.pumpAndSettle();
    expect(find.text('Add an account first'), findsOneWidget);
    expect(find.text('Add transaction'), findsNothing);
  });
  testWidgets('accounts explains balances versus transaction categories', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await emptyController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();

    expect(find.text('Accounts are where your money lives'), findsOneWidget);
    expect(find.textContaining('Salary, freelance income'), findsOneWidget);
    await tester.tap(find.text('Add account').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Add only places that can have a balance'),
      findsOneWidget,
    );
    expect(find.text('Where is the money held or owed?'), findsOneWidget);
  });

  testWidgets('transaction form identifies income and expense categories', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add entry'));
    await tester.pumpAndSettle();

    expect(find.text('Paid from'), findsOneWidget);
    expect(
      find.textContaining('Groceries, Dining, Travel or Subscriptions'),
      findsOneWidget,
    );
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('Received into'), findsOneWidget);
    expect(
      find.textContaining('Salary, Freelance income or Refund'),
      findsOneWidget,
    );
  });

  testWidgets('recurring page can open the add recurring form', (tester) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recurring'));
    await tester.pumpAndSettle();

    expect(find.text('Add recurring'), findsOneWidget);
    expect(find.textContaining('Phase 2'), findsNothing);
    await tester.tap(find.text('Add recurring'));
    await tester.pumpAndSettle();

    expect(find.text('Add recurring entry'), findsNWidgets(2));
    expect(find.text('Expected amount'), findsOneWidget);
    expect(find.text('Repeats'), findsOneWidget);
    expect(find.textContaining('added as pending'), findsOneWidget);
  });

  testWidgets('accounts and transactions expose correction controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit account').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit account'), findsOneWidget);
    expect(find.text('Include in combined balance'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit transaction').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit transaction'), findsOneWidget);
    expect(find.text('Date 2 August 2026'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('recurring schedules expose edit pause and delete actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);
    final category = controller.categories
        .firstWhere((item) => item.kind == 'expense')
        .id;
    await controller.addRecurring(
      kind: 'expense',
      name: 'Internet',
      amount: Money.parse('999.00'),
      accountId: controller.accounts.first.id,
      categoryId: category,
      startDate: previewNow.add(const Duration(days: 30)),
      frequency: 'monthly',
    );

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recurring'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Recurring entry actions'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit recurring entry'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets(
    'planning desktop tabs fit and expose budgets goals and estimates',
    (tester) async {
      tester.view.physicalSize = const Size(1266, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = await seededController();
      addTearDown(controller.dispose);
      final category = controller.categories.firstWhere(
        (c) => c.kind == 'expense',
      );
      await controller.database.savePlanningItem(
        kind: 'budget',
        name: category.name,
        amountMinor: 1500000,
        categoryId: category.id,
      );
      await controller.database.savePlanningItem(
        kind: 'goal',
        name: 'Emergency fund',
        amountMinor: 30000000,
        savedMinor: 8500000,
        monthlyContributionMinor: 2000000,
        targetDate: DateTime(2027, 6, 30),
      );
      await controller.reload();
      await tester.pumpWidget(
        ControllerTestHost(
          onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
          child: JustNumbersApp(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Planning'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly spending plan'), findsOneWidget);
      if (Platform.isWindows) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/planning-budgets.png'),
        );
      }
      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(find.text('Emergency fund'), findsOneWidget);
      if (Platform.isWindows) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/planning-goals.png'),
        );
      }
      await tester.tap(find.text('Estimations'));
      await tester.pumpAndSettle();
      expect(find.text('Explore your cash flow'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reports exclude pending recurring expenses', (tester) async {
    tester.view.physicalSize = const Size(1266, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = await seededController();
    addTearDown(controller.dispose);
    final category = controller.categories
        .firstWhere((item) => item.kind == 'expense')
        .id;
    const pendingAmount = Money(77777777);
    await controller.addRecurring(
      kind: 'expense',
      name: 'Pending only',
      amount: pendingAmount,
      accountId: controller.accounts.first.id,
      categoryId: category,
      startDate: previewNow,
      frequency: 'monthly',
    );
    expect(controller.snapshot!.home.pendingEntries, greaterThan(0));

    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(controller.closeDatabase)),
        child: JustNumbersApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text(pendingAmount.format()), findsNothing);
  });
}
