# JustNumbers stabilization review

Date: 18 September 2026  
Scope: the current local workspace at C:/MyApps/JustNumbers. This is a review, not an implementation pass.

Latest: [Stabilization Phase 6](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_6.md)
adds F12 plist repair, F13 backup policy, the F23 Windows event bridge, F26 logging
correction and local F27 dependency/signing/release safeguards. Current checks:
196 passing tests, clean analysis, Windows release/Android debug builds, and
expected unsigned-release rejection. Native acceptance, full native advisory
review and remaining F19/F21/F24 hardening are still open. No repository or Linear
project was created.

Previous: [Stabilization Phase 5](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_5.md)
repairs F08/F20 and the reproduced F22 layouts, completes remaining F07 export
provider wiring, and improves F23 status reporting. Earlier phases repaired
recovery, transport and financial correctness. At that phase: 186 passing tests,
zero failed/skipped tests, clean analysis, Windows release and Android debug builds.
Other security/native/release findings remain open as listed in the phase records.
Findings below describe the original review snapshot. The Phase 5 note corrects
the original F22 overflow's attribution (Home header before Loans navigation).

Follow-up: [Stabilization Phase 1](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_1.md)
has replaced the historical characterization probes with desired-behavior
regressions. The current baseline is 72 passing tests plus 13 failing defect
regressions. The probe-pass counts and reproduction instructions below describe
the original review snapshot, not current product correctness.

## Verdict

**Not ready to be the sole store of important financial records or for a production cross-device release.** The encryption primitives are sensible, but recovery, transport integration, accounting corrections, and production UI wiring have important defects. A clean analyzer and passing component tests did not detect these defects.

This report supersedes any inference that the earlier verification checklist meant all advertised workflows were working end to end. It does not claim every vulnerability has been found.

No production source or dependency versions were changed during this review. Diagnostic probes were added at [tool/stabilization_review_test.dart](C:/MyApps/JustNumbers/tool/stabilization_review_test.dart). They use in-memory databases, temporary directories, synthetic identities, and loopback sockets, not the user's financial ledger. No GitHub or organization access was used.

## Evidence and coverage

| Check | Result |
| --- | --- |
| Flutter static analysis | No issues found |
| Existing automated suite | 69 tests passed again |
| Targeted review probes | 13 completed; intentionally characterize/record defects, not a claim that the defects are fixed |
| Public Dart registry audit | 123 installed entries; one retracted development dependency; no current advisory or discontinued flags returned |
| Platform/source review | Dart application, storage, security, sync, calculations, page wiring, native runners/manifests, dependency configuration, tests and product documentation |
| iOS property-list structure | Three dictionaries contain values without preceding keys |
| Native device validation | Not performed in this review; Windows screenshot APIs, Android biometrics/file picker/backup, and iOS build/runtime still need real-device checks |

Graph discovery returned insufficient Dart results, so source inspection was used. Generated Drift code was consulted for structure, not independently audited line by line. Prior Windows release and Android debug builds are documented in .docs/VERIFICATION.md; those builds were not rerun here. iOS was not built. No live-user-data migration, destructive reset, external-network penetration test, exhaustive dependency CVE scan, accessibility certification, or large-ledger performance benchmark was performed.

Severity: **P1** = fix before relying on the affected workflow/releasing it; **P2** = important stabilization work. “Reproduced” refers to isolated tests; “source-confirmed” refers to a directly identifiable implementation/contract defect. Risks requiring device validation are explicitly identified.

## P1 findings

### F01 — Setup generates a recovery key but never presents it

Source-confirmed: [security_controller.dart:195](C:/MyApps/JustNumbers/lib/security/security_controller.dart:195), [security_gate.dart:262](C:/MyApps/JustNumbers/lib/presentation/security_gate.dart:262).

setup() opens the unlocked session and returns SetupResult. The setup screen ignores that result. pendingRecoveryKey is never assigned and the controller never enters confirmRecovery, so the existing recovery-confirmation screen is unreachable during normal setup. The user can finish setup without ever receiving the only recovery key.

Fix: explicitly transition through recovery presentation/confirmation before ordinary ledger access; preserve safe interruption behavior. Test the real production setup UI through lock and recovery, not only controller return values. Existing users need a deliberate, authenticated regeneration flow.

