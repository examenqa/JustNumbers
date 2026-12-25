import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:yaml/yaml.dart';
import 'package:sqlite3/sqlite3.dart';

/// Local build/dependency evidence, not a complete native SBOM or CVE clearance.
Future<void> main(List<String> args) async {
  final engine = sqlite3.openInMemory();
  late final Map<String, String> databaseEngine;
  try {
    engine.execute('PRAGMA cipher_log_level = NONE');
    // Public synthetic key initializes provider metadata on this in-memory DB.
    engine.execute('PRAGMA key = "x\'${List.filled(32, '11').join()}\'"');
    databaseEngine = {
      'sqlite':
          engine.select('SELECT sqlite_version() AS version').single['version']
              as String,
      'sqlcipher': engine
          .select('PRAGMA cipher_version')
          .single
          .values
          .single
          .toString(),
      'cipherProvider': engine
          .select('PRAGMA cipher_provider')
          .single
          .values
          .single
          .toString(),
      'cipherProviderVersion': engine
          .select('PRAGMA cipher_provider_version')
          .single
          .values
          .single
          .toString(),
      'scope':
          'Host Dart native asset; mobile binaries still require device verification.',
    };
  } finally {
    engine.close();
  }
  final output = File(
    args.isEmpty ? '.docs/release-inventory.json' : args.single,
  );
  final lock = loadYaml(await File('pubspec.lock').readAsString()) as YamlMap;
  final packages = lock['packages'] as YamlMap;
  final components = <Map<String, Object?>>[];
  for (final entry in packages.entries) {
    final value = entry.value as YamlMap;
    final description = value['description'];
    components.add({
      'name': entry.key.toString(),
      'version': value['version'].toString(),
      'source': value['source'].toString(),
      'scope': value['dependency'].toString(),
      if (description is YamlMap) 'archiveSha256': description['sha256'],
    });
  }
  components.sort(
    (a, b) => (a['name'] as String).compareTo(b['name'] as String),
  );
  Future<Map<String, Object>> fingerprint(File file) async => {
    'path': file.path.replaceAll('\\', '/'),
    'bytes': await file.length(),
    'sha256': (await sha256.bind(file.openRead()).first).toString(),
  };
  final sources = <Map<String, Object>>[];
  for (final name in [
    'pubspec.yaml',
    'pubspec.lock',
    'toolchain.lock.json',
    'android/app/build.gradle.kts',
    'android/build.gradle.kts',
    'android/settings.gradle.kts',
    'android/gradle.properties',
    'android/gradle/wrapper/gradle-wrapper.properties',
  ]) {
    sources.add(await fingerprint(File(name)));
  }
  final artifacts = <Map<String, Object>>[];
  final excludedDiagnostics = <String>[];
  final windows = Directory('build/windows/x64/runner/Release');
  if (await windows.exists()) {
    final files = await windows
        .list(recursive: true, followLinks: false)
        .where((f) => f is File)
        .cast<File>()
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      if (file.uri.pathSegments.last == 'NONE') {
        excludedDiagnostics.add(file.path.replaceAll('\\', '/'));
        continue;
      }
      artifacts.add(await fingerprint(file));
    }
  }
  final apk = File('build/app/outputs/flutter-apk/app-debug.apk');
  if (await apk.exists()) artifacts.add(await fingerprint(apk));
  final distribution = File('build/packages/JustNumbers-windows-unsigned.zip');
  if (await distribution.exists()) {
    artifacts.add(await fingerprint(distribution));
  }
  final data = {
    'format': 'justnumbers-local-release-inventory-v1',
    'generatedAtUtc': DateTime.now().toUtc().toIso8601String(),
    'toolchain': jsonDecode(await File('toolchain.lock.json').readAsString()),
    'hostDatabaseEngine': databaseEngine,
    'historicalDiagnosticsExcludedFromDistribution': excludedDiagnostics,
    'limitations': [
      'Local unsigned Windows and Android debug artifacts only.',
      'Flutter plugins/native Gradle, CocoaPods and binary components require separate review.',
      'This inventory is not a complete SBOM, signature or proof of no vulnerabilities.',
    ],
    'inputs': sources,
    'dartPackages': components,
    'artifacts': artifacts,
  };
  await output.parent.create(recursive: true);
  await output.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(data)}\n',
    flush: true,
  );
  stdout.writeln(
    'Recorded ${components.length} Dart packages and ${artifacts.length} artifact hashes.',
  );
}
