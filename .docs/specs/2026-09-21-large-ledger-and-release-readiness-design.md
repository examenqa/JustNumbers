# Large-ledger and release-readiness design

Date: 21 September 2026

Status: approved specification with all four user-requested clarifications
incorporated. At specification approval, implementation had not started.
As of 22 September 2026, Deliverable A is implemented and accepted; see
`../LARGE_LEDGER_PERFORMANCE.md` and `../bounded-ledger-reads-worklog.md` for
implementation and closeout evidence. B/C/D/E remain separate and incomplete by
this acceptance. Specification approval is not completion or approval of the
entire previous stabilization review.
No repository, external project, signing identity or scheduled task is created.

## 1. Outcome and scope

JustNumbers must remain a private, offline-first Flutter application on desktop
and mobile. A growing ledger must not require loading its entire history to open
a screen, and a large ledger must be recoverable and synchronizable without
weakening authentication or raising the old monolithic-message caps.

The primary acceptance dataset is 100,000 realistic transactions with valid
journal entries, relationships, edits and deletions. This is a verification
target, not a promise that every dataset with that record count fits every
device: encoded size, journal history and available storage also matter.

The work is split into independently verifiable deliverables:

| Deliverable | Outcome | Completion boundary |
| --- | --- | --- |
| A. Bounded ledger reads | Pages and summaries replace full transaction loading | All production screen consumers migrated and equivalence/performance checks pass |
| B. Streaming file operations | Large encrypted backups, safe restore and streamed CSV/native export | Large round-trip and cancellation/corruption tests pass |
| C. Bounded sync | Large initial and incremental LAN/file transfers | Two independent databases converge; retry and fault tests pass |
| D. Provider lifecycle | Supported, verified encryption binaries and stronger release checks | Actual selected-platform artifacts verified; policy checks alone do not complete the upgrade |
| E. Native acceptance | Device and signed-build evidence | Actual device evidence and Android release APK/AAB signed with the user-owned release identity; debug signing never satisfies release acceptance |

A precedes B; B precedes C because a large import must have a usable safety
backup. D is independent and must not wait indefinitely for scalability work.
E validates the resulting builds. Each deliverable receives its own bounded
implementation plan and handoff; partial delivery never implies all five pass.

Preserve accounts, categories, transactions, recurring entries, loans, budgets,
goals, estimations, reports, locking and local sync. No bank connections, cloud
backend, account system, always-on service, Bluetooth feature or UI redesign is
included. Git/CI, Linear, publishing and paid signing remain user-controlled.
Use synthetic data for development, not the user's private ledger.

## 2. Historical pre-implementation observations — 21 September 2026

- `AppController._reloadOnce` calls `getEntries`, retains every active entry and
  passes that list to loan reconciliation. Home, transactions, reports, planning
  and loan screens all consume the list; replacing only the transaction widget
  would give incorrect or incomplete financial results elsewhere.
- Transactions currently filter the full list and display 50 rows. Search is
  literal case-insensitive substring matching across descriptions and displayed
  source-account/category names, including missing-name fallbacks.
- `PostingPolicy` excludes deleted, pending and future entries from posted
  totals. It deliberately distinguishes UTC/local calendar cutoffs. Transfers
  affect account balances but are excluded from income/expense reports.
- `LoanSchedule` derives installment credit from posted payment amounts and
  reconciles principal separately. An opening balance below original principal
  has explicit untracked-history behavior.
- `exportSnapshot`, backup encoding and restore construct whole-object maps.
  In-place restore creates new dominating versions and tombstones; it is not a
  raw database replacement. Losing that behavior could resurrect deleted data
  or undo restore when a peer next synchronizes.
- `changesForPeer` reads the entire pending journal. Protocol v1 transports one
  request/response batch. Its existing replay, reference, trust and rollback
  checks must survive the new transfer layer.
- `FileExportService.saveText` creates a complete UTF-8 buffer, including for
  Android/iOS provider export. Streaming Dart encryption alone cannot solve the
  mobile export memory problem.
