# JustNumbers direct synchronization protocol v1

Status: implemented v1 core for Windows and Android, with explicitly listed follow-up hardening and model extensions. The protocol is transport-independent and uses no vendor relay or cloud service.

## Scope and guarantees

JustNumbers transfers source ledger records only between devices explicitly paired by the user. Application payloads are encrypted before they reach a local network, hotspot, Bluetooth-assisted discovery channel, removable drive, or cable workflow. The application does not run a central service and does not contact an analytics, account, or relay endpoint.

Network observers may still learn ordinary connection metadata such as local IP addresses, timing, and transfer sizes. The protocol does not claim to hide this metadata.

Supported v1 transports:

1. Temporary TCP sessions on the same Wi-Fi or personal hotspot, discovered by a short-lived UDP announcement.
2. QR-directed local TCP connection when discovery fails.
3. Encrypted .finance-sync request and response files.

Bluetooth and Wi-Fi Direct are discovery adapters reserved for later platform work. They must carry the same pairing and sync envelopes.

## Dataset identity

Every ledger has a random 128-bit ledger_id. Pairing and every sync envelope bind to this ID.

A device with another non-empty ledger is never merged automatically. Version 1 cancels pairing in that case. Backup-and-replace, separate profiles, and controlled cross-ledger merge are documented future workflows.

## Device identity

Each installation has a random UUID device ID, Ed25519 signing key, X25519 static key-agreement key, human-readable name and platform type, per-device monotonic sequence, and Lamport clock.

Private keys are generated with the operating-system cryptographic random source and stored with flutter_secure_storage (Windows Credential Manager / Android Keystore-backed storage). Only public keys enter SQLite and pairing messages. Keys and plaintext financial payloads are never logged.

## Pairing (confirmation version 2)

Pairing requires both devices:

1. Host opens a temporary local TCP listener and displays a QR payload.
2. QR contains protocol version, ledger ID, device ID/name/type, endpoint, expiry, random nonce, Ed25519 public key, static X25519 public key, and ephemeral X25519 public key.
3. Scanner validates structure/expiry, creates its own nonce and ephemeral key, and sends a signed pairing response.
4. Both derive a secret from the ephemeral X25519 exchange and canonical transcript.
5. Both display the same six-digit value derived with HMAC-SHA256.
6. The user confirms on both devices. The joiner's signed decision and host's
   signed completion bind to the hash of the exact offer/response transcript.
   One immutable candidate is permitted per offer; extra messages abort.
7. Each stores the approved identity as trusted. The joiner adopts the ledger
   only inside its final transaction, after rechecking emptiness and revocation.

Both devices must be updated for new pairing; old confirmation offers are rejected.
Existing trusted keys and version 1 sync envelopes remain compatible. Lost final
acknowledgement delivery can leave one-sided approved trust; retry with the same
identity. This is not a distributed atomic commit.

A mismatch aborts and destroys pending ephemeral keys. The six-digit value is only a human comparison value and is never used as an encryption key.

## Session cryptography

Trusted network sessions use fresh signed X25519 ephemeral keys. HKDF-SHA256
derives the AES-256-GCM session key from the shared secret and challenge nonce
with a fixed protocol context. The canonical handshake transcript is AEAD
associated data. The bounded v1 exchange carries one authenticated request and
one authenticated response, each with a fresh encryption nonce. The inner signed
envelope additionally binds source, destination, ledger and recorded session ID.

Receivers verify the trusted handshake, authenticate/decrypt the transport and
inner envelope, then validate parsed batch identity, sequence and record data
before mutation. Trust and active-session state are rechecked at apply time.
Random session IDs are recorded to reject replay. Fresh ephemeral keys provide
forward secrecy for network sessions.

## Encrypted sync files

Extension: .finance-sync.

The outer JSON envelope contains only format/schema versions, source and intended destination device IDs, ledger ID, random session ID, export timestamp, sender ephemeral X25519 public key, nonce, ciphertext/tag, Ed25519 signature, and optional non-sensitive device names.

The payload uses AES-256-GCM with a key derived from the sender ephemeral key and recipient static X25519 public key. The signature covers the canonical header, nonce, and ciphertext. Files for another ledger/destination, unknown/revoked sender, unsupported schema, invalid signature/tag, or processed session are rejected before mutation.

Static recipient key compromise can expose old file envelopes retained by an attacker; file v1 therefore does not claim full forward secrecy. Network sessions use two ephemeral keys and do provide forward secrecy.

## Change journal and ordering

