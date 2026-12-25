# Startup/integrity latency — separate investigation

Date: 22 September 2026. Diagnosis/design only; product implementation requires
approval. Deliverable A remains closed and accepted. Its criteria and original
measurements have not been changed. B/C/D/E, backup formats, sync protocol,
device acceptance, signing and UI changes are excluded.

## 1. Root cause and startup trace

There are two different integrity gates, not one:

1. `SecurityController.initialize` loads lock configuration and security state.
   On credential unlock, it derives the wrapping key, authenticates/unwraps the
   ledger key, and calls `DatabaseEncryptionService.prepareEncryptedDatabase`.
   For an existing encrypted file, that opens SQLCipher and runs
   `PRAGMA cipher_integrity_check`, then closes the native connection. Credential
   KDF cost depends on the configured parameters, not transaction count.
2. `_openSession` checks pending restore recovery, establishes the ledger ID if
   necessary, and calls `AppController.initialize`. The ordinary no-pending-restore
   branch only checks state; completing an interrupted restore is a different,
   potentially large workflow and must still precede ledger preparation.
3. Lazy database opening configures SQLCipher, enables foreign keys/WAL and
   `cipher_memory_security`, runs supported migrations when needed, and ensures
   the three read indexes. The probe times this separately from the controller.
4. `backfillSyncBaseline` examines **every current record, including tombstones**
   in all seven financial tables. It is not a quick test for missing baselines.
   For each keyset batch of at most 100 IDs, each record is fetched separately.
   An initialized record then fetches one matching journal version separately;
   its original payload hash, vectors, schema/defaults, timestamps and current
   payload equivalence are checked. All this repeats on a no-op startup.
5. `seedDefaults` checks 40 stable category IDs and 40 legacy-category predicates.
   On the measured initialized fixtures there are no repairs. Real legacy repairs
   can rekey many rows, in bounded batches, and must occur **after** authentication.
6. `reload` materializes due recurring items, then builds the SQL-backed snapshot.
   The mixed fixtures deliberately have only a future template, so they do not
   measure an overdue recurring backlog. Catch-up can add work per due occurrence
   (currently at most 120 occurrences per template per materialization pass).
7. The snapshot reads dimension metadata and SQL balances, loan totals, Home
   counts/seven recents, monthly facts and estimates. SQL scans remain O(n), but
   no full history is materialized. Calendar scheduling and publishing the snapshot
   finish controller initialization. Unlock publishes the session only on success.

The normal controller does **not** run the full linked-payment validator. It
aggregates loan payments for the snapshot. The probe runs full link validation
as a separately labelled postcheck, never charges it to normal startup, and does
not propose removing it from mutation/import validation paths.

### Repeated work and query arithmetic

For M initialized records and B keyset batches (including each table's final
empty query), preparation performs approximately `2M + B + 2` SELECTs plus B
transaction starts and B commits. At 100k base transactions, the mixed fixture
has M = 101,063 (including 1,000 repayments and dimension records), B = 1,022:

- 101,063 current-record queries;
- 101,063 matching-journal queries;
- 1,022 ID-page queries and two setting reads;
- 1,022 transaction starts and 1,022 commits;
- **203,150 SQL SELECT requests / 205,194 observed executor operations**.

These are logical executor calls, not a count of every low-level port message;
Drift also has connection/control/notification traffic. Every query in the
background configuration crosses the executor boundary. The indexed lookups are
not individually pathological; their repetition is expensive.

For a missing legacy baseline, each record adds two current-row reads, an
existence check, separate vector/hash writes, two counter reads, two counter
writes and a journal insert: roughly **10 database requests per record**. The
100k legacy fixture has 101,005 records and 1,022 batches, with 1,013,119 observed
executor operations. Committing every 100 records is not the dominant cost.
Resume currently revisits the already-committed prefix, then does the same work
for the remaining missing baselines; cancellation after 100 does not avoid most
of a 101,005-record job.

For already-hashed records, the journal JSON is decoded; a canonical serialization
is hashed; vector strings/maps are decoded and canonicalized multiple times;
the historical payload is hydrated through its generated model and serialized
again for persisted timestamp/default normalization; both normalized/current
maps are canonicalized again for equality. These are candidates for reducing
redundant work, **not permission to omit the original payload hash check**.

### Index verification