### F02 — A crash during security-file replacement can make an existing ledger look unconfigured

Reproduced, R05: [security_store.dart:205](C:/MyApps/JustNumbers/lib/security/security_store.dart:205).

Writes rotate security.json to security.json.previous. When the main file is missing, read() searches for a bare .previous in the process working directory instead. Simulating the crash window returns null despite the valid sibling backup. A subsequent setup could replace wrappers for an existing encrypted database with wrappers for a different key.

Fix: recover the exact sibling file, authenticate/validate candidates, and prohibit new-ledger setup when an existing encrypted database has unresolved security metadata. Add interruption tests at each rename boundary.

### F03 — Backups cannot independently recover a lost device

Source-confirmed and already acknowledged in the security documentation: [encrypted_backup_service.dart:76](C:/MyApps/JustNumbers/lib/application/encrypted_backup_service.dart:76), [encrypted_backup_service.dart:122](C:/MyApps/JustNumbers/lib/application/encrypted_backup_service.dart:122), [security_controller.dart:632](C:/MyApps/JustNumbers/lib/security/security_controller.dart:632).

The backup key is derived from the random ledger key. The envelope includes neither a recovery-wrapped ledger key nor its derivation metadata. Restore requires an already-unlocked matching ledger. A backup plus the printed recovery key is insufficient after the local security configuration is lost. A fresh installation generates different keys/identifiers.

Fix: design a versioned, independently recoverable encrypted envelope and a locked/fresh-install restore flow. Preserve old-format import where the original key still exists. Verify recovery on a clean device before calling backups a disaster-recovery solution. Until then, the UI should explicitly describe this limitation.

### F04 — Restoring a snapshot can make subsequent edits disappear from synchronization

Reproduced, R11: [database.dart:2101](C:/MyApps/JustNumbers/lib/data/database.dart:2101), [sync_engine.dart:92](C:/MyApps/JustNumbers/lib/sync/sync_engine.dart:92).

Restore rewinds record version vectors, device settings, journals, checkpoints and processed sessions. In the probe, device B receives account revision 2; A restores revision 1 and makes a different revision-2 edit. B treats the new edit as equal and ignores it. Both devices retain different account names without a conflict.

Fix: implement restore as a new monotonic history/epoch or an explicit rebase-and-repair protocol. Do not simply restore operational device identity, trust/revocation state and synchronization counters as ordinary financial data. Include previously revoked peers in restore security tests.

### F05 — The LAN sync transport subscribes to each socket more than once

Reproduced stream behavior, R01; source-confirmed integration: [local_sync_service.dart:424](C:/MyApps/JustNumbers/lib/sync/local_sync_service.dart:424), [local_sync_service.dart:92](C:/MyApps/JustNumbers/lib/sync/local_sync_service.dart:92), [local_sync_service.dart:104](C:/MyApps/JustNumbers/lib/sync/local_sync_service.dart:104).

_readLine() creates a fresh transformed stream and consumes .first. Both client and server call it for the handshake and again for the payload. A Dart Socket is single-subscription; the next read throws “Stream has already been listened to.” Component-level crypto and batch tests therefore do not establish functioning LAN synchronization.

Fix: maintain one bounded framed reader per connection throughout the entire protocol. Test the real client/server transport with fragmented packets, multiple frames in one packet, disconnects, timeouts, and retries.

### F06 — Pairing approval is not bound to the candidate shown to the user

Source-confirmed security flaw; adversarial end-to-end exploit not run: [pairing_service.dart:153](C:/MyApps/JustNumbers/lib/sync/pairing_service.dart:153), [pairing_service.dart:125](C:/MyApps/JustNumbers/lib/sync/pairing_service.dart:125).

The host completes the UI's candidate future for the first pair-response, but later pair-response messages on the same connection can replace the mutable candidate. finishIfReady() trusts that replacement when the user approves the originally displayed code. A peer able to send a second valid self-signed response can change the identity/public keys being approved without updating the displayed verification code.

Fix: use a one-way pairing state machine, accept exactly one candidate/transcript per session, bind both confirmations to its hash, reject out-of-order/repeated messages, and enforce expiry on the host. Add an adversarial candidate-substitution regression test.

