# Bounded Ledger Reads — Deliverable A Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove full transaction-history loading from initialization, refresh and all financial screens while preserving existing financial results and interactions.

**Architecture:** Put bounded pages and SQL summaries behind a typed ledger-read interface using the existing Drift background executor. The controller publishes consistent session-scoped snapshots; screen-owned asynchronous requests reject stale results. Keep mutations, journaling and current backup/sync formats intact.

**Tech Stack:** Flutter 3.47.2, Dart 3.13.2, Drift 2.34.3, sqlite3 3.6.0, SQLCipher 4.19.0; existing dependencies only.

**Spec:** [Approved large-ledger/release-readiness specification](../specs/2026-09-21-large-ledger-and-release-readiness-design.md), particularly sections 2, 3 and the query/UI/resource requirements of section 7.

**Status:** Deliverable A implemented and verified on 22 September 2026, using the approved Native execution method. The original checklist below is retained as the approved plan; completed-task status, rulings and actual gate/benchmark evidence are tracked in `../bounded-ledger-reads-worklog.md`. All A acceptance gates passed; B/C/D/E remain separate. The instrumented 100k startup-integrity cost remains documented as a performance limitation.

## Global Constraints

- “Use synthetic data for development, not the user's private ledger.”
- “Keep integer-minor-unit arithmetic and overflow rejection; never convert money aggregates to floating-point SQL totals.”
- “No financial record-schema or wire-format change is required for A.”
- “A normal screen must not fetch a full ledger/journal list; a transaction request returns at most 50 rows.”
- “Existing auto-lock timing is unchanged.”
- “Golden updates require actual visual inspection.”
- Keep the shared SDK unchanged; use `.toolchains/flutter-3.47.2` explicitly.
- No app Git initialization, commits, worktrees, CI, Linear, signing setup or publishing. Save local checkpoints and logs instead of committing.
- Prefer graph tools for discovery; the current graph has stale Dart source offsets, so verify current bodies before editing. Do not hand-edit `database.g.dart`.
- No loss of old backup/recovery or sync compatibility. Run their existing regressions even though B/C are outside this plan.

## Review Focus

1. Persisted UTC inputs hydrate as local DateTime values with the current Drift integer mapping; queries must match the existing persisted ledger, not invent preserved timezone flags. Test in Tasks 1–2.
2. Duplicate/hidden/deleted category names and archived accounts affect search labels differently from IDs; search and report buckets must preserve visible-name fallbacks. Test in Tasks 1–2 and 7.
3. A query completing after a filter change, midnight, resume or lock must not show old rows or stale financial totals. Test in Tasks 5–7.
4. A loan with 100k linked payments must not reintroduce full-list loading through payment validation or installment history. Test in Tasks 3 and 8.
5. Baseline preparation must classify missing hash/no journal, valid hash/no matching journal, and valid hash/matching journal for all seven financial/planning types. Interrupted/repeated runs must preserve atomicity and sequences; hashed-but-unjournaled records must raise an explicit integrity error, never be overlooked. Test in Task 4.

## Scope boundaries and follow-on work

This is the first plan, not a single plan pretending to implement five subsystems.

| Spec deliverable | This plan | Separate handoff requirement |
| --- | --- | --- |
| A: bounded screen reads | Tasks 1–9 | No remaining A screen consumer may depend on a full list |
| B: streamed backup/restore/export | Preserve current behavior only | New backup + recovery key must recover a completely blank installation; streaming CSV must neutralize formulas, not merely quote them |
| C: bounded sync | Preserve current v1 behavior only | Immutable journal/snapshot spool plus concurrent-edit/delete test; authenticated complete-transfer commit |
| D: provider upgrade | No native-library change | Supported actual binaries, expiry policy, SQLCipher-major review and engine pin; assess this plan next so the deadline does not wait for B/C |
| E: device/signing acceptance | Windows release/Android debug are regression evidence only | Actual two-device/iOS acceptance and verified user-owned Android release signature; remains incomplete without these |

Manual CSV export may still materialize its selected rows and final text until B.
It must do so only on explicit export, never to render Reports or refresh the
controller. Large backups/initial sync remain subject to their existing caps.
Do not describe A as making those workflows scalable. Provider support follow-up
is recorded in the approved spec; do not create an automation without a request.

## File and responsibility map

New product files:

- `lib/data/ledger_read_models.dart`: immutable request/result records and moved `DashboardFacts` value class.
- `lib/data/ledger_reader.dart`: read interface only.
- `lib/data/sql_ledger_reader.dart`: page/count and aggregate orchestration in read transactions.
- `lib/data/ledger_read_functions.dart`: one registered Dart-compatible lowercase SQLite scalar function.
- `lib/data/ledger_read_sql.dart`: shared parameterized predicates and query strings; no connection ownership.
- `lib/application/latest_ledger_request.dart`: latest-request-wins state and disposal for screen-owned reads.

Existing product files:

- `lib/data/database.dart`: connection setup, read indexes, bounded baseline preparation and loan query/validation entry points.
- `lib/application/app_controller.dart`: consistent reload snapshot, generation, tracked reads, calendar refresh and cache removal.
- `lib/core/loan_schedule.dart`: installment calculation from aggregate payment totals.
- `lib/core/planning.dart`: estimate construction from exact aggregate inputs.
- `lib/presentation/app.dart`: lifecycle refresh, first-load progress and retry wiring.
- `lib/presentation/pages/home_transactions.dart`: recent/count home state and asynchronous transaction pages.
- `lib/presentation/pages/reports_accounts.dart`: asynchronous report summary and explicit-only legacy CSV row fetch.
- `lib/presentation/pages/planning_page.dart`: budget summary and estimate consumers.
- `lib/presentation/pages/loans_page.dart`: aggregate-backed installment consumers.

New test files:

- `test/support/ledger_read_fixture.dart`: real database seeding and registration helper; no production test hooks.
- `test/ledger_page_query_test.dart`, `test/ledger_summary_query_test.dart`, `test/ledger_loan_totals_test.dart`.
- `test/ledger_backfill_test.dart`, `test/latest_ledger_request_test.dart`, `test/ledger_read_ui_test.dart`.
- `test/support/recording_query_executor.dart`: test-only forwarding executor recording SQL and returned row counts.
- `test/support/legacy_baseline_fixture.dart`: supported pre-sync schema fixture construction, migration provenance and bounded integrity assertions shared by Task 4 and Task 9; never operates on a private database.
- `tool/ledger_read_benchmark_test.dart`: new opt-in benchmark, not a replacement for the historical benchmark evidence.

Existing tests requiring consumer migration are explicitly listed in Task 8.

## Commands and test-cycle rules

Run from `C:/MyApps/JustNumbers` in PowerShell:

```powershell
$taskSdk = 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'
$taskDart = "$taskSdk/bin/cache/dart-sdk/bin/dart.exe"
$taskFlutter = "$taskSdk/bin/cache/flutter_tools.snapshot"
& $taskDart $taskFlutter test --no-pub test/ledger_page_query_test.dart
& $taskDart $taskFlutter analyze --no-pub
& $taskDart $taskFlutter test --no-pub
```

Each task: add the named failing regression, run it and inspect the intended
failure, implement the smallest change, rerun the named tests and then the
unfiltered suite. Newly declared interfaces can begin with throwing method
bodies so the red test exercises a missing behavior rather than a syntax error.
Do not leave throwing bodies at task completion. Log unrelated suite failures
by name; never hide them by narrowing the final test command. Flutter processes
run sequentially to avoid native DLL locks. No new dependency resolution is
needed for these changes.

