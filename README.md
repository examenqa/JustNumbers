# JustNumbers

A privacy-first personal finance ledger built with Flutter for Windows, Android, and iOS. It works without an account or cloud service and stores financial data in a local SQLCipher-encrypted database.

## Current MVP

- Planning: repeating category budgets, editable savings goals, and adjustable 3–24 month cash-flow estimates. Goals and budgets are encrypted, backed up, and synchronized; scenario overrides are temporary.

- Editable accounts with exact integer-minor-unit balances and combined-balance inclusion controls
- Dated income, expenses, account-to-account transfers, correction, search, filtering, and sync-safe soft deletion
- Default income and expense categories
- Factual dashboard, pending-recurring reminders, period reports, category totals, and CSV export
- Editable recurring schedules with pause, resume, delete, and explicit pending confirmation
- Saved-loan tracking, overdue/partial installments, upcoming EMI visibility, and payment recording into the ledger
- Reducing-balance EMI, reverse-rate, duration, flat-rate, and amortization engines
- SQLCipher encryption, local app lock, recovery key, configurable auto-lock, device authentication where available, and best-effort screen-capture protection
- Independently recoverable encrypted backups (backup + matching recovery key), fresh-install recovery, and confirmed in-place restore with a safety backup
- QR pairing, encrypted local-network/file sync, conflict review, device revocation, and automatic nearby sync while JustNumbers is open and unlocked on both devices
- Optional reminders for recurring entries, loan payments and daily entry (Settings → Reminders)
- Custom, renamed and hidden categories (Settings → Categories)

## Current limitations

- Due recurring entries are prepared when the app opens or refreshes. Android delivers reminders while the app is closed; Windows shows them only while the app is running.
- Reminders are planned from the ledger as it was when last open on that device: up to 60 days of due dates and 30 days of daily reminders.
- Automatic sync needs both apps open and unlocked on the same network; there is no background service.
- Trusted-device recovery is not implemented. New v3 backups need their matching recovery key for fresh-install recovery; old v2 backups still need the original unlocked installation.
- Windows and Android builds are verified locally. iOS requires signing and device validation on macOS.
- Financial screens use database pages and SQL summaries; bounded-read acceptance passed at 10k/100k. Startup still examines the full sync history and is slow at 100k in instrumented debug tests. Very large full backups and initial sync can still exceed existing caps; see the performance report below.
- The coordinated toolchain update includes SQLCipher 4.19.0 and OpenSSL 3.6.4. Native device/provider acceptance and a complete native security review remain open; passing builds and advisory scans are not a security clearance.

## Run

This checkout uses the isolated Flutter 3.47.2 / Dart 3.13.2 SDK at
`C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2`. The previous shared SDK is
unchanged; the global `flutter` command may still select it. Point your IDE to
the isolated SDK, or use these project-root PowerShell commands:

```powershell
$taskSdk = 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'
$taskDart = "$taskSdk/bin/cache/dart-sdk/bin/dart.exe"
$taskFlutter = "$taskSdk/bin/cache/flutter_tools.snapshot"
& $taskDart $taskFlutter pub get --enforce-lockfile
& $taskDart $taskFlutter run -d windows
```

After changing Drift tables, run `& $taskDart run build_runner build --delete-conflicting-outputs`.
Use the same SDK for every command; run native tests and builds sequentially on Windows.

Windows Developer Mode must be enabled for Flutter plugins to create symlinks. Android builds additionally require the Android SDK; iOS builds require Xcode on macOS.

## Android signing key

Create the key **before** entering real data. Android only installs an update
signed with the same key; changing keys means uninstalling, which erases the
ledger on that phone.

```powershell
./tool/create_android_key.ps1
```

It writes the key to `%USERPROFILE%\JustNumbers-signing`, outside this repository,
and the ignored `android/key.properties`. Copy both somewhere safe, then build with
`flutter build apk --release`.

## Verify

Phase 6 adds platform backup policy, Windows session events, corrected SQLCipher
logging, targeted dependency cleanup and fail-closed Android release signing.
Phase 5 repairs production refresh, narrow/large-text layouts and export safety.
Earlier phases repair financial correctness, recovery/backups and transport safety.
The review closeout adds security-operation cancellation and shared retry limits,
bounded key derivation, file-operation draining/key cleanup, safety-backup retention
and loan installment history. The native/performance follow-up adds compatible plugin
updates, transaction paging and shared budget calculations. Current unfiltered suite:
**349 tests pass**, with clean analysis. Deliverable A's twelve repeated 10k/100k
read/baseline benchmarks, persistent restart/fault checks and 100k-linked-loan stress
case pass. Review fixes and final Windows release/Android debug builds are verified. Native
device acceptance, native dependency review and release signing are still pending.
Update both devices before syncing: financial record schema is now 4.

Use the pinned SDK commands above for `analyze` and `test`. The PowerShell runner
supports baseline, regressions, and all (default):
`./tool/verify_stabilization.ps1 -FlutterSdk 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'`.

See [Phase 6 verification and limitations](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_6.md).
See [review closeout and remaining work](C:/MyApps/JustNumbers/.docs/STABILIZATION_CLOSEOUT.md).
See [native dependency audit and open security items](C:/MyApps/JustNumbers/.docs/NATIVE_DEPENDENCY_AUDIT.md)
and [large-ledger measurements and remaining limits](C:/MyApps/JustNumbers/.docs/LARGE_LEDGER_PERFORMANCE.md).
See [the coordinated Flutter/encryption upgrade](C:/MyApps/JustNumbers/.docs/TOOLCHAIN_ENCRYPTION_UPGRADE.md)
for the current toolchain, loaded native versions, compatibility evidence and visual-baseline review.
The local release gate is `tool/verify_release.ps1 -FlutterSdk <SDK path>`;
it does not publish or sign releases. Its Windows ZIP excludes historical logs.
Platform build checks remain flutter build windows and flutter build apk --debug.

Bounded-read evidence and limitations: `.docs/LARGE_LEDGER_PERFORMANCE.md` and
`.docs/bounded-ledger-reads-worklog.md`; final gate output:
`.docs/bounded-ledger-release-gate-final.log`. The new synthetic acceptance runner is
`tool/verify_ledger_reads.ps1 -FlutterSdk <SDK path>`; it preserves verified fixtures
and result files. Streamed backup/export, bounded sync, provider follow-up and
physical-device/release-signing acceptance are separate deliverables.

No analytics, advertisements, bank connectors, cloud clients, or remote crash reporters are included.