Captured `EXPLAIN QUERY PLAN` output uses the covering primary-key index for the
ID range, the primary-key index for a current row, and `journal_record_version`
for the matching journal ordered by descending local sequence. No new integrity
index is justified by these plans. Drift's installed native backend already
defaults to prepared-statement caching; enabling it again is not an optimization.

## 2. Evidence and interpretation

The opt-in probe calls the existing production methods, using subclasses only
to time their boundaries and a forwarding `QueryInterceptor` to count/time
queries. It keeps at most 200 SQL-shape entries, no per-record trace or payload
collection. Source SQLCipher fixtures and v1/DDL provenance are hash-checked;
all writes target new copies under `build/startup-integrity-fixtures`.

The detailed A SQL-shape allow-list is intentionally not inside this timing
probe. It reconstructs/normalizes a large allow-list per observed history query;
the lighter probe caches query classification instead. The original A medians
(116.6s initialized, 191.9s first legacy, 179.5s resume) remain valid for their
instrumented environment, but must not be called release-device latency.
Comparing separate historical runs does not isolate an exact instrumentation
overhead percentage: host load, caches and instrumentation differ.

All **28 diagnostic cases passed**: 12 JIT cases, 10 profile/AOT matrix cases,
two profile cipher checks and four profile locality/cache controls. All 26
record-integrity cases retained ID/committed batches <=100 and matching journal
lookups <=1. Both sizes/environments cancelled at exactly 100 committed records
and resumed the same checksum-verified copy in a different process. Fresh-process
repeated startup also preserved state. Financial-field digests, tombstones,
baseline journal counts and sequence/Lamport assertions passed. These probes do
not replace the original injected-fault regression tests or A acceptance.

### New measurements (seconds, exploratory runs)

| Operation | JIT 10k | JIT 100k | Profile/AOT 10k | Profile/AOT 100k |
| --- | ---: | ---: | ---: | ---: |
| Initialized controller startup | 3.917 | 33.370 | 2.692 | 24.637 |
| Repeated startup, new process, same verified copy | 4.669 | 31.238 | 2.693 | 24.611 |
| First legacy preparation | 10.630 | 94.146 | 7.349 | 69.885 |
| Cancel after 100 committed records | 0.236 | 0.233 | 0.076 | 0.066 |
| Resume in another process | 10.978 | 96.758 | 7.271 | 68.704 |

The mixed "100k" fixture has 101,000 transaction rows; the legacy fixture has
100,000 transaction rows plus 1,005 related records. Do not treat these as a pure
same-shape before/after comparison. Detailed results are the named JSON/log pairs
in this directory, with process IDs and working-copy hashes.

### Profile/AOT normal-startup breakdown

| Stage | 10k, ms | 100k, ms | Queries / rows | Bottleneck interpretation |
| --- | ---: | ---: | --- | --- |
| SQLCipher pre-controller gate, separately measured | 36.6 | 271.6 | Full file page authentication | O(database bytes), native/synchronous; not the dominant measured cost |
| Connection, schema and existing-index opening | 8.3 | 6.2 | Fixed setup on these already-migrated files | Excluded from controller total; no migration timing claim |
| Baseline/current-version integrity | 2,586.9 | 23,722.3 | 22,494 / 205,194 logical executor operations; 11,063 / 101,063 records | N+1 reads, native/IPC wait and Dart validation |
| Category defaults, no repairs | 8.2 | 6.9 | 81 SELECTs; no financial writes here | Small fixed lookup work |
| Recurring materialization, future template | 0.5 | 0.4 | One template SELECT; no due writes | No backlog measured |
| Consistent SQL snapshot | 96.7 | 907.3 | 12 SELECTs; recents <=7; dimension-sized groups | O(n) aggregate scans |
| Controller total | 2,692.4 | 24,637.0 | Integrity plus defaults/recurring/snapshot | Approximately 96% in integrity |

In 100k profile integrity, **17.071s** is awaited query/commit time and **6.652s**
is residual client-side work/overhead. The two single-row payload families account
for almost all those reads. Legacy preparation spends **60.121s** awaiting database
operations out of **69.885s** total. Counter churn and repeated row/update calls
are much more significant than the roughly one thousand batch commits.

### Controlled alternatives

All controls use the same production algorithm and same accepted-source hash;
only diagnostic connection placement/cache configuration differs.