### F07 — Mobile save/export calls violate the installed file-picker API

Source-confirmed against the installed plugin, not a native-device reproduction: [encrypted_backup_service.dart:44](C:/MyApps/JustNumbers/lib/application/encrypted_backup_service.dart:44), [sync_file_service.dart:49](C:/MyApps/JustNumbers/lib/sync/sync_file_service.dart:49), [reports_accounts.dart:166](C:/MyApps/JustNumbers/lib/presentation/pages/reports_accounts.dart:166), [security_settings.dart:571](C:/MyApps/JustNumbers/lib/presentation/security_settings.dart:571).

file_picker 10.3.10 throws on Android/iOS when saveFile is called without bytes. All four paths omit bytes and then attempt a desktop-style File write. This affects encrypted backups, sync-file export, report CSV, and recovery-document export. The report's picker call is also outside its try/catch.

Fix: generate bytes first and implement a platform-aware export adapter. Do not assume mobile destinations are writable desktop paths. Test success, cancellation, provider failure, backgrounding, and auto-lock using the native pickers.

### F08 — The real application does not rebuild after ledger changes

Reproduced in SecurityApp, R09: [security_gate.dart:155](C:/MyApps/JustNumbers/lib/presentation/security_gate.dart:155), compared with [app.dart:184](C:/MyApps/JustNumbers/lib/presentation/app.dart:184).

The test/demo JustNumbersApp listens to AppController; the production security-gated shell does not. After adding an account, the controller contains it but the Accounts screen remains unchanged until navigating away and back. The same missing subscription affects balances and other ordinary data changes.

Fix: subscribe to the active AppController within the unlocked production boundary, and detach cleanly on locking/controller replacement. Run CRUD tests through the same app entry point as production.

### F09 — Loan balances do not reconcile with corrected/deleted EMI transactions

Reproduced, R03: [database.dart:1180](C:/MyApps/JustNumbers/lib/data/database.dart:1180), [app_controller.dart:324](C:/MyApps/JustNumbers/lib/application/app_controller.dart:324).

A repayment inserts an ordinary expense with no loanPaymentId and separately updates outstanding principal. Deleting the expense restores the bank balance but leaves the principal reduced. Editing it has no linked reconciliation path. Calculating from the passed Loan object also risks stale-state principal updates; aggregate balance conflicts cannot safely represent two independent offline repayments.

Fix: model identifiable loan-payment events, preserve principal/interest allocation, and derive/reconcile outstanding from those events. Define edit, reversal, overpayment, partial-payment and concurrent-sync behavior. An atomic initial insert alone is not enough.

### F10 — Both devices can independently create the same recurring bill

Reproduced, R12: [database.dart:1406](C:/MyApps/JustNumbers/lib/data/database.dart:1406), [database.dart:1704](C:/MyApps/JustNumbers/lib/data/database.dart:1704).

Each device checks only its local occurrences and uses a random new transaction ID. Two offline devices with the same recurring template both materialize the same due date. After synchronization, both pending transactions survive. Confirming both would double-count the expense.

Fix: deterministic occurrence identity based on series and scheduled occurrence, with idempotent insertion and defined edit/skip/tombstone semantics. Test offline generation on both peers and repeated sync in both directions.

### F11 — Flat-rate EMI totals use a reducing-balance schedule

Reproduced calculation path, R06: [loan_emi_calculator.dart:46](C:/MyApps/JustNumbers/lib/presentation/pages/loan_emi_calculator.dart:46), [loan_emi_calculator.dart:75](C:/MyApps/JustNumbers/lib/presentation/pages/loan_emi_calculator.dart:75).

The flat-rate EMI is passed to the reducing-balance schedule and total repayment is calculated as EMI × returned schedule length. For ₹600,000 at 12% over 60 months, EMI is ₹16,000, but the schedule ends at 48 months and the displayed total becomes ₹768,000 instead of ₹960,000. Even reducing-balance totals should sum actual installments, including final rounding adjustments.

Fix: separate flat/reducing schedules and sum their actual cash flows. Clear/recalculate results when method or inputs change so labels cannot describe stale results.

### F12 — iOS Info.plist contains invalid dictionary entries

