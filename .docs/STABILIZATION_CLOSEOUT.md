# Review closeout — remaining local implementation work

Implemented 19 September 2026, after stabilization Phases 1–6. This is not
production-release approval. No real ledger was opened or reset, and no Git,
Linear, signing, organization access or publishing action was taken.

## Security operations (F24)

- Setup, initialization, PIN/recovery/device unlock and security settings now
  share an operation gate. Concurrent security operations are rejected.
- Lock invalidates pending operations, hides the session immediately, clears
  session key material, requests native prompt dismissal and drains work before
  another unlock or destructive reset. Late native authentication cannot publish
  an unlocked session. Disposal also invalidates and closes the session.
- PIN/passphrase settings checks, recovery-key tests and recovery-document
  authentication share persisted retry delays. Recovery unlock respects the
  delay but remains available after it expires, including recovery-required mode.
- Argon2 parameters are validated before isolate work: version 1/Argon2 0x13,
  16-byte salt, 512–65536 KiB memory, 1–6 iterations and 1–4 lanes. Normal new
  credentials retain the existing stronger defaults; these bounds also allow
  existing test/compatible low-cost records. AES wrapper field sizes are checked.
- Security metadata reads are bounded to 256 KiB, attempt counters/delays are
  bounded and security logs are trimmed. Derived-key cleanup covers KDF errors.

A config write already committed at the lock boundary remains committed. Lock
does not promise to undo a completed credential change. Unsupported native
prompt dismissal may take until the OS prompt finishes; the result is rejected.

## File operations and safety backups (F19, F21)

- Backup encode/validate/restore/write and sync-file preparation/import work
  participate in session draining. Production Settings/Sync services register
  closers with the application controller. Their owned mutable backup-key copies
  are cleared after outstanding work drains.
- Native file pickers are outside database-operation draining: an unattended
  picker does not indefinitely keep the database/key open. Late picker results
  are rejected. A mobile provider that already received export bytes cannot be
  recalled; this remains an explicit platform limitation.
- Backup restore checks cancellation inside its database transaction. Atomic
  exports check session authorization before final rename as well as staging;
  cancellation after old-file rotation restores the previous complete file.
- Backup/security reads enforce byte limits while streaming, not just file-size
  metadata. Temporary plaintext byte buffers used in backup crypto are cleared.
  Dart strings/objects and native/internal copies are not guaranteed zeroizable.
- After a new safety backup authenticates, retain the newest ten authenticated
  `safety-*.jnbak` files in the managed backup directory for this key/ledger.
  Manual exports, foreign/unreadable backups, symlinks and staging files are not
  retention candidates. Failed deletions leave the old file intact. This is not
  a hard disk-space quota, and changing a ledger/key can leave older files for
  manual review. Unit tests use a retention limit of two in a temporary folder.

Tests cover cancelled staged writes, rollback after old-file rotation, failed
filesystem writes, foreign/corrupt/manual backup preservation and delayed-picker
completion. Actual OS process-kill/power-loss/full-disk testing is still separate;
no user disk was filled or real backup pruned during verification.

## Loan installments (F17)

Phase 4 fixed future-start dates and principal reconciliation, but did **not**
complete overdue installment tracking. This follow-up adds:

- A month-end-aware schedule bounded by the recorded term; missed installments
  stay overdue rather than moving forward with today's date.
- Oldest-first allocation of recorded, cleared EMI cash payments, with partial
  and advance payments. Deleting a payment reopens the affected installment.
  The schedule derives from synced/backup-restored records; no second mutable
  paid-status cache or schema migration is introduced.
- Separate overdue totals, upcoming reminders and an installment-history dialog
  accessible for active and completed loans. Mobile/large-text and lock dismissal
  are covered through the production application shell.
- If an opening balance already includes repayments, installments before the
  loan's UTC creation day are explicitly **History not tracked**, not invented
  as paid or overdue. Only tracked installments receive new payment allocations.

This is a cash-payment schedule, not a lender's amortization/re-aging engine.
It does not infer missing historical transactions, penalty interest, payment
holidays or contractual changes. Closed-app OS notifications remain unsupported.

## Remaining release work

1. Complete native dependency/SBOM/advisory review. The follow-up inventory and
   compatible plugin upgrades are implemented. The coordinated Flutter 3.47.2
   upgrade now includes SQLCipher 4.19.0 / OpenSSL 3.6.4 and their reviewed fixes.
   Full native SBOM/provider acceptance and built-in-Kotlin/plugin migration
   remain open. See the
   [upgrade report](C:/MyApps/JustNumbers/.docs/TOOLCHAIN_ENCRYPTION_UPGRADE.md).
2. Actual two-device Wi-Fi/file-sync and interruption tests; native biometrics,
   keystore invalidation, suspend/capture and OS backup-transfer acceptance.
3. macOS/iOS builds and physical-device accessibility/keyboard/screen-reader QA.
4. User-owned signing and signed-package acceptance. Git/CI and Linear remain
   explicitly deferred by the user.
5. Large-ledger profiling and 50-row UI paging are implemented. Database paging,
   lower-memory loading and chunked backup/sync remain open; the 100k fixture
   exceeds the existing payload caps. See
   [performance results](C:/MyApps/JustNumbers/.docs/LARGE_LEDGER_PERFORMANCE.md).
   External security review remains separate release work.

Original closeout verification is recorded in `.docs/closeout-release-gate.log`;
the native/performance follow-up uses `.docs/native-performance-release-gate.log`.
Current artifact hashes are in `.docs/release-inventory.json`.
The coordinated SDK/encryption upgrade gate uses
`.docs/toolchain-upgrade-release-gate.log`: 217 tests, clean analysis,
Windows release, Android debug and unsigned Windows packaging. Its two added
tests enforce the loaded SQLCipher/OpenSSL security floors.

Original closeout gate: **211 tests passed**, no failures/skips; clean static analysis;
Windows release and Android debug built successfully; clean unsigned Windows
ZIP packaged. Inventory records 114 Dart packages and 17 artifact hashes.
Existing native-access/Kotlin plugin migration warnings remain; passing builds
do not establish physical-device acceptance or native dependency safety.

Native/performance follow-up gate (20 September 2026): **215 tests passed**,
clean analysis, Windows release and Android debug, unsigned Windows ZIP and
refreshed release inventory. The four added tests cover the old SQLCipher file,
UTC/local predicates, budget totals and 100k transaction paging/search.