| Profile/AOT 100k control | Controller time | Sampled process RSS | Interpretation |
| --- | ---: | ---: | --- |
| Background database, default cache target (-2000 KiB) | 24.637s | 124.7 MiB | Baseline |
| Background database, fixed 32MiB cache target | 24.130s | 158.9 MiB | ~2.1% faster for ~34MiB more RSS: reject as the first change |
| Same-isolate native database, default cache | 16.031s | 113.1 MiB | ~34.9% faster with identical 205,194 operations |
| Same-isolate native database, 32MiB target | 15.807s | 147.9 MiB | Little extra benefit; reject cache increase |

With local query execution, integrity awaited time falls from 17.071s to 8.939s;
residual time falls only from 6.652s to 6.202s. This strongly implicates per-query
executor-boundary overhead, rather than a missing index or just hash CPU.
The same-isolate JIT controls also improve 100k from 33.370s to 26.965s, but the
size of the effect differs by runtime. The control is **not a production worker
implementation**, and running native work on the UI isolate is not recommended.

### Measurement limitations

- Initial investigation runs are exploratory single runs per case, with a
  separate fresh-process repeat of initialized startup; they are not three-run
  medians or performance acceptance of a proposed implementation.
- Windows Flutter test JIT/debug and Windows Flutter profile/AOT results are
  separate environments. AOT uses the actual controller/data layer with a
  diagnostic entry point, not the full interactive unlock UI.
- Query awaited time includes SQLite/SQLCipher work, IPC and scheduling. It is
  **not pure database CPU**. Stage time minus that sum includes model decoding,
  hashing, loop/query construction, allocation, GC and probe overhead; it is
  **not pure hash CPU**. No VM CPU-sample attribution is claimed.
- Opening, file copy/checksum, preflight, independent financial digest and final
  verification are outside the controller/preparation timing. Preflight warms
  OS/database caches. This is not a cold-disk benchmark.
- RSS is process footprint, not incremental allocation; 5ms samples can miss
  short peaks. A synchronous native cipher check blocks the sampling timer, so
  its RSS peak evidence is especially incomplete. No mobile latency claim.
- The original 100k linked-loan stress acceptance is preserved. These mixed
  startup fixtures have 1,000 linked payments, not 100k; do not relabel them.

## 3. Integrity model and checkpoint decision

**Do not introduce persisted verification checkpoints in this first optimization.**
An encrypted/MACed checkpoint can authenticate its contents but, without an
independent freshness anchor, cannot prove that the whole database/checkpoint
pair was not replaced with an older valid pair. A high-water sequence, database
mtime, user_version or `data_version` is not that trust anchor. Neither is a
checksum stored beside the database. No trusted external account is assumed.

| Threat / lifecycle question | Required treatment |
| --- | --- |
| Checkpoint tampering | No checkpoint grants startup trust in this design. A future design would need authenticated binding to ledger identity, schema/algorithm version and a trustworthy freshness source. |
| Unclean shutdown / killed process | Let SQLite/WAL recover; authenticate again. Uncommitted batch changes roll back; committed baseline records are rechecked and must not allocate duplicate versions/stamps. |
| Modified journal rows | Keep full cipher-page authentication and the current-record/matching-journal checks. A changed current matching payload/hash/vector must still fail closed. Do not describe this as scanning every obsolete journal version. |
| Inserted/deleted/reordered records | Visit every current ID including tombstones, in stable key order; newly inserted/unbaselined records follow existing baseline rules. Missing matching history must fail. Physical order is not a trust signal. |
| Whole-file rollback / coherent removal | Current local page MACs and current-version hashes do not prove freshness or completeness against replacement with a fully valid older database, or a coherent rewrite by someone possessing the key. This is an existing trust boundary, not a new performance shortcut or a claim to solve rollback attacks. |
| Sequence/Lamport/vector continuity | Preserve the exact existing vector/hash comparisons and mutation/stamp semantics; baseline tests assert unique sequences, expected counters and no-op stability. Do not invent a global authenticated hash chain: the current journal has per-record base/content hashes, not such a chain. |
| Full rescan triggers | Every new startup/session still performs the required current-record scan. Cancellation/failure never produces a reusable "verified" flag. |
| Schema migration | Use the existing migrator and supported schema normalization before verification; authenticate old journal payloads before applying generated defaults. No financial schema change is proposed. |
| Restore/import | Keep pending restore recovery before startup preparation; preserve existing import/link validation and session refresh. No persisted trusted checkpoint survives or bypasses these operations. |
| Stale cached success | No cross-session success cache. Any worker completion is bound to the live session/request; lock/reset/failure invalidates it, drains work, and cannot publish a late successful snapshot. |