## Shared interfaces to establish in Task 1

Use named records to avoid unnecessary mutable model classes. Collections in
published results are unmodifiable. Domain imports are `database.dart`,
`core/planning.dart`, and the moved `DashboardFacts`; no data-layer import of
`AppController` is allowed.

```dart
enum ReportRange { thisMonth, lastMonth, thisYear, all }
typedef EntryPage = ({List<LedgerEntry> rows, int matchedCount,
  int totalCount, int page, int generation});
typedef LoanPaymentTotals = ({int principalMinor, int cashMinor});
typedef ReportSummary = ({int entryCount, int incomeMinor,
  int expenseMinor, Map<String, int> expensesByDisplayName});
typedef HomeSummary = ({DashboardFacts facts, List<LedgerEntry> recent,
  int totalEntries, int pendingEntries});
typedef ReloadSnapshot = ({List<Account> accounts, List<Category> categories,
  List<RecurringTemplate> recurring, List<Loan> loans,
  List<PlanningItem> planning, HomeSummary home,
  Map<String, LoanPaymentTotals> loanPayments, CashEstimate estimate});

abstract interface class LedgerReader {
  Future<EntryPage> entriesPage({String query = '', String kind = 'all',
    int page = 0, int generation = 0});
  Future<HomeSummary> homeSummary(DateTime asOf);
  Future<CashEstimate> estimate(DateTime asOf);
  Future<ReloadSnapshot> reloadSnapshot(DateTime asOf);
  Future<ReportSummary> reportSummary(ReportRange range, DateTime asOf);
  Future<Map<String, int>> budgetSpending(DateTime month, DateTime asOf);
  Future<Map<String, LoanPaymentTotals>> loanPaymentTotals(DateTime asOf);
  Future<List<Loan>> reconciledLoans(DateTime asOf);
  // Temporary explicit-export bridge; never call from a build/reload method.
  Future<List<LedgerEntry>> legacyReportRows(ReportRange range, DateTime asOf);
}
```

`SqlLedgerReader(AppDatabase database)` implements this interface. Move, do not
change, the existing `DashboardFacts` fields/calculation contract; re-export it
from `app_controller.dart` for source compatibility during migration.

### Task 1: Real database pages, counts, literal Unicode search and indexes

**Files:** Create the four data read files above; modify `database.dart`; create
`test/support/ledger_read_fixture.dart` and `test/ledger_page_query_test.dart`.
**Consumes:** existing account/category/ledger tables and current display-name filters.
**Produces:** `entriesPage` with the signature above and
`void registerLedgerReadFunctions(sqlite.Database database)`.

- [ ] Add the shared real test fixture below. Each query test suite declares `late ReadFixture f;`, calls `f = await createReadFixture()` in `setUp`, and closes `f.db` in `tearDown`. Add page tests for 0, 1, 50, 51 and 101 entries and equal-date deterministic ordering. Never seed the controller's list to test paging.

```dart
typedef ReadFixture = ({AppDatabase db, LedgerReader reader, String accountId});
Future<ReadFixture> createReadFixture() async {
  final db = AppDatabase.forTesting(
    NativeDatabase.memory(setup: registerLedgerReadFunctions));
  await db.seedDefaults();
  await db.addAccount(name: 'CAFÉ bank', type: 'bank', openingBalanceMinor: 10000);
  return (db: db, reader: SqlLedgerReader(db),
    accountId: (await db.getActiveAccounts()).single.id);
}
Future<void> addReadEntry(ReadFixture f, String description,
    {String kind = 'expense', int amount = 100, DateTime? date,
     String status = 'cleared', String? categoryId}) => f.db.addEntry(
  kind: kind, occurredAt: date ?? DateTime(2026, 9, 18),
  amountMinor: amount, accountId: f.accountId, categoryId: categoryId,
  description: description, status: status);

test('51 rows return only the requested page and matching count', () async {
  for (var i = 0; i < 51; i++) { await addReadEntry(f, 'Row $i'); }
  final first = await f.reader.entriesPage(generation: 7);
  final last = await f.reader.entriesPage(page: 1, generation: 7);
  expect(first.rows, hasLength(50));
  expect(last.rows, hasLength(1));
  expect(first.matchedCount, 51);
  expect({...first.rows.map((e) => e.id), ...last.rows.map((e) => e.id)}, hasLength(51));
  expect(last.generation, 7);
});
```

- [ ] Run `test/ledger_page_query_test.dart` red. Add literal query cases `%`, `_`, backslash, `CAFÉ`, a non-Latin name, empty and all-whitespace text. Preserve existing non-trimmed substring semantics. Include archived account and hidden/deleted category fallback labels.
- [ ] Register the function in the existing native background setup after SQLCipher configuration. Register it in test native setup too; do not edit package cache or encryption primitives.

```dart
void registerLedgerReadFunctions(sqlite.Database database) {
  database.createFunction(functionName: 'jn_lower',
    argumentCount: const sqlite.AllowedArgumentCount(1),
    deterministic: true, directOnly: true,
    function: (args) => (args[0] as String).toLowerCase());
}
```

Use `instr(jn_lower(value), ?)` with the Dart-lowercased query. No SQL string
interpolation of user text, `LIKE` wildcard behavior, ASCII-only `lower`, or
persisted normalized-column migration. The function runs on the database isolate;
substring scanning may remain O(n) in SQL, but does not load n Dart records into
the UI isolate. Benchmark it instead of claiming indexed substring search.

- [ ] Implement row/count queries in one `database.transaction`. Count all nondeleted entries separately from matches; clamp page to `[0, max(0,(count-1)~/50)]`. Reject negative pages/unknown kinds before querying. Use identical predicates for count and rows:

```sql
SELECT e.* FROM ledger_entries e
LEFT JOIN accounts a ON a.id=e.account_id AND a.deleted_at IS NULL AND a.status='active'
LEFT JOIN categories c ON c.id=e.category_id AND c.deleted_at IS NULL
  AND c.hidden=0 AND c.status='active' AND c.kind IN ('income','expense')
WHERE e.deleted_at IS NULL
  AND (?='all' OR e.kind=?)
  AND (?='' OR instr(jn_lower(e.description),?)>0
    OR instr(jn_lower(coalesce(a.name,'Archived account')),?)>0
    OR instr(jn_lower(coalesce(c.name,'Uncategorised')),?)>0)
ORDER BY e.occurred_at DESC,e.id DESC LIMIT 50 OFFSET ?
```

- [ ] Map `e.*` with the generated ledger table mapper, not hand-parsed DateTime fields. Re-read records through the database in tests: current Drift integer mapping stores epoch seconds and hydrates local dates. Test UTC/local inputs around midnight against the existing hydrated rows.
- [ ] Inspect `EXPLAIN QUERY PLAN` on synthetic data. Add idempotent `CREATE INDEX IF NOT EXISTS` in `beforeOpen` for `(occurred_at DESC,id DESC) WHERE deleted_at IS NULL`, `(kind,occurred_at DESC,id DESC) WHERE deleted_at IS NULL`, and the loan/payment index in Task 3 only when plans show their use. No table or financial schema version bump for indexes.
- [ ] Run page tests, old schema-opening tests and the unfiltered suite. Record the red/green outcome and query plan in `.docs/bounded-ledger-reads-worklog.md`.

### Task 2: Exact financial summary queries

