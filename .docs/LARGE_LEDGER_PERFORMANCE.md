# Large-ledger profiling

## Deliverable A — verified complete, 22 September 2026

The implementation now uses 50-row database pages, seven-row Home recents,
SQL financial summaries and session-scoped snapshots. `AppController.entries`
and its full-history reload have been removed. Baseline examination and linked
loan validation process at most 100 records per batch, with one matching journal
payload per integrity lookup. Dimension metadata is not artificially capped at
50; account/category/loan groups are checked against their actual cardinality.

The old measurements below are historical, not the current implementation's
acceptance evidence. The new opt-in runner is `tool/ledger_read_benchmark_test.dart`.
It produces separate initialized-read and genuinely legacy-pre-baseline fixtures,
three fresh-process measurements per size/family, and cross-process cancellation/
restart evidence. Files are synthetic SQLCipher databases under
`build/ledger-read-fixtures`; fixtures and existing result files are never
overwritten. The legacy family retains its encrypted schema-v1 source, DDL
provenance/hash, real migration output, and manifest. It does not strip journals
from normal writes to manufacture a legacy state.

Preparation timing excludes fixture generation, copying, schema migration and
post-verification. RSS is sampled every 5 ms in the measured window and includes
the database isolate, not Flutter tooling processes. Sampling is approximate and
does not guarantee capture of sub-sample peaks. Recorder metadata is capped at
200 observations, with counters/maxima retained separately. These are Windows
Flutter test JIT/debug measurements, not release UI frame timings or mobile
acceptance. The closed SQL-shape checker adds instrumentation overhead.

Final gate: 349 ordinary tests passed, analysis clean, locked dependencies,
Windows release and Android debug builds, unsigned Windows packaging and inventory
all passed after the last fix (`bounded-ledger-release-gate-final.log`). Both
benchmark families, restart/fault gates and the 100k-loan case passed. See
`bounded-ledger-reads-worklog.md` and `ledger-*.json`/logs for evidence.
B/C large backup and sync limits remain unchanged; this is A acceptance only.

### Final closeout verification — 22 September 2026

**Deliverable A remains Complete / Accepted.** 100k bounded-read correctness and
bounded history working sets passed for the tested workloads. Constant-time startup
is neither achieved nor an A requirement; release-device/mobile latency is not
established. B/C/D/E are not completed by this acceptance.

The closeout inspected the SQL reader, controller/session lifecycle, baseline and
loan-validation loops, query-shape recorder, regression tests, benchmark runner and
sequential launch script, original logs and all 17 result JSON files (12 primary,
four cancellation/resume, one linked-loan). Source and schema-v1/DDL provenance
hashes match the retained files. Three distinct measurement copies per size/family
and separate Flutter invocations in the runner/logs support the fresh-process claim.
Recomputed startup/preparation medians agree with the tables below.
See `bounded-ledger-closeout-artifacts.json` for the artifact checks.

Fresh verification: `verify_release.ps1 -ChecksOnly` passed **349 ordinary tests**,
clean analysis and enforced dependency/toolchain locks. An explicit visual run
passed **23 tests**: 13 existing design/UI tests (including six unchanged golden
comparisons), nine bounded-read UI tests and one synthetic preview test.
Logs: `bounded-ledger-closeout-checks.log` and
`bounded-ledger-closeout-visuals-final.log`. No golden baselines were updated.
After the final helper/documentation edits, the pinned checks were repeated:
349 tests passed again with clean analysis and enforced locks
(`bounded-ledger-closeout-checks-final.log`).

**Post-final-implementation visual inspection was performed during this closeout**
on fresh 1440x1024 Home, Transactions, Reports, Planning/budgets, Loans and Accounts
renders in `build/ledger-read-previews/closeout-2026-09-22-final`.
Layout, displayed amounts, table/card alignment and visible controls were checked;
no new layout regression was found. Home/Accounts both show 7,750; income 8,000,
expenses 1,250 and cash-flow difference 6,750 agree with the synthetic opening
balance of 1,000. Budget spending and the overdue loan agree with the fixture.
The existing filled-button test-font block artifact remains visible: those glyphs
are not visually validated by these renders. Existing action/text assertions and
unchanged goldens pass; this is not physical-device/font-rendering acceptance.
The first expanded preview attempt failed on an ambiguous Home test selector;
only the helper was corrected, and the failed log is retained.

The final diff changes documentation/evidence and the opt-in preview helper, not
product code, dependencies or benchmark code. Expensive benchmarks and native
builds were therefore not rerun. The successful final Windows release/Android debug
build log was checked, and **all eight inventory inputs, 17 artifact hashes and
15 decompressed Windows ZIP files** were verified against `release-inventory.json`.
The ZIP contains exactly the inventoried Windows files, with no ledger/export/log
files. Existing artifacts and inventory were not regenerated. No Git repository
exists, so `git diff` is unavailable; a 591-file pre-closeout SHA-256 manifest and
final comparison record the local scope and evidence preservation instead.
The final comparison (`bounded-ledger-closeout-final.json`) confirms that 586 of
591 previously inventoried files are byte-for-byte unchanged; the five changes
are four documentation files and the opt-in preview helper. Existing benchmark
results/logs, fixture/provenance files, release inventory/packages, product source
and golden masters are unchanged. New closeout evidence is recorded separately.