Structure-confirmed; macOS build not run: [Info.plist:34](C:/MyApps/JustNumbers/ios/Runner/Info.plist:34).

Three nested scene-manifest dictionaries contain camera/network description strings with no preceding keys. XML well-formedness does not make this a valid property-list dictionary.

Fix: keep usage descriptions at the appropriate keyed root entries, repair scene dictionaries, run plutil -lint and build/test on macOS. iOS cannot be signed off from the Android/Windows build results.

### F13 — Android's default OS backup policy contradicts a strict device-only promise

Configuration-confirmed; actual OS upload not observed: [AndroidManifest.xml:7](C:/MyApps/JustNumbers/android/app/src/main/AndroidManifest.xml:7).

Neither the app manifest nor inspected merged debug manifest defines backup opt-out/exclusion rules. Android enables Auto Backup by default and normally includes app-private files. This can copy the encrypted database and security metadata into the user's OS backup. Encryption does not make that equivalent to “never leaves this device.” [Android backup documentation](https://developer.android.com/identity/data/autobackup).

Fix: explicitly decide cloud-backup and device-transfer policy, implement appropriate old/new Android exclusion rules, and test restore with OS-secure-storage key loss. Audit iOS backup inclusion separately; it was not device-verified here.

## P2 findings

### F14 — Failed pairing changes ledger identity before either user approves

Reproduced, R04: [pairing_service.dart:204](C:/MyApps/JustNumbers/lib/sync/pairing_service.dart:204).

The join path sets ledger_id before connecting. A refused connection leaves the new ID committed. Its “has data” test checks only accounts and transactions, so a goal-only ledger is incorrectly considered empty. There is also a separate identity inconsistency: setup creates SecurityConfig.ledgerId independently from database.ensureLedgerId, while backups use the former and synchronization uses the latter.

Fix: adopt the ledger identity transactionally after successful authenticated pairing, inspect all material record types, and explicitly distinguish/align ledger identity with device-specific encryption metadata. Preserve original state on rejection or failure.

### F15 — Database key verification is invoked without awaiting completion

Reproduced, R08: [database_encryption.dart:69](C:/MyApps/JustNumbers/lib/security/database_encryption.dart:69), [database_encryption.dart:137](C:/MyApps/JustNumbers/lib/security/database_encryption.dart:137).

Wrong-key prepareEncryptedDatabase completes successfully before verification fails as an uncaught asynchronous error. The migration path also removes rollback data without awaiting its final verifyKey call. The earlier target-file verification reduces the migration risk but does not fix the broken completion/error contract.

Fix: await verification before reporting success or removing rollback. Enable discarded/unawaited-future lints where appropriate and add failure-path tests.

### F16 — Default category seeding duplicates income and drops common expenses

Reproduced, R02: [database.dart:990](C:/MyApps/JustNumbers/lib/data/database.dart:990).

Concatenating two indexed collections restarts the index for expenses. The result has 24 income entries (including two Salary entries) and only the first 16 expense names. Travel, Subscriptions, Entertainment and other intended categories are absent.

Fix: seed the two kinds separately. Existing installations need an idempotent repair/migration that preserves category references and budget IDs; changing the loop alone will not repair them.

### F17 — EMI due dates cannot represent payment history or overdue installments

Reproduced future-start case, R07: [loan_dialogs.dart:421](C:/MyApps/JustNumbers/lib/presentation/pages/loan_dialogs.dart:421).

nextLoanDueDate uses only today's month and dueDay. It ignores the start date and completed installment history. Future-start loans appear due early; past unpaid due dates automatically move to next month. Recording a payment does not satisfy a particular installment.

Fix: track scheduled installments and their settled/unpaid state. Display overdue separately from upcoming. OS reminders while closed are also not implemented; README documents that limitation, so it should not be advertised as an existing capability.

### F18 — Month-end recurring dates permanently drift

Reproduced, R13: [database.dart:1444](C:/MyApps/JustNumbers/lib/data/database.dart:1444).

The next date is based on the previously clamped day: 31 January → 28 February → 28 March → 28 April. Leap-day yearly recurrence similarly loses its original anchor.

Fix: persist the intended day/month/end-of-month rule and calculate each occurrence from that anchor. Define time-zone and daylight-saving behavior rather than relying only on Duration arithmetic.