**Files:** `ledger_read_models.dart`, `sql_ledger_reader.dart`, `ledger_read_sql.dart`,
`lib/core/planning.dart`; create `test/ledger_summary_query_test.dart`.
**Consumes:** Task 1 registration and hydrated date semantics.
**Produces:** `homeSummary`, `estimate`, `reportSummary`, `budgetSpending`, `legacyReportRows`;
`PlanningMath.historyFromTotals({required int balanceMinor, required int incomeMinor,
required int expenseMinor, required int samples}) -> CashEstimate`.

- [ ] Add explicit-money fixtures with opening 10000, cleared income 1000, cleared expense 300, pending expense 900 and tomorrow's expense 700. Expected current balance 10700, income 1000, expense 300, pending count 1, active entry count 4. Add a transfer of 200 to a second account: source becomes 10500, destination increases 200, included combined balance is unchanged.

```dart
test('pending and future amounts do not leak into posted facts', () async {
  await addReadEntry(f, 'income', kind: 'income', amount: 1000);
  await addReadEntry(f, 'expense', amount: 300);
  await addReadEntry(f, 'pending', amount: 900, status: 'pending');
  await addReadEntry(f, 'future', amount: 700, date: DateTime(2026,9,19));
  final value = await f.reader.homeSummary(DateTime(2026,9,18,12));
  expect(value.facts.combinedBalanceMinor, 10700);
  expect(value.facts.incomeThisMonthMinor, 1000);
  expect(value.facts.expensesThisMonthMinor, 300);
  expect(value.pendingEntries, 1);
  expect(value.totalEntries, 4);
});
```

- [ ] Run summary tests red. Add month-end/leap-day and year tests, excluded accounts, deleted records, duplicate category display names and hidden categories. Reports group expenses by the existing display label; budgets group by category ID. Do not change current split allocation policy as part of optimization.
- [ ] Build timestamp bounds from `DateTime(year,month,day)` in Dart and bind via Drift date variables. Use the persisted-date result from Task 1, not SQL UTC `strftime` as a replacement for local month/year rules. Posting is `deleted_at IS NULL AND status='cleared' AND occurred_at < nextLocalMidnight` for this current integer-mapped database.
- [ ] Implement account movement queries and group summaries. Empty SQL sums become integer zero; integer-overflow errors become read errors, not zeros or floating-point fallbacks.

```sql
WITH moves(account_id,delta) AS (
  SELECT account_id,CASE WHEN kind='income' THEN amount_minor ELSE -amount_minor END
  FROM ledger_entries WHERE deleted_at IS NULL AND status='cleared' AND occurred_at < ?
  UNION ALL
  SELECT destination_account_id,amount_minor FROM ledger_entries
  WHERE deleted_at IS NULL AND status='cleared' AND kind='transfer' AND occurred_at < ?
)
SELECT account_id,SUM(delta) AS movement FROM moves GROUP BY account_id
```

For month/report totals, aggregate integer `SUM(CASE...)` plus counts without
returning entry rows. Preserve balances for entries referencing archived accounts
where the old facts map did, but combine only active included accounts.

- [ ] Implement estimate queries separately: only included source accounts, three full local months before the current month, transfers excluded from income/expense samples. Reuse total included balance. Use integer nearest-third rounding `(total ~/ 3) + (total % 3 >= 2 ? 1 : 0)` for nonnegative totals; test large exact values and compare to hand-computed expectations, not a floating oracle.
- [ ] Assemble home facts, counts and seven recent rows in one read transaction. `legacyReportRows` uses identical report predicates and is only callable by explicit CSV export; it is intentionally not a scalable B implementation. Task 5 composes the complete reload snapshot after Task 3 supplies loan totals.
- [ ] Run summary, financial correctness, planning and unfiltered tests. Add overflow fixtures through test-only direct inserts and assert a surfaced error rather than wrapped/rounded money.

### Task 3: Loan totals and bounded link validation

**Files:** `sql_ledger_reader.dart`, `ledger_read_sql.dart`, `database.dart`,
`lib/core/loan_schedule.dart`; create `test/ledger_loan_totals_test.dart`.
**Consumes:** Task 2 posted-date predicate.
**Produces:** `loanPaymentTotals`, `reconciledLoans` and
`LoanSchedule.fromTotals(Loan loan, {required int principalPaidMinor,
required int cashPaidMinor, required DateTime asOf})`.

- [ ] Reuse the existing loan schedule fixtures in `test/review_closeout_test.dart`, then pin aggregate inputs to fixed results: opening principal 10000, principal paid 1000, cash paid 1200 means reconciled outstanding 9000 and installment credit 1200. Include partial/advance payments, deletion reopening an installment, historical untracked installments and negative outstanding overpayment.

```dart
test('aggregate schedule matches posted cash, not principal', () {
  final schedule = LoanSchedule.fromTotals(reconciledLoan,
    principalPaidMinor: 1000, cashPaidMinor: 1200, asOf: DateTime(2026,9,18));
  expect(schedule.installments.first.paidMinor, 1200);
});
```

Here `reconciledLoan` is the existing closeout fixture loan adjusted to
`outstandingMinor: 9000`, `principalMinor: 10000`, `emiMinor: 2000`, September 1
start, September 10 first due date and creation before the first due date.
Construct it through `database.addLoan` and read it through `reconciledLoans`
in integration tests; pure schedule tests can use the fixture's `copyWith`.

- [ ] Run red. Implement grouped `SUM(loan_principal_minor)` and `SUM(amount_minor)` for posted linked rows. Reconcile each loan from its stored opening outstanding; never write a paid-derived outstanding value back to the loan record.

```sql
SELECT loan_payment_id, SUM(coalesce(loan_principal_minor,0)) AS principal,
  SUM(amount_minor) AS cash FROM ledger_entries
WHERE loan_payment_id IS NOT NULL AND deleted_at IS NULL
  AND status='cleared' AND occurred_at < ? GROUP BY loan_payment_id
```

- [ ] Make `getLoans(asOf: ...)` delegate to bounded aggregation even when called from `recordLoanPayment`; preserve its paid-date and current-date checks. Retain `knownEntries` only for old test/reference callers during migration, then remove its production use.
- [ ] Refactor the existing `LoanSchedule` constructor to calculate totals and delegate to `fromTotals`. Keep one installment allocation implementation; no second mutable paid-status cache.
- [ ] Change `validateLoanPaymentLinks` to keyset-read at most 100 linked rows per batch (including deleted rows as today), preserving `validateLoanPayment` and missing-loan/start-date checks. Use stable ID ordering and a bound `id > lastId`; never `.get()` the entire linked history. Callers keep their enclosing transaction.
- [ ] Run loan/financial/sync regressions and the full suite. Record query plans for `(loan_payment_id,occurred_at,id)` and remove unnecessary indexes.

### Task 4: Restartable bounded baseline preparation

**Files:** `database.dart`, `app_controller.dart`, `presentation/app.dart`;
create `test/ledger_backfill_test.dart`, `test/support/legacy_baseline_fixture.dart`
and the basic forwarding/fault-injection executor in
`test/support/recording_query_executor.dart` (Task 8 extends its read contracts).
**Consumes:** existing `_nextSyncStamp`, `_recordHash`, `_appendJournal` and seven financial record tables.
**Produces:** `Future<void> backfillSyncBaseline({bool Function()? isCancelled,
void Function(int completed)? onProgress})` (existing no-argument calls stay valid),
controller getters `bool get preparing` and `int get preparationCompleted`;
`BaselineIntegrityException(String code, String recordType, String recordId)`
in `database.dart`. The exception carries no payload, financial values or keys.
Progress counts committed **examined** records (including valid no-ops), not just
new journals; reset it for each retry and label it accordingly.