### Verified measurements

Three fresh processes per read-family size. Values are median milliseconds (range).
Each initialized-read fixture contains 10k/100k base entries plus 1,000 linked payments,
20 accounts, 40 categories, a loan, a future recurring template and a budget;
one base entry is edited and another tombstoned. Hashes and journals originate
from production mutation APIs. The baseline fixture instead contains 10k/100k legacy
entries plus 201 records of each of five related types (no pre-v3 planning rows),
including pending/tombstoned data.

| Operation | 10k median (range), ms | 100k median (range), ms |
| --- | ---: | ---: |
| Initialized controller startup, including integrity | 13,022 (12,879–13,187) | 116,596 (108,253–122,594) |
| Warm controller reload | 113 (105–125) | 1,052 (1,030–1,083) |
| First transaction page | 22 (21–29) | 177 (172–194) |
| Deep transaction page | 33 (30–52) | 313 (309–340) |
| Unicode/literal substring search | 34 (34–46) | 262 (231–265) |
| All-time report | 53 (49–56) | 498 (460–516) |
| Budget summary | 7 (7–7) | 30 (29–35) |
| Estimate | 63 (59–64) | 599 (587–621) |
| Loan with 1,000 payments | 4 (3–4) | 4 (4–6) |
| First legacy baseline preparation | 22,980 (22,437–24,855) | 191,902 (186,856–198,147) |
| 201-dimension reload/report/budget case | 197 (190–200) | 1,387 (1,386–1,402) |

At 10k, maximum sampled RSS across these windows: initialized startup 205.6 MiB,
warm read operations 170.8 MiB, legacy preparation 176.1 MiB. At 100k, initialized
startup peaked at 189.4 MiB, warm read windows at 190.2 MiB, legacy preparation
at 186.5 MiB, and the 201-dimension window at 193.9 MiB. These are process
footprints, not incremental per-query allocations. Fresh-process startup follows
fixture metadata validation; this is not a cold-OS-cache storage benchmark.

All three 100k initialized-read runs passed. **Bounded memory does not mean
constant-time startup**: integrity
checking still examines the full history, and these instrumented debug startup
times are a material remaining performance limitation. No release-device latency
claim or comparison against the old unauthenticated fixture is made.

The expensive path is `AppController.initialize` calling `backfillSyncBaseline`
before category repair. Even already-initialized records are visited in 100-ID
batches: each current record and its matching journal payload are read, vectors
checked, and canonical payloads hashed/compared. Repeated database-isolate round
trips and authentication/serialization work therefore scale with history; there
is no persisted integrity shortcut. SQL scans for summaries/search add their own
cost, but they do not explain away the full-history startup integrity pass.
The 100k startup median is **116.6 seconds**, initial legacy preparation **191.9
seconds**, and interrupted legacy resume **179.5 seconds**. These significant
limitations remain open. A separate future optimization should profile release
builds on representative devices and isolate database round trips from canonical
validation costs, then evaluate bounded batching/caching only with equivalent
tamper detection, cancellation, rollback and restart guarantees. No integrity
checks or caps were weakened, and no such optimization is implemented here.

The separate **100k linked-payments** fixture passed in a fresh measured process:
aggregate/installment history 1,163 ms; full bounded link validation 4,683 ms;
new repayment 1,943 ms; correction/deletion and reconciliation 3,791 ms. Raw
validation batches never exceeded 100. Source-file checksum preservation and
post-mutation canonical record/journal integrity passed. The result does not
record a whole-file checksum of the mutated output database. These are single-run
stress checks, not three-run
medians and not part of the mixed-fixture timing comparison.

### Interruption, rollback and restart

Each size was cancelled after exactly 100 committed account records, checkpointed
and closed. A fresh process resumed that same checksum-verified interrupted file.
The retained schema-v1 sources and pre-baseline sources were unchanged.

| Legacy base entries | Cancelled attempt, ms | Resume, ms | Final journal/sequence/lamport count | Newly journaled on resume |
| --- | ---: | ---: | ---: | ---: |
| 10k | 405 | 22,600 | 11,005 | 10,905 |
| 100k | 267 | 179,548 | 101,005 | 100,905 |

Both attempts first committed 100 accounts. Resume examined all records, including
those already committed, and created the remaining 101 account baselines, 201
category baselines, 10k/100k transaction baselines, and 201 each for splits,
recurring templates and loans. Planning was empty in these historical fixtures;
current planning baseline states are covered by the ordinary regression suite.
Maximum committed/examined batch was 100; matching-journal payload reads were at
most one row. Resume sampled peak RSS was 173.8 MiB (10k) / 184.1 MiB (100k).

Separate copies failed on the third journal insert: vector/hash/journal/stamp
updates rolled back, then same-process retry and canonical no-op verification
passed. Cross-process resume is established by the separate cancellation cases,
not by these injected-fault retries. These
injected failures are distinct from cancellation. No-op preparation changed no
records, journal counts or counters; no duplicate baseline versions or local
sequences were found. Per-type counts, financial totals/references/tombstones,
provenance and checksums are retained in the JSON artifacts. Later runs additionally
record an independent bounded financial-payload digest before/after preparation.