The goal is equivalence with existing corruption/tamper checks, not a new claim
that an offline database can detect all coherent rollback attacks. If stronger
freshness guarantees are required, design them separately before accepting an
incremental/checkpoint-based shortcut. Do not move required verification after
the unlock gate merely to improve the displayed startup time.

## 4. Proposed optimization — worker-local full preparation

**Recommended first implementation:** execute the unchanged, bounded preparation
routine and its native database connection together in a dedicated startup worker.
The UI/session owner exchanges a start request, bounded progress/cancellation
messages and a final success/error, rather than relaying every record query.
Keep normal financial-screen reads on their existing background executor.

This removes repeated boundary crossings; it does **not** reduce required record
coverage or change financial/journal query cardinalities. The 100k preparation
still performs its current SELECTs locally in the worker. A progress notification
per committed <=100-record batch is enough; no record/journal history is sent to
the UI. Do not substitute `computeWithDatabase` that relays each query to another
executor isolate: that would preserve the diagnosed overhead.

### Startup/session integration contract

1. Preserve credential/key authentication and encrypted-file verification. Resolve
   pending restore recovery and ledger identity before worker preparation.
2. While the security session is still unpublished, drain/close any temporary
   connection used for pending-restore work. Give the worker an explicit file
   location, an owned key copy, request/session identity and cancellation channel.
   Do not capture the security controller or an existing Drift database object.
3. The worker creates a **local** native connection using the existing SQLCipher
   settings, migrations and Unicode registration, then calls the shared baseline
   routine. Keep <=100-record transactions, one matching journal payload per
   lookup, original-payload authentication, normalization and failure semantics.
4. On success/error/cancellation, drain and close the worker database before the
   owner continues or retries. Clear owned key buffers and terminate the worker.
   The worker is not a long-lived additional key store or a second active writer.
5. On success only, create the normal screen connection/controller, seed/repair
   categories and load its SQL snapshot. An internal **one-use, session-bound
   completion handle** records that this startup already performed preparation;
   it is not persisted, exported, accepted from disk or usable after lock/reset.
   This avoids running the same full scan twice. A missing, failed, mismatched or
   consumed handle cannot authorize skipping preparation.
6. Serialize startup/import/restore ownership through this handoff. Do not permit
   application mutations between worker verification and normal initialization.
   Preserve current SQLite transaction/concurrency semantics; do not claim a
   new globally atomic snapshot across the entire startup. Independently writable
   processes/external raw-file changes need explicit treatment in the integration
   review, not an assumption that a local mutex controls all writers.

The handoff and key/cancellation lifetime are the highest-risk part. The first
implementation step must prove them with a small worker prototype and integration
tests before replacing the live path. If exclusive startup ownership cannot be
established, do not ship a bypass token or allow concurrent unsynchronized
connections; revise the worker ownership design instead. No database schema,
backup format, sync protocol or persistent metadata change is needed.

### Other approaches evaluated

| Approach | Decision |
| --- | --- |
| Persisted verified checkpoint / changed-record-only scan | Reject for this iteration: no independent freshness anchor; could hide stale/coherently replaced state. |
| New global hash chain / Merkle tree | Separate security/schema design; full verification of the anchor and external mutations remains necessary. Too broad for first optimization. |
| Fetch hundreds of journal payloads in one query | Do not relax the accepted single-matching-payload query bound. Worker locality preserves existing query shapes instead. |
| More indexes / prepared-statement cache | Existing plans and enabled statement cache provide no evidence for another index/toggle. |
| Larger page cache | Measured marginal benefit and additional memory; not selected. Never disable cipher memory security or authentication for speed. |
| Deferred required validation after unlock | Reject: would expose trusted-looking financial data before the gate succeeds. |
| Reusing decode/vector/canonical work inside one record | Possible second, independently reviewed change; preserve exact old-schema/default/timestamp/type semantics. Keep the original hash authentication. Not needed to start the worker-local change. |
| Transaction-local stamp reservation and combined metadata writes | Promising later legacy-only optimization. Read counters once per batch, allocate equivalent ordered stamps, persist final counters and rows/journals atomically; never cache across transactions. Needs dedicated failure/overflow/sequence tests before implementation. |
| Resume cursor skipping previously verified rows | Not selected: existing committed hashes are evidence to recheck, not a durable freshness proof. Retain full revisitation. |

