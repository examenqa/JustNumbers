import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/data/ledger_read_models.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';

import 'support/recording_query_executor.dart';
import 'support/ledger_read_contract.dart';
import 'support/production_app_harness.dart';

import 'package:justnumbers/presentation/pages/home_transactions.dart'
    show EntryTile;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);
  late AppDatabase db;
  late RecordingQueries queries;
  late LedgerReadContract contract;
  setUp(() async {
    queries = RecordingQueries();
    db = AppDatabase.forTesting(
      NativeDatabase.memory(setup: registerLedgerReadFunctions)
          .interceptWith(queries),
    );
    await db.seedDefaults();
    await db.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 100000,
    );
    contract = LedgerReadContract(
      accounts: 1,
      categories:
          (await db.getVisibleCategories('income')).length +
          (await db.getVisibleCategories('expense')).length,
      loans: 1,
    );
    queries.onSelect = (r) => contract.check(r);
  });
  tearDown(() => db.close());

  for (final sql in [
    'SELECT e.* FROM ledger_entries e',
    'SELECT e.description AS note FROM ledger_entries e',
    'SELECT e.id FROM ledger_entries e',
    'SELECT e.description, a.name FROM ledger_entries e JOIN accounts a ON a.id=e.account_id',
    'WITH history AS (SELECT * FROM ledger_entries) SELECT * FROM history',
    'SELECT group_concat(description) FROM ledger_entries',
    'SELECT json_group_array(description) FROM ledger_entries',
    'SELECT id, SUM(amount_minor) FROM ledger_entries GROUP BY id',
    'SELECT * FROM ledger_entries WHERE deleted_at IS NULL ORDER BY occurred_at DESC,id DESC LIMIT 51',
    'SELECT * FROM ledger_entries WHERE loan_payment_id IS NOT NULL ORDER BY id ASC LIMIT 101',
  ]) {
    test('rejects unsafe projection even when empty: $sql', () async {
      queries.enabled = true;
      await expectLater(db.customSelect(sql).get(), throwsStateError);
    });
  }
  test('transaction forwarding cannot hide an unbounded getEntries', () async {
    queries.enabled = true;
    await expectLater(db.transaction(db.getEntries), throwsStateError);
    expect(queries.selectCount, 1);
  });
  test('scalar integer aggregates may scan all rows', () async {
    queries.enabled = true;
    final row = await db
        .customSelect(
          "SELECT COUNT(*) AS n, SUM(amount_minor) AS total FROM ledger_entries WHERE deleted_at IS NULL AND status = 'cleared'",
        )
        .getSingle();
    expect(row.read<int>('n'), 0);
  });
  test(
    'group count is bounded by known dimensions, not truncated to page size',
    () async {
      final first = (await db.getActiveAccounts()).single;
      await db.addAccount(name: 'Second', type: 'cash', openingBalanceMinor: 0);
      final second = (await db.getActiveAccounts()).firstWhere(
        (a) => a.id != first.id,
      );
      for (final id in [first.id, second.id]) {
        await db.addEntry(
          kind: 'expense',
          accountId: id,
          amountMinor: 1,
          occurredAt: DateTime(2026, 9, 18),
          description: 'Group',
        );
      }
      queries.enabled = true;
      final reader = SqlLedgerReader(db);
      await expectLater(
        reader.homeSummary(DateTime(2026, 9, 18)),
        throwsStateError,
      );
      contract = LedgerReadContract(
        accounts: 2,
        categories: contract.categories,
        loans: 1,
      );
      expect(
        (await reader.homeSummary(DateTime(2026, 9, 18))).facts.accountBalances,
        {first.id: 99999, second.id: -1},
      );
    },
  );
  testWidgets(
    'production navigation never accumulates bounded transaction pages',
    (tester) async {
      final recorded = RecordingQueries();
      final f = await ProductionAppHarness.create(
        withAccount: true,
        interceptor: recorded,
      );
      final bounds = LedgerReadContract(
        accounts: 1,
        categories: f.app.categories.length,
        loans: 0,
      );
      for (var i = 0; i < 101; i++) {
        await f.app.database.addEntry(
          kind: 'expense',
          amountMinor: 100,
          accountId: f.app.accounts.single.id,
          occurredAt: DateTime(2026, 9, 18).subtract(Duration(minutes: i)),
          description: 'Stored row $i',
        );
      }
      await f.app.reload();
      recorded.onSelect = bounds.check;
      recorded.enabled = true;
      await f.mount(tester);
      for (final label in [
        'Transactions',
        'Reports',
        'Accounts',
        'Planning',
        'Loans',
        'Home',
        'Transactions',
      ]) {
        recorded.scope = label;
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(f.app.error, isNull);
        expect(f.app.snapshot!.home.recent, hasLength(7));
        expect(tester.takeException(), isNull);
      }
      for (var page = 0; page < 3; page++) {
        final tiles = tester
            .widgetList<EntryTile>(find.byType(EntryTile))
            .toList();
        expect(tiles.length, lessThanOrEqualTo(50));
        expect(tiles, isNotEmpty);
        expect(tiles.first.entry.description, 'Stored row ${page * 50}');
        expect(f.app.snapshot!.home.recent, hasLength(7));
        if (page < 2) {
          await tester.tap(find.byTooltip('Next transaction page'));
          await tester.pumpAndSettle();
        }
      }
      expect(bounds.maxRawRows, 50);
      expect(recorded.selects.length, lessThanOrEqualTo(200));
    },
  );

  test('fresh baseline scalar existence checks are classified', () async {
    queries.enabled = true;
    final row = await db
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM sync_journal_entries '
          'WHERE record_type=? AND record_id=?) AS present',
          variables: [
            const Variable<String>('transaction'),
            const Variable<String>('absent'),
          ],
        )
        .getSingle();
    expect(row.read<int>('present'), 0);
  });

  test(
    'loan payment mutations and baseline examine bounded actual rows',
    () async {
      final account = (await db.getActiveAccounts()).single.id;
      await db.addLoan(
        name: 'Loan',
        lender: '',
        principalMinor: 100000,
        startDate: DateTime(2026, 9, 1),
        annualRatePercent: 0,
        months: 12,
        emiMinor: 10000,
        dueDay: 10,
        interestMethod: 'reducing',
      );
      final loan = (await db.getLoans(asOf: DateTime(2026, 9, 18))).single;
      queries.scope = 'loan-payment';
      queries.enabled = true;
      await db.recordLoanPayment(
        loanId: loan.id,
        paidAt: DateTime(2026, 9, 10),
        amountMinor: 1000,
        accountId: account,
        description: 'Payment',
        interestMinor: 0,
        asOf: DateTime(2026, 9, 18),
      );
      queries.scope = 'baseline';
      await db.backfillSyncBaseline();
      expect(contract.maxJournalRows, 1);
    },
  );
  test(
    'reload pages and every financial summary obey actual query contracts',
    () async {
      final account = (await db.getActiveAccounts()).single.id;
      for (var i = 0; i < 101; i++) {
        await db.addEntry(
          kind: 'expense',
          amountMinor: 100,
          accountId: account,
          occurredAt: DateTime(2026, 9, 18),
          description: 'Row $i',
        );
      }
      final app = AppController(db, clock: () => DateTime(2026, 9, 18));
      queries.enabled = true;
      await app.reload();
      expect(app.error, isNull);
      final reader = SqlLedgerReader(db);
      for (var page = 0; page < 3; page++) {
        final result = await reader.entriesPage(page: page);
        expect(result.rows.length, page == 2 ? 1 : 50);
        expect(app.snapshot!.home.recent, hasLength(7));
        expect(app.snapshot!.home.totalEntries, 101);
      }
      for (final range in ReportRange.values) {
        await reader.reportSummary(range, DateTime(2026, 9, 18));
      }
      await reader.budgetSpending(DateTime(2026, 9), DateTime(2026, 9, 18));
      await reader.estimate(DateTime(2026, 9, 18));
      await db.validateLoanPaymentLinks();
      expect(queries.selects.length, lessThanOrEqualTo(200));
    },
  );
}
