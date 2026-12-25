import 'dart:convert';

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/core/loan_calculator.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/core/planning.dart';
import 'package:justnumbers/core/posting_policy.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/presentation/pages/loan_dialogs.dart';
import 'package:justnumbers/sync/sync_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase a, b;
  final today = DateTime(2026, 9, 18);
  var session = 0;
  setUp(() async {
    a = AppDatabase.forTesting(NativeDatabase.memory());
    b = AppDatabase.forTesting(NativeDatabase.memory());
    for (final pair in [(a, 'a', 'b'), (b, 'b', 'a')]) {
      await pair.$1.setSetting('device_id', pair.$2);
      await pair.$1.setSetting('ledger_id', 'ledger');
      await pair.$1.trustDevice(
        deviceId: pair.$3,
        ledgerId: 'ledger',
        displayName: pair.$3,
        deviceType: 'test',
        signingPublicKey: base64Encode(List.filled(32, 1)),
        exchangePublicKey: base64Encode(List.filled(32, 2)),
      );
    }
  });
  tearDown(() async {
    await a.close();
    await b.close();
  });
  Future<void> send(AppDatabase from, AppDatabase to) async {
    final batch = await SyncEngine(from).createBatch(await to.ensureDevice());
    await SyncEngine(to)
        .applyBatch(batch, sessionId: 'financial-${session++}', method: 'test');
    await SyncEngine(from)
        .acknowledgeExport(await to.ensureDevice(), batch, method: 'test');
  }

  Future<String> account() async {
    await a.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 1000000,
    );
    return (await a.getActiveAccounts()).single.id;
  }

  Future<Loan> loan({int opening = 100000}) async {
    await a.addLoan(
      name: 'Loan',
      lender: 'Lender',
      principalMinor: 100000,
      outstandingMinor: opening,
      startDate: DateTime(2026, 1),
      annualRatePercent: 12,
      months: 12,
      emiMinor: 10000,
      dueDay: 31,
      interestMethod: 'reducing',
    );
    return (await a.getLoans()).single;
  }

  Future<void> series(
    String accountId, {
    DateTime? start,
    String frequency = 'monthly',
  }) => a.addRecurringTemplate(
    kind: 'expense',
    name: 'Bill',
    amountMinor: 1000,
    accountId: accountId,
    startDate: start ?? DateTime(2026, 1, 31),
    frequency: frequency,
  );

  test(
    'concurrent offline overpayment is visible rather than silently clamped',
    () async {
      final bank = await account();
      final saved = await loan();
      await send(a, b);
      for (final db in [a, b]) {
        await db.recordLoanPayment(
          loanId: saved.id,
          paidAt: today,
          amountMinor: 60000,
          interestMinor: 0,
          accountId: bank,
          description: 'Principal payment',
          asOf: today,
        );
      }
      await send(a, b);
      await send(b, a);
      expect((await a.getLoans()).single.outstandingMinor, -20000);
      expect((await a.getLoans()).single.status, 'overpaid');
    },
  );
  test('schedule offset and occurrence identity do not follow recipient local zone', () async {
    final bank = await account();
    await series(bank, start: DateTime.utc(2026, 1, 30, 18, 30));
    final template = (await a.getRecurring()).single;
    // Simulate an imported schedule created at midnight UTC+05:30.
    await (a.update(
      a.recurringTemplates,
    )..where((r) => r.id.equals(template.id))).write(
      RecurringTemplatesCompanion(
        ruleJson: Value(
          jsonEncode({
            'frequency': 'monthly',
            'interval': 1,
            'anchorDay': 31,
            'anchorMonth': 1,
            'utcOffsetMinutes': 330,
          }),
        ),
      ),
    );
    await a.materializeDueRecurring(through: DateTime.utc(2026, 3, 31));
    expect(
      (await a.getEntries()).map((e) => e.occurredAt.toUtc()),
      containsAll([
        DateTime.utc(2026, 1, 30, 18, 30),
        DateTime.utc(2026, 2, 27, 18, 30),
        DateTime.utc(2026, 3, 30, 18, 30),
      ]),
    );
    await send(a, b);
    final instant = DateTime.utc(2026, 5, 30, 18, 30);
    for (final pair in [(a, instant), (b, instant.toLocal())]) {
      await pair.$1.addEntry(
        kind: 'expense',
        occurredAt: pair.$2,
        amountMinor: 1000,
        accountId: bank,
        description: 'Same occurrence',
        recurringSeriesId: template.id,
        status: 'pending',
      );
    }
    final left = (await a.getEntries()).firstWhere(
      (e) => e.description == 'Same occurrence',
    );
    final right = (await b.getEntries()).firstWhere(
      (e) => e.description == 'Same occurrence',
    );
    expect(left.id, right.id);
  });
  test('backup rejects a payment with missing loan and leaves existing state intact', () async {
    final bank = await account();
    final saved = await loan();
    await a.recordLoanPayment(
      loanId: saved.id,
      paidAt: today,
      amountMinor: 10000,
      interestMinor: 1000,
      accountId: bank,
      description: 'Payment',
      asOf: today,
    );
    final snapshot = await a.exportSnapshot();
    ((snapshot['transactions'] as List).single as Map)['loanPaymentId'] =
        'missing';
    await expectLater(b.replaceFromSnapshot(snapshot), throwsFormatException);
    expect(await b.getEntries(), isEmpty);
    expect(await b.getActiveAccounts(), isEmpty);
  });
  test(
    'deleted built-in category is not resurrected by startup seeding',
    () async {
      await a.seedDefaults();
      final category = (await a.getVisibleCategories('expense')).first;
      await (a.update(
        a.categories,
      )..where((r) => r.id.equals(category.id))).write(
        CategoriesCompanion(
          deletedAt: Value(DateTime.now()),
          revision: const Value(2),
        ),
      );
      await a.seedDefaults();
      expect(
        (await a.getVisibleCategories('expense'))
            .where((r) => r.id == category.id),
        isEmpty,
      );
    },
  );
  test('flat schedule preserves principal and contractual interest including tiny rounding', () {
    for (final principal in [1, 2, 101, 60000000]) {
      final rows = LoanCalculator.schedule(
        principalMinor: principal,
        annualRatePercent: 12,
        months: 60,
        interestMethod: 'flat',
      );
      expect(rows, hasLength(60));
      expect(rows.fold<int>(0, (s, r) => s + r.principalMinor), principal);
      expect(
        rows.fold<int>(0, (s, r) => s + r.interestMinor),
        (principal * .6).round(),
      );
      expect(
        rows.every(
          (r) =>
              r.interestMinor >= 0 &&
              r.emiMinor == r.principalMinor + r.interestMinor,
        ),
        isTrue,
      );
      expect(rows.last.closingMinor, 0);
    }
  });
  test('reducing schedule total includes exact final adjusted instalment', () {
    final rows = LoanCalculator.schedule(
      principalMinor: 100001,
      annualRatePercent: 9.5,
      months: 17,
    );
    expect(rows.fold<int>(0, (s, r) => s + r.principalMinor), 100001);
    expect(rows.last.closingMinor, 0);
    expect(
      rows.fold<int>(0, (s, r) => s + r.emiMinor),
      100001 + rows.fold<int>(0, (s, r) => s + r.interestMinor),
    );
  });
  test('calculator rejects nonfinite rates and unbounded duration', () {
    for (final rate in [double.nan, double.infinity, -1.0, 101.0]) {
      expect(
        () => LoanCalculator.schedule(
          principalMinor: 1000,
          annualRatePercent: rate,
          months: 12,
        ),
        throwsArgumentError,
      );
    }
    expect(
      () => LoanCalculator.schedule(
        principalMinor: 1000,
        annualRatePercent: 1,
        months: 1201,
      ),
      throwsArgumentError,
    );
  });
  test(
    'payment deletion propagates and restores an imported opening balance',
    () async {
      final bank = await account();
      final saved = await loan(opening: 80000);
      final controller = AppController(a, clock: () => today);
      await controller.recordLoanPayment(
        loan: saved,
        payment: const Money(10000),
        accountId: bank,
        paidAt: today,
      );
      expect((await a.getLoans(asOf: today)).single.outstandingMinor, 70800);
      final entry = (await a.getEntries()).single;
      expect(entry.loanPrincipalMinor, 9200);
      expect(entry.loanInterestMinor, 800);
      await send(a, b);
      expect((await b.getLoans(asOf: today)).single.outstandingMinor, 70800);
      await controller.deleteEntry(entry.id);
      await send(a, b);
      expect((await b.getLoans(asOf: today)).single.outstandingMinor, 80000);
      expect(controller.facts.combinedBalanceMinor, 1000000);
    },
  );
  test('stale loan objects cannot overwrite a preceding payment', () async {
    final bank = await account();
    final saved = await loan();
    final c = AppController(a, clock: () => today);
    await c.recordLoanPayment(
      loan: saved,
      payment: const Money(10000),
      accountId: bank,
      paidAt: today,
    );
    await c.recordLoanPayment(
      loan: saved,
      payment: const Money(10000),
      accountId: bank,
      paidAt: today,
    );
    expect((await a.getLoans(asOf: today)).single.outstandingMinor, 81910);
    expect(
      (await a.getEntries()).map((e) => e.loanInterestMinor),
      containsAll([1000, 910]),
    );
  });
  test(
    'lender interest is preserved and ordinary edits cannot detach repayment',
    () async {
      final bank = await account();
      final saved = await loan();
      final c = AppController(a, clock: () => today);
      await c.recordLoanPayment(
        loan: saved,
        payment: const Money(10000),
        interest: const Money(500),
        accountId: bank,
        paidAt: today,
      );
      final e = (await a.getEntries()).single;
      await expectLater(
        c.updateEntry(
          entry: e,
          kind: 'income',
          amount: const Money(10000),
          accountId: bank,
          description: 'Changed',
          occurredAt: today,
        ),
        throwsStateError,
      );
      expect((await a.getLoans(asOf: today)).single.outstandingMinor, 90500);
      await c.updateEntry(
        entry: e,
        kind: 'expense',
        amount: const Money(10000),
        accountId: bank,
        description: 'Receipt 42',
        occurredAt: today,
      );
      expect((await a.getEntries()).single.loanInterestMinor, 500);
      await expectLater(
        a.updateLoanOutstanding(saved.id, 123),
        throwsStateError,
      );
    },
  );
  test(
    'invalid, future and pre-start repayments roll back without cash movement',
    () async {
      final bank = await account();
      final saved = await loan();
      for (final args in [
        (200000, 0, today),
        (10000, -1, today),
        (10000, 10001, today),
        (10000, 0, DateTime(2025)),
        (10000, 0, DateTime(2027)),
      ]) {
        await expectLater(
          a.recordLoanPayment(
            loanId: saved.id,
            paidAt: args.$3,
            amountMinor: args.$1,
            interestMinor: args.$2,
            accountId: bank,
            description: 'Invalid',
            asOf: today,
          ),
          throwsArgumentError,
        );
      }
      expect(await a.getEntries(), isEmpty);
      expect((await a.getLoans()).single.outstandingMinor, 100000);
    },
  );
  test(
    'independent offline repayments both survive sync and reversal',
    () async {
      final bank = await account();
      final saved = await loan();
      await send(a, b);
      for (final db in [a, b]) {
        await db.recordLoanPayment(
          loanId: saved.id,
          paidAt: today,
          amountMinor: 10000,
          interestMinor: 1000,
          accountId: bank,
          description: 'Payment',
          asOf: today,
        );
      }
      await send(a, b);
      await send(b, a);
      expect((await a.getLoans()).single.outstandingMinor, 82000);
      expect((await b.getLoans()).single.outstandingMinor, 82000);
      expect(await a.getUnresolvedConflicts(), isEmpty);
      final payment = (await a.getEntries()).first;
      await a.softDeleteEntry(payment.id);
      await send(a, b);
      expect((await b.getLoans()).single.outstandingMinor, 91000);
    },
  );
  test(
    'repayment allocations survive snapshot restore and delete correctly',
    () async {
      final bank = await account();
      final saved = await loan();
      await a.recordLoanPayment(
        loanId: saved.id,
        paidAt: today,
        amountMinor: 10000,
        interestMinor: 1000,
        accountId: bank,
        description: 'Payment',
        asOf: today,
      );
      final snapshot = await a.exportSnapshot();
      await b.replaceFromSnapshot(snapshot);
      expect((await b.getLoans()).single.outstandingMinor, 91000);
      await b.softDeleteEntry((await b.getEntries()).single.id);
      expect((await b.getLoans()).single.outstandingMinor, 100000);
    },
  );
  test('same offline recurrence confirmed on one device converges without conflict', () async {
    await series(await account());
    await send(a, b);
    for (final db in [a, b]) {
      await db.materializeDueRecurring(through: DateTime(2026, 1, 31));
    }
    expect((await a.getEntries()).single.id, (await b.getEntries()).single.id);
    await a.updateEntryStatus((await a.getEntries()).single.id, 'cleared');
    await send(a, b);
    await send(b, a);
    await send(a, b);
    expect((await b.getEntries()).single.status, 'cleared');
    expect(await a.getUnresolvedConflicts(), isEmpty);
    expect(await b.getUnresolvedConflicts(), isEmpty);
  });
  test(
    'concurrent confirm versus skip is retained as a real conflict',
    () async {
      await series(await account());
      await send(a, b);
      for (final db in [a, b]) {
        await db.materializeDueRecurring(through: DateTime(2026, 1, 31));
      }
      await a.updateEntryStatus((await a.getEntries()).single.id, 'cleared');
      await b.updateEntryStatus((await b.getEntries()).single.id, 'skipped');
      await send(a, b);
      expect(await b.getEntries(), hasLength(1));
      expect(
        (await b.getUnresolvedConflicts()).where(
          (c) => c.recordType == 'transaction',
        ),
        hasLength(1),
      );
    },
  );
  test(
    'concurrent reloads and deleted occurrences do not regenerate bills',
    () async {
      await series(await account());
      await Future.wait(
        List.generate(
          5,
          (_) => a.materializeDueRecurring(through: DateTime(2026, 3, 31)),
        ),
      );
      expect(await a.getEntries(), hasLength(3));
      final deleted = (await a.getEntries()).first;
      await a.softDeleteEntry(deleted.id);
      final template = (await a.getRecurring()).single;
      await a.updateRecurringTemplate(
        id: template.id,
        kind: template.kind,
        name: template.name,
        amountMinor: template.amountMinor,
        accountId: template.accountId,
        nextDueDate: deleted.occurredAt,
        frequency: 'monthly',
      );
      await a.materializeDueRecurring(through: deleted.occurredAt);
      expect(await a.getEntries(), hasLength(2));
    },
  );
  test(
    'leap-day yearly recurrence and monthly anchor survive clamping',
    () async {
      await series(
        await account(),
        start: DateTime(2024, 2, 29),
        frequency: 'yearly',
      );
      await a.materializeDueRecurring(through: DateTime(2028, 2, 29));
      expect(
        (await a.getEntries()).map((e) => e.occurredAt),
        contains(DateTime(2028, 2, 29)),
      );
      expect(await a.getEntries(), hasLength(5));
    },
  );
  test('independent default categories have stable identities and no sync duplicates', () async {
    await a.seedDefaults();
    await b.seedDefaults();
    await send(a, b);
    await send(b, a);
    final salary = (await b.getVisibleCategories('income'))
        .where((c) => c.name == 'Salary');
    expect(salary, hasLength(1));
    expect(await b.getVisibleCategories('expense'), hasLength(28));
    expect(await b.getUnresolvedConflicts(), isEmpty);
    final count = (await a.select(a.syncJournalEntries).get()).length;
    await a.seedDefaults();
    expect((await a.select(a.syncJournalEntries).get()).length, count);
  });
  test(
    'legacy duplicate seed repair preserves transaction references and budgets',
    () async {
      await a.seedDefaults();
      final canonical = (await a.getVisibleCategories('expense')).first;
      final legacy = canonical.copyWith(
        id: 'legacy-groceries',
        contentHash: '',
      );
      await a.into(a.categories).insert(legacy.toCompanion(false));
      final bank = await account();
      await a.addEntry(
        kind: 'expense',
        occurredAt: today,
        amountMinor: 100,
        accountId: bank,
        categoryId: legacy.id,
        description: 'Food',
      );
      await a.savePlanningItem(
        kind: 'budget',
        name: 'Food budget',
        amountMinor: 1000,
        categoryId: legacy.id,
      );
      await a.seedDefaults();
      expect((await a.getEntries()).single.categoryId, canonical.id);
      expect((await a.getPlanningItems()).single.categoryId, canonical.id);
      expect(
        (await a.getVisibleCategories('expense'))
            .where((c) => c.name == canonical.name),
        hasLength(1),
      );
      a.validateSnapshot(await a.exportSnapshot());
      await send(a, b);
      expect((await b.getEntries()).single.categoryId, canonical.id);
    },
  );
  test(
    'Home and Planning agree on posted cash with pending and future entries',
    () async {
      final bank = await account();
      for (final args in [
        ('income', 'cleared', today),
        ('expense', 'pending', today),
        ('expense', 'cleared', DateTime(2026, 9, 19)),
        ('income', 'skipped', today),
      ]) {
        await a.addEntry(
          kind: args.$1,
          occurredAt: args.$3,
          amountMinor: 10000,
          accountId: bank,
          description: 'Entry',
          status: args.$2,
        );
      }
      final c = AppController(a, clock: () => today);
      await c.reload();
      expect(c.facts.combinedBalanceMinor, 1010000);
      expect(c.facts.incomeThisMonthMinor, 10000);
      expect(c.facts.expensesThisMonthMinor, 0);
      expect(
        PlanningMath.history(
          c.accounts,
          await a.getEntries(),
          today,
        ).balanceMinor,
        c.facts.combinedBalanceMinor,
      );
      expect(
        (await a.getEntries()).where((e) => PostingPolicy.isPosted(e, today)),
        hasLength(1),
      );
    },
  );
  test(
    'loan due dates honor future start, month end and an injected date',
    () async {
      final saved = await loan();
      expect(
        nextLoanDueDate(saved, asOf: DateTime(2026, 2, 1)),
        DateTime(2026, 2, 28),
      );
      expect(
        nextLoanDueDate(
          saved.copyWith(startDate: DateTime(2027, 2, 15)),
          asOf: today,
        ),
        DateTime(2027, 2, 28),
      );
      expect(
        nextLoanDueDate(
          saved.copyWith(startDate: DateTime(2027, 2, 15), dueDay: 5),
          asOf: today,
        ),
        DateTime(2027, 3, 5),
      );
    },
  );
}