## 5. Expected impact and proposed targets

Normal startup remains **O(n)**. The measured locality control suggests a useful
100k floor around 16s on this host/runtime with the existing algorithm, not instant
startup. A real worker adds launch/handoff/progress overhead; no 16s promise is
made. SQL snapshot aggregation (~0.9s at 100k), full cipher-page verification and
per-record canonical checks remain. Legacy preparation also remains O(n) and
write-heavy; it should benefit from locality, but there is no measured worker-local
legacy speedup yet and no numerical legacy promise.

Based on the ~35% AOT control improvement, propose a first implementation gate of
**at least 30% lower median 100k normal initialized controller startup**, measured
with the actual session/worker integration (including launch/handoff) against
contemporaneous unmodified baseline runs in the same profile/release environment.
At today's ~24.6s baseline that suggests ~17.2s or less, but the relative gate is
authoritative after new paired runs. Also require no >10% median regression at
10k or in legacy/resume runs; investigate noisy results rather than hiding them.
These are **proposed new-task targets**, not changes to Deliverable A criteria.
Use at least three fresh processes per case, alternate before/after runs, and
report median/range and memory. Avoid claiming success from this diagnosis's
single control measurement.

## 6. Risks

- Key copies or worker closures could outlive lock/cancellation; require owned
  buffers, bounded messages, finalization and worker-exit evidence.
- A stale/forged-internal completion handle or connection handoff race could
  bypass preparation. Bind it to the live request and consume it once; keep the
  session unpublished until worker drain and snapshot success.
- Cancellation may starve if local async work never yields to worker messages.
  Yield to the event loop at each bounded batch and check cancellation within the
  batch. Verify rollback of the currently uncommitted batch and no late publication.
- Multiple connections/writers can invalidate assumptions; serialize app-owned
  startup/restore/import work and explicitly test handoff/exclusive ownership.
- Moving existing code can change migration setup, timestamp hydration, stream
  invalidation or exception propagation. Reuse the same implementation and run
  historical schema/corruption tests against both execution paths.
- Any later canonical-comparison or stamp-allocation optimization has higher
  semantic risk than locality alone; review/test it as a separate change.

## 7. Small, reviewable implementation plan (approval required)

1. Establish a worker lifecycle contract and synthetic prototype using the local
   native executor, unchanged baseline algorithm and default cache. Prove start,
   progress, cancellation, exception propagation, connection ownership and key
   cleanup. Do not integrate a skip/completion handle until these pass.
2. Share the existing bounded preparation routine between current and worker paths
   without rewriting authentication logic or SQL shapes. Add equivalent-results
   tests for all seven types, old schema payloads and missing/corrupt history.
3. Integrate the session-owned startup handoff and one-use completion result;
   preserve pending restore -> integrity -> category repair -> snapshot ordering.
   Test lock/reset/retry/reentrant initialization and concurrent app-owned work.
4. Run the complete correctness/boundedness/UI suite, worker/process-kill faults
   and fresh-process resume matrix. Fail closed on every lifecycle error.
5. Measure at least three fresh-process paired baseline/worker runs at 10k/100k
   and for first legacy/repeat/resume. Include real worker overhead and RSS. Keep
   default cache; reject the change if it does not meet the agreed latency gate.
6. Run locked dependencies, analysis, ordinary/golden tests, Windows release and
   Android debug build gates for the actual product diff. Publish a separate
   performance report. Only then consider another approval for canonical-work
   reuse or legacy counter/write batching if remaining latency justifies it.

## 8. Acceptance tests for the proposed implementation

- All existing ordinary, financial, migration, backup/recovery and sync tests;
  no weakened assertions, changed A bounds or security-warning suppression.
- Actual SQL instrumentation: pages <=50, Home <=7, baseline IDs/committed
  batches <=100, matching journal payload <=1, link-validation batches <=100;
  metadata dimensions remain uncapped and no history-sized messages/collections.
- Both worker and legacy path reject missing matching journals, malformed vectors,
  changed current payloads and changed journal payloads for every type, before
  repairs could conceal damage. Keep v2/v3 journal normalization and v1 migration.
- Inject failure before/after metadata and journal writes and before commit; verify
  rolled-back hashes/vectors/stamps, committed earlier batches and no duplicates.