All twelve primary measurement artifacts have `correctnessPassed: true`, as do
both interruption/resume pairs and the separate 100k-linked-loan case. See
`bounded-ledger-acceptance-attempt2.log` for the completed sequential queue.

Resume local evidence with:

```powershell
./tool/verify_ledger_reads.ps1 -FlutterSdk 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'
```

Existing verified results are checked against fixture hashes and skipped. For a
fresh experiment, invoke the Dart test runner as specified in the approved plan,
using a new named `LEDGER_FIXTURE_DIR` child and new `.docs` JSON output paths.
Synthetic fixtures use a public test key and must never hold private data.

## Historical measurements — 19 September 2026

### Implemented at that time

- Transactions build at most 50 rows per page, with previous/next controls.
  Search and type changes reset the page; reload/deletion clamps the visible page.
  Account/category search names are indexed once per build. This is **UI paging**,
  not database paging: the controller still holds the ledger in memory.
- Posting/month cutoffs are prepared once per scan instead of repeatedly
  constructing local calendar dates. UTC/local calendar behavior is preserved.
- Budget summaries and cards share a single category-total pass.
- Reload reads ledger entries once and shares them with loan reconciliation;
  loan principal totals use one scan, and an empty loan list avoids another read.
- Oversized backups are rejected using the calculated envelope size before AES
  encryption. The original size cap and final actual-size/authentication checks
  remain intact; owned plaintext buffers still clear in `finally`.

### Measurements at that time

Same Windows host, Flutter test JIT/debug, synthetic SQLCipher database on disk
with a background database isolate. These are comparative timings, not release
frame-rate or mobile acceptance results. Code and compatible dependency updates
are both included in the after measurement. One run per dataset, no statistical
confidence claim.

| Operation (milliseconds) | 10k before | 10k after | 100k before | 100k after |
| --- | ---: | ---: | ---: | ---: |
| Controller reload | 432 | 228 | 4,279 | 2,123 |
| Dashboard facts, 20 reads | 2,700 | 32 | 27,843 | 222 |
| Budgets, repeated category API | 3,909 | 9 | 38,764 | 180 |
| Budgets, shared one-pass API | — | 0.289 | — | 6.372 |
| Search scan | 2.44 | 2.40 | 7.11 | 5.95 |
| Snapshot creation | 494 | 476 | 4,646 | 4,772 |
| Sync-batch preparation | 272 | 264 | 2,668 | 2,574 |
| Backup encode / oversized rejection | 4,027 | 3,955 | 19,324 | 4,834 |

The 100k backup timing measures **rejection**, not a successful backup. Peak process
RSS in the complete benchmark fell from about 1.99 GB to 1.36 GB; the after-run
100k RSS was about 1.21 GB. These include synthetic seeding, snapshots and payloads,
not just steady-state screen memory.

Evidence: `performance-baseline.json`, `performance-current.json` and their logs.
At that time `test/performance_regression_test.dart` used a fabricated 100k
in-memory list for navigation. It now uses 101 real production writes; the new
opt-in acceptance runner supplies authentic 100k evidence. Posting/month and
budget regressions remain in the ordinary suite. Timing thresholds are not placed
in the ordinary unit suite because host load changes them.

### Remaining scalability work at that time — not production-ready at 100k

- The 10k fixture produces an approximately 24.6 MB encrypted backup and 9.75 MB
  plaintext sync batch. The 100k fixture produces an approximately 184.5 MB
  snapshot and 97.6 MB sync batch: it exceeds the existing 64 MiB backup and
  16 MiB sync caps. It cannot complete that full backup/initial-sync workflow.
  Incremental transfers can be smaller; record count alone is not a capacity limit.
- All ledger rows are still loaded. Reload takes about 2.1 seconds at 100k in this
  fixture. Database-level paging/aggregates and bounded working sets remain needed.
- Chunked authenticated backup/restore and bounded multi-batch sync require format,
  resume/replay, atomicity and migration design. Do not raise caps to conceal the
  issue or weaken authentication/rollback checks.
- Snapshot serialization and backup crypto still involve large in-process copies.
  Background work/streaming and cancellation should be profiled on physical devices.

The generator inserts rows in batches, bypassing normal per-entry validation and
journaling. Synthetic journal hashes are fixture values, so the benchmark does
**not** establish replay/import correctness, cold-start backfill performance,
power-loss tolerance or on-device UI latency. Only temporary synthetic databases
were created and removed; no user data was used.

### Historical reproduction (not A acceptance)

```powershell
flutter test --no-pub tool/large_ledger_benchmark_test.dart --dart-define=BENCHMARK_OUTPUT=.docs/performance-current.json
flutter test --no-pub test/performance_regression_test.dart
```

Optional `--dart-define=LEDGER_SIZES=10000,100000` controls dataset sizes, bounded
at 100,000. Keep this opt-in benchmark outside the normal `test/` suite.