- The existing benchmark's 100k fixture exceeds the 64 MiB backup and 16 MiB
  sync limits. Its synthetic journal hashes bypass import validation, so it
  cannot establish end-to-end sync correctness.

Sources: current files under `lib/application`, `lib/data`, `lib/core`,
`lib/presentation/pages` and `lib/sync`; historical measurements are in
`../LARGE_LEDGER_PERFORMANCE.md`. Some graph locations were stale; the relevant
current source bodies were read directly to confirm these observations.

## 3. A — database-backed pages and summaries

### Ownership and interfaces

Introduce a focused ledger-read layer around Drift on the existing background
database executor. It owns filters, deterministic ordering, counts and aggregate
queries. The controller owns session-scoped view state and invalidation, not a
full ledger cache. Widgets receive typed results, not arbitrary SQL or snapshots.

Required read contracts:

- Transaction page: filter, literal search, page number and fixed size 50;
  returns at most 50 records, matched count and a data-generation identifier.
  Use SQL limit/offset initially to retain numbered previous/next navigation;
  do not fetch preceding rows into Dart. Sort by date descending and stable ID
  descending to disambiguate identical dates. Benchmark deep pages explicitly.
- Home summary: seven recent records, total/pending counts, account balances,
  current-month income/expenses and combined included-account balance.
- Report summary: period income/expense/category totals; separate paged or
  streaming row access for export, never a hidden all-time transaction list.
- Planning summary: category spending and historical monthly aggregates used by
  estimates; account balances used by goals. Preserve existing exclusions.
- Loan summary: posted principal and cash paid per loan; adapt schedule math to
  these totals without retaining all payment rows. Fetch payment-detail rows
  only for the selected loan and page them if displayed.

Small account/category/template/plan collections may remain session-cached in A.
The bounded-memory claim applies to transaction and journal history, not to an
unlimited number of accounts or plans. High-cardinality lookup collections must
be measured and explicitly reported rather than hidden in the benchmark.

### Correctness and query behavior

Page rows and their count come from the same read transaction. Multi-part
financial summaries use one consistent read snapshot and one captured `asOf`.
Read generations invalidate after edits, imports, restore, category/account
renames, recurring materialization and relevant calendar changes. Search/filter
changes reset to page one. Deletion clamps an empty last page. A late response
from an older search, generation or unlocked session cannot replace newer state.

Keep integer-minor-unit arithmetic and overflow rejection; never convert money
aggregates to floating-point SQL totals. SQL filters must match existing date,
status, archived-account, split, transfer, loan and budget behavior. Characterize
the actual persisted DateTime mapping before choosing SQL boundaries; do not
reinterpret stored timestamps as a migration shortcut.

Preserve Dart search semantics, including Unicode case behavior and literal `%`,
`_` and backslash. SQLite's default ASCII-oriented case handling is not sufficient
evidence of equivalence. Use local derived normalized search fields if required,
with bounded backfill and update on every relevant mutation/import. Derived
fields/indexes are rebuildable and are not new financial sync records.

Add only indexes justified by the actual query plans. Derived schema changes
must be additive/migrated transactionally and covered by old-database tests.
No financial record-schema or wire-format change is required for A.

Initialization also needs bounded journal-baseline backfill: read missing-hash
records in batches and atomically update each record with its journal metadata.
Restart must not duplicate sequence entries or leave a hash without its journal.
Mutations/sync remain disabled until required baseline preparation completes;
show progress and support cancellation at transaction boundaries.

### UI and session behavior

Keep the existing layout and controls. Show loading, retry and no-match states
distinctly; a failed query must not display zero as a financial result. Brief
refreshes may retain clearly refreshing data from the same unlocked session.
Lock immediately hides all views, invalidates requests and drains owned work
before closing the database. No late query or native picker may restore a view
after lock. Existing auto-lock timing is unchanged.

## 4. B — streaming backups, restore and file access