- Cancel at record 1/99/100/101 and kill the worker/process around commit. Reopen
  the same file in a fresh process; verify counts, financial digest, tombstones,
  references, sequence/Lamport values and canonical no-op startup. Exercise actual
  native worker termination, not only a thrown exception in the same process.
- Simultaneous initialization, lock/reset and delayed completion must not publish
  an old snapshot or consume another session's success. Assert closed database,
  worker exit, cleared owned key buffers and no new work after cancellation.
- Pending restore/import ordering and conflicting app-owned writers must obey the
  startup handoff contract. Confirm full linked-loan validation remains connected.
- Reuse the authentic 100k-linked-payment workload in new output paths; compare
  loan principal/cash totals and mutation rollback with accepted behavior.
- Profile/release 10k/100k fresh normal/repeat/legacy/resume runs: >=30% median
  normal-100k reduction with no agreed regressions; record stages, calls, bounds,
  sampled RSS and process identities. Add external RSS sampling to cover native
  blocking peaks. No full unlock/KDF/mobile claim without measuring that path.
- Relevant golden/UI regressions remain unchanged; Windows release/Android debug
  builds are regression gates, not device/signing acceptance. A schema/metadata
  change is not planned; if one becomes necessary, stop for design approval and
  add explicit migration/rollback/backward-compatibility tests first.

## 9. Reproduction and investigation verification

The scripts refuse existing run labels/results/logs. For another complete matrix,
choose new labels in a copied/parameterized driver; never overwrite these files.
No product implementation or experimental cache setting is enabled in the app.

```powershell
./tool/run_startup_integrity_probes.ps1 -Environment jit
$taskSdk = 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'
& "$taskSdk/bin/cache/dart-sdk/bin/dart.exe" "$taskSdk/bin/cache/flutter_tools.snapshot" build windows --profile --no-pub --target tool/startup_integrity_profile_app.dart
./tool/run_startup_integrity_probes.ps1 -Environment profile
./tool/run_startup_integrity_controls.ps1
./tool/verify_release.ps1 -FlutterSdk $taskSdk -ChecksOnly
```

The diagnostic profile executable lives under `build/windows/x64/runner/Profile`;
the accepted release executable/ZIP/inventory are not rebuilt. This probe has no
private-ledger fallback: it only accepts the named synthetic fixture sizes/paths.
Initial lint findings in the new helper were corrected before profiling the final
AOT build. Verification results and preservation hashes are recorded alongside
this design. Implementation approval remains outstanding.

Final verification: `final-checks.log` records **349 ordinary tests passed**, clean
analysis and enforced dependency/toolchain locks. This includes the existing six
golden comparisons, bounded-read, corruption/hash, rollback, migration, linked-loan,
security, backup and sync regressions. No golden master changed. The diagnostic
Windows profile/AOT build passed (`profile-build.log`); Android/release application
builds were not repeated because no product source, dependencies or native source
changed. All **591 previously inventoried accepted files** and **17 release
artifacts / eight inventory inputs** match their accepted hashes. Temporary Flutter
profile engine-cache files and the generated default Windows target were restored
to their exact original hashes after profiling. The diagnostic Profile executable
and new synthetic results remain separate. See `EVIDENCE_SUMMARY.json` for result
hashes, per-stage summaries and preservation checks. No Git repository was created.

## References checked

- [SQLCipher API](https://www.zetetic.net/sqlcipher/sqlcipher-api/):
  `cipher_integrity_check` verifies database page HMACs; retain it.
- [SQLCipher design](https://www.zetetic.net/sqlcipher/design/): page encryption
  and authentication are distinct from application journal/version validation.
- [Drift isolates](https://drift.simonbinder.eu/isolates/): queries are relayed
  between client and executor; simply using `computeWithDatabase` does not
  automatically remove those per-query messages. Separate connections also need
  explicit lifecycle/stream coordination.
- [Dart isolate messaging](https://api.dart.dev/dart-isolate/SendPort/send.html):
  do not send database objects or capture unrelated session state in worker
  closures. Bound message payloads and keep ledger keys out of diagnostics.
- [SQLite cache_size](https://www.sqlite.org/pragma.html#pragma_cache_size):
  the negative setting is an approximate connection-local cache target, not a
  hard limit on total process memory. The 32MiB control is not a shipped setting.
