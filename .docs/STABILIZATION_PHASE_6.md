# Stabilization Phase 6 — local release and platform hardening

Implemented and locally verified: 19 September 2026.
No Git repository, GitHub, Linear, organization access, real-ledger mutation,
signing identity creation, or publication was performed. User/device acceptance
remains deferred. This closes the locally executable release-hardening work,
not the full production-release acceptance checklist.

## Changes

### Platform privacy and configuration

- **F12:** repaired the three malformed iOS scene dictionaries. Usage-description
  keys remain at the root. Cross-platform tests validate dictionary pairing,
  duplicate keys and required usage descriptions. `plutil`, Xcode build and iOS
  runtime acceptance still require a Mac/device.
- **F13:** Android explicitly disables OS backup and excludes every supported
  app storage domain from legacy backup, cloud backup and Android device transfer.
  The built debug APK and merged manifest contain the exclusions. This does not
  disable JustNumbers' explicit encrypted export or trusted-device LAN sync.
  The policy follows [Android's backup documentation](https://developer.android.com/identity/data/autobackup).
- iOS startup requests and verifies directory backup exclusion on Documents and
  Application Support before reading security metadata/opening the ledger. Failure
  leaves the application on a security error screen, without resetting its data.
  Native code uses [Apple's backup-exclusion resource value](https://developer.apple.com/documentation/foundation/urlresourcevalues/isexcludedfrombackup).
- iOS security/sync keychain writes now use non-synchronizing, unlocked-this-device
  accessibility. The startup bridge updates only six known existing app keychain
  entries in place; it neither enumerates nor exports their values. These Swift
  changes are source-implemented and Dart-contract-tested, **not device-tested**.
  This is not a universal hardware/biometric-bound storage claim.
- **F23, native bridge:** Windows registers workstation lock/disconnect and power
  suspend/resume notifications and unregisters on shutdown. Notifications reach
  the existing immediate sleep/session policy, dismiss forms and hide the ledger.
  Ordinary focus loss continues to use the configurable delay. Settings reports
  registration failure, and resume retries registration/capture protection. See
  [Windows session notifications](https://learn.microsoft.com/en-us/windows/win32/api/wtsapi32/nf-wtsapi32-wtsregistersessionnotification)
  and [power notifications](https://learn.microsoft.com/en-us/windows/win32/power/wm-powerbroadcast).
  C++ compilation and mocked native-message tests pass; physical suspend/RDP/lock
  timing and capture behavior are not certified.

### Logging, dependencies and release safeguards

- **F26:** set `cipher_log_level = NONE` before keyed access and plaintext
  migration. The prior `cipher_log = NONE` selected a filename, not a logging
  level. A wrong-key regression checks that no `NONE` file is created/appended.
  Existing historical files are preserved. The correct setting is documented in
  [SQLCipher's API reference](https://www.zetetic.net/sqlcipher/sqlcipher-api/#cipher_log_level).
- **F27, dependency cleanup:** targeted `build_daemon` update from retracted
  4.1.3 to 4.1.6. Removed unused direct archive, cupertino_icons, drift_flutter and
  flutter_riverpod dependencies, also eliminating their now-unused transitive
  packages, including the old EOL sqlite3_flutter_libs/sqlcipher_flutter_libs.
  SQLCipher continues to come from the configured sqlite3 native-asset hook;
  encryption/wrong-key/migration/backup tests still pass.
- xml and yaml, already-resolved development dependencies, are now explicitly
  declared for cross-platform configuration tests and the inventory tool.
- No broad major-version upgrade was attempted. Flutter/Gradle/plugin migration
  warnings remain and require separately tested native dependency updates.
- Android release signing no longer falls back to the debug key. Release task
  graphs fail without all signing inputs, and known debug aliases/filenames are
  rejected. Debug builds still work. Credentials can be supplied by ignored
  `android/key.properties` or the four `JUSTNUMBERS_*` environment variables in
  `android/key.properties.example`/build.gradle.kts. Real signing was not tested.
- `toolchain.lock.json` records the tested Flutter/Dart revision. The local gate
  refuses a different SDK, restores with `--enforce-lockfile`, runs full analysis
  and tests, builds Windows release/Android debug, packages Windows and records
  SHA-256 inventories. It neither installs an SDK nor publishes/signs anything.
- `tool/package_windows.ps1` packages known runtime outputs into a clean unsigned
  ZIP. An old `NONE` log found beside the Windows executable is deliberately
  excluded and left untouched. Generated data containing diagnostic/ledger files
  makes packaging fail rather than silently including them.

## Verification and evidence

- Full test suite: **196 passed, zero failures or skips**; ten new tests.
- Static analysis: clean. Approved desktop golden files are unchanged.
- Pinned local release gate: passed, including Windows release and Android debug.
- Android release dry run: expected rejection with the explicit missing-signing
  message; no release was produced. Gradle `validateSigningRelease` is not created
  without usable signing configuration, so the check uses the release task graph.
- Built APK inspection confirms `allowBackup=false` and compiled resource
  references for both backup-rule formats.
- Dart registry metadata: **114 installed packages**, none reported retracted,
  discontinued or advisory-affected in this snapshot. This is not CVE clearance.
- Recorded the resolved Android release runtime graph. Full native/CocoaPods,
  transitive binary and engine vulnerability review remains incomplete; the
  generated inventory explicitly does not claim to be a complete SBOM.
- Host native asset reports SQLite **3.53.3**, SQLCipher **4.17.0 community**.
  This host probe does not establish the version loaded by a physical phone.
- Android still emits native-access/Kotlin-plugin/AGP deprecation warnings; an
  initial build also reported the pre-existing SDK XML-version warning.

Evidence in this directory: `phase6-release-gate.log`, `phase6-platform-tests.log`,
`phase6-analyze.log`, `phase6-signing-guard.log`, `phase6-apk-manifest.log`,
`phase6-pub-outdated.json`, `phase6-android-dependencies.log`,
`phase6-dependency-update.log`, `release-inventory.json`.

Run from the workspace:

```powershell
.\tool\verify_release.ps1 -FlutterSdk 'C:\dev\flutter'
```

Use `-ChecksOnly` to omit builds/packaging/inventory. For user testing, use
`build/packages/JustNumbers-windows-unsigned.zip` (extract the whole ZIP) or
`build/app/outputs/flutter-apk/app-debug.apk`. Neither is a signed production
distribution. The ZIP excludes historical logs retained in the original build folder.

## Remaining work — do not treat this as release approval

This list records the Phase 6 handoff. The subsequent
[review closeout](C:/MyApps/JustNumbers/.docs/STABILIZATION_CLOSEOUT.md)
implements the local F19/F21/F24 items in point 3 and adds F17 installment tracking;
native/device validation and release work remain separate.

1. Actual Android backup/device-transfer and iOS exclusion/keychain migration
   tests, including lost OS-keystore recovery. The new policy cannot recall
   backups made by older versions or user-exported files copied to cloud storage.
2. Real two-device Wi-Fi/file-sync, biometrics, Windows suspend/session/capture,
   large-text/keyboard/screen-reader journeys, and macOS/iOS build acceptance.
3. Remaining F19 file-operation/key lifecycle, F21 backup retention/interruption
   coverage, and F24 security-mutation serialization/reauthentication throttling
   and persisted KDF bounds. These were not silently declared solved by passing
   release/platform tests.
4. Full native dependency/SBOM review, plugin migrations, user-owned signing,
   signed-package validation, and eventual Git/CI/Linear setup. No credentials
   need to be provided until the user elects to prepare a signed release.
