# Coordinated Flutter/encryption upgrade — 20–21 September 2026

## Scope

Approved bounded migration: install Flutter 3.47.2 separately, update the native
encryption dependency, preserve existing encrypted databases and recovery files,
and verify Windows/Android without signing or publishing. Large-ledger memory,
chunked backup and sync changes are a separate architectural follow-up.

No real ledger was read or changed. No application Git repository, CI, Linear
project or signing identity was created. The SDK itself is an official Flutter
Git checkout; it is not the application's source repository.

## Isolated toolchain

- SDK: `C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2`.
- Official repository: `https://github.com/flutter/flutter.git`, tag `3.47.2`.
- Framework commit: `d3b14c876900e553bc736ca19295fc09e3853e8e`.
- Engine commit: `a804b261645ef8c13eb3d5c44a5c2fb0340c5539`.
- Dart: 3.13.2. Framework channel: stable.
- The shared `C:/dev/flutter` SDK remains unchanged.
- `.toolchains/` is excluded from source control and Dart analysis. Configure
  IDEs to use this workspace SDK; the global `flutter` command can still resolve
  to the old installation. Do not use that old SDK for this checkout.

The official Windows release manifest returned `NoSuchKey`. Installation instead
used the verified official Git tag and that tag's own PowerShell engine/Dart
bootstrap scripts. The Flutter tool snapshot was generated with its bundled Dart
runtime. No SDK source code or dependency constraint was patched or overridden.
The isolated SDK's `stable` branch tracks `origin/stable` for Flutter channel
inspection, while its HEAD stays at the pinned tag. Do not run an unreviewed
`flutter upgrade`; the local gate rejects a different toolchain revision.

## Dependency changes

| Package | Previous | New resolved version |
| --- | --- | --- |
| sqlite3 | 3.5.2 | 3.6.0 |
| hooks | 2.0.2 | 2.2.0 |
| record_use | 0.6.0 | 1.1.1 |
| meta | 1.18.0 | 1.19.0 |
| matcher | 0.12.19 | 0.12.20 |
| test_api | 0.7.11 | 0.7.12 |
| vector_math | 2.2.0 | 2.4.3 |

The application requires Dart `^3.13.2` and Flutter `>=3.47.2`; the exact verified
SDK is in `toolchain.lock.json`. Other app/plugin dependency lines were retained.
No database schema, backup format or sync protocol changed in this migration.

## Acceptance checks

`test/native_crypto_release_test.dart` checks the actual loaded native library,
not just the declared package version. Both new checks were run against the old
engine first and failed for the intended reasons: SQLCipher 4.18.0 and OpenSSL
3.6.3. Evidence: `toolchain-upgrade-security-baseline.log`.

