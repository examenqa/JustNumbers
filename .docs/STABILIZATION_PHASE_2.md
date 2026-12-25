# Stabilization Phase 2 — recovery and backup safety

Completed: 18 September 2026. Scope: F01, F02, F03, F04 and F15 from the review.
No actual user ledger was opened, reset or migrated during development. Tests use
temporary directories and synthetic records. No GitHub or organization access.

## Implemented

- Setup shows the generated recovery key before ordinary ledger access. The user
  re-enters it or explicitly accepts the risk of skipping confirmation. Locking
  clears the pending key and dismisses recovery dialogs. Recovery-dialog input
  now lives until the dialog is actually disposed.
- Security configuration recovers the validated exact `security.json.previous`
  sibling if the main file is missing. Corrupt main files fail closed. New setup
  refuses an existing ledger with unresolved security metadata.
- Existing encrypted database preparation and migration now await key verification;
  errors reach their caller instead of escaping asynchronously.
- Production backups are v3, authenticated encrypted envelopes containing the
  recovery-wrapped ledger key and derivation metadata. A fresh installation can
  restore using only that backup and its matching recovery key, choose a new
  PIN/passphrase, and save a newly generated recovery key.
- Fresh restore authenticates and rehearses imports before persisting installation
  state. It stages an encrypted envelope, saves wrappers before database creation,
  and resumes on unlock after interruption. Import plus completion marker commit
  together, preventing a second import if cleanup is interrupted.
- Snapshots are captured in one database transaction. Sibling rotation protects
  backup/config writes; new backup artifacts are authenticated before replacement.
  Restore rechecks the selected file and rejects a changed preview, then creates
  an authenticated safety backup before replacing financial state.
- Restore creates new journal entries and merges/increments record vectors. It
  preserves local identity, sequence/lamport counters, checkpoints, replay history
  and device trust/revocations. Current-only records become tombstones. Fresh
  recovery creates a new device identity with no trusted peers.
- Nullable financial fields are explicitly restored, including clearing deletion
  markers. Missing/duplicate sections, invalid typed rows and missing referenced
  accounts/categories/transactions are rejected; import failures roll back.
- Backup callers check that their original unlocked session remains active.
  Mobile manual-backup export supplies bytes to the native picker. This addresses
  only the backup portion of F07, not the other export paths.

## Verification

| Check | Result |
| --- | --- |
| Flutter analysis | No issues |
| Full unfiltered tests | 92 passed, 10 known later-phase failures; exit 1 |
| Recovery/setup/restore tests | 20 passed (17 new plus 3 graduated regressions) |
| Windows release build | Passed |
| Native mobile picker / physical-device recovery | Not run |
| iOS build | Not run |

The production UI test fills the real setup form, submits it with real Argon2id
wrappers and a temporary SQLCipher ledger, checks a wrong recovery confirmation,
confirms the real key, locks, and unlocks through the actual recovery dialog.
It also restores a v3 backup through the fresh setup screen, with only the native
file chooser substituted, and verifies a lock dismisses the recovery-key copy
dialog and clears the pending key.

Integration tests cover clean-install recovery with a different PIN/OS secret
store, wrong keys, authenticated-header tampering, bounded KDF resources,
encrypted-at-rest storage, interruption before database creation, idempotent
reopening after import commit, refusing existing-install overwrites, orphan
database protection and legacy v2 compatibility.

Safety tests cover file rotation boundaries, concurrent config writes, corrupt
configuration, preservation of revoked peers and synchronization metadata,
current-only tombstones, invalid imports, transaction rollback, changed previews,
safety-backup authentication and locked-session rejection. F04 verifies a
post-restore edit converges on a second ledger through the sync engine.

Remaining regression failures are F05/F08/F09/F10/F11/F14/F16/F17/F18/F22.
They remain enabled and are scheduled for later stabilization phases. The full
suite is still red; this build is not ready to be the sole store of important data.

## How to use recovery

1. Save the recovery key during setup. Existing installations that never saved a
   key should authenticate and regenerate one in Settings > App lock.
2. Create a new backup and keep its matching recovery key separately. A backup
   created before key regeneration continues to need the old key.
3. On a fresh installation, select Restore a backup, choose the `.jnbak` file,
   enter its recovery key, then choose and confirm a new PIN/passphrase.
4. Save the newly presented recovery key. Pair other devices again; device trust
   is deliberately not imported.

Existing unlocked installations can restore matching backups through Settings,
with a safety backup made first. If locked, the local recovery-key flow can unlock
the existing ledger before this restore. A corrupt database that cannot open is
not automatically overwritten: keep it for repair or use a fresh installation.

## Limits and compatibility

- Old v2 backups still require the original unlocked installation and cannot be
  made independently recoverable retroactively. Create a v3 backup now.
- Regenerating a recovery key updates local security and future backups; it cannot
  revoke copied historical backups/wrappers or a previously exposed ledger key.
- A restart during key presentation preserves the lock but not the plaintext
  key. Unlock with the chosen PIN and regenerate a key if it was not saved.
- File tests simulate interruption boundaries, not abrupt physical power loss,
  filesystem corruption, or cross-process writers. OS/device validation remains.
- Snapshot and restore work is transactional, but very large ledgers and backup
  sizes up to the 64 MiB limit still need performance testing.
- Dart cannot guarantee erasure of immutable strings or every managed-memory copy.
- Real mobile picker behavior, biometric invalidation, pairing/LAN security and
  the remaining review findings are not certified by this phase.

Build: `C:/MyApps/JustNumbers/build/windows/x64/runner/Release/justnumbers.exe`.
Keep the full Release folder together; the executable needs its bundled files.
Full-suite output: `.docs/phase2-test-results.log`.