### F19 — Network input limits and session teardown are incomplete

Source-confirmed risk, not load-tested: [local_sync_service.dart:424](C:/MyApps/JustNumbers/lib/sync/local_sync_service.dart:424), [local_sync_service.dart:442](C:/MyApps/JustNumbers/lib/sync/local_sync_service.dart:442), [pairing_service.dart:146](C:/MyApps/JustNumbers/lib/sync/pairing_service.dart:146), [sync_page.dart:85](C:/MyApps/JustNumbers/lib/presentation/pages/sync_page.dart:85).

The LAN size check runs after LineSplitter emits a complete line, so a newline-free stream grows the buffer before the limit is checked. Pairing has no comparable frame bound. Accepted connections are not tracked/terminated by close(); locking closes the DB while in-flight callbacks and copied backup keys may still exist. Backup/sync import reads whole files before applying resource limits.

Fix: enforce raw-byte frame caps, connection limits and handshake deadlines; track and cancel accepted sockets and active operations. Tie operations and copied key buffers to an unlocked-session generation, and await shutdown before closing storage. Test lock/revoke/dispose during every protocol phase.

### F20 — CSV quoting does not neutralize spreadsheet formulas

Source-confirmed: [reports_accounts.dart:162](C:/MyApps/JustNumbers/lib/presentation/pages/reports_accounts.dart:162).