The SQLCipher floor is 4.19.0. The reviewed OpenSSL branches require at least
3.5.8, 3.6.4 or 4.0.2 respectively. Unknown providers/branches fail for review;
these are host release checks, not proof of mobile or Apple runtime acceptance.
Floors reflect the reviewed advisories, not a promise that future disclosures
cannot affect these versions. Sources:
[SQLCipher 4.19.0 advisory](https://www.zetetic.net/blog/2026/09/08/sqlcipher-4.19.0-release/)
and [OpenSSL 3.6 advisories](https://www.openssl-library.org/news/vulnerabilities-3.6/).

The targeted 17-test run passed, including the old SQLCipher 4.17.0 file,
write/reopen, wrong-key rejection, fresh recovery and legacy backup behavior.
Evidence: `toolchain-upgrade-compatibility.log`.

## Completed local verification — 21 September 2026

The resumed full release gate exited successfully: locked dependency resolution,
clean analysis, **217 tests passed**, Windows release, Android debug and clean
unsigned Windows ZIP. Evidence: `toolchain-upgrade-release-gate.log`.
The fresh release inventory records 114 Dart packages and 17 artifact hashes;
all 17 artifact hashes were independently recomputed and matched.

The actual host engine reports SQLCipher **4.19.0 community**, SQLite **3.53.4**,
and **OpenSSL 3.6.4 25 Aug 2026**. Static inspection of all three SQLCipher
libraries in the newly built APK found the same SQLCipher/OpenSSL version markers:

| APK library | Bytes | SHA-256 |
| --- | ---: | --- |
| `lib/arm64-v8a/libsqlcipher.so` | 5084288 | `e8047b36207b17fcadb1b46eddb7755a25541c3ac9e8efbd3d46b665c8d78246` |
| `lib/armeabi-v7a/libsqlcipher.so` | 4097888 | `f618de2dbbf7455b05189959d70aa47fcd841b9656de4413a48bbe0631d9ff5d` |
| `lib/x86_64/libsqlcipher.so` | 5943232 | `473581aa5473627f2de9274b1602969787e1a2f46f805ace10a048bf3556d8a9` |

APK inspection is static evidence, not a physical-device runtime test.

The Android native inventory refresh succeeded: **97 Maven modules / 94
artifacts** (`android-native-inventory.json` and
`toolchain-upgrade-native-inventory.log`). The OSV refresh checked **207 public
package versions with zero matches** (`dependency-advisories.json`, checked
2026-09-21T03:01:05Z), including all seven upgraded Dart packages. Only public
package coordinates and versions were sent. This does not cover all native C/C++
internals, Apple dependency graphs, unknown vulnerabilities or device behavior.
The previous usage-limit interruption no longer blocks these checks.

The optional `verify_stabilization.ps1 -Suite all` runner also had an existing
variable typo: it referenced `$taskFlutter` instead of `$taskFlutterTool`.
Before the fix, the actual command passed analysis then exited 1 with
"The variable '$taskFlutter' cannot be retrieved because it has not been set."
The one-token correction uses the same initialized snapshot path as its other
branches. Verification evidence is retained in
`toolchain-upgrade-runner-red.log` (analysis output; the terminating error was
returned by the shell) and `toolchain-upgrade-runner-green.log`. The corrected
command completed with analysis exit 0 and all 217 tests passing (exit 0).
The one-token fix and updated handoff documents also received read-only review
with no additional findings.

Passing runs are not warning-free: tests emit Drift's debug multi-database
warning, and Android builds retain native-access, Kotlin/plugin-migration and
SDK XML warnings. These were not suppressed or converted into acceptance claims
for device behavior or future toolchains.

## Visual baseline review

The first full run had 212 passing tests and five failing golden-test cases,
covering six images. Differences were 0.07–0.34% of pixels. The old masters, new
renders and all six isolated diffs were visually inspected: differences were
confined to rounded border/corner rendering. No application UI code changed;
text, financial values and layout positions remained unchanged in those diffs.

The six baselines were refreshed with the new SDK, without weakening pixel
comparison tolerances. Old images are retained in
`toolchain-upgrade-golden-baseline/`. The 13 design-preview tests then passed.
The subsequent unfiltered suite passed all 217 tests. Evidence:
`toolchain-upgrade-goldens.log` and `toolchain-upgrade-release-gate.log`.

A Windows build attempted concurrently with golden tests encountered a locked
`sqlcipher.dll`. Verification was rerun sequentially; native tests and desktop
builds must not run concurrently against the same generated asset directory.

## Local commands

Run from the project root:

```powershell
./tool/verify_release.ps1 -FlutterSdk 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'
```

For direct Flutter commands without changing global PATH:

```powershell
$taskSdk = 'C:/MyApps/JustNumbers/.toolchains/flutter-3.47.2'
$taskDart = "$taskSdk/bin/cache/dart-sdk/bin/dart.exe"
$taskFlutter = "$taskSdk/bin/cache/flutter_tools.snapshot"
& $taskDart $taskFlutter run -d windows
```

The previous unsigned Windows package is preserved as
`build/packages/JustNumbers-pre-flutter-3.47-windows-unsigned.zip`. It is a rollback
artifact, not the recommended release; it still contains the old native libraries.

## Remaining scope

Independent read-only review found no critical defects and approved local handoff
subject to the repeated gate passing (now completed). It identified these
explicit follow-ups, not grounds to claim production security clearance:

- **Required before 1 November 2026:** move the bundled provider to a supported
  OpenSSL branch, or establish a reviewed supported provider build. OpenSSL 3.6
  support ends on that date according to the
  [official lifecycle](https://openssl-library.org/roadmap/). Static version-floor
  tests do not enforce support expiry or detect future advisories. Recheck
  advisories and support status before any distribution. This is a documented
  deadline, not an automated reminder or scheduled update.
- Minor gate hardening: require explicit review of a future SQLCipher major
  rather than accepting every major above 4, and explicitly compare
  `engineRevision` in the toolchain lock. The current framework pin resolves to
  the documented engine, and the current SQLCipher 4.19.0 is unaffected.

The staged Kotlin compatibility bridge is retained for the current plugin set;
there is no claim of completed built-in-Kotlin/Gradle-10 migration. Native device
tests, Apple builds/provider review, external security review, signing and release
acceptance remain separate requirements. Large-ledger limits are unchanged; see
[the performance report](C:/MyApps/JustNumbers/.docs/LARGE_LEDGER_PERFORMANCE.md).
