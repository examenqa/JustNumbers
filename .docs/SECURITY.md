# JustNumbers local security architecture

Status: implemented for the current Windows and Android roadmap targets, but
not production-ready. Real-device recovery, key invalidation, destructive reset,
sleep/session locking, and migration-interruption testing are still required.

## Security boundary

JustNumbers has no identity account and no recovery server. The application
starts without opening the ledger database. A successful local credential,
recovery-key, or operating-system authentication unwraps a random 256-bit ledger
key; only then is the SQLCipher database opened. Locking closes Drift/SQLite,
clears loaded financial models, drops the in-session backup key, and immediately
replaces the UI with non-financial content.

The ledger key is generated with `Random.secure`, is never displayed, and is not
derived from a PIN. PIN/passphrase and recovery wrappers use AES-256-GCM with a
random 96-bit nonce and fixed, versioned associated data. Credential derivation
uses Argon2id v1.3 with a unique 128-bit salt:

| Device class | Memory | Iterations | Parallelism | Output |
|---|---:|---:|---:|---:|
| Windows/macOS/Linux | 64 MiB | 3 | 1 | 256 bits |
| Android/iOS | 32 MiB | 3 | 1 | 256 bits |

Parameters and their format version are persisted per wrapper so they can be
upgraded later without changing the encrypted database. A desktop test asserts
the current 64 MiB policy completes within an eight-second upper boundary on the
development machine; real-device tuning is still required.

## Data at rest and migration

The `sqlite3` native-asset hook explicitly selects SQLCipher. Every connection:

1. supplies the random ledger key with SQLCipher raw-key syntax before reading;
2. confirms a non-empty `cipher_version`;
3. disables SQLCipher diagnostic logging;
4. enables cipher memory security, foreign keys, in-memory temp storage, and WAL;
5. reads `sqlite_master` so an incorrect key fails immediately.

Existing plaintext databases are migrated to a separate encrypted file through
`sqlcipher_export`. The target is checked with `cipher_integrity_check`, the
SQLite `user_version` is preserved, and an atomic rename retains a rollback copy
until the encrypted file opens successfully. A failed export leaves the source
unchanged. Successful migration removes plaintext rollback and partial files.

SQLCipher encrypts database pages and WAL/journal pages. SQLite temporary storage
is forced to memory. Tests verify the main-file header is not the SQLite plaintext
header, a known marker is absent, the correct key opens, a wrong key fails, and a
plaintext migration preserves both records and `user_version`.

## Device-specific metadata

`security.json` resides in application support storage and is never included in
sync. It contains salts, KDF parameters, authenticated ledger-key wrappers,
device-only lock preferences, recovery confirmation, and a local security log.
It contains no PIN, passphrase, recovery key, raw biometric data, financial
value, or plaintext ledger key. Updates use a temporary file and rollback file.

Failed-attempt state survives restart. It is authenticated with HMAC-SHA-256
using a random key in operating-system secure storage. Missing or modified state
is treated conservatively. Attempts 6–8 receive increasing short delays; later
attempts receive exponentially increasing delays capped at 15 minutes. At the
recovery threshold, primary entry pauses but recovery/device methods remain; data
is not automatically erased.

Device quick unlock uses `local_auth`, which returns only success or failure, and
an OS-secure-storage-protected ledger-key copy. Secure-storage loss or
invalidation disables quick unlock and falls back to the primary credential or
recovery key. Hardware-backed, authentication-bound key semantics differ by OS;
the current wrapper must not be described as hardware-bound on every platform.

## Recovery and backup

The recovery key is 128 random bits rendered as eight four-character groups. It
is shown only during setup or deliberate regeneration. Its Argon2id/AES-GCM
wrapper is stored; the recovery key itself is not. Regeneration atomically
replaces the local wrapper. It does not revoke copies of old wrappers already
stored in backups: an old backup still needs its original recovery key. A local recovery document
contains only the app name, key, creation date, ledger ID, instructions, and a
warning.

