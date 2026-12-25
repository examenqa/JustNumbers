# Stabilization Phase 1 — baseline and regression harness

Completed: 18 September 2026. This phase changes tests, verification tooling and documentation only.

The user confirmed the app has not been used for real data. No data-preservation migration is required for the current installation. Nothing was reset or deleted from the app's actual storage.

## Verified baseline

| Check | Result |
| --- | --- |
| Static analysis | Clean |
| Baseline test lane | 72 passed: the existing 69 plus 3 new production-shell tests |
| Stabilization regression lane | 13 failed on the reviewed defects, as expected before fixes |
| Baseline runner exit | 0 |
| Regression runner exit | 1 (failures are not converted into successes) |
| Flutter / Dart | 3.44.8 / 3.12.2 |
| Flutter framework revision | 058e0af2c2 |

**The full suite is deliberately red at this stage.** Passing the baseline lane does not mean the app is stable or the review findings are fixed. No tests are skipped, and the default Flutter test command still includes the regressions.

## What changed

- [Production application fixture](C:/MyApps/JustNumbers/test/support/production_app_harness.dart): mounts the actual SecurityApp used by main.dart, with an isolated in-memory ledger and secret/config stores. It cleans up even after failed assertions.
- [Production-shell baseline tests](C:/MyApps/JustNumbers/test/production_app_test.dart): account-form cancellation, transaction-form routing, and locking with an active form/loaded financial data.
- [Desired-behavior regression tests](C:/MyApps/JustNumbers/test/stabilization/regressions_test.dart): replace the former probes that asserted broken behavior.
- [Actual LAN-client regression](C:/MyApps/JustNumbers/test/stabilization/lan_client_test.dart): calls LocalSyncService.syncWith against a signed, encrypted loopback protocol peer. No UDP discovery, real peer identity, or public-network connection is used.
- [Verification runner](C:/MyApps/JustNumbers/tool/verify_stabilization.ps1): explicit baseline/regressions/all lanes; default is all; preserves failing status.
- [Source baseline](C:/MyApps/JustNumbers/.docs/stabilization-source-baseline.json): SHA-256 fingerprints for 44 production/dependency/platform files. This is a comparison reference, not source history or a backup.
- The old tool/stabilization_review_test.dart command now forwards to desired-behavior tests; it no longer reports success because defects are present.

No production Dart/native source, dependency constraints/lockfile, generated database schema, or golden reference image was edited.

## Failure contracts

Each test's F-number maps to the [review](C:/MyApps/JustNumbers/.docs/STABILIZATION_REVIEW_2026-09-18.md).

| Finding | Required behavior | Observed Phase 1 failure | Fix phase |
| --- | --- | --- | --- |
| F02 | Recover sibling security.json.previous | Read returns null | 2 |
| F04 | Post-restore edit converges on another peer | No change applied | 2 |
| F05 | Actual LAN client completes handshake and payload | Socket stream listened to twice | 3 |
| F08 | Saved account appears without leaving its page | Model updated; visible row missing | 5 |
| F09 | Deleting repayment restores both balances | Outstanding remains 91,000 instead of 100,000 minor units | 4 |
| F10 | Both devices produce one recurring occurrence | Two transactions survive sync | 4 |
| F11 | Flat-rate UI shows contractual total | Expected ₹960,000 absent | 4 |
| F14 | Rejected pairing preserves ledger identity | Ledger ID changes | 3 |
| F15 | Wrong-key preparation rejects its awaited Future | Preparation reports success | 2 |
| F16 | Seed unique income and required household categories | Two Salary categories | 4 |
| F17 | EMI is not due before loan start | Due date precedes start | 4 |
| F18 | Month-end recurrence retains its anchor | March 28 rather than March 31 | 4 |
| F22 | Mobile Loans layout fits its width | 66-pixel horizontal overflow at 360 × 640 | 5 |

The calculator regression now exercises the actual calculator through the production shell, rather than duplicating its calculation in the test. The account-refresh regression fills and saves the real account dialog. The LAN test fails inside the actual application transport, not merely in a demonstration of Dart stream behavior.

## Run the checks

From C:/MyApps/JustNumbers in PowerShell:

```powershell
.\tool\verify_stabilization.ps1 -Suite baseline -FlutterSdk 'C:\dev\flutter'
.\tool\verify_stabilization.ps1 -Suite regressions -FlutterSdk 'C:\dev\flutter'
.\tool\verify_stabilization.ps1 -Suite all -FlutterSdk 'C:\dev\flutter'
```

If flutter is on PATH, omit -FlutterSdk. The runner uses the initialized SDK directly; it does not install software, resolve/upgrade packages, or reset data.

Equivalent cross-platform test commands with Flutter on PATH:

```text
flutter analyze --no-pub
flutter test --no-pub --exclude-tags stabilization
flutter test --no-pub test/stabilization
flutter test --no-pub
```

The baseline-only command is a development aid, never a release gate by itself. A future release requires the unfiltered full suite to pass. As a finding is repaired, keep its desired-behavior regression and add its edge cases; do not change the assertion back to the broken result or hide it with skip/expected-failure logic. Passing tests can graduate into the ordinary baseline files.

## Scope and remaining acceptance work

- The production UI fixture begins at an already-unlocked session with placeholder wrappers. It validates the real widget/controller connection, not real biometric authentication, encrypted first-use setup, or recovery.
- Phase 2 must add isolated fresh-install setup/recovery and backup-loss/interrupted-write integration tests with real cryptographic wrappers. F01/F03 are not yet covered by the new fixture.
- The LAN regression covers the production client against a test protocol peer. Actual server/discovery behavior, adversarial pairing, fragmentation, disconnects, revocation and two physical devices remain Phase 3 work.
- Other source-confirmed findings still need dedicated regression/device checks during their implementation phases. The 13 tests are not complete coverage of all 27 findings.
- Mobile pickers, iOS compilation, OS backup policy, screenshot enforcement and native authentication require platform integration/device tests.
- The future-start loan test uses a date one year ahead of runtime because the current due-date function has no injected clock. Introduce that seam when repairing the scheduling domain.
- Windows font availability affects text metrics; the fixture loads Segoe UI when present. Cross-platform layout testing remains required.
- Existing Drift warnings about multiple test databases are from separate in-memory executors, not shared real-ledger files.
- Product runtime and dependency files are unchanged. New test infrastructure is the deliverable; no application rebuild is needed for this phase.

## Next

Phase 2: recovery-key presentation, interrupted configuration recovery, awaited encryption verification, independently recoverable backups, safe snapshot replacement and restore/sync history semantics. The current user-data migration burden can be omitted, but recovery and interrupted-write safety still need to be correct for future use.

