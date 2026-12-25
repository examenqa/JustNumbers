import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'security_crypto.dart';
import 'device_secret_storage.dart';
import '../core/atomic_file.dart';

enum CredentialType { pin, passphrase }

final class SecurityEvent {
  const SecurityEvent(this.type, this.at, [this.detail]);
  final String type;
  final DateTime at;
  final String? detail;

  Map<String, Object?> toJson() => {
    'type': type,
    'at': at.toUtc().toIso8601String(),
    if (detail != null) 'detail': detail,
  };

  factory SecurityEvent.fromJson(Map<String, dynamic> json) => SecurityEvent(
    json['type'] as String,
    DateTime.parse(json['at'] as String),
    json['detail'] as String?,
  );
}

final class SecurityConfig {
  SecurityConfig({
    required this.ledgerId,
    required this.credentialType,
    required this.primaryKdf,
    required this.primaryWrapper,
    required this.recoveryKdf,
    required this.recoveryWrapper,
    required this.recoveryConfirmed,
    this.appLockEnabled = true,
    this.quickUnlockEnabled = false,
    this.autoLockSeconds = 300,
    this.lockWhenMinimized = false,
    this.lockOnBackground = true,
    this.lockOnSleep = true,
    this.screenCaptureProtectionEnabled = true,
    this.failedAttempts = 0,
    this.failedCounterMac = '',
    this.blockedUntilUtc,
    this.recoveryRequired = false,
    List<SecurityEvent>? log,
  }) : log = log ?? <SecurityEvent>[];

  final String ledgerId;
  CredentialType credentialType;
  KdfParameters primaryKdf;
  EncryptedKeyWrapper primaryWrapper;
  KdfParameters recoveryKdf;
  EncryptedKeyWrapper recoveryWrapper;
  bool recoveryConfirmed;
  bool appLockEnabled;
  bool quickUnlockEnabled;
  int autoLockSeconds;
  bool lockWhenMinimized;
  bool lockOnBackground;
  bool lockOnSleep;
  bool screenCaptureProtectionEnabled;
  int failedAttempts;
  String failedCounterMac;
  DateTime? blockedUntilUtc;
  bool recoveryRequired;
  final List<SecurityEvent> log;

  Map<String, Object?> toJson() => {
    'format': 'justnumbers-security-v1',
    'ledgerId': ledgerId,
    'credentialType': credentialType.name,
    'primaryKdf': primaryKdf.toJson(),
    'primaryWrapper': primaryWrapper.toJson(),
    'recoveryKdf': recoveryKdf.toJson(),
    'recoveryWrapper': recoveryWrapper.toJson(),
    'recoveryConfirmed': recoveryConfirmed,
    'appLockEnabled': appLockEnabled,
    'quickUnlockEnabled': quickUnlockEnabled,
    'autoLockSeconds': autoLockSeconds,
    'lockWhenMinimized': lockWhenMinimized,
    'lockOnBackground': lockOnBackground,
    'lockOnSleep': lockOnSleep,
    'screenCaptureProtectionEnabled': screenCaptureProtectionEnabled,
    'failedAttempts': failedAttempts,
    'failedCounterMac': failedCounterMac,
    'blockedUntilUtc': blockedUntilUtc?.toUtc().toIso8601String(),
    'recoveryRequired': recoveryRequired,
    'log': log.map((event) => event.toJson()).toList(),
  };

