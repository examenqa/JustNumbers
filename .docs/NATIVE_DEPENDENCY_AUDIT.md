# Native dependency follow-up — 19 September 2026

> Historical report. The SDK/encryption versions and upgrade blockers below
> describe the earlier pass. The [coordinated upgrade](C:/MyApps/JustNumbers/.docs/TOOLCHAIN_ENCRYPTION_UPGRADE.md)
> supersedes them with Flutter 3.47.2, SQLCipher 4.19.0 and OpenSSL 3.6.4.
> Machine-readable inventory/advisory files are refreshed in place; consult
> their timestamps and the upgrade report for current verification.

## Result and release status

This is a **partial native audit with compatible fixes**, not a security clearance.
The pinned Flutter SDK remains 3.44.8 / Dart 3.12.2. No SDK pins were overridden,
user ledger was opened, or signing/publishing configuration was supplied.

| Component | Before | Resolved now | Reason / scope |
| --- | --- | --- | --- |
| file_picker | 10.3.10 | 11.0.3 | Android provider-path validation; remove Tika; migrate app calls to static API |
| flutter_secure_storage | 10.3.1 | 10.3.4 | Android key-migration/concurrent-instance fixes within the 10.x migration line |
| mobile_scanner | 7.4.0 | 7.4.2 | Native lifecycle/orientation fixes |
| sqlite3 | 3.5.0 | 3.5.2 | Compatible native asset update |
| Host SQLCipher | 4.17.0 | 4.18.0 community | Verified through the loaded native engine |
| Host SQLite | 3.53.3 | 3.53.4 | Verified through the loaded native engine |
| Host OpenSSL | 3.6.2 | 3.6.3 (9 June 2026) | Verified provider metadata; newer fixes still outstanding |