### Format and writer

Introduce a separately versioned framed backup format; keep v2/v3 readers and
their existing caps/compatibility behavior. New exports use the new format and
clearly state that older app versions cannot read them. No automatic rewrite
of an existing backup occurs.

Use existing reviewed cryptographic primitives, not a new cipher. A file has a
bounded header, ordered authenticated data frames, and an authenticated final
manifest committing to the header, frame sequence, counts and complete content.
Use a fresh per-export context and domain-separated keys/nonces. The format must
bind frame index/type to its authentication data and detect missing, reordered,
duplicated, substituted, truncated or appended content. A valid individual frame
is never sufficient to accept an incomplete backup. Exact encoding, nonce
allocation and known-answer vectors must be documented and reviewed before the
codec is implemented.

Design budget: at most 1 MiB plaintext per frame and 2 MiB encoded frame, 64 KiB
header, 1 GiB complete transfer and 2 million records. Limit individual encoded
records to the plaintext-frame budget; larger records produce an explicit
unsupported-record error, not a silent skip. Validate lengths/counts before
allocation and enforce actual streamed totals, not just declared totals. These
are distinct limits for a new bounded format, not increases to v1/v2/v3 caps.
No compression is required in this first version.

Read source tables in bounded batches inside a consistent database snapshot.
Pause app writes during snapshot generation and show that state; network/native
file-provider work must not hold the database transaction open. Write an
encrypted spool first, finalize/authenticate it, then hand off for export.
File export cancellation restarts the export rather than resuming encryption
with reused nonce state. Temporary material is app-owned and encrypted at rest.

### Restore and recovery

Stream, authenticate and validate into an encrypted staging store with a fresh
temporary key. No records become live until the final manifest, schemas and
cross-record relationships all validate. Preview shows verified counts and
metadata, not the full snapshot object. Before in-place restore, create and
authenticate a safety backup using the scalable path; failure aborts restore.

Apply in one live-database transaction, reading staging/current rows in bounded
batches. Preserve the current restore semantics: merge version vectors, create
dominating local revisions, journal restored/deleted records and supersede old
conflicts. Do not replace the live SQLCipher file to avoid these requirements.
SQL rollback protects against cancellation, storage failure and process death
before commit. A committed restore is not undone by a subsequent lock.

A new-format backup plus its valid recovery key must be sufficient to restore
and unlock the ledger on a genuinely clean installation with no existing
database, security configuration, ledger key, secure-store entries or prior
device state. The backup must carry authenticated recovery-wrapped ledger-key
material and all bounded metadata required to recover it, including algorithm
identifiers, derivation parameters, salt and wrapper nonce/tag. No old PIN,
original device, cached secret or separately exported security configuration
may be required. Missing recovery material makes a new-format backup invalid;
the writer must fail rather than silently produce a locally recoverable-only
file. Validate parameter and length bounds before derivation/allocation, and
authenticate the recovery material in the file's cryptographic context.

Device identity and trusted-peer state must not be restored from that material
or copied from the backed-up device metadata. Fresh recovery creates a new
device identity and empty trust state, preserves the logical ledger identity,
and requires explicit re-pairing. Establish new local unlock credentials and
recovery configuration through the existing recovery flow. Legacy v2 recovery
limitations remain explicit; v3 independent recovery remains supported. Staging
never becomes a bypass around record validation or recovery authentication.

### Native file boundary and CSV

Add an app-owned path/stream transfer abstraction alongside the current text
export seam. Desktop copies to a staging file and commits with the existing
atomic-write guarantees. Android must stream through content-provider handles;
iOS must use supported document-provider/file APIs without loading the whole
file into Dart. Implement platform bridges where the current plugin API cannot
provide this behavior; do not interpret a content URI as a filesystem path.

