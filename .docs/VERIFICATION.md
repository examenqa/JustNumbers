# Verification status

## Deliverable A complete — 22 September 2026

Bounded database-backed financial reads and full-ledger cache removal are
implemented. Independent review found a startup category-repair/integrity ordering
issue; all four new regressions reproduced it, and the fix passes. The 100k loan
fixture also exposed repeated full payment-link validation on single inserts;
targeted link validation fixes that while preserving sync/restore checks and rollback.
The final pinned gate passes **349 tests**, clean analysis, Windows release and Android debug
builds, locked dependency resolution and local packaging/inventory. Evidence:
`bounded-ledger-review-red.log`, `bounded-ledger-review-suite.log`,
`bounded-ledger-review-analysis.log`, `bounded-ledger-loan-write-suite.log`,
`bounded-ledger-release-gate-final.log`. All twelve 10k/100k read/baseline runs,
both persistent interruption/resume and injected-fault cases, and the dedicated
100k-linked-loan stress case passed. A is complete; B/C/D/E remain separate.
See `bounded-ledger-reads-worklog.md` and `LARGE_LEDGER_PERFORMANCE.md`.

Final closeout independently rechecked source/query bounds and all 17 benchmark
results/provenance, reran 349 ordinary tests with clean analysis and locked
dependencies, and passed 23 explicit visual/UI tests including six unchanged
golden comparisons. Six fresh desktop screen renders were inspected after the
final implementation; the known filled-button test-font artifact remains a
visual-evidence limitation, not a newly introduced UI change. Eight inventory
inputs, 17 artifacts and all 15 Windows ZIP files match their recorded hashes.
No product/benchmark code changed, so native builds and expensive benchmarks
were not repeated. See `bounded-ledger-closeout-checks.log`,
`bounded-ledger-closeout-visuals-final.log` and
`bounded-ledger-closeout-artifacts.json`.

Existing Drift multi-database test warnings and Java native-access/Kotlin-plugin/
Android SDK XML build warnings remain visible. No dependency/provider upgrade,
physical-device/iOS acceptance or production release signature is claimed.
100k startup integrity examination remains slow in the instrumented debug runner
(median 116.6 seconds); bounded memory is not a constant-time startup guarantee.
The sections below describe the previous stabilization/toolchain gate.

## Historical stabilization/toolchain status — before Deliverable A

The post-Phase-6 review closeout implements security-operation cancellation,
shared reauthentication throttling, KDF/input bounds, backup/sync-file lifecycle
cleanup, safety-backup retention and overdue/partial EMI tracking. The follow-up
adds compatible native dependency upgrades, 50-row transaction paging, shared
budget totals, faster posting predicates and early oversized-backup rejection.
The coordinated upgrade uses Flutter 3.47.2 / Dart 3.13.2 and loads SQLCipher
4.19.0 with OpenSSL 3.6.4 on Windows. The unfiltered suite reports **217 passing
tests, zero failures or skips**; analysis is clean. Six desktop goldens were
refreshed after reviewing small border/corner rendering differences; old masters
are retained and pixel tolerances are unchanged. The pinned-toolchain gate builds Windows release
and Android debug, verifies locked dependency resolution, and inventories artifacts.
Android release tasks explicitly reject missing signing credentials. No signed
production release or iOS build was made. Physical-device acceptance and native
dependency work are still open. Git and Linear are deferred.

See [Phase 6 results](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_6.md) and
[the review findings](C:/MyApps/JustNumbers/.docs/STABILIZATION_REVIEW_2026-09-18.md).
The [closeout scope and remaining work](C:/MyApps/JustNumbers/.docs/STABILIZATION_CLOSEOUT.md)
distinguishes implemented fixes from native/device acceptance. Latest full-gate
output: `.docs/toolchain-upgrade-release-gate.log`. Artifact hashes:
`.docs/release-inventory.json`. See the
[upgrade report](C:/MyApps/JustNumbers/.docs/TOOLCHAIN_ENCRYPTION_UPGRADE.md)
for compatibility evidence and current acceptance limits.

The [native dependency audit](C:/MyApps/JustNumbers/.docs/NATIVE_DEPENDENCY_AUDIT.md)
is historical. The 21 September refresh records 97 resolved Maven modules and an
OSV check of 207 public package versions with no matches. The coordinated upgrade
addresses the previously identified SQLCipher/OpenSSL version gaps;
the zero-match result does not cover all native binary vulnerabilities.
The [large-ledger report](C:/MyApps/JustNumbers/.docs/LARGE_LEDGER_PERFORMANCE.md)
records before/after timings and the 100k fixture's unsupported backup/initial-sync
sizes. At that stage, UI-only paging did not eliminate full-ledger memory use;
Deliverable A now replaces that screen-read path as described above. Backup and
sync serialization remain separate limitations.

## Historical pre-stabilization verification

Verified on Windows 11 on 2026-09-18.

## Toolchains

- Flutter 3.44.8 stable / Dart 3.12.2
- Visual Studio Build Tools 2022 with C++ tooling
- Android Studio and Android SDK 35/36
- Windows Developer Mode enabled for Flutter plugin symlinks

## Automated verification

- flutter analyze: no issues.
- flutter test: all 69 tests passed.
- Planning coverage: integer calculations, month-end goal dates, budget exclusions, input validation, schema 2 migration, older-backup compatibility, encrypted planning backup restore, cross-device goal edits/deletions, concurrent budget conflicts, mobile goal editing, and desktop visual baselines.
- Coverage includes exact money/loan calculations, SQLCipher migration and wrong-key rejection, backup authentication/restore, account and transaction correction, recurring lifecycle, app-lock overlay security, sync authentication/replay/rollback/conflict/tombstone behavior, navigation, responsive widgets, and golden images.
- flutter build windows: release build passed.
- flutter build apk --debug: passed.

## Privacy verification

- No application account, analytics SDK, cloud database, relay, or server endpoint is configured.
- Discovery uses local UDP broadcast and runs only while the Sync screen is mounted.
- LAN sync uses an authenticated ephemeral X25519 handshake, HKDF-SHA256, and AES-256-GCM.
- Private identity keys are held in OS secure storage; financial payloads and keys are not logged.
- SQLCipher encrypts the local ledger and automated tests reject an incorrect key.
- Screen-capture protection defaults on and remains best effort across operating-system capture tools.
- Untrusted/revoked identities, replayed sessions, wrong destinations, and tampered batches are rejected.
- Sync files contain encrypted payloads plus non-secret routing/authentication metadata, not plaintext records.
- Internet connectivity and a vendor service are not required. Local-network metadata such as IP addresses, timing, and transfer size remains visible to the operating system and network.

## Build artifacts

- Windows release: build/windows/x64/runner/Release/justnumbers.exe
- Android debug: build/app/outputs/flutter-apk/app-debug.apk

## Known build notes

- Flutter reports a forward-looking Built-in Kotlin migration warning for file_picker and mobile_scanner; it does not fail the current Android build.
- The installed Android command-line tools also report an SDK XML version warning; the APK still builds successfully.
- Nearby automatic sync is scoped to the open Sync screen. Bluetooth/Wi-Fi Direct discovery and an always-running background service are not implemented.
- iOS compilation, signing, and on-device capture behavior require validation on macOS.