The [file-picker changelog](https://pub.dev/packages/file_picker/changelog)
identifies the Android path-traversal correction in 11.0.2 and Tika removal in
11.0.3. Production backup, recovery, reports and sync-file calls now use an
app-owned injectable gateway around the 11.x API. The
[scanner changelog](https://pub.dev/packages/mobile_scanner/changelog) records the
lifecycle/orientation changes. Secure-storage 10.3.2–10.3.4 release notes in the
resolved package describe the Android fixes; this does not upgrade the separately
resolved Windows secure-storage plugin (still 4.1.0) or establish keystore migration
acceptance on real devices.

## Evidence and advisory coverage

- `android-native-inventory-baseline.json`: 100 resolved Maven modules.
- `android-native-inventory.json`: 97 modules, 94 external artifact fingerprints
  from `debugRuntimeClasspath`; Tika is absent. Tink Android remains 1.21.0,
  Gson 2.13.2 and Camera core 1.6.1.
- `dependency-advisories-baseline.json`: 210 public package/version queries,
  no OSV matches. `dependency-advisories.json`: 207 queries (97 Maven and 110
  hosted Dart packages), no matches at the recorded timestamp.
- `release-inventory.json`: locked Dart packages, host database/provider versions,
  build inputs and artifact SHA-256 values. SDK packages are not queried as Pub
  packages.
- `test/fixtures/sqlcipher-4.17.0.sqlite`: synthetic old-engine encrypted fixture.
  The new regression test opens it, writes, checks integrity, closes and reopens
  a temporary copy. It is publicly keyed and contains no financial data.

OSV receives only public coordinates and versions. **No matches does not mean
no vulnerabilities**: the file-picker fix and the C-library issues below show
why upstream review is necessary. This is not a full CycloneDX/SPDX SBOM. Native
C/C++ internals, Flutter engine internals, unresolved CocoaPods/Apple frameworks,
release-only Gradle variants and physical-device provider versions are not
cleared by the Maven/Pub scan.

## Open security/toolchain items

### SQLCipher 4.19.0 upgrade — open

The [upstream 4.19.0 advisory](https://www.zetetic.net/blog/2026/09/08/sqlcipher-4.19.0-release/)
fixes two low-risk issues affecting 4.18.0 and earlier: unsafe schema-alias quoting
in `sqlcipher_export`, and invalid `hexkey` URI handling that can create an
unencrypted new database. Upstream assigns each a CVSS 4.0 score of 2.1.

Source-based reachability assessment, **not proof of absence**: this app's
`database_encryption.dart` uses the fixed `encrypted` export alias, escapes the
attached path, and supplies a raw key through `PRAGMA key`, not a `hexkey` URI.
No attacker-selected alias is exposed by that migration path. The vulnerable
library version nevertheless remains bundled and should be upgraded.

The [Dart sqlite3 changelog](https://pub.dev/packages/sqlite3/changelog) maps
3.6.0 to SQLCipher 4.19.0. A local resolution attempt failed because:

```
Flutter 3.44.8 -> meta 1.18.0 (SDK pin)
sqlite3 >=3.6.0 -> hooks ^2.2.0 -> record_use ^1.0.0 -> meta ^1.19.0
```

Retained the compatible 3.5.2 lock instead of overriding SDK constraints. The next
step is a separately staged Flutter/Dart/plugin migration (or a reviewed upstream
backport), followed by old-encrypted-file, recovery, native builds and device tests.

### OpenSSL provider update — open

The loaded host provider is OpenSSL 3.6.3. The
[OpenSSL 3.6 advisory list](https://www.openssl-library.org/news/vulnerabilities-3.6/)
contains later fixes in 3.6.4, including CVE-2026-63072 (CMS key-unwrapping heap
overflow) and CVE-2026-75803 (empty-ciphertext AEAD verification). Their version
ranges include 3.6.3. These are examples, not an exhaustive CVE manifest.
This application does not expose CMS or the named OpenSSL AEAD APIs through its
Dart application interface, but binary-wide reachability has not been proven.
Do not treat the provider upgrade to 3.6.3 as complete advisory remediation.
Update and verify the provider delivered by the eventual SQLCipher native asset
on every target; do not infer its version from another vendor's binary matrix.

### Android Kotlin migration — compatibility bridge retained

Flutter 3.44's build-file detection and file_picker 11's AGP-major check disagree
when built-in Kotlin is disabled. A project-local, file-picker-only bridge applies
KGP and Java-compatible JVM target 17. It does not patch the shared pub cache.
The scanner compiles with its own compatibility path. `android.builtInKotlin=false`
and `android.newDsl=false` remain in place. Enabling built-in Kotlin under this
SDK failed during plugin configuration and was reverted.

[Flutter's migration documentation](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin)
describes built-in support with newer Flutter versions after all plugins migrate.
The forward-looking KGP warning, Java native-access warning and SDK XML tooling
warning remain; no Gradle 10 readiness is claimed.

## Reproduce

Run from the project root with the pinned Flutter SDK:

```powershell
./tool/verify_release.ps1 -FlutterSdk 'C:/dev/flutter'
# From android/, with JAVA_HOME set to the installed JDK:
./gradlew.bat --init-script ../tool/native_inventory.gradle :app:justNumbersNativeInventory --console=plain
# Back at the project root; sends public dependency coordinates to OSV:
./tool/audit_dependencies.ps1
```

Full local gate output: `native-performance-release-gate.log`. Physical-device
file picker, biometrics, secure-storage migration, pairing and interruption tests,
Apple builds, external security review and owned signing remain separate gates.

Re-verified 20 September 2026 after the interruption: clean analysis, all 215
tests, Windows release, Android debug and unsigned Windows packaging passed.
An additional Android `--rerun-tasks` build executed all 188 tasks successfully,
including file-picker and scanner Kotlin compilation; evidence is in
`native-upgrade-android-rerun.log`. The native inventory, public-package advisory
check and final artifact hashes were refreshed afterward.

A separate read-only scoped code review found no actionable regression in this
follow-up's calculations, paging, backup preflight, picker migration or Kotlin
bridge. It explicitly excluded the documented open native security, scale,
physical-device and release gates from any completion claim.
