# JustNumbers — as-built architecture and implementation status

This describes the working MVP. PRODUCT_SPEC.md records broader product direction, not the current implementation contract.

## Architecture

JustNumbers uses Flutter across Windows, Android, and iOS, with Dart calculation services and a local SQLCipher database. Presentation calls application controllers, which call calculation, security, sync, and Drift repository services. There is no account service, analytics, advertising, bank connector, cloud client, or remote crash reporter.

Main folders:

- lib/presentation: adaptive screens, dialogs, lock shell, and settings.
- lib/application: controller and encrypted-backup orchestration.
- lib/core: exact money, loan, and recurrence calculations.
- lib/data: Drift schema, migrations, repository, and sync journal.
- lib/security: credential KDF, key wrapping, SQLCipher, and lock state.
- lib/sync: pairing, encrypted bundles, LAN/file transports, and conflicts.
- test: deterministic widget, domain, persistence, security, and sync tests.

## Persisted data

Implemented tables are accounts, categories, ledger_entries, transaction_splits, recurring_templates, loans, trusted_devices, sync_journal_entries, sync_checkpoints, sync_conflicts, processed_sync_sessions, sync_history_entries, and app_settings.

Money is stored in integer minor units. Financial mutations are transactional, deletion is sync-safe soft deletion, and synchronized records carry revision, vector, and content-hash metadata.

## Working flows

Planning is now available for repeating category budgets, savings goals, and cash-flow scenarios. See [PLANNING.md](PLANNING.md) for calculation assumptions and sync compatibility. Schema 3 adds the encrypted, synchronized planning_items table; existing schema 2 ledgers migrate in place and older backups remain restorable.

1. First launch creates an empty encrypted ledger and default categories. The user creates a PIN or passphrase and receives a recovery key.
2. Accounts can be created or corrected and included in or excluded from combined balances.
3. Dated income, expenses, and transfers can be created, corrected, searched, filtered, or removed.
4. Recurring schedules can be created, edited, paused, resumed, or removed. Due occurrences become pending entries that the user confirms or skips.
5. Loans can be saved and edited. Recording an EMI atomically creates its expense and reduces outstanding principal.
6. Reports filter cleared activity by period, exclude transfers and pending/skipped occurrences, and export CSV.
7. Manual backup writes an authenticated AES-256-GCM .jnbak envelope. Restore validates it, creates a safety backup, and replaces the ledger.
8. Devices pair without accounts and exchange authenticated encrypted changes over the local network or files, with conflict, history, trust, and revocation controls.

## Screen status

- Home: balance, current-period facts, distribution, pending-recurring notice, recent activity, and account balances.
- Transactions: search/filter, create, edit, transfer, confirm/skip pending entries, and delete.
- Recurring: schedule creation and full lifecycle controls.
- Loans: saved loans, EMI visibility/payment recording, four calculator modes, tooltips, and amortization preview.
- Reports: period controls, factual totals, category totals, and CSV export.
- Accounts: create, edit, inclusion control, and balances.
- Planning: category budgets compared with cleared expenses, savings progress and target dates, and adjustable 3–24 month estimates.
- Sync: pairing, discovery, manual/automatic sync, file bundles, conflicts, history, and trusted-device management.
- Settings: security, auto-lock, capture protection, currency, backup/restore, privacy, and destructive reset.

## Security and backup

The ledger is encrypted with SQLCipher. A random 256-bit ledger key is wrapped with AES-256-GCM using a key derived from the PIN or passphrase with Argon2id; the credential is not stored. A separate recovery key can unwrap the ledger key. Capture protection is best effort because Windows capture tools do not all honor the same APIs.

Backups use justnumbers-encrypted-backup-v2 with AES-256-GCM, a random nonce, authenticated metadata, and atomic temporary-file replacement. Restore authenticates and validates the snapshot before writing and creates a safety backup first.

## Calculation rules

- Transfers affect account balances but not income/expense totals.
- Reports include cleared entries only.
- Reducing-balance EMI handles zero interest and final rounding.
- Flat-rate repayment adds flat interest over the term.
- Reverse-rate estimation uses bounded search and is labelled an estimate.
- EMI recording updates the ledger and loan in one database transaction.

## Verification

The suite covers calculations, persistence, correction, soft deletion, recurring lifecycle/materialization, backup/restore, security, sync, navigation, responsive UI, and deterministic golden images.

Run flutter analyze, flutter test, flutter build windows, and flutter build apk --debug.

## Deliberate current limitations

- Due recurring entries materialize when the app opens or refreshes; no operating-system notification process runs while it is fully closed.
- Nearby automatic sync runs while the Sync screen is open, not as an always-running background service.
- The recovery key is the supported offline recovery method. Trusted-device recovery and recovery from only a backup file are not supported.
- Windows and Android are locally verifiable. iOS signing and device validation require macOS/Xcode.
- Split-entry editing and user-managed category administration remain broader product-spec items, not disconnected controls in the current UI.