Production backup paths now use `justnumbers-encrypted-backup-v3`. The encrypted
envelope carries the recovery-wrapped ledger key and its Argon2id parameters,
never the plaintext recovery key or PIN. AES-256-GCM authenticates the snapshot
and all versioned header fields, including the recovery wrapper. KDF resources
are bounded before processing imported files; backup files are limited to 64 MiB.
The backup encryption key is domain-separated from the ledger key.

A fresh installation offers Restore a backup before opening a ledger. A v3
backup plus its original recovery key is sufficient without the original PIN,
security.json or OS secret store. The user chooses a new lock and receives a new
recovery key. Fresh restore does not overwrite an existing installation. Existing
users can unlock with their recovery key, then restore in Settings. A damaged
database that cannot open must be kept for repair or recovered on a fresh
installation; there is no automatic destructive replacement.

Fresh restore stages only the authenticated encrypted envelope, persists the new
wrappers, then imports financial records transactionally. An encrypted database
completion marker commits with the import so reopening can resume without
re-importing. The staged file is removed after commit. Security and backup writes
use serialized `.part`/`.previous` sibling rotation; missing main configuration
recovers only its validated exact sibling. Corrupt main configuration fails
closed. Setup is forbidden when unresolved local ledger files already exist.
These tests model interruption boundaries, not arbitrary disk/power failures.

Snapshots are read in one database transaction. In-place restore authenticates
the preview again, rejects changed files, and first writes an authenticated safety
backup. Restored records are new local edits with merged/incremented vectors and
monotonic journal counters; current-only records become tombstones. Local device
identity, trust/revocations, replay history, and checkpoints are never restored
from backup. Fresh installations get a new identity and must pair again. Conflicts
with edits made independently on another device still need user resolution.

Older v2 backups remain readable with the original unlocked ledger key, but
cannot provide independent fresh-install recovery. Create a new v3 backup after
saving your recovery key. Changing a recovery key cannot revoke an already-copied
backup or ledger key. Store each backup's corresponding key separately and safely.

## Privacy and lifecycle

- Meaningful pointer or keyboard interaction resets inactivity; animations,
  polling, sync, and timers do not.
- Ordinary desktop focus changes start the configured auto-lock grace period
  without replacing the visible app with a fake screenshot shield. Hidden,
  paused, minimized, and detached states still cover financial content before
  lock policy evaluation.
- Screen capture protection is enabled by default and can be changed under
  Settings > App lock. Windows uses `WDA_EXCLUDEFROMCAPTURE`; Android toggles
  `FLAG_SECURE`. Both are applied before the first visible frame.
- iOS observes active recording, mirroring, and screen sharing and covers every
  app window while capture is active. iOS does not provide an equivalent API for
  reliably blocking still screenshots; the app states this limitation.
- Native capture controls are defense in depth, not DRM. They cannot stop a
  physical camera, a compromised operating system, or every third-party capture
  implementation.
- Lock Now is available globally and from Security settings.
- Recovery and credential fields disable autofill suggestions; recovery copying
  requires an explicit clipboard warning.

Notification financial content is not currently implemented elsewhere in the
product. Reminders use generic text by default and never include
amounts. Turning on names stores them in the operating system's notification
schedule, outside the encrypted ledger.

## Threat model

| Threat | Intended protection | Important limitation |
|---|---|---|
| Casual UI access | Lock screen, delays, privacy shield | An already-unlocked session is accessible until its policy locks |
| Copied database / stolen locked device | SQLCipher random key; Argon2id-wrapped key | Weak PINs remain guessable; UI warns but allows them |
| Offline credential brute force | Argon2id, unique salt, 64/32 MiB policy | Managed-runtime and device performance vary |
| Backup theft | Authenticated encrypted envelope, recovery wrapping, ledger binding | Possession of backup plus its matching recovery key grants access |
| Lost recovery document | Regenerate the local recovery wrapper | Old backups and copies of wrappers remain usable with their old keys |
| Secure-storage/biometric invalidation | Primary and recovery fallback | Quick wrapper hardware binding varies by platform |
| Untrusted/revoked paired device | Existing sync trust and revocation checks | Trusted-device **recovery authorization is not implemented yet** |
| Debug/crash-log leakage | No secret/financial logging; SQLCipher log disabled | OS crash dumps may capture process memory |
| Malicious same-user process | At-rest encryption while closed | Same-user malware may observe input or an unlocked process |
| Fully compromised OS | No claimed protection | OS/admin/malware can capture keys and UI after unlock |

