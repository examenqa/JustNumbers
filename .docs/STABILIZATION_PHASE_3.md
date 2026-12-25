# Stabilization Phase 3 — pairing and sync transport

Implemented: 19 September 2026. This phase repairs F05, F06 and F14, adds
transport/input/shutdown hardening for F19, and repairs the sync-file portions
of F07/F21. It does not close every finding in the original review.

## Changes

- LAN connections now use one framed reader across handshake and payload. Raw
  input is bounded before UTF-8/JSON decoding, including newline-free input.
  Fragmented and coalesced packets work without resubscribing to the socket.
- Pairing binds the displayed immutable candidate, signed approvals and signed
  completion to one transcript. Replacing a candidate, changing the transcript,
  unsigned/out-of-order approval, expiry and revocation abort pairing.
- Joining does not adopt the host's ledger until approval succeeds. Financial
  rows, goals/budgets, tombstones and existing trust prevent switching a nonempty
  ledger. Eligibility and trust are checked again at commit, including data added
  while the confirmation dialog was open. Seed categories are excluded.
- LAN handshake identity, signed envelope sender and decrypted batch sender must
  agree. File import also binds its decrypted sender to the signed envelope.
- Services close active sockets and drain their network operations before the
  application closes storage. Production lock changes state immediately; shared
  shutdown futures ensure repeated close calls await the same cleanup.
- Limits: 16 KiB pairing/handshake frames, 16 MiB LAN payload frames and sync
  files, four accepted LAN connections, 30-second default LAN reads/writes and
  three-minute pairing offers. Discovery hints are bounded and displayed using
  the stored trusted name. No chunked transfer for larger ledgers is implemented.
- Sync-file import checks file length and bounds the stream while reading.
  Mobile sync export supplies bytes to the native picker. Desktop sync export
  uses recoverable sibling rotation instead of delete-before-rename.
- Concurrent identity initialization uses one serialized operation per secret
  store. Production backups use the current logical ledger ID after pairing;
  existing installation key-wrapping metadata is not rewritten by pairing.

## Compatibility and failure behavior

New pairing uses confirmation version 2. Update both devices before generating
new pairing QR codes; old offers are rejected. Previously trusted public keys,
LAN sync envelope version 1 and encrypted sync-file formats remain supported.

If delivery of the final pairing acknowledgement fails after the host commits,
only the host may have stored the approved peer. Two independent devices cannot
commit atomically. Retry pairing with the same identity and compare codes again;
the host cannot silently replace that identity's keys or revive a revoked peer.

Each installation retains its own encryption/wrapping keys even after joining a
shared logical ledger. The backup's logical ID follows the snapshot, while the
embedded recovery wrapper remains unchanged. A real-wrapper recovery test checks
that the matching recovery key still recovers the backup after logical adoption.

## Verification

- Static analysis: no issues.
- Baseline lane: **126 passed**, exit 0.
- Windows release rebuild: passed. Keep the entire
  `build/windows/x64/runner/Release` folder together, not just `justnumbers.exe`.
- Android debug APK rebuild: passed (`build/app/outputs/flutter-apk/app-debug.apk`).
  Gradle emitted the existing plugin Kotlin migration and SDK XML warnings plus
  a Java native-access warning. This is a debug build, not a signed release.
- Full test suite: **126 passed, 8 failed**, exit 1. Remaining failures are
  F08/F09/F10/F11/F16/F17/F18/F22; none are skipped or marked expected-success.
- F05 and F14 retain their original desired-behavior assertions and now run in
  the ordinary baseline. The compatibility review runner includes both.
- 32 new tests cover real loopback pairing endpoints, actual LAN client/server
  round trips, fragmented packets, lost responses after commit, retries,
  revocation, invalid/oversized/stalled input, session teardown, production lock
  ordering, authenticated file import/replay, logical backup ID and identity races.
- Test data uses isolated in-memory databases, synthetic keys and temporary
  directories. No actual ledger, secure-storage identity or GitHub access used.

Full-suite evidence: `.docs/phase3-test-results.log`.

## Remaining acceptance work

- Physical Windows/Android Wi-Fi discovery, firewall behavior, QR camera,
  native mobile pickers and iOS builds still require device testing. Loopback
  tests are not a substitute for that matrix.
- F19 is not claimed fully closed: cancellation across all native file-picker,
  backup and security operations, copied-key erasure, and lock/revoke during
  every operation boundary need further security-lifecycle work. File imports
  have session/transaction guards but are not registered as drained network tasks.
- F07/F21 remain open for other export paths and native provider verification.
  Android OS-backup policy (F13), capture enforcement reporting (F23) and general
  security mutation serialization (F24) are also outstanding.
- Dart cannot guarantee erasure of every managed-memory copy. Large-ledger
  performance, backup retention and external security testing remain unverified.
- Phase 4 is financial correctness: EMI reconciliation, recurring deduplication,
  category integrity, flat-rate totals, date anchors and consistent balances.
  Production page refresh/mobile layout remain Phase 5 work.

This is not a production-readiness certification.
