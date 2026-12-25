import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/application/reminder_gateway.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/core/reminders.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';

import 'support/production_app_harness.dart';

class _Gateway implements ReminderGateway {
  bool allowed = false;
  List<PlannedReminder> scheduled = const [];
  @override
  bool get supported => true;
  @override
  bool get worksWhenClosed => true;
  @override
  int get limit => 200;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      scheduled = reminders;
}

void main() {
  setUpAll(loadTestFonts);

  group('category storage', () {
    late AppController app;
    setUp(() async {
      app = AppController(
        AppDatabase.forTesting(
          NativeDatabase.memory(setup: registerLedgerReadFunctions),
        ),
      );
      await app.initialize();
    });
    tearDown(() async {
      await app.closeDatabase();
      app.dispose();
    });
    Category find(String name, {String kind = 'expense'}) =>
        app.allCategories.singleWhere((c) => c.name == name && c.kind == kind);

    test('a custom category survives restart checks and is synced', () async {
      await app.saveCategory(kind: 'expense', name: '  Pets ');
      final added = find('Pets');
      expect(app.categories.last.id, added.id);
      // Startup authenticates every stored version before seeding.
      await app.initialize();
      expect(app.error, isNull);
      expect(find('Pets').id, added.id);
      final journal = await app.database
          .select(app.database.syncJournalEntries)
          .get();
      expect(journal.where((row) => row.recordId == added.id), isNotEmpty);
    });

    test('duplicate, empty and oversized names are refused', () async {
      for (final name in ['rent', ' ', 'x' * 81]) {
        await expectLater(
          app.saveCategory(kind: 'expense', name: name),
          throwsFormatException,
        );
      }
      // The same name may describe both an income and an expense.
      await app.saveCategory(kind: 'income', name: 'Rent');
    });

    test('reusing a renamed built-in name stays a separate category', () async {
      final builtIn = find('Rent');
      await app.saveCategory(
        id: builtIn.id,
        kind: 'expense',
        name: 'Home rent',
      );
      await app.saveCategory(kind: 'expense', name: 'Rent');
      final mine = find('Rent');
      await app.initialize();
      expect(find('Rent').id, mine.id);
      expect(find('Home rent').id, builtIn.id);
    });

    test('hiding keeps old entries labelled and editable', () async {
      await app.addAccount(
        name: 'Bank',
        type: 'bank',
        openingBalance: const Money(0),
      );
      final travel = find('Travel');
      await app.addEntry(
        kind: 'expense',
        amount: const Money(100),
        accountId: app.accounts.single.id,
        categoryId: travel.id,
        description: 'Bus',
        occurredAt: DateTime.now(),
      );
      await app.setCategoryHidden(travel.id, true);
      expect(app.categories.any((c) => c.id == travel.id), isFalse);
      expect(app.categoryName(travel.id), 'Travel');
      bool offered(String? selected) => app
          .categoryChoices('expense', selectedId: selected)
          .any((c) => c.id == travel.id);
      expect(offered(null), isFalse);
      expect(offered(travel.id), isTrue);
      await app.setCategoryHidden(travel.id, false);
      expect(offered(null), isTrue);
    });
  });

  testWidgets('reminder settings ask permission before scheduling', (
    tester,
  ) async {
    final original = ReminderGateway.platform;
    final gateway = _Gateway();
    ReminderGateway.platform = gateway;
    addTearDown(() => ReminderGateway.platform = original);
    final fixture = await ProductionAppHarness.create();
    await fixture.mount(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily entry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are turned off'), findsOneWidget);
    expect(gateway.scheduled, isEmpty);

    gateway.allowed = true;
    await tester.tap(find.text('Daily entry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are turned off'), findsNothing);
    expect(gateway.scheduled, isNotEmpty);

    await tester.tap(find.text('Daily entry'));
    await tester.pumpAndSettle();
    expect(gateway.scheduled, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings add a category on a phone-sized screen', (
    tester,
  ) async {
    final fixture = await ProductionAppHarness.create();
    await fixture.mount(tester, size: const Size(390, 844));
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Settings'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Reminders'), findsOneWidget);
    await tester.ensureVisible(find.text('Edit categories'));
    await tester.tap(find.text('Edit categories'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add category'));
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(textField('Category name'), 'Pets');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(fixture.app.categories.any((c) => c.name == 'Pets'), isTrue);
  });
}