Memory cannot be perfectly erased in Dart's managed runtime. Mutable byte arrays
are overwritten where practical, decrypted database access is closed on lock,
and no secrets are intentionally logged. Immutable credential strings may remain
until garbage collection.

## Stabilization transport verification

The [Phase 3 record](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_3.md) documents
transcript-bound pairing approvals, bounded frames/files, authenticated sender
binding and network shutdown before storage closes on lock. New QR pairing
requires confirmation version 2 on both devices. Existing trusted keys remain
compatible. Tests use real loopback endpoints, not physical device Wi-Fi.

Phase 5 distinguishes requested capture protection from OS accepted, unavailable
and failed responses; resume retries it. OS acceptance remains best-effort and
does not prove every screenshot method is blocked. Native session/power behavior
still needs device verification.

Reports/recovery exports require a plaintext warning confirmation. Reports escape
CSV formula prefixes while retaining numeric amounts. Shared save handling passes
bytes to mobile providers and uses guarded, recoverable desktop replacement.
Locking cannot recall copies already handed to a native provider or committed to
disk. Mutable transfer buffers are cleared afterward, but managed strings cannot
be reliably erased. See STABILIZATION_PHASE_5.md for tested boundaries.

Phase 6 adds Android OS-backup/device-transfer exclusions, iOS directory exclusion
and device-only keychain policy, and native Windows session/power notifications.
The Android packaged manifest and mocked native contracts are verified; iOS
implementation, real OS backup/restore and Windows suspend/capture timing still
need physical-device acceptance. Existing OS backups cannot be recalled.
General security-operation serialization and complete file-operation/cancellation/
key-copy cleanup remain outstanding. See STABILIZATION_PHASE_6.md for boundaries.

## Historical security implementation phases and verification

These original feature phases are distinct from the 2026 stabilization phases.
See [Stabilization Phase 2](C:/MyApps/JustNumbers/.docs/STABILIZATION_PHASE_2.md)
for current recovery verification and remaining limits.

### Phase 1 — completed for current targets

- Random ledger key, SQLCipher database, safe plaintext migration
- PIN/passphrase setup and Argon2id wrappers
- Lock/unlock, Lock Now, interaction-based automatic lock

### Phase 2 — implemented, device validation pending

- OS authentication quick unlock and secure-storage fallback
- Native/Flutter mobile privacy shields
- Configurable native screen-capture protection on Windows and Android, plus
  iOS recording/mirroring protection
- Lifecycle/background locking and progressive persistent delays
- Windows build and Android APK build pass

Native sleep/session transitions and biometric invalidation still require real
Windows and Android device test matrices. Linux system authentication is not yet
implemented.

### Phase 3 — implemented, print UX pending

- Recovery generation, confirmation, unlock, test, regeneration/revocation
- Local exportable recovery text document

Printing uses the operating system after export; there is no dedicated print
dialog yet.

### Phase 4 — partial

- Local security log, advanced per-device lock settings, encrypted backup and
  safety-restore integration
- Trusted-device recovery protocol: **not implemented**
- Fresh-install encrypted-backup recovery: implemented during stabilization Phase 2; native mobile/device verification pending
- Optional destructive wipe-after-failures: intentionally absent and disabled

### Phase 5 — partial

- This threat model, library/API review, automated crypto/migration/backup tests,
  Windows and Android builds
- Pending: external audit, penetration testing, macOS/Linux/iOS builds, real
  supported-device testing, OS-session-lock tests, and secure-storage key-
  invalidation tests

The feature must not be called production-ready until those pending tests and
the remaining stabilization and supported-device verification work is complete.