**Decision: detect and stop, do not invent missing history.** A valid content hash
proves consistency with a payload, not the missing event's base hash, sequence,
Lamport value or peer acknowledgement history. A therefore does not attempt an
automatic repair of a hashed-but-unjournaled record. It raises
`BaselineIntegrityException('missing_journal', type, id)` and leaves that record,
its vector/hash and sync counters unchanged. The UI says: “Ledger preparation
stopped because its sync history is incomplete. Restore a known-good backup or
seek recovery assistance.” Keep the ledger locked out of mutations/sync; retry
must report the same unresolved error, not bypass it. No automatic reset/restore.

| State at examination | Required action |
| --- | --- |
| Empty hash, no journal for this record, supported pre-baseline metadata | Create its first baseline atomically using existing vector/hash/journal conventions |
| Valid hash, no journal matching the current version/payload (even if older journals exist) | Explicit `missing_journal` integrity error; no new sequence or fabricated baseline |
| Valid hash and matching journal | No-op: preserve record, hash, vector, journal and both counters byte-for-byte |
| Invalid hash/vector, or empty hash with existing journal evidence inconsistent with a supported legacy state | Explicit `invalid_baseline` integrity error; no silent normalization |

“Matching” means the same record type/ID, hash and vector, with journal payload
validation using existing supported serialization/schema and tombstone rules.
Verify the journal hash against its original canonical payload, then decode that
supported payload and compare all persisted record fields. Do not re-hash an old
version after silently adding newly introduced nullable/default fields and call
the resulting difference corruption. Pin pre-v4 journal payloads through the real
schema upgrade alongside current records; only documented compatible defaults may
be applied for comparison. If an existing compatibility case cannot be validated,
record an unresolved A gate instead of weakening validation or rewriting history.
A matching normal
mutation, imported version or restored version already satisfies preparation;
do not require `baseHash == null`, a local-only vector, or `changedFields == {'*'}`.
Do not assume one lifetime journal per record: edits legitimately create history.
Existing matching history is not duplicated by preparation. Use bound exact-match
lookups (`LIMIT 1` or scalar `EXISTS`/`COUNT`), never hydrate its full history.

- [ ] Add a parameterized three-state fixture for **each** of `account`, `category`, `transaction`, `transaction_split`, `recurring_template`, `loan`, and `planning_item`, including tombstones and valid references. Obtain missing-hash legacy rows from the supported fixture below; use validated current companions for additional planning cases (planning did not exist in v1). Obtain valid hashed rows/journals from normal mutations or the existing canonical persistence path. For the missing-journal integrity fixture only, remove the relevant journal in a disposable test DB while preserving its authentic hash/vector/counters. Label this fault injection, not a legitimate historical fixture. Also test an older journal without a matching current version, invalid hashes, and empty hashes with contradictory history.
- [ ] Before implementation, run the matrix red: legacy rows become prepared, the hashed/no-journal row throws the explicit error, and already-prepared rows are unchanged across two runs. Verify exact count and counter deltas for newly prepared versions, not just the journal table's unique constraint. Use the existing small fixture `f` from Task 1 for this no-op regression:

```dart
await addReadEntry(f, 'Already journaled');
final beforeSequence = await f.db.getSetting('sync_sequence');
final beforeLamport = await f.db.getSetting('sync_lamport');
final beforeCount = (await f.db.customSelect(
  'SELECT COUNT(*) AS n FROM sync_journal_entries').getSingle()).read<int>('n');
await f.db.backfillSyncBaseline();
await f.db.backfillSyncBaseline();
expect(await f.db.getSetting('sync_sequence'), beforeSequence);
expect(await f.db.getSetting('sync_lamport'), beforeLamport);
expect((await f.db.customSelect(
  'SELECT COUNT(*) AS n FROM sync_journal_entries').getSingle()).read<int>('n'),
  beforeCount);
```

- [ ] Replace the giant transaction with ordered per-table **keyset examination of all rows**, not `WHERE content_hash=''`. Use `ORDER BY id ASC LIMIT 100`, then `WHERE id > ? ORDER BY id ASC LIMIT 100`; include deleted records. Each batch validates/classifies up to 100 financial records, with only bounded single-record journal lookups. Matching records still advance the cursor, preventing a no-op loop. Keep the cursor local to the run; after restart, safely re-examine from the start. Use the existing table objects/companions and fixed type map, never user-supplied SQL identifiers.

```sql
-- First transaction batch: all baseline states are candidates.
SELECT e.* FROM ledger_entries e ORDER BY e.id ASC LIMIT 100;
-- Subsequent batches; repeat this fixed-table pattern for the other six types.
SELECT e.* FROM ledger_entries e WHERE e.id > ? ORDER BY e.id ASC LIMIT 100;
-- Cheap existence check before deciding whether an empty-hash row is legacy.
SELECT EXISTS(SELECT 1 FROM sync_journal_entries
  WHERE record_type = ? AND record_id = ?) AS has_history;
```

For a supported empty-hash/no-journal legacy row, preserve its financial fields
and existing baseline vector convention (`VersionVector.empty().increment(device)`),
rehydrate the updated single record, compute `_recordHash` from its canonical
payload, then append the baseline with `_nextSyncStamp` and `_appendJournal`.
Preserve existing payload/tombstone compatibility; this is not a conflict-policy
rewrite. The record/vector/hash writes, journal insert, `sync_sequence` and
`sync_lamport` changes must share **one batch transaction**. On any integrity
error, cancellation or insert failure, roll back that entire batch, including
counter allocations; previously committed batches remain valid. Advance cursor
and progress only after commit. A failed run is never reported as prepared.

- [ ] Build `legacy_baseline_fixture.dart` with a documented schema-v1 DDL fixture representing the supported `from < 2` migration in `AppDatabase.migration`: the six original financial tables plus settings, no journal/trust/checkpoint tables, no sync-schema/vector/hash columns, no planning table, and no v4 loan principal/interest columns. Seed valid synthetic pre-sync rows directly with old-schema fields, not `addEntry` followed by metadata erasure. Open through the real migrator to v4 and stop before controller initialization. Assert schema parity with a fresh current DB, unchanged financial values/references, the six tables' default empty hashes/vectors, an empty journal, and an empty newly introduced planning table. Record DDL provenance and validate the supported-state assumptions against migration tests; if they cannot be established, mark this fixture/gate incomplete, not a fabricated successful benchmark. Use this same verified builder for Task 9.
- [ ] Exercise 201 rows per type to cross two full 100-record batches. For supported mixed legacy/prepared states, cancel after the first committed batch, close/reopen, resume and run again; assert exactly one new baseline per previously unprepared version, unchanged existing history, complete hashes and no extra counter increments on the final no-op run. Use a test-only forwarding executor to inject failure after vector/hash writes and after counter allocation but before journal insert, then before commit. Assert the entire failed batch rolls back. No production fault-injection API is needed.
- [ ] Repeat interrupted/restart tests with a hashed/no-journal row placed before, inside and after the first batch boundary for every type. After reopen it must still be detected (even though its hash is nonempty); earlier committed batches stay intact, the failing batch remains unchanged, and repeat attempts neither duplicate journals nor consume sequences. A corruption fixture is expected to fail explicitly, not to finish preparation. Include imported/restored and multiply-edited valid records to pin compatibility.
- [ ] Wire cancellation to controller closure; keep mutations/sync inaccessible until all seven tables finish. Serialize double initialization/queued retry per controller; lock cancels and drains. Retry re-examines all states and cannot skip the failing row. Run baseline, controller, backup/sync regressions and the unfiltered suite. Record maximum financial records per batch (100), maximum journal lookup payloads per query (1), counter deltas and integrity outcomes.

