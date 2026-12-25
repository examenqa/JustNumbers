# Stabilization Phase 5 — production interactions and export safety

Completed: 19 September 2026. Local implementation and automated verification only.
No Git repository, GitHub access, Linear project/issues, or organization access
was created or used. No real ledger was opened or reset. User acceptance is deferred.

## Implemented

- **F08 production refresh:** the actual security-gated application now listens
  to its active ledger controller. Saves, edits and deletions refresh visible
  pages without navigating away. Reloading an already-loaded empty ledger keeps
  the page subtree alive, preserving search and selected-page state. Requests
  received during a refresh are serialized and followed by another refresh.
  Lock drains queued/in-progress reloads without restoring cleared ledger data.
- **Inbound LAN refresh:** the transport invokes an awaited post-apply callback
  after committing a received batch. The Sync page refreshes both its ledger
  controller and sync lists while the same unlocked session is active. Loopback
  endpoint tests verify both controllers receive current account data.
- **F22 responsive layouts:** narrow/large-text layouts stack Home's date/privacy
  header, metric cards, Transactions actions, Loans toolbar and calculator choices.
  Section headers stack their actions where necessary; Reports cards grow with
  large text. Desktop layouts retain the approved, unchanged golden baselines.
- **F07 remaining export paths:** a shared adapter passes UTF-8 bytes to native
  Android/iOS save providers and uses recoverable desktop path replacement.
  Reports, recovery documents, encrypted backups and encrypted sync exports use
  it. Native content URIs are never treated as local filesystem paths.
- **F20 CSV:** all text fields are quoted/escaped and formula-like prefixes,
  including leading whitespace/control characters, are neutralized. Unicode and
  multiline descriptions remain valid quoted cells. Monetary amounts use exact
  integer formatting and remain numeric, including negative expenses.
- **Plaintext-export consent:** Reports and recovery documents show explicit
  privacy warnings before opening the system save dialog. Picker errors are
  handled in the UI; cancellation does not report success. Report export disables
  duplicate requests while busy. Recovery preparation authenticates the key
  without changing recovery configuration and checks the session again afterward.
- **Export session guards:** desktop writes check the session after the picker,
  when entering the serialized write, and after staging before rotating the old
  destination. A rejected staged write removes its temporary file. Mutable
  provider byte buffers are cleared after completion/error.
- **F23 status reporting (partial):** Settings distinguishes checking, OS accepted,
  disabled, unavailable and failed capture-protection requests. Requests are
  serialized, stale completions cannot overwrite newer status, and resume retries
  the requested protection. OS acceptance is explicitly best-effort, not proof
  that every screenshot utility is blocked.

### Correction to the earlier F22 diagnosis

The original regression observed a 66-pixel overflow after navigating to Loans,
but detailed error capture identified its first source as Home's date header.
Both that header and the narrow Loans controls are repaired. Tests now check Home
before navigation and each finance page separately, including the EMI calculator,
at 360 x 640 and text scales 1.0 and 2.0.

## Verification

- Full unfiltered suite: **186 passed, zero failed or skipped** (exit 0).
- Static analysis: **no issues** (exit 0).
- **29 additional tests**, plus enhanced real-network assertions. Coverage includes
  production CRUD refresh/search preservation; report warning/cancel/error/lock
  flows; recovery-key verification; native-provider byte contract and URI handling;
  guarded replacement; formula-safe CSV; OS-status responses and serialization;
  queued reload/lock handling; and normal/large-text finance-page layouts.
- Former F08/F22 regressions are untagged and pass in the ordinary suite. No
  desktop golden images were updated to accept changed output.
- Windows release rebuild: passed. Android debug APK rebuild: passed.
- Android retains native-access, Kotlin-plugin migration (file_picker and
  mobile_scanner), and SDK XML-version warnings. No dependency upgrade or signing
  change was attempted in this phase. Windows reports its existing NuGet fallback.
- Drift emits debug warnings for tests intentionally using separate in-memory
  databases to represent separate devices; they do not share query executors.

Evidence: `phase5-tests.log`, `phase5-analyze.log`, `phase5-design.log`,
`phase5-export.log`, `phase5-interactions.log`, `phase5-windows-build.log`,
`phase5-android-build.log` in this directory. Earlier initial/layout logs record
intermediate runs and are not the final gate.

Build outputs:

- `build/windows/x64/runner/Release/justnumbers.exe` — retain its entire Release folder.
- `build/app/outputs/flutter-apk/app-debug.apk` — debug build, not a signed release.

## Remaining acceptance and hardening

This is not a whole-product production-readiness certification. Physical
two-device Wi-Fi/file sharing, actual Android/iOS document providers, Windows
capture/session/suspend behavior, biometrics, and iOS build/signing still need
native acceptance. Layout tests are not accessibility certification: populated
long-text/keyboard/landscape combinations and screen-reader journeys need wider
coverage. Closed-app notifications were not added.

Native save providers can retain bytes already handed to them: locking cannot
recall a completed/provider-owned copy. A desktop export committed just before a
lock also cannot be recalled. Managed immutable strings cannot be reliably erased.
Do not interpret session guards as universal export cancellation or secure erasure.

Open review work includes F13 OS-backup policy, remaining F19 file-operation/key
lifecycle hardening, F21 safety-backup retention/interruption coverage, F23 native
event acceptance, F24 general security-mutation serialization/throttling, and
F26/F27 dependency/release infrastructure. Their earlier phase notes remain
applicable. Git and Linear tracking are explicitly deferred by the user.