Descriptions, account names and category names are quoted but not made formula-safe. A value such as =1+1 can be interpreted as a formula when the exported file is opened in a spreadsheet. The risk requires someone to open an export containing crafted text; it is not code execution inside JustNumbers. [OWASP CSV injection guidance](https://community.owasp.org/attacks/CSV_Injection).

Fix: use a spreadsheet-safe text export policy for untrusted text fields, preserve numeric columns as numbers, and test formula prefixes, control characters, quotes and line breaks.

### F21 — Backup snapshots and replacement writes are not fully crash/concurrency-safe

Source-confirmed gaps: [database.dart:2209](C:/MyApps/JustNumbers/lib/data/database.dart:2209), [encrypted_backup_service.dart:98](C:/MyApps/JustNumbers/lib/application/encrypted_backup_service.dart:98), [sync_file_service.dart:148](C:/MyApps/JustNumbers/lib/sync/sync_file_service.dart:148).

Snapshot tables are read sequentially outside a single read transaction, allowing concurrent writes to produce a mixed-time snapshot. Backup/sync export deletes an existing destination before renaming the .part file, leaving a crash window without the old backup.

Fix: capture a consistent transaction snapshot, validate the new artifact, use recoverable replacement/rotation, and add disk-full/interruption tests. Also define safety-backup retention; repeated large syncs can accumulate files indefinitely.

### F22 — The Loans toolbar overflows at mobile width

Reproduced, R10: [loans_page.dart:27](C:/MyApps/JustNumbers/lib/presentation/pages/loans_page.dart:27).

At 360 × 640 logical pixels with the app's Segoe UI font loaded, Flutter reports a 66-pixel horizontal overflow. Two labeled segmented controls and Add loan are kept in a single row.

Fix: stack/wrap toolbar actions at narrow widths and test large text scaling, long labels, keyboard-open forms and landscape. Desktop golden screenshots alone do not cover mobile accessibility.

### F23 — Capture-protection status reports preference rather than successful enforcement

Source-confirmed: [screen_capture_protection.dart:11](C:/MyApps/JustNumbers/lib/security/screen_capture_protection.dart:11), [security_gate.dart:84](C:/MyApps/JustNumbers/lib/presentation/security_gate.dart:84), [security_settings.dart:45](C:/MyApps/JustNumbers/lib/presentation/security_settings.dart:45).

Native failures are converted to false, but the caller ignores the result and caches the requested setting. Settings can continue to imply protection is enabled without knowing whether the OS accepted it. iOS recording/sharing protection is not a general screenshot blocker.

Fix: distinguish requested/enforced/unsupported/error states and retain the best-effort limitation in user-facing copy. Verify Windows session-lock/suspend/resume explicitly: the setting relies on Flutter detached lifecycle, while the inspected runner has no explicit Windows session/power event bridge.

### F24 — Security operations need serialization and session cancellation

Source-confirmed hardening gap; races not exhaustively reproduced: [security_controller.dart:780](C:/MyApps/JustNumbers/lib/security/security_controller.dart:780), [security_controller.dart:655](C:/MyApps/JustNumbers/lib/security/security_controller.dart:655), [security_controller.dart:356](C:/MyApps/JustNumbers/lib/security/security_controller.dart:356).

_busy sets a flag but does not reject concurrent operations. Credential changes, recovery regeneration and quick-unlock settings have independent async paths; sensitive-settings credential checks do not share unlock throttling. A lock or reset during an awaited operation needs an explicit stale-session guard rather than relying on whether a widget is still mounted. Persisted KDF parameters also need safe bounds before allocating resources.

Fix: serialize security mutations, cancel/reject results belonging to an old session, apply consistent reauthentication throttling, and validate configuration sizes/KDF ranges. Do not describe ordinary secure-storage quick unlock as universally hardware/authentication-bound; the documentation correctly avoids that claim.

### F25 — Home and Planning use different definitions of current balance

Source-confirmed: [app_controller.dart:42](C:/MyApps/JustNumbers/lib/application/app_controller.dart:42), [planning.dart:77](C:/MyApps/JustNumbers/lib/core/planning.dart:77).

Dashboard facts include future-dated cleared entries, whereas Planning excludes entries after today. The same ledger can therefore present different starting balances without explaining why.

Fix: centralize posted/as-of/scheduled accounting rules and name any intentional differences in the UI. Explicitly validate allowed status/date combinations and apply the same semantics in reports, budgets and projections.

### F26 — SQLCipher logging is redirected to a file named NONE, not disabled

Observed file output and source-confirmed: [database_encryption.dart:37](C:/MyApps/JustNumbers/lib/security/database_encryption.dart:37).

PRAGMA cipher_log = NONE chooses a log target. The workspace contains a file named NONE with SQLCipher error messages produced by tests. SQLCipher documents cipher_log_level = NONE as the output-disable setting. No financial values or keys were observed in this small diagnostic file; this finding is about an incorrect privacy/logging guarantee, not demonstrated secret leakage. [SQLCipher logging documentation](https://www.zetetic.net/sqlcipher/sqlcipher-api/#cipher_log).

Fix: configure the correct logging-level pragma and test that a wrong-key attempt leaves no unintended diagnostic file. Do not silently delete existing user artifacts as part of that change.

### F27 — Release tooling is not yet production-ready

Configuration-confirmed: [build.gradle.kts:29](C:/MyApps/JustNumbers/android/app/build.gradle.kts:29), [pubspec.lock:68](C:/MyApps/JustNumbers/pubspec.lock:68).

Android release builds use the debug signing key. build_daemon 4.1.3 is retracted. This workspace has no .git directory or checked-in CI workflow, so it cannot currently demonstrate a reproducible release history from this checkout. A separate repository may exist elsewhere; it was not accessed.

Fix: provision owned release signing outside source control, establish versioned backups/source control and CI, pin toolchains, and validate packaged release artifacts on each supported OS. Do not publish/debug-sign production APKs or blindly upgrade all dependencies together.

## Dependency assessment

Registry snapshot from dart pub outdated --json --show-all on the review date:

| Package | Installed | Upgradable under current constraints | Latest reported |
| --- | --- | --- | --- |
| build_daemon (development transitive) | 4.1.3, retracted | 4.1.6 | 4.1.6 |
| drift / drift_dev | 2.34.3 / 2.34.5 | 2.35.0 | 2.35.0 |
| flutter_secure_storage | 10.3.1 | 10.3.4 | 11.2.0 |
| sqlite3 | 3.5.0 | 3.5.2 | 3.6.0 |
| mobile_scanner | 7.4.0 | 7.4.2 | 7.4.2 |
| file_picker | 10.3.10, exact pin | 10.3.10 | 13.1.0 |
| flutter_riverpod | 2.6.1 | 2.6.1 | 3.4.3 |
| archive | 4.0.9 | 4.3.0 | 4.3.0 |
| build_runner | 2.15.1 | 2.15.1 | 2.16.1 |

No installed Dart entry was flagged as advisory-affected or discontinued by that command. That is registry metadata, not proof of absence of vulnerabilities. Being outdated or retracted also does not by itself mean exploitable.

The installed file_picker Android configuration includes tika-core 3.2.3. The widely reported Tika XXE issue affects versions through 3.2.1, so that particular advisory is not evidence of an affected 3.2.3 build. The resolved full Gradle graph, CocoaPods graph, Flutter engine and bundled SQLCipher/crypto binaries still require a versioned SBOM and native advisory review. [Apache Tika security notices](https://tika.apache.org/security.html).

No imports of archive, flutter_riverpod, drift_flutter or cupertino_icons were found in the application/test/tool Dart sources. Confirm they are unnecessary and remove unused direct dependencies to reduce maintenance and transitive exposure. Update safe patch/minor versions first; handle file_picker/secure-storage major migrations separately with native tests and backup compatibility checks.

## Other usability and maintainability work

These are release checklist items/design limitations, not additional reproduced vulnerabilities:

- The security error screen only offers retry. Add a safe, understandable recovery path that never overwrites a ledger whose key is unresolved.
- Goals are explicitly manual earmarks, and estimates are simple historical-average scenarios. They are not automatically linked savings accounts or investment predictions. Preserve that clear wording and expose missing/sparse-history assumptions.
- Budgets depend on category integrity, so the seed repair and cross-device category handling must precede judging budget usability.
- Recurrence generation occurs on reload/open and is capped at 120 occurrences per pass. Clarify long-backlog handling and whether scheduled notifications while closed are a product requirement.
- Large lists and whole-ledger calculations are eager; add pagination/virtualization and benchmark 10k/100k transactions, long sync journals, repeated backups and many goals.
- Use bounded money/rate/duration parsing consistently, including extreme numbers, NaN/infinity, zero-duration schedules and malformed imports.
- Validate sync/backup records semantically as well as cryptographically: kinds/status enums, money bounds, referenced accounts/categories, deleted dependencies and date ranges.
- Large controller/database/page modules mix calculations, persistence, protocol and UI concerns. Extract tested domain policies and platform adapters after correctness fixes, not before.
- Lock-dismissed forms, authenticated export, screen-reader labels, keyboard focus/escape, 200% text scaling, contrast and error recovery need a cross-platform interaction matrix.
- Current tests disproportionately exercise JustNumbersApp, in-memory database operations and cryptographic helpers. Add production SecurityApp and native service integration tests.
- Keep .docs/VERIFICATION.md and user-facing promises tied to verified workflows; distinguish “implemented”, “component-tested”, “device-tested” and “not supported”.

## Recommended stabilization order

1. **Protect recoverability:** F01–F04, F15, F21. Establish fresh-device restoration and crash-safe security metadata before relying on new data.
2. **Repair trust and connections:** F05–F07, F13–F14, F19, F23–F24. Keep LAN sharing limited to trusted test networks until the pairing/transport fixes are verified.
3. **Restore financial correctness:** F09–F11, F16–F18, F25, followed by old-data repair migrations.
4. **Repair production interactions:** F08, F20, F22; exercise every CRUD/export/lock flow through the production app.
5. **Harden release infrastructure:** F26–F27, native dependency audit, signed platform builds and real-device acceptance tests.

Definition of done: clean analysis + component tests + production-shell CRUD/recovery tests + actual two-device LAN/file-sync round trips + fresh-install backup recovery + interruption/revocation/lock tests + correct EMI/recurrence reconciliation + signed release/mobile accessibility checks. Convert the characterization probes to desired-behavior regression tests as each defect is fixed.

## Reproducing the review probes

Use the installed Flutter toolchain:

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter test --no-pub tool/stabilization_review_test.dart
```

Probe mapping: R01→F05, R02→F16, R03→F09, R04→F14, R05→F02, R06→F11, R07→F17, R08→F15, R09→F08, R10→F22, R11→F04, R12→F10, R13→F18.

The review probes currently **assert the presence of known defects** (R10 records the layout exception). They must not be added unchanged as permanent “correctness” expectations. Multi-database Drift warnings in the two-device tests concern separate in-memory instances and are not evidence of actual shared-file corruption.
