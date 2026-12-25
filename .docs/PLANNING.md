# Goals, budgets and estimations

Open Planning in the sidebar or mobile drawer.

## Budgets

Add one repeating monthly limit per expense category. Progress counts cleared expenses through today in the selected month. Transfers, pending/skipped entries and future-dated transactions are excluded. Limits apply to all months, and unused amounts do not roll over. Editing a limit changes historical comparisons too. Categories without budgets are excluded from the budget summary.

## Goals

Create, edit or delete a goal with a target amount, already-saved amount, monthly contribution and optional target date. These are manually earmarked amounts: no transaction is created and no account balance changes. Do not allocate the same savings to multiple goals.

Completion estimates assume contributions at each month end, starting in the current month, with no interest or investment return. Required monthly savings use only month ends on or before the target date. Completed goals stop contributing to the monthly earmarking total.

## Estimations

The starting balance includes cleared activity through today in accounts included in the combined balance. Defaults are the previous three complete calendar months of cleared income and expenses in those accounts, divided by three even if a month has no records. Transfers are excluded from income/expense averages. Missing history is explicitly shown; users can enter monthly assumptions and project 3, 6, 12 or 24 months.

The estimate is starting balance plus months times income minus expenses. It allows negative balances. It does not separately add recurring entries, EMI schedules, interest, inflation or market returns. Those expected costs belong in the user's monthly assumption. Goal contributions are shown as earmarking, not deducted from the account projection. Overrides reset when leaving the tab.

## Persistence and compatibility

Database schema 3 adds planning_items without changing existing ledger rows. Goals and budgets use the existing encrypted database, version vectors, journal, conflicts and deletion tombstones. Budget identifiers are stable per category, so independently created limits on paired devices conflict instead of duplicating.

Encrypted backups include planning records. Schema 2 backups remain restorable. Update all paired devices to this version before syncing new planning records: older versions reject schema 3 batches. No cloud service is added.

Verification covers calculations, invalid input, duplicate budgets, CRUD, backup round trips, schema 2 migration, old backups, cross-device edits/deletions and the mobile goal/estimate flow.
