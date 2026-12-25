import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/data/database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  test('transfers move balances without changing income or expenses', () async {
    await database.seedDefaults();
    await database.addAccount(
      name: 'Cash',
      type: 'cash',
      openingBalanceMinor: 100000,
    );
    await database.addAccount(
      name: 'Savings',
      type: 'savings',
      openingBalanceMinor: 500000,
    );
    final accounts = await database.getActiveAccounts();
    final cash = accounts.singleWhere((item) => item.name == 'Cash');
    final savings = accounts.singleWhere((item) => item.name == 'Savings');
    final incomeCategory = (await database.getVisibleCategories('income'))
        .first;
    final expenseCategory = (await database.getVisibleCategories('expense'))
        .first;

    await database.addEntry(
      kind: 'income',
      occurredAt: DateTime.now(),
      amountMinor: 200000,
      accountId: cash.id,
      categoryId: incomeCategory.id,
      description: 'Income',
    );
    await database.addEntry(
      kind: 'expense',
      occurredAt: DateTime.now(),
      amountMinor: 50000,
      accountId: cash.id,
      categoryId: expenseCategory.id,
      description: 'Expense',
    );
    await database.addEntry(
      kind: 'transfer',
      occurredAt: DateTime.now(),
      amountMinor: 100000,
      accountId: cash.id,
      destinationAccountId: savings.id,
      description: 'Move funds',
    );

    final controller = AppController(database);
    await controller.reload();
    expect(controller.facts.incomeThisMonthMinor, 200000);
    expect(controller.facts.expensesThisMonthMinor, 50000);
    expect(controller.facts.accountBalances[cash.id], 150000);
    expect(controller.facts.accountBalances[savings.id], 600000);
    expect(controller.facts.combinedBalanceMinor, 750000);
  });

  test('soft deletion removes an entry and retains a tombstone', () async {
    await database.seedDefaults();
    await database.addAccount(
      name: 'Cash',
      type: 'cash',
      openingBalanceMinor: 0,
    );
    final account = (await database.getActiveAccounts()).single;
    await database.addEntry(
      kind: 'income',
      occurredAt: DateTime(2026, 8, 1),
      amountMinor: 10000,
      accountId: account.id,
      description: 'Test',
    );
    final entry = (await database.getEntries()).single;
    await database.softDeleteEntry(entry.id);

    expect(await database.getEntries(), isEmpty);
    final stored = await (database.select(
      database.ledgerEntries,
    )..where((row) => row.id.equals(entry.id))).getSingle();
    expect(stored.deletedAt, isNotNull);
    expect(stored.revision, 2);
  });

  test('loans persist and EMI payments update both loan and ledger', () async {
    await database.seedDefaults();
    await database.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 10000000,
    );
    final account = (await database.getActiveAccounts()).single;
    await database.addLoan(
      name: 'Car loan',
      lender: 'Local bank',
      principalMinor: 5000000,
      outstandingMinor: 5000000,
      startDate: DateTime(2026, 1, 1),
      annualRatePercent: 12,
      months: 60,
      emiMinor: 111222,
      dueDay: 5,
      interestMethod: 'reducing',
    );

    var loan = (await database.getLoans()).single;
    expect(loan.name, 'Car loan');
    expect(loan.outstandingMinor, 5000000);

    final controller = AppController(database);
    await controller.reload();
    await controller.recordLoanPayment(
      loan: loan,
      payment: const Money(111222),
      accountId: account.id,
      paidAt: DateTime(2026, 8, 3),
    );

    loan = (await database.getLoans()).single;
    expect(loan.outstandingMinor, 4938778);
    final entry = (await database.getEntries()).single;
    expect(entry.kind, 'expense');
    expect(entry.amountMinor, 111222);
    expect(entry.description, 'EMI — Car loan');
    final query = database.select(database.syncJournalEntries)
      ..where((row) => row.recordType.equals('loan'))
      ..where((row) => row.recordId.equals(loan.id));
    final journal = await query.get();
    // Payment allocation is journaled with the transaction, not a competing
    // mutable loan balance. The original loan row is intentionally unchanged.
    expect(journal, hasLength(1));
    expect(entry.loanPaymentId, loan.id);
    expect(entry.loanPrincipalMinor, 61222);
    expect(entry.loanInterestMinor, 50000);
  });

  test('recurring entries materialize once and require confirmation', () async {
    await database.seedDefaults();
    await database.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 0,
    );
    final account = (await database.getActiveAccounts()).single;
    final category = (await database.getVisibleCategories('income')).first;
    final today = DateTime.now();
    final due = DateTime(today.year, today.month, today.day);

    await database.addRecurringTemplate(
      kind: 'income',
      name: 'Freelance retainer',
      amountMinor: 250000,
      accountId: account.id,
      categoryId: category.id,
      startDate: due,
      frequency: 'monthly',
    );
    await database.materializeDueRecurring(through: due);

    var entries = await database.getEntries();
    expect(entries, hasLength(1));
    expect(entries.single.status, 'pending');
    expect(entries.single.recurringSeriesId, isNotNull);

    await database.materializeDueRecurring(through: due);
    entries = await database.getEntries();
    expect(entries, hasLength(1));

    final recurring = (await database.getRecurring()).single;
    expect(recurring.nextDueDate.isAfter(due), isTrue);

    final controller = AppController(database);
    await controller.reload();
    expect(controller.facts.incomeThisMonthMinor, 0);

    await controller.confirmPendingEntry(entries.single.id);
    expect(controller.facts.incomeThisMonthMinor, 250000);
    expect((await database.getEntries()).single.status, 'cleared');
  });

  test('account and transaction edits update facts and sync history', () async {
    final clock = DateTime(2026, 8, 5, 12);
    await database.seedDefaults();
    await database.addAccount(
      name: 'Cash',
      type: 'cash',
      openingBalanceMinor: 10000,
    );
    final account = (await database.getActiveAccounts()).single;
    final expense = (await database.getVisibleCategories('expense')).first;
    final income = (await database.getVisibleCategories('income')).first;
    await database.addEntry(
      kind: 'expense',
      occurredAt: clock,
      amountMinor: 5000,
      accountId: account.id,
      categoryId: expense.id,
      description: 'Incorrect entry',
    );
    final entry = (await database.getEntries()).single;
    final controller = AppController(database, clock: () => clock);
    await controller.reload();

    await controller.updateAccount(
      account: account,
      name: 'Wallet',
      type: 'wallet',
      openingBalance: const Money(10000),
      included: false,
    );
    await controller.updateEntry(
      entry: entry,
      kind: 'income',
      amount: const Money(7500),
      accountId: account.id,
      categoryId: income.id,
      description: 'Corrected income',
      occurredAt: clock,
    );

    expect(controller.accounts.single.name, 'Wallet');
    expect(controller.accounts.single.included, isFalse);
    expect((await database.getEntries()).single.kind, 'income');
    expect(
      (await database.getEntries()).single.description,
      'Corrected income',
    );
    expect(controller.facts.accountBalances[account.id], 17500);
    expect(controller.facts.combinedBalanceMinor, 0);
    expect(controller.facts.incomeThisMonthMinor, 7500);

    final accountJournal = await (database.select(
      database.syncJournalEntries,
    )..where((row) => row.recordType.equals('account'))).get();
    final transactionJournal = await (database.select(
      database.syncJournalEntries,
    )..where((row) => row.recordType.equals('transaction'))).get();
    expect(accountJournal, hasLength(2));
    expect(transactionJournal, hasLength(2));
  });

  test(
    'recurring schedules can be edited paused resumed and deleted',
    () async {
      final clock = DateTime(2026, 8, 5, 12);
      final due = DateTime(2026, 8, 15);
      await database.seedDefaults();
      await database.addAccount(
        name: 'Bank',
        type: 'bank',
        openingBalanceMinor: 0,
      );
      final account = (await database.getActiveAccounts()).single;
      final category = (await database.getVisibleCategories('expense')).first;
      await database.addRecurringTemplate(
        kind: 'expense',
        name: 'Old rent',
        amountMinor: 100000,
        accountId: account.id,
        categoryId: category.id,
        startDate: due,
        frequency: 'monthly',
      );
      final controller = AppController(database, clock: () => clock);
      await controller.reload();
      var template = controller.recurring.single;

      await controller.setRecurringPaused(template, true);
      template = controller.recurring.single;
      expect(template.status, 'paused');
      await database.materializeDueRecurring(through: DateTime(2026, 12, 31));
      expect(await database.getEntries(), isEmpty);

      await controller.updateRecurring(
        template: template,
        kind: 'expense',
        name: 'Rent',
        amount: const Money(125000),
        accountId: account.id,
        categoryId: category.id,
        nextDueDate: due,
        frequency: 'monthly',
      );
      template = controller.recurring.single;
      expect(template.name, 'Rent');
      expect(template.amountMinor, 125000);
      expect(template.status, 'paused');

      await controller.setRecurringPaused(template, false);
      await database.materializeDueRecurring(through: due);
      final generated = (await database.getEntries()).single;
      expect(generated.status, 'pending');
      expect(generated.amountMinor, 125000);

      template = controller.recurring.single;
      await controller.deleteRecurring(template);
      expect(await database.getRecurring(), isEmpty);
      final stored = await (database.select(
        database.recurringTemplates,
      )..where((row) => row.id.equals(template.id))).getSingle();
      expect(stored.deletedAt, isNotNull);
      final journal = await (database.select(
        database.syncJournalEntries,
      )..where((row) => row.recordType.equals('recurring_template'))).get();
      // SQL rows without ORDER BY have no chronological ordering guarantee.
      final latest = journal.reduce(
        (a, b) => a.localSequence > b.localSequence ? a : b,
      );
      expect(latest.operation, 'delete');
      expect(latest.recordId, template.id);
    },
  );

  test('backup validates and restores after a later change', () async {
    await database.seedDefaults();
    await database.addAccount(
      name: 'Original',
      type: 'cash',
      openingBalanceMinor: 12345,
    );
    final directory = await Directory.systemTemp.createTemp(
      'justnumbers-test-',
    );
    final path = '${directory.path}/ledger.jnbak';
    final service = EncryptedBackupService(
      database: database,
      encryptionKey: List<int>.filled(32, 7),
      ledgerId: 'ledger-test',
    );
    await service.writeBackup(path);
    final preview = await service.validatePath(path);
    expect(preview.accountCount, 1);

    await database.addAccount(
      name: 'Later',
      type: 'bank',
      openingBalanceMinor: 0,
    );
    expect(await database.getActiveAccounts(), hasLength(2));
    await database.replaceFromSnapshot(preview.snapshot);
    final restored = await database.getActiveAccounts();
    expect(restored, hasLength(1));
    expect(restored.single.name, 'Original');
    await directory.delete(recursive: true);
  });
}