Financial record schema 4 stores each repayment's loan link and principal/interest
allocation on its transaction. Outstanding principal is derived from the opening
loan balance and posted linked payments, not replicated as payment-driven loan
edits. All participating devices must support schema 4. Older schema 2/3 data
remains readable by the updated application.

Recurring occurrences have deterministic series/instant IDs and deterministic
initial versions. Identical independent generation deduplicates; later explicit
confirmation dominates untouched pending state. Progress-only template updates
merge when all configuration matches. Conflicting user decisions remain conflicts.

Database replacement is never used as routine synchronization. Every user mutation writes a journal row in the same SQLite transaction as the record with local sequence, Lamport clock, record type/UUID, operation, schema, version vector, base/content hashes, changed fields, and canonical payload.

Each record stores its version vector, schema version, and content hash. A peer checkpoint records the highest mutually acknowledged sequence. Incremental exports contain only later changes and retained tombstones.

Wall-clock timestamps are display metadata only. Version-vector dominance determines ordering; Lamport/device ID provides deterministic processing order, not silent conflict resolution.

## Merge and conflicts

- Remote vector dominates local: apply remote.
- Local vector dominates or equals remote: ignore as already known.
- Concurrent versions: preserve both payloads in sync_conflicts and keep the last locally confirmed version in balances and reports.

The Sync screen shows the record type and differing fields. Version 1 provides Keep local, Keep remote, and Resolve later. Either explicit choice merges both version vectors, increments the resolver device, hashes the result, and journals a new dominating version. Proven field-level automatic merge, manual per-field editing, and Keep both are deferred rather than implemented unsafely.

## Applying a batch

1. Authenticate and decrypt the complete envelope.
2. Validate ledger, schema, trust, revocation, replay, record hashes, references, and checkpoint.
3. Create and verify a local safety backup for a large or first sync.
4. Start one SQLite transaction.
5. Apply dominated records, tombstones, safe merges, and preserve conflicts.
6. Record receipt, peer checkpoint, and history.
7. Commit and recompute balances/reports.
8. Return an authenticated acknowledgement.

Any exception rolls back the transaction. The acknowledgement advances the sender checkpoint only after receiver commit.

## Tombstones

Deletions are journaled and synchronized. Version 1 retains tombstones indefinitely, which is conservative and prevents deletion resurrection. A future garbage collector may remove only tombstones acknowledged by every non-revoked peer after a documented retention period. The existing safety-backup workflow provides current recovery.

## Settings classification

Safe global settings: primary currency, category ordering/visibility, dashboard section visibility.

Device-local settings: window geometry, theme when device-specific, notification permission/time, backup folder, biometric/application-lock material, discovery preference, and automatic-sync toggle. Device-local settings never enter the journal.

## Service lifetime and permissions

With automatic sync on, discovery/listeners run while the ledger is open and
unlocked. With it off, they run only while the Sync screen is open. Individual sessions close
after completion, cancellation or timeout. Locking closes active
network connections; storage shutdown waits for tracked network tasks. Automatic
sync is off by default. Handshake/pairing frames are limited to 16 KiB, LAN payloads
and sync files to 16 MiB, and accepted LAN connections to four. LAN operations have
30-second read/write deadlines; pairing expires after three minutes.

Android declares network access needed for local sockets. Camera access is requested only when Scan QR is selected. Nearby, Bluetooth, and location permissions are not requested by v1; future adapters must explain and request them at activation time.

## Recovery

Before first or large sync, create and authenticate an encrypted local safety
backup. A failed apply leaves that batch uncommitted. A lost response after remote
commit can be retried idempotently. Users can retry, import a response file, revoke
a peer, or restore the safety backup.

## Known limitations

- Live Bluetooth discovery and Wi-Fi Direct are not part of v1.
- Background sync is not implemented. Optional nearby automatic sync is scoped
  to an open, unlocked ledger. It turns on after the first pairing unless a
  choice was already made.
- iOS/macOS runners share the Dart protocol but are not compiled on Windows.
- SQLCipher and independently recoverable encrypted application backups are
  implemented. Safety backups are authenticated encrypted envelopes. Remaining
  hardening and native acceptance limits are tracked in the stabilization records.
- The current finance schema synchronizes accounts, categories, transactions
  (including linked repayment allocations), splits, recurring templates, loans,
  goals and budgets. Phase 4 implements new-occurrence deduplication and linked
  payment reconciliation; ambiguous historical unlinked data is not reconstructed.
- Conflict v1 supports Keep local, Keep remote, and Resolve later; manual per-field merge and Keep both are follow-up UI work.
- File transport cannot provide full forward secrecy against later compromise of a recipient static key.