### Task 5: Session-safe snapshots and latest-request state

**Files:** `app_controller.dart`, `sql_ledger_reader.dart`; create `application/latest_ledger_request.dart`,
`test/latest_ledger_request_test.dart`; extend `test/phase5_controller_test.dart`.
**Consumes:** `LedgerReader`, `ReloadSnapshot`.
**Produces:** `SqlLedgerReader.reloadSnapshot(DateTime asOf)`, optional controller constructor dependency `LedgerReader? reader`,
`int get generation`, `ReloadSnapshot? get snapshot`,
`Future<T> readLedger<T>(Future<T> Function(LedgerReader) action)`,
`Future<void> refreshForCalendarChange()` and the class below.

```dart
class LatestLedgerRequest<T> extends ChangeNotifier {
  T? value;
  Object? error;
  bool loading = false;
  int _request = 0;
  bool _closed = false;
  void invalidate({bool clearValue = false}) {
    if (_closed) return;
    ++_request; loading = false; error = null;
    if (clearValue) value = null;
    notifyListeners();
  }
  Future<void> load(Future<T> Function() action) async {
    if (_closed) return;
    final ticket = ++_request;
    loading = true; error = null; notifyListeners();
    try {
      final next = await action();
      if (!_closed && ticket == _request) value = next;
    } catch (e) {
      if (!_closed && ticket == _request) error = e;
    } finally {
      if (!_closed && ticket == _request) {
        loading = false; notifyListeners();
      }
    }
  }
  @override
  void dispose() { _closed = true; ++_request; value = null; super.dispose(); }
}
```

- [ ] Write delayed-result tests before implementation: complete a newer result before an older one, then repeat with an old error. Dispose while a request is pending. Invalidate during a debounce window, complete the old request before starting the next, and assert it was rejected. Use controlled futures around the real reader for controller tests; never replace financial answers with a permissive stub.

```dart
test('old completion cannot overwrite the newest result', () async {
  final state = LatestLedgerRequest<int>();
  final old = Completer<int>(), recent = Completer<int>();
  final a = state.load(() => old.future);
  final b = state.load(() => recent.future);
  recent.complete(2); await b;
  old.complete(1); await a;
  expect(state.value, 2);
  state.dispose();
});
```

- [ ] Run red. `reload` retains existing coalesced-loop behavior but obtains one `ReloadSnapshot`, captures session/generation before awaiting, and publishes all fields together only while active. Increment generation when reload is requested, not after old rows have already repainted. Keep old same-session snapshot while visibly refreshing, but mark errors and provide retry instead of converting them to zero.
- [ ] Implement `SqlLedgerReader.reloadSnapshot` in one read transaction: fetch active accounts, visible income/expense categories, recurring templates, planning items, reconciled loans, home summary, loan totals and estimate. Reuse the same captured `asOf` and inner aggregate results rather than rerunning loan or balance scans; do not leave a partial snapshot when a component fails. Materialize due recurring entries before this read transaction through the existing controller workflow.
- [ ] `readLedger` registers each read with `SessionOperations`; `closeDatabase` cancels new reads, clears all published snapshots/metadata, drains in-flight reads/reloads, then closes the DB. The screen's request state owns no DB/key and must dispose on unmount/session replacement.
- [ ] Add a local-midnight timer while initialized/unlocked and lifecycle resume refresh; `refreshForCalendarChange` compares year/month/day and timezone offset, refreshes when changed and reschedules. Cancel timer on closure. Do not alter auto-lock or introduce a background service. Test clock advancement without waiting for real midnight.
- [ ] Keep the old `entries` bridge only until Tasks 6–8 migrate its consumers; it is not part of the finished controller contract. Run controller/security/full tests and record rejected late-result assertions.

### Task 6: Home and transaction screen integration

**Files:** `home_transactions.dart`, `app_controller.dart`, `presentation/app.dart`;
create `test/ledger_read_ui_test.dart`.
**Consumes:** `snapshot.home`, `generation`, `readLedger`, `LatestLedgerRequest<EntryPage>`.
**Produces:** real paged search UI without a full-list filter in `build`.

- [ ] Seed 51 entries through the real database with known IDs and unique descriptions; no recurring rows may alter this fixture. Establish paging at the data/state level: the first page (`page: 0`) returns 50 records, the second (`page: 1`) returns one, their union equals the seeded ID set and their intersection is empty. Both report total/matched count 51, the correct page and generation. Assert the published `LatestLedgerRequest<EntryPage>.value` has the same contract. Do not infer returned-page size from the number of widgets a lazy list happens to build.

```dart
// f is the real 51-row ReadFixture. Record expectedIds while seeding.
final first = await f.reader.entriesPage(page: 0, generation: 7);
final second = await f.reader.entriesPage(page: 1, generation: 7);
final firstIds = first.rows.map((e) => e.id).toSet();
final secondIds = second.rows.map((e) => e.id).toSet();
expect(first.rows, hasLength(50));
expect(second.rows, hasLength(1));
expect(firstIds.intersection(secondIds), isEmpty);
expect(firstIds.union(secondIds), unorderedEquals(expectedIds));
expect((first.page, second.page), (0, 1));
expect((first.matchedCount, second.matchedCount), (51, 51));
expect((first.totalCount, second.totalCount), (51, 51));
expect((first.generation, second.generation), (7, 7));
final state = LatestLedgerRequest<EntryPage>();
await state.load(() => f.reader.entriesPage(page: 1, generation: 7));
expect(state.value!.rows.single.id, second.rows.single.id);
expect((state.value!.page, state.value!.matchedCount), (1, 51));
state.dispose();
```

- [ ] Navigate in `ProductionAppHarness` against the same 51-row database and sort order; query expected pages through its actual controller reader before mounting. Verify the first visible row changes on Next and returns on Previous. Use unique seeded descriptions (and scrolling into view when needed), not `findsNWidgets(50)`. Retain lazy construction; there is no requirement to instantiate all page rows.

```dart
// first/second are expected pages from the harness's real reader, as above.
await fixture.mount(tester);
await tester.tap(find.text('Transactions')); await tester.pumpAndSettle();
expect(find.text(first.rows.first.description), findsOneWidget);
await tester.tap(find.byTooltip('Next transaction page'));
await tester.pumpAndSettle();
expect(find.text(second.rows.single.description), findsOneWidget);
expect(find.text(first.rows.first.description), findsNothing);
await tester.tap(find.byTooltip('Previous transaction page'));
await tester.pumpAndSettle();
expect(find.text(first.rows.first.description), findsOneWidget);
```

- [ ] Assert the page indicator is first-of-two then second-of-two; Previous is disabled on the first page and Next on the last. On the second page, search and type-filter changes reset the published page to zero and update matched count/indicator. Delete its only record through the production mutation path, refresh and assert clamp to page zero with 50 total/matched records. Cover empty ledger versus no results, loading with navigation disabled, surfaced query error/retry, and recovery to the correct page. Pin the actual existing indicator copy and button semantics, without changing copy merely to fit this example.
- [ ] Run red. Home uses the seven recent rows, total count, pending count and facts from one snapshot. Transaction state calls the following outside `build`, on initial mount, relevant generation change and control changes:

```dart
Future<void> fetchPage() => request.load(() => widget.controller.readLedger(
  (reader) => reader.entriesPage(query: query, kind: kind, page: page,
    generation: widget.controller.generation)));
```