CSV export also streams rows with the existing plaintext warning, CSV syntax
escaping and explicit spreadsheet formula-injection protection. Quoting commas,
quotes or line breaks alone does not neutralize formulas. Untrusted text cells
(including descriptions and account/category names) must remain text when they
begin with `=`, `+`, `-` or `@`, including after leading whitespace/control
characters. Preserve the existing neutralization policy across streamed chunks;
cover tab, carriage return, line feed and leading C0 control characters in tests.
Keep genuine app-generated numeric amount cells numeric, including negatives.
Prefer direct output after explicit consent; any required plaintext
temporary file is app-private, short-lived and cleaned on success/cancellation
and next startup. Do not claim secure erasure on managed/flash storage.

An external provider can leave a partial output or retain data already received.
Close/cancel the stream and report failure accurately; never promise cross-provider
atomicity or recall of an exported copy. Backups remain encrypted, and incomplete
ones are rejected on import. Native dialogs do not hold the database/key session
open indefinitely. Orphan cleanup targets only known app-owned operation files.

## 5. C — bounded LAN and file sync

Version the transfer protocol separately from financial record schema 4. Keep
pairing, trusted device identity, vector conflict semantics and tombstones.
Authenticate capabilities and bind the selected protocol into the transcript.
Old peers may continue the existing bounded v1 exchange when it fits; otherwise
show an update-required message. Never silently downgrade a failed authenticated
new-protocol transfer to v1 or mark a partial export complete.

The sender captures a fixed journal high-water sequence and creates an immutable
encrypted transfer spool in bounded reads. Changes after that sequence belong to
the next transfer. The high-water mark alone is not a consistency guarantee:
spool generation must either capture it and read every payload in one consistent
database snapshot, or read only immutable journal payloads committed atomically
with their sequence numbers, with every read bounded by the captured mark.
The preferred path uses the journal's stored payloads; do not reconstruct an old
change by fetching the current live record. No concurrent edit, delete, restore
or journal maintenance may mutate/remove a captured payload during generation.
If that immutability cannot be guaranteed, use the snapshot path. Include ordered
changes and the required journal/transaction boundaries; a sequence gap is not
silently treated as acknowledged data.

Use bounded authenticated frames and a final transfer commitment, with the B
frame/total limits as the starting policy. Reuse the existing cryptographic
primitives but use distinct protocol contexts for backups, files and each LAN
direction. Retain fresh ephemeral network keys and file recipient binding. File
sync still does not claim forward secrecy after recipient static-key compromise.

Receive into encrypted staging. Validate destination, ledger, sender, record
hashes/schema, sequence, references and full-transfer commitment before mutation.
Recheck revocation and session authorization before applying. Create the scalable
safety backup when required. Apply the complete logical transfer in one database
transaction using bounded cursors; validate cross-record relationships against
the final candidate state. Do not apply each received frame directly to the live
ledger: dependencies and rollback guarantees can cross frame boundaries.

Only commit financial changes, conflicts, processed-transfer receipt and peer
checkpoint together. A lost acknowledgement can be retried idempotently by
checking the committed receipt and commitment; conflicting reuse of a transfer
ID is rejected. Staging progress is not a financial checkpoint. Bidirectional
sync remains two local commits, not a distributed atomic transaction; communicate
one-direction-only completion and reconcile it on retry.

LAN transport uses backpressure, bounded queues and idle read/write deadlines;
it does not reject a healthy large transfer merely for taking over 30 seconds
in total. Explicit cancellation, lock, peer revocation and leaving Sync close
the connection and discard uncommitted work. For the first version, interrupted
uncommitted transfers restart; only already committed work is skipped via
receipts/checkpoints. Cross-process byte-offset resume is deliberately excluded
to avoid retaining session keys or reusing nonce state. UI says “Retry”, not
“Resume from where you stopped”.

Only one large staging/apply operation per ledger runs at a time. Authenticated
peers cannot bypass disk/record limits or flood multiple staging stores. Conflicts
and sync history must be paged rather than loading an arbitrarily large result.
One encrypted `.finance-sync` file may contain multiple bounded frames and a
final manifest; it uses the native streaming file boundary from B.