  factory SecurityConfig.fromJson(Map<String, dynamic> json) {
    if (json['format'] != 'justnumbers-security-v1') {
      throw const FormatException('Unsupported local security format.');
    }
    final failures = json['failedAttempts'] as int? ?? 0;
    final delay = json['autoLockSeconds'] as int? ?? 300;
    if (failures < 0 ||
        failures > 100 ||
        delay < -1 ||
        delay > 86400 ||
        (json['log'] as List? ?? const []).length > 1000) {
      throw const FormatException('Invalid local security settings.');
    }
    return SecurityConfig(
      ledgerId: json['ledgerId'] as String,
      credentialType: CredentialType.values.byName(
        json['credentialType'] as String,
      ),
      primaryKdf: KdfParameters.fromJson(
        (json['primaryKdf'] as Map).cast<String, dynamic>(),
      ),
      primaryWrapper: EncryptedKeyWrapper.fromJson(
        (json['primaryWrapper'] as Map).cast<String, dynamic>(),
      ),
      recoveryKdf: KdfParameters.fromJson(
        (json['recoveryKdf'] as Map).cast<String, dynamic>(),
      ),
      recoveryWrapper: EncryptedKeyWrapper.fromJson(
        (json['recoveryWrapper'] as Map).cast<String, dynamic>(),
      ),
      recoveryConfirmed: json['recoveryConfirmed'] as bool? ?? false,
      appLockEnabled: json['appLockEnabled'] as bool? ?? true,
      quickUnlockEnabled: json['quickUnlockEnabled'] as bool? ?? false,
      autoLockSeconds: json['autoLockSeconds'] as int? ?? 300,
      lockWhenMinimized: json['lockWhenMinimized'] as bool? ?? false,
      lockOnBackground: json['lockOnBackground'] as bool? ?? true,
      lockOnSleep: json['lockOnSleep'] as bool? ?? true,
      screenCaptureProtectionEnabled:
          json['screenCaptureProtectionEnabled'] as bool? ?? true,
      failedAttempts: json['failedAttempts'] as int? ?? 0,
      failedCounterMac: json['failedCounterMac'] as String? ?? '',
      blockedUntilUtc: switch (json['blockedUntilUtc']) {
        final String value => DateTime.parse(value).toUtc(),
        _ => null,
      },
      recoveryRequired: json['recoveryRequired'] as bool? ?? false,
      log: [
        for (final value in json['log'] as List? ?? const [])
          SecurityEvent.fromJson((value as Map).cast<String, dynamic>()),
      ],
    );
  }
}

abstract interface class SecuritySecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

final class PlatformSecuritySecretStore implements SecuritySecretStore {
  const PlatformSecuritySecretStore([this.storage = deviceSecretStorage]);
  final FlutterSecureStorage storage;

  @override
  Future<String?> read(String key) => storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => storage.delete(key: key);
}

final class MemorySecuritySecretStore implements SecuritySecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

abstract interface class SecurityConfigStore {
  Future<SecurityConfig?> read();
  Future<void> write(SecurityConfig config);
  Future<void> delete();
  Future<File> recoveryDocumentFile(String requestedPath);
}

final class FileSecurityConfigStore implements SecurityConfigStore {
  FileSecurityConfigStore({this._directory});
  Directory? _directory;

  Future<Directory> _resolveDirectory() async {
    final existing = _directory;
    if (existing != null) return existing;
    final support = await getApplicationSupportDirectory();
    final result = Directory(p.join(support.path, 'JustNumbers'));
    _directory = result;
    return result;
  }

  Future<File> get _file async =>
      File(p.join((await _resolveDirectory()).path, 'security.json'));

  @override
  Future<SecurityConfig?> read() async {
    SecurityConfig parse(String content) => SecurityConfig.fromJson(
      (jsonDecode(content) as Map).cast<String, dynamic>(),
    );
    final content = await AtomicFile.read(
      await _file,
      maxBytes: 256 * 1024,
      validate: (content) {
        parse(content);
      },
    );
    return content == null ? null : parse(content);
  }

  @override
  Future<void> write(SecurityConfig config) async =>
      AtomicFile.write(await _file, jsonEncode(config.toJson()));

  @override
  Future<void> delete() async {
    for (final suffix in ['', '.part', '.previous']) {
      final file = File('${(await _file).path}$suffix');
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Future<File> recoveryDocumentFile(String requestedPath) async =>
      File(requestedPath);
}