- [ ] On search/type change set `page=0`, debounce search for 200 ms, and call `request.invalidate(clearValue: true)` immediately. A pending old response must not repaint during the debounce window. On successful fetch adopt the returned clamped page; never start queries in a widget's `build` method.
- [ ] Display loading/error/retry states with the existing visual language, preserve keyboard focus and Add entry behavior. Disable stale page-navigation actions while loading. Dispose debounce timer, listeners and request state.
- [ ] Test rename/import-triggered generation refresh, delayed failure, active form plus lock, and narrow/large-text layouts. Run full suite; inspect golden diffs rather than blindly regenerating them.

### Task 7: Reports, budgets, estimates, accounts and loan UI

**Files:** `reports_accounts.dart`, `planning_page.dart`, `loans_page.dart`,
`app_controller.dart`; extend `ledger_read_ui_test.dart`, `planning_test.dart`,
`phase5_export_test.dart` and `review_closeout_test.dart`.
**Consumes:** report/budget reader methods, snapshot facts/estimate/loan totals,
`LoanSchedule.fromTotals` and latest-request state.
**Produces:** no all-entry scans in these screen paths; manual CSV still works.

- [ ] Add production-shell assertions for report range changes during an outstanding request, budget month changes, account inclusion toggles, custom estimate inputs surviving refresh, loan correction/deletion and overdue totals. Use the numeric fixture from Task 2 and fixed loan fixtures from Task 3, asserting displayed results independently.

```dart
final report = await f.reader.reportSummary(ReportRange.thisMonth, DateTime(2026,9,18));
expect(report.incomeMinor, 1000);
expect(report.expenseMinor, 300);
expect(report.entryCount, 2); // Task 2 four-entry fixture: two are not posted.
```

- [ ] Run red. Reports and budgets own disposable request state keyed by selected period and controller generation. Reports group/display the same top ten expense labels. Keep zero-data and failure states separate. Accounts uses cached snapshot balances. Estimates consumes `snapshot.estimate` without overwriting user scenario controllers. All loan schedule construction uses the current loan plus its aggregate cash/principal totals, including paid-off history dialogs.
- [ ] Move CSV's selected-row query inside the existing confirmed export action, through tracked `readLedger`; leave the native picker outside DB-operation draining and keep session/mounted checks. Keep `ReportCsv.text` and `ReportCsv.amount` unchanged. Do not call `legacyReportRows` to enable the button; use `ReportSummary.entryCount`.

```dart
final accountNames = {for (final a in controller.accounts) a.id: a.name};
final categoryNames = {for (final c in controller.categories) c.id: c.name};
final rows = await controller.readLedger(
  (reader) => reader.legacyReportRows(selectedRange, capturedAsOf));
final content = ReportCsv.encode(rows,
  accountName: (id) => accountNames[id] ?? 'Archived account',
  categoryName: (id) => categoryNames[id] ?? 'Uncategorised');
```

Capture range/as-of and name lookup maps for the export so a later UI selection
does not label it as a different report. Keep the existing plaintext warning and
late-picker cancellation behavior. This bridge does not claim bounded CSV memory.

- [ ] Extend CSV tests for `=1+1`, `+1+1`, `-1+1`, `@SUM(1,1)`, whitespace/BOM/control prefixes, quotes/newlines and negative numeric amounts. Verify export rows match the selected summary, with no transfer/pending/future leakage. B will additionally test streamed chunk boundaries.
- [ ] Run financial, planning, loan, CSV and full tests plus visual inspection of all changed screens.

### Task 8: Remove full-ledger state and prove read bounds

**Files:** `app_controller.dart`; `test/support/recording_query_executor.dart`,
`production_app_harness.dart`, `performance_regression_test.dart`,
`design_preview_test.dart`, `database_test.dart`, `financial_ui_test.dart`,
`phase5_controller_test.dart`, `phase5_ui_test.dart`, `production_app_test.dart`;
update controller-using native-memory fixtures in `financial_correctness_test.dart`,
`planning_test.dart`, `security_controller_test.dart`, `security_ui_test.dart`.
**Consumes:** all completed screen consumers.
**Produces:** no `AppController.entries`, one real database-backed performance/UI path.

**Acceptance rule:** No production screen, reload, loan-edit, planning, or
report-render path may execute an unbounded query that materializes
transaction/history rows into Dart. Full-dataset SQL aggregate/count scans are
allowed when their returned result set is bounded and the query does not hydrate
the underlying transaction history. SQL work complexity and Dart materialization
are different measurements; an O(n) SQLite scan is not itself a read-bound failure.

- [ ] Add a test-only forwarding `QueryExecutor` wrapper recording SQL, result-column names, bound limit/offset values, query scope and returned-row counts from the actual delegate. Forward transaction executors too. Retain only this metadata, not result payloads; cap/sample repeated diagnostic traces and maintain counters/maxima so the recorder itself does not retain a 100k history. Use test-scope labels around actual operations, not production-only counters or a caller assertion that declares every query “safe.”
- [ ] Maintain reviewed projection/shape contracts for actual generated SQL: raw transaction/history projections (including selected fields, aliases, joins and CTEs) require a bounded query and returned count; aggregate projections must contain only group keys and aggregates, never raw row payloads, `group_concat`/JSON history arrays, or a group per transaction ID. A regex looking only for `SELECT *`, `LIMIT`, or `COUNT` is insufficient. Reject unclassified history-reading shapes until reviewed. Record `EXPLAIN`/scan timing separately; do not reject permitted aggregates for lacking `LIMIT`.

| Returned result contract | Bound into Dart |
| --- | --- |
| Home recent transactions | At most 7 rows |
| Transaction page | At most 50 rows |
| Baseline examination / loan-link validation | At most 100 financial records per batch/query; release each batch before reading the next |
| Baseline matching-journal lookup | At most 1 journal payload per lookup (or 1 scalar existence/count row) |
| COUNT / scalar SUM / combined fixed financial facts | At most 1 result row per scalar/fixed summary query |
| Grouped balances, reports, loan totals, planning totals | At most one row per documented account/category-display/category-ID/loan key (or fixed period bucket), bounded by the relevant dimension count, not transaction count |

Dimension collections are the explicit A metadata exception in the spec, not a
promise of a constant 50 groups. Assert the bound from each fixture's known group
cardinality, include archived/fallback groups where the query requires them, and
measure high-cardinality cases in Task 9. Do not truncate financial groups to pass
instrumentation. Verify no controller/screen state accumulates raw rows across
pages or validation batches; individual bounded fetches concatenated into a
full-history list still violate A.

- [ ] Unit-test the recorder with real SQL: reject unrestricted `SELECT e.* FROM ledger_entries e`, aliased/subset raw-row projections, `getEntries()` hydration, `LIMIT 51` page reads and `LIMIT 101` batch reads; reject history collection hidden in an aggregate. The unrestricted projection must fail even on a small/empty fixture. Accept full-dataset `COUNT(*)`, integer `SUM`, grouped report/loan/planning queries with verified group-count bounds. Also test transaction-wrapper forwarding so a query inside `transaction` cannot evade recording. Separately assert bounded published/controller state after visiting all three pages of the 101-row fixture; the SQL recorder alone cannot detect a Dart list that accumulates otherwise-bounded query results. Review batch consumers for retained previous batches and corroborate with Task 9 memory evidence. An allowed-shape example (1 returned row irrespective of ledger size) is:

```sql
SELECT COUNT(*) AS n, SUM(amount_minor) AS total
FROM ledger_entries WHERE deleted_at IS NULL AND status = 'cleared';
```

- [ ] Replace the existing 100k fake-list UI fixture with database seeding. Use a smaller 101-row production-write test in the fast suite and the real 100k dataset in Task 9. Update old tests that inspect controller entries to query the small test DB or assert `snapshot.home`/page behavior; preserve their original correctness assertions.
- [ ] Run the full suite red with recording tests that reject unbounded raw transaction/history materialization during initialized screen navigation, reload, loan edits, planning and report rendering, while accepting bounded-result SQL scans under the contracts above. Remove the temporary `entries` field and all reload calls to `getEntries`. Do not replace it with a getter that silently queries the entire table.

```dart
await controller.reload();
final page = await controller.readLedger((r) => r.entriesPage());
expect(page.rows.length, lessThanOrEqualTo(50));
expect(controller.snapshot!.home.recent.length, lessThanOrEqualTo(7));
```

- [ ] Preserve `AppDatabase.getEntries` only for explicit legacy operations, small reference tests and compatibility paths outside A. Classify every remaining production call by reason; no screen or loan-edit path may use it. Register the lowercase function in any migrated memory/opened-native fixture before reads; the function does not require encryption in isolated memory tests.
- [ ] Run full tests. Make a static consumer inventory as a supplement, not the proof: search graph first, then literal `entries`/`getEntries` searches when stale graph results omit callers. Save the remaining-call classification in the worklog.

### Task 9: Large-data evidence, final gate and handoff

**Files:** create `tool/ledger_read_benchmark_test.dart`; modify
`test/support/legacy_baseline_fixture.dart` from Task 4,
`.docs/LARGE_LEDGER_PERFORMANCE.md`, `.docs/VERIFICATION.md`, `README.md`;
produce `.docs/bounded-ledger-reads-worklog.md` and benchmark JSON/log artifacts.
**Consumes:** complete A implementation, real SQLCipher on a temporary disk DB.
**Produces:** measured A acceptance with B/C/D/E explicitly still separate.

**Two distinct benchmark families are mandatory.** Fully journaled production
data measures ordinary ledger reads; a separately verified supported pre-baseline
database measures baseline preparation. Opening an already-journaled 100k ledger
does not demonstrate migration/backfill performance.

- [ ] Build **initialized-read** 10k/100k fixtures using the production `addEntry` path, wrapped in bounded seeding transactions. Mix transactions, valid linked loan payments, edits, tombstones and recurring/planning records. Finish baseline preparation and validate all hashes/journals before saving. Record fixture composition and journal validity. Seed outside the measured process; do not benchmark setup allocation as steady-state screen memory. Use this bounded skeleton with an explicitly supplied temporary `db`, valid `accountId` and expense `categoryId`:

```dart
for (var start = 0; start < count; start += 100) {
  final end = start + 100 < count ? start + 100 : count;
  await db.transaction(() async {
    for (var i = start; i < end; i++) {
      await db.addEntry(kind: 'expense', accountId: accountId,
        categoryId: categoryId, amountMinor: 100 + (i % 17),
        occurredAt: DateTime(2026, 1, 1).add(Duration(days: i % 260)),
        description: 'Synthetic café expense $i');
    }
  });
}
```

Create valid loans through `addLoan` with sufficient principal, post linked
payments through `recordLoanPayment`, and correct/delete IDs read back from
bounded queries after insertion through the existing mutation APIs. Log the additional counts separately from
the requested base entry count. All generated journal payloads/hashes come from
production mutation methods. `LEDGER_FAMILY=reads` writes app-owned synthetic
fixtures under `build/ledger-read-fixtures` with filenames `ledger-10000.sqlite`
and `ledger-100000.sqlite`. Refuse paths outside that directory and refuse
overwriting an existing fixture; a rebuild uses a new explicitly selected,
validated child output directory. No private app directory is eligible.

- [ ] Build separate **legacy-pre-baseline** fixtures with the Task 4 verified schema-v1 builder, at 10k/100k base transactions, using old-schema direct insertion and valid references. Include the historically supported six financial types and tombstones; do not invent pre-v3 planning records or v4 loan principal splits. Run the actual v1-to-v4 schema migrator in the **prepare process only**, then close/checkpoint without calling controller initialization, seed defaults, or baseline preparation. Save `legacy-prebaseline-10000.sqlite` / `legacy-prebaseline-100000.sqlite`, plus their schema-v1 source and provenance manifest. This is a genuine supported post-schema-migration/pre-baseline state: all legacy rows still need their first vector/hash/journal. Never manufacture it by deleting hashes/journals from normal mutation output. Task 4 separately covers current planning baseline/integrity states.
- [ ] Verify the legacy manifest before measurement: schema version 4 after the real upgrade, preserved financial values/relationships, expected nonzero missing-hash count equal to all seeded legacy records, no financial journals, default empty vectors, and no allocated sync stamps. Record original schema, DDL provenance, source/output file hashes, per-type/entry/status counts and independently calculated financial expectations. Use bounded record checks and SQL aggregates. If historical validity or hash/journal preconditions cannot be demonstrated, fail the fixture gate; do not substitute already-initialized data.
- [ ] Run **three fresh measurement processes per family and size**. Each uses its own temporary copy of a closed, checkpointed fixture; neither source files nor prior run results may be modified. Finish copying/opening and validate metadata preconditions outside the timed preparation interval, without invoking preparation. The read family measures cold **already-initialized startup/integrity examination**, warm reload, page 0, deep page, literal/Unicode search, all-time report, budget summary, estimates and a high-payment-count loan. Record medians/ranges, measured-window peak RSS and returned-row maxima, plus high-cardinality account/category sensitivity. Do not label its startup timing “legacy backfill.” Do not compare different fixture shapes as a pure before/after speedup.
- [ ] For `LEDGER_FAMILY=baseline`, start the timer immediately before `backfillSyncBaseline` and stop immediately after it completes or throws. Record elapsed time, starting RSS, sampled peak RSS over that interval (including the DB isolate), sampling interval, maximum financial records examined per committed/attempted batch (100), maximum journal payload lookup rows (1), and examined/newly-journaled counts by type. Do not use whole-process lifetime peak RSS as if it described only baseline work. Report schema upgrade, file copy, process startup, fixture generation and post-validation separately, excluded from preparation elapsed/peak sampling. Run each benchmark child independently with no other Flutter test/build process competing for the native engine.
- [ ] After preparation, require correctness before publishing a valid measurement: no missing/invalid hashes; one newly created baseline per legacy record/version; exact per-type journal and `sync_sequence`/`sync_lamport` deltas; distinct unique local sequences; no duplicate newly-created `(record_type,record_id,content_hash,version_vector_json)` baselines; exact canonical payload/hash/vector correspondence; unchanged financial totals, references and tombstones. Stream integrity verification in at most 100-record batches with at most one journal payload lookup at a time; scalar aggregate checks may scan all rows. Do not count post-validation time as preparation, and do not load its full history into Dart. A second no-op preparation must leave records/journals/counters unchanged. For this initially empty-journal fixture, final journal count equals seeded financial-record count; normal edited read fixtures legitimately have more journal rows than records.
- [ ] Add a separately labelled restart measurement for each 10k/100k legacy fixture. In a fresh copy/process, cancel after the first committed batch using the existing cancellation/progress callbacks, verify exactly that batch committed (its fixture-derived size may be less than 100), close and persist the interrupted copy. Resume that **same interrupted copy** in another fresh process (not a fresh untouched fixture); record first-attempt and resumed elapsed/peak RSS separately, max batch sizes and counter/journal deltas. Resume must complete all remaining work without duplicating the first batch, and a further no-op must allocate nothing. Also run Task 4's mid-batch executor fault injection against a separate copy to prove vector/hash/journal/counter rollback before restart; identify cancellation versus injected failure in the artifact. A deliberate interruption is an expected test outcome, not a successful completed preparation. Unresolved integrity failure makes benchmark acceptance fail.

