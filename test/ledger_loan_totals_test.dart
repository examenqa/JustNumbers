import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/core/loan_schedule.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';

import 'support/recording_query_executor.dart';

void main() {
  late AppDatabase db;
  late SqlLedgerReader reader;
  late RecordingQueries queries;
  late Loan loan;
  late String account;
  final asOf = DateTime(2026, 9, 18);
  setUp(() async {
    queries = RecordingQueries();
    db = AppDatabase.forTesting(
      NativeDatabase.memory(setup: registerLedgerReadFunctions)
          .interceptWith(queries),
    );
    reader = SqlLedgerReader(db);
    await db.seedDefaults();
    await db.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 100000,
    );
    account = (await db.getActiveAccounts()).single.id;
    await db.addLoan(
      name: 'Loan',
      lender: 'Lender',
      principalMinor: 10000,
      startDate: DateTime(2026, 9, 1),
      annualRatePercent: 0,
      months: 5,
      emiMinor: 2000,
      dueDay: 10,
      interestMethod: 'reducing',
    );
    loan = (await db.select(db.loans).get()).single;
  });
  tearDown(() => db.close());

  Future<void> pay({int amount = 1200, int interest = 200}) =>
      db.recordLoanPayment(
        loanId: loan.id,
        paidAt: DateTime(2026, 9, 10),
        amountMinor: amount,
        accountId: account,
        description: 'Repayment',
        interestMinor: interest,
        asOf: asOf,
      );

  test('separate cash and principal aggregates reconcile without changing the loan', () async {
    await pay();
    final totals = await reader.loanPaymentTotals(asOf);
    expect(totals[loan.id], (principalMinor: 1000, cashMinor: 1200));
    final reconciled = (await reader.reconciledLoans(asOf)).single;
    expect(reconciled.outstandingMinor, 9000);
    expect((await db.select(db.loans).get()).single.outstandingMinor, 10000);
    final schedule = LoanSchedule.fromTotals(
      reconciled,
      principalPaidMinor: 1000,
      cashPaidMinor: 1200,
      asOf: asOf,
    );
    expect(schedule.installments.first.paidMinor, 1200);
    expect(schedule.installments.first.remainingMinor, 800);
    expect(schedule.historyIncomplete, isFalse);
    expect(() => totals.clear(), throwsUnsupportedError);
  });

  test(
    'cash advances oldest first and tombstone deletion reopens installments',
    () async {
      await pay(amount: 2500, interest: 0);
      var totals = (await reader.loanPaymentTotals(asOf))[loan.id]!;
      var reconciled = (await reader.reconciledLoans(asOf)).single;
      var schedule = LoanSchedule.fromTotals(
        reconciled,
        principalPaidMinor: totals.principalMinor,
        cashPaidMinor: totals.cashMinor,
        asOf: asOf,
      );
      expect(schedule.installments.first.status, InstallmentStatus.paid);
      expect(schedule.installments[1].paidMinor, 500);
      await db.softDeleteEntry((await db.getEntries()).single.id);
      expect(await reader.loanPaymentTotals(asOf), isEmpty);
      reconciled = (await reader.reconciledLoans(asOf)).single;
      schedule = LoanSchedule.fromTotals(
        reconciled,
        principalPaidMinor: 0,
        cashPaidMinor: 0,
        asOf: asOf,
      );
      expect(schedule.overdueMinor, 2000);
      expect(reconciled.outstandingMinor, 10000);
    },
  );

  test('future payments do not reduce earlier outstanding and overpayment stays negative', () async {
    await db.addEntry(
      kind: 'expense',
      occurredAt: DateTime(2026, 9, 19),
      amountMinor: 11000,
      accountId: account,
      description: 'Future synced allocation',
      loanPaymentId: loan.id,
      loanPrincipalMinor: 11000,
      loanInterestMinor: 0,
    );
    expect((await reader.reconciledLoans(asOf)).single.outstandingMinor, 10000);
    final paid = (await reader.reconciledLoans(DateTime(2026, 9, 19))).single;
    expect((paid.outstandingMinor, paid.status), (-1000, 'overpaid'));
    expect(
      LoanSchedule.fromTotals(
        paid,
        principalPaidMinor: 11000,
        cashPaidMinor: 11000,
        asOf: DateTime(2026, 9, 19),
      ).installments.first.status,
      InstallmentStatus.settled,
    );
  });

  test('incomplete opening history is not fabricated as paid installments', () {
    final old = loan.copyWith(
      startDate: DateTime(2026, 1, 1),
      months: 12,
      outstandingMinor: 6000,
      createdAt: DateTime.utc(2026, 3, 15),
    );
    final value = LoanSchedule.fromTotals(
      old,
      principalPaidMinor: 0,
      cashPaidMinor: 0,
      asOf: DateTime(2026, 4, 1),
    );
    expect(value.historyIncomplete, isTrue);
    expect(value.installments.first.status, InstallmentStatus.notTracked);
    expect(value.installments[1].status, InstallmentStatus.notTracked);
    expect(value.installments[2].status, InstallmentStatus.notTracked);
    expect(value.nextUnpaid!.dueDate, DateTime(2026, 4, 10));
  });

  test(
    'loan reads payment writes and link validation never hydrate over 100 rows',
    () async {
      for (var i = 0; i < 101; i++) {
        await pay(amount: 1, interest: 0);
      }
      queries.enabled = true;
      queries.onSelect = (result) {
        if (result.columns.contains('occurred_at')) {
          expect(result.rowCount, lessThanOrEqualTo(100), reason: result.sql);
        }
      };
      expect((await db.getLoans(asOf: asOf)).single.outstandingMinor, 9899);
      await pay(amount: 1, interest: 0);
      queries.reset();
      await db.transaction(() => db.validateLoanPaymentLinks());
      final batches = queries.selects
          .where((s) => s.columns.contains('occurred_at'))
          .toList();
      expect(batches.map((s) => s.rowCount), [100, 2]);
    },
  );

  test('loan grouping avoids a temporary history sort', () async {
    final rows = await db
        .customSelect(
          'EXPLAIN QUERY PLAN '
          'SELECT loan_payment_id, SUM(loan_principal_minor) FROM ledger_entries '
          "WHERE loan_payment_id IS NOT NULL AND deleted_at IS NULL AND status='cleared' "
          'AND occurred_at < ? GROUP BY loan_payment_id',
          variables: [Variable<DateTime>(asOf)],
        )
        .get();
    final details = rows.map((r) => r.read<String>('detail')).join('\n');
    expect(details, isNot(contains('USE TEMP B-TREE')), reason: details);
  });

  test(
    'one new payment validates its link without revisiting old raw payments',
    () async {
      for (var i = 0; i < 101; i++) {
        await pay(amount: 1, interest: 0);
      }
      queries.enabled = true;
      queries.onSelect = (r) {
        if (r.columns.contains('occurred_at')) {
          expect(r.rowCount, lessThanOrEqualTo(1), reason: r.sql);
        }
      };
      await pay(amount: 1, interest: 0);
      expect((await reader.loanPaymentTotals(asOf))[loan.id], (
        principalMinor: 102,
        cashMinor: 102,
      ));
    },
  );

  for (final invalid in ['missing loan', 'before start', 'bad allocation']) {
    test(
      'new payment $invalid rejects and rolls back its stamp and row',
      () async {
        final sequence = await db.getSetting('sync_sequence');
        final lamport = await db.getSetting('sync_lamport');
        final journals =
            (await db
                    .customSelect(
                      'SELECT COUNT(*) AS n FROM sync_journal_entries',
                    )
                    .getSingle())
                .read<int>('n');
        await expectLater(
          db.addEntry(
            kind: 'expense',
            occurredAt: invalid == 'before start' ? DateTime(2026, 8, 1) : asOf,
            amountMinor: 100,
            accountId: account,
            description: 'Rejected payment',
            loanPaymentId: invalid == 'missing loan' ? 'missing' : loan.id,
            loanPrincipalMinor: invalid == 'bad allocation' ? 99 : 100,
            loanInterestMinor: 0,
          ),
          throwsFormatException,
        );
        expect(await db.getEntries(), isEmpty);
        expect(await db.getSetting('sync_sequence'), sequence);
        expect(await db.getSetting('sync_lamport'), lamport);
        expect(
          (await db
                  .customSelect(
                    'SELECT COUNT(*) AS n FROM sync_journal_entries',
                  )
                  .getSingle())
              .read<int>('n'),
          journals,
        );
      },
    );
  }

  test(
    'validation still rejects invalid deleted links in a later batch',
    () async {
      for (var i = 0; i < 101; i++) {
        await pay(amount: 1, interest: 0);
      }
      final last =
          await (db.select(db.ledgerEntries)
                ..orderBy([(e) => OrderingTerm.desc(e.id)])
                ..limit(1))
              .getSingle();
      await (db.update(
        db.ledgerEntries,
      )..where((e) => e.id.equals(last.id))).write(
        LedgerEntriesCompanion(
          loanPaymentId: const Value('missing-loan'),
          deletedAt: Value(asOf),
        ),
      );
      await expectLater(db.validateLoanPaymentLinks(), throwsFormatException);
    },
  );
}