## 6. D — provider and release policy

As checked on 21 September, sqlite3 3.6.0 is the latest published package in its
[changelog](https://pub.dev/packages/sqlite3/changelog). The local upgrade evidence
records bundled SQLCipher 4.19.0 / OpenSSL 3.6.4. OpenSSL 3.6 support ends
1 November 2026; 3.5 LTS is listed through 8 April 2030 in the
[official lifecycle](https://openssl-library.org/roadmap/).

Prefer maintained upstream artifacts using a supported provider. If unavailable,
evaluate reproducible SQLCipher builds against the latest patched OpenSSL 3.5
LTS as the candidate; a lower minor number on an LTS branch is not by itself a
reason to reject it. This is a candidate, not an unverified compatibility claim.
Source provenance, compiler flags, licenses, ABI coverage and hashes must be
recorded. Do not patch the shared SDK/pub cache, load arbitrary system crypto,
disable encryption or download unsigned third-party replacement DLLs as a fix.

The implementation plan must establish build feasibility for Windows x64 and the
three current Android ABIs before selecting custom binaries. If it would require
new licensing, external hosting or a materially different maintenance commitment,
stop for a specific user decision. Apple provider/build selection requires macOS
verification and cannot inherit Windows acceptance.

Add explicit SQLCipher-major review, engine-revision pinning and branch-support
expiry checks to the local release gate. Tests use an injected reference date
for expiry boundaries; the release command uses today's UTC date. Expiry blocks
release verification, not access to a user's existing ledger. A version-floor
test or future deadline entry is not a substitute for actually upgrading the
bundled provider and checking each resulting binary. Recheck advisories at the
time of selection/build. No automated reminder is created by this specification.

## 7. Verification and acceptance

### Required correctness and failure tests

- Compare new query/aggregate results against independently specified amounts
  and the established behavior on empty, small and large datasets. Include UTC
  and local midnight/month boundaries, leap days, pending/future/deleted entries,
  equal timestamps, renamed/archived categories, Unicode/literal search, splits,
  transfers, loan allocations, overpayment, budgets and estimate inputs.
- Verify late search/reload results, deletion on the final page, failed refresh,
  active-form lock, cancellation and post-lock result suppression through the
  production shell. Preserve desktop/mobile and large-text layouts.
- Use valid production-generated hashes, version vectors and mutation journals
  for large restore/sync fixtures. Do not reuse benchmark-only dummy hashes as
  correctness evidence. Include edits/deletions/conflicts across chunk boundaries.
- Round-trip 100k data through fresh recovery, in-place restore, initial LAN sync,
  file request/response and a subsequent incremental sync. Compare canonical
  financial content/tombstones and derived totals; device-local IDs/metadata may
  legitimately differ and must be tested separately.
- The fresh-recovery round trip must use a separate empty application directory
  and empty secure storage with no access to the source installation. Supply only
  the new-format backup, its valid recovery key and newly chosen local unlock
  credentials. Verify complete financial recovery, lock/reopen with the new
  credentials, a new device identity and no inherited trusted peers. Wrong keys,
  absent/tampered recovery wrappers and excessive derivation metadata must fail
  without installing a usable ledger or partial security configuration.
- Pause large sync-spool generation between bounded reads, then edit and delete
  records whose captured payloads have not yet been read. The completed spool
  must contain exactly their committed versions through the captured high-water
  mark; the later edit/tombstone must appear only in the next transfer. Applying
  both transfers must converge without mixed-version payloads, missing changes,
  hash errors or checkpoint advancement over untransferred changes.
- CSV acceptance includes text cells beginning with `=1+1`, `+1+1`, `-1+1`,
  `@SUM(1,1)`, tab, CR, LF and leading C0 controls, plus whitespace/control-prefixed
  formulas. Exercise descriptions and account/category names, commas/quotes,
  embedded newlines and chunk boundaries. Assert formula neutralization as well
  as CSV quoting, and verify numeric negative amount cells remain numeric.
- Reject bad tags/signatures, wrong keys/ledger/recipient, corrupt lengths,
  missing/reordered/duplicate frames, missing final manifests, trailing data,
  invalid references, revoked peers, replay and forged acknowledgements.
- Inject faults before/after staging, final validation, safety backup, each apply
  phase, database commit and acknowledgement. Verify atomicity, receipt behavior
  and cleanup. Exercise cancellation and bounded disk exhaustion with temporary
  fixtures, never by filling the user's actual disk.

### Resource acceptance

Instrument rows fetched, active decoded frames and queue sizes. A normal screen
must not fetch a full ledger/journal list; a transaction request returns at most
50 rows. Transfer processing holds at most two decoded data frames plus one
bounded database batch, excluding fixed crypto/runtime overhead. Staging and
database rollback/WAL use disk space and must be reported/preflighted where the
platform exposes capacity; errors must still be handled when capacity changes.

Measure 10k and 100k in a separate benchmark process after seeding, including
cold initialization/backfill, warm navigation, deep pages, all-time reports,
backup/recovery and initial/incremental sync. Run at least three repetitions and
report medians, ranges, peak RSS, transferred bytes and fixture characteristics.
Compare the same host/build mode against the recorded baseline; JIT/debug RSS is
not a release/mobile memory claim. Report any regression explicitly. Correctness
and boundedness are hard gates; wall-clock targets are measured rather than
encoded as flaky ordinary test timeouts.

### Native acceptance and signing

Run the unfiltered Flutter suite, analysis, Windows release, Android debug,
goldens and artifact inventory after each relevant deliverable, sequentially for
native builds/tests. Re-run encryption compatibility fixtures with any provider
change. Golden updates require actual visual inspection.

Android debug is a local regression build only. Release readiness additionally
requires an actual Android release APK/AAB signed with the user-owned release
identity; a debug-signed artifact cannot satisfy the release gate, even if named
"release". Verify the produced artifact's signature and signing-certificate
fingerprint against the user's expected release identity, rather than relying
only on build type, alias or keystore filename. Record the artifact hash and
non-secret certificate fingerprint with acceptance evidence. Missing signing
configuration or absent artifact verification leaves deliverable E incomplete;
it must not fall back to debug signing. APK install acceptance, or install
acceptance of APKs generated from an AAB, remains distinct from signature checks.

Prepare runnable device integration tests and a manual matrix for Windows plus
Android, Android-to-Android, and iOS once a Mac/device is available: pairing,
large LAN/file transfer, connection loss, lock/suspend, native authentication,
secure-store invalidation, capture protection, document providers and recovery.
Automated loopback tests do not count as actual two-device Wi-Fi acceptance.

Signing uses user-owned identities and platform-required tooling. Keep secrets
out of source, logs and documents; do not generate, enroll, purchase, upload or
publish identities without the user's explicit setup choices. No missing native
test is converted into a pass. A device/build evidence matrix distinguishes
passed, failed and not run with reasons.

## 8. Rollout and review gates

A can ship locally before any new backup/sync format. B requires old-backup
fixtures and recovery round-trips before new exports become default. C requires
both peers to support the new format for large transfers; old bounded imports
stay supported and authenticated. D has separate compatibility/build evidence.

Keep the previous unsigned build and compatibility fixtures. Preserve original
backups. Database migrations and new-format files may prevent an older binary
from opening them; do not advertise package rollback as data-format downgrade.
No real user data is reset during migration or verification.

This specification records contracts and acceptance, not an implementation
completion claim. The user's conditional approval is satisfied by the explicit
fresh-install recovery, consistent sync spool, Android release-signing and CSV
formula-injection requirements above. No overall stabilization closeout or
release-readiness approval is implied. Next: the writing-plans workflow produces
the first executable plan for user review and execution-method selection.
There is no application Git repository, so this document is saved locally
without a commit, respecting the user's deferred repository setup.
