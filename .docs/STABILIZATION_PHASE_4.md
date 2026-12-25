# Stabilization Phase 4 — financial correctness

Implemented: 19 September 2026. Scope: F09, F10, F11, F16, F17, F18 and F25.
No user ledger was opened or reset. Verification uses temporary/in-memory data.

Correction: F17 was only partially addressed here (future-start due dates).
Overdue/partial installment tracking was implemented later; see
[review closeout](C:/MyApps/JustNumbers/.docs/STABILIZATION_CLOSEOUT.md).

## Repayments and balances

Each new EMI transaction stores its loan link, principal portion and interest
portion together. The stored loan balance is its opening outstanding principal;
the displayed outstanding is derived from cleared linked payments through the
selected day. Payments do not overwrite a second mutable balance on the loan.

- Deleting a payment restores both cash and loan principal, locally and after sync.
- Separate offline payments both survive merge. A concurrent overpayment remains
  visible as an overpayment for review, rather than being silently clamped to zero.
- The repayment form accepts the lender's interest figure. Leaving it blank uses
  a simple one-month estimate against the recorded balance (original principal
  for flat-rate loans). Saved allocations remain stable: correcting an earlier
  payment does not silently rewrite later lender figures.
- Ordinary transaction editing can correct account/category/description. To change
  a repayment amount or date, delete it and record the corrected payment in Loans.
  Generic kind/status changes cannot detach the payment's allocation.
- Local payments reject pre-start/future dates, invalid allocations, inactive
  accounts and principal above the currently recorded outstanding amount.
- Backup and incoming sync validate allocation totals and loan references. Linked
  allocations survive backup restore and remain reversible afterwards.

This is cash-basis personal tracking: the entire EMI is a cash outflow in Reports;
its principal/interest split also reconciles the loan. It is not accrual accounting
or a substitute for lender statements. Fees, arrears, daily interest and irregular
repayment timing are not automatically reconstructed by the monthly estimate.

## Recurrence

- Each occurrence has a deterministic ID based on series and scheduled instant.
  Identical independent generation starts with the same deterministic version.
  One device's later confirmation dominates another device's untouched pending
  occurrence; genuine concurrent confirmation/skip or content edits remain conflicts.
- Generation runs transactionally. Repeated/concurrent reloads, deleted occurrence
  tombstones and rewound cursors do not create a second transaction with that ID.
- Progress-only schedule changes merge by the furthest cursor when configuration
  matches. Pause, delete and configuration disagreements are not auto-merged.
- Monthly/yearly rules retain their original day/month anchor across short months
  and leap years. Editing only other fields does not turn January 31 into March 28.
- New rules retain their creation UTC offset for deterministic calendar arithmetic
  across devices. This is a fixed-offset schedule, not an IANA/DST timezone engine.
  Dates are displayed in each device's local zone; named-zone scheduling and travel
  UX still require product/device acceptance work.
- The existing 120-occurrence-per-refresh backlog cap remains. Further refreshes
  continue the backlog; no closed-app OS notification service was added.

## Categories and calculations

- Built-in income/expense lists are seeded independently with stable IDs and
  deterministic versions. Fresh installations no longer create duplicate Salary
  categories or omit Travel/Subscriptions. Repeated startup is idempotent.
- Untouched legacy duplicates of known defaults are tombstoned after transaction,
  recurring, split and budget references are remapped and journaled. Modified or
  hidden categories are preserved. Existing canonical tombstones are not resurrected.
- Flat-rate schedules allocate principal and contractual interest separately in
  integer minor units. Displayed repayment totals sum the schedule, including
  rounding adjustments, instead of reusing a reducing-balance schedule.
- Calculation inputs reject nonfinite rates and out-of-range principal/duration.
- EMI due dates cannot precede the loan start; the calculation accepts an injected
  date for deterministic tests. Future-start loans cannot record a payment yet.
- Home balances/month totals, Reports, budgets and Planning use one posted-entry
  rule: cleared, non-deleted, dated through today. Future entries stay visible in
  Transactions but do not enter current cash totals. Combined balance and planning
  still respect account inclusion; Reports shows ledger-wide cash flow.

## Compatibility

Database/sync/backup record schema is now **4**, adding nullable principal/interest
fields to transactions. Update both devices before syncing. Older applications
reject schema 4 instead of silently discarding payment allocations. New builds
can read supported schema 2/3 snapshots and migrate the local database in place.
Encrypted backup envelope format remains v3; its record schema is now 4.

Historical unlinked EMI transactions cannot be safely inferred from descriptions.
Their previously stored outstanding balance remains the opening baseline; new
payments are linked. Likewise, old independently generated random-ID duplicate
occurrences are not guessed away. The user previously confirmed there is no real
data to preserve/migrate, so no speculative historical financial reconstruction
or actual installation reset was performed.

## Verification

- Static analysis: clean.
- Baseline: **155 passed**, exit 0.
- Windows release and Android debug APK builds: passed. Android still emits the
  existing Kotlin-plugin migration and SDK XML warnings; it is not a signed release.
- Full suite: **155 pass, 2 fail**, exit 1. Only the existing Phase 5 F08 production
  refresh and F22 mobile Loans layout regressions remain red. No skipped tests.
- All six previously failing Phase 4 regressions now participate in the ordinary
  baseline; only F08/F22 retain the stabilization exclusion tag.
- 23 new tests: 21 financial/sync/date/category/backup cases plus two real
  production-shell tests for repayment input and report filtering.
- The migration fixture now accurately models old tables without schema 4 fields.
  The loan journal test checks allocation journaling, rather than requiring the
  old duplicate mutable loan-balance update.

Evidence: `.docs/phase4-test-results.log`, `.docs/phase4-financial-test.log`,
`.docs/phase4-ui-test.log`, `.docs/phase4-baseline.log`,
`.docs/phase4-windows-build.log`, `.docs/phase4-android-build.log`.
Physical two-device/mobile acceptance remains pending.

Artifacts: `build/windows/x64/runner/Release/justnumbers.exe` (keep its entire
Release folder) and `build/app/outputs/flutter-apk/app-debug.apk`.

Phase 5 is production refresh, interaction/export safety and responsive UI.
Other security, dependency and platform findings from the review remain open;
this phase is not a production-readiness certification.