```powershell
foreach ($ledgerSize in @(10000, 100000)) {
  foreach ($ledgerFamily in @('reads', 'baseline')) {
    & $taskDart $taskFlutter test --no-pub tool/ledger_read_benchmark_test.dart "--dart-define=LEDGER_MODE=prepare" "--dart-define=LEDGER_FAMILY=$ledgerFamily" "--dart-define=LEDGER_SIZE=$ledgerSize"
    if ($LASTEXITCODE -ne 0) { throw 'Fixture preparation failed' }
    foreach ($ledgerRun in 1..3) {
      & $taskDart $taskFlutter test --no-pub tool/ledger_read_benchmark_test.dart "--dart-define=LEDGER_MODE=measure" "--dart-define=LEDGER_FAMILY=$ledgerFamily" "--dart-define=LEDGER_SIZE=$ledgerSize" "--dart-define=BENCHMARK_OUTPUT=.docs/ledger-$ledgerFamily-$ledgerSize-run$ledgerRun.json"
      if ($LASTEXITCODE -ne 0) { throw 'Benchmark verification failed' }
    }
  }
  & $taskDart $taskFlutter test --no-pub tool/ledger_read_benchmark_test.dart "--dart-define=LEDGER_MODE=interrupt" "--dart-define=LEDGER_FAMILY=baseline" "--dart-define=LEDGER_SIZE=$ledgerSize" "--dart-define=BENCHMARK_OUTPUT=.docs/ledger-baseline-$ledgerSize-interrupted.json"
  if ($LASTEXITCODE -ne 0) { throw 'Interruption verification failed' }
  & $taskDart $taskFlutter test --no-pub tool/ledger_read_benchmark_test.dart "--dart-define=LEDGER_MODE=resume" "--dart-define=LEDGER_FAMILY=baseline" "--dart-define=LEDGER_SIZE=$ledgerSize" "--dart-define=BENCHMARK_OUTPUT=.docs/ledger-baseline-$ledgerSize-resumed.json"
  if ($LASTEXITCODE -ne 0) { throw 'Restart verification failed' }
}
```

The runner accepts `LEDGER_MODE` only in `{prepare,measure,interrupt,resume}`
(default measure), `LEDGER_FAMILY` only in `{reads,baseline}` (required),
`LEDGER_SIZE` only in `{10000,100000}`, and non-prepare modes require an explicit
output path inside `.docs`. Interruption/resume modes are baseline-only. Optional
`LEDGER_FIXTURE_DIR` must resolve to a named child of `build/ledger-read-fixtures`;
omission uses that directory. Validate all resolved paths before creating/copying
files; refuse existing outputs. `interrupt` creates a separate app-owned
`restart-<size>` child with the copied fixture and a manifest tying it to the
source checksum and completed batch. `resume` requires that manifest, verifies
it, and opens that interrupted copy, never regenerating it silently. Record
precondition and postcondition results in every artifact (`correctnessPassed`
must be true for acceptance). Fail on wrong totals, migration integrity errors,
exceeded row/batch bounds or unexpected restart behavior; elapsed time has no
host-sensitive pass threshold. Post-preparation hash/counter correctness is
mandatory evidence, not an optional timing annotation.

- [ ] Run the final gate and retain its complete output:

```powershell
& ./tool/verify_release.ps1 -FlutterSdk $taskSdk *> .docs/bounded-ledger-release-gate.log
if ($LASTEXITCODE -ne 0) { throw 'Bounded-ledger gate failed' }
```

- [ ] Request independent code review per the execution method, resolve critical/important findings, rerun affected tests and the full gate after fixes. No claim of passing tests comes from this plan's anticipated results.
- [ ] Update documentation with actual counts/timings, known warnings, native binaries unchanged, historical benchmark caveats and all unfinished B/C/D/E work. Specifically retain blank-install recovery, immutable-spool/concurrent-mutation, release-certificate and formula-injection requirements for their owning plans.
- [ ] Hand off A only if every production financial screen has bounded transaction reads and equivalent totals, both 10k/100k benchmark families and restart/integrity gates pass, the old regression suite passes, and the Windows/Android regression builds succeed. Android debug does not satisfy release signing. Any unresolved financial result, row/batch bound, migration integrity check, production-screen consumer or scope condition leaves A incomplete; a successful navigation benchmark alone cannot close it.

## Self-review and execution choice

### Revision self-review (four requested corrections)

- **Task 4:** All seven types are examined with keyset batches, including already-hashed records. The three-state matrix distinguishes legacy creation, explicit failure for missing current journal evidence, and a no-op for matching existing history. Counter/vector/hash/journal rollback, repeated runs, mixed-state boundary faults and all-type restart tests are required. No claim of automatic missing-history reconstruction is made.
- **Task 9:** Initialized reads and historically valid pre-baseline preparation have separate 10k/100k fixtures, provenance, fresh-process timings and correctness gates. Only the latter measures first baseline creation. Generation/copy/schema migration/post-validation are outside that timing; peak RSS is window-scoped. Interrupted copies resume in new processes and must preserve prior committed work. Planning coverage stays in Task 4 instead of fabricating planning rows in schema v1.
- **Task 8:** Instrumentation rejects raw-history hydration and accumulation, not legitimate SQL scans. Projection/returned-row contracts permit bounded aggregates and distinguish dimension cardinality from transaction cardinality. Negative and positive recorder tests cover this boundary and transaction forwarding.
- **Task 6:** The 51-record test proves 50+1 returned records, exact ID coverage/count/page/generation and published request state. UI checks exercise visible-row changes, controls, resets, deletion clamp and asynchronous states without asserting eager construction of 50 widgets.

Contradiction check: progress now means committed examined records; retry scans all
states rather than only empty hashes. Existing mutation/import/restore journals
satisfy baseline checks without being rewritten, and valid historical versions
are not confused with duplicate new baselines. Aggregate dimension bounds do not
silently cap financial totals. Integer arithmetic, financial equivalence, loan
aggregation, stale-result rejection, Unicode/literal search, backup/sync
compatibility and Windows/Android regression gates are unchanged. B/C/D/E remain
out of scope. This self-review described the original plan revision. It was
subsequently approved and implemented; executed results are recorded in the
linked worklog, not inferred from this checklist.

Coverage: page/count/search/index behavior (1); financial and persisted-date rules
(2); loan summaries and validation (3); initialization/backfill (4); cancellation,
generation and calendar invalidation (5); home/transactions (6); remaining financial
screens and CSV preservation (7); full-list removal and instrumentation (8);
resource evidence and complete regression gate (9). All five Review Focus items
have an owning task. Future-format, provider and physical/signed-release work is
explicitly excluded, not omitted from overall acceptance.

Recommended execution: **Native** (the main agent implements the tasks sequentially,
then an independent reviewer checks the whole deliverable). The tasks share
controller/read interfaces and touch the same source files; sequential execution
avoids conflicting edits and native test/build locks. Subagent-driven execution
with a separate implementer/reviewer per task is also available, at higher context
and coordination cost. Wait for the user's plan review and method selection
before modifying product code.
