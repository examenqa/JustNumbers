import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart' as hashes;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

import '../application/app_controller.dart';
import '../application/encrypted_backup_service.dart';
import '../core/atomic_file.dart';
import '../data/database.dart';
import 'database_encryption.dart';
import 'security_crypto.dart';
import 'security_store.dart';
import 'private_storage_policy.dart';

enum SecurityState {
  loading,
  needsSetup,
  confirmRecovery,
  locked,
  unlocked,
  error,
}

final class UnlockResult {
  const UnlockResult._(this.success, this.message, this.retryAfter);
  final bool success;
  final String? message;
  final Duration retryAfter;

  factory UnlockResult.ok() => const UnlockResult._(true, null, Duration.zero);
  factory UnlockResult.failure(String message, [Duration? retryAfter]) =>
      UnlockResult._(false, message, retryAfter ?? Duration.zero);
}

final class SetupResult {
  const SetupResult({required this.recoveryKey, required this.warning});
  final String recoveryKey;
  final String warning;
}

final class SecurityController extends ChangeNotifier {
  SecurityController({
    SecurityCrypto? crypto,
    SecurityConfigStore? configStore,
    SecuritySecretStore? secretStore,
    DatabaseEncryptionService? encryption,
    LocalAuthentication? localAuthentication,
    DateTime Function()? clock,
  }) : crypto = crypto ?? SecurityCrypto(),
       configStore = configStore ?? FileSecurityConfigStore(),
       secretStore = secretStore ?? const PlatformSecuritySecretStore(),
       encryption = encryption ?? DatabaseEncryptionService(),
       localAuthentication = localAuthentication ?? LocalAuthentication(),
       clock = clock ?? DateTime.now;

  static const _failureMacKeyName = 'security.failed-counter-hmac-v1';
  static const _quickLedgerKeyName = 'security.quick-ledger-key-v1';
  static const recoveryWarning =
      'Save this key somewhere private, separately from your encrypted backups. '
      'A backup and its recovery key can restore your ledger on a new installation. '
      'If you lose both your PIN or passphrase and your recovery key, '
      'JustNumbers cannot reset them for you.';

  final SecurityCrypto crypto;
  final SecurityConfigStore configStore;
  final SecuritySecretStore secretStore;
  final DatabaseEncryptionService encryption;
  final LocalAuthentication localAuthentication;
  final DateTime Function() clock;

  SecurityState state = SecurityState.loading;
  SecurityConfig? config;
  AppController? appController;
  String? error;
  bool busy = false;
  int _generation = 0;
  bool _disposed = false;
  Completer<void>? _operationDone;
  Completer<void>? _lockDone;
  static final Object _operationZoneKey = Object();

  void _checkOperation() {
    final generation = Zone.current[_operationZoneKey] as int?;
    if (_disposed || (generation != null && generation != _generation)) {
      throw StateError(
        'The operation was cancelled because the session ended.',
      );
    }
  }

  void _requireUnlocked() {
    _checkOperation();
    if (state != SecurityState.unlocked || appController == null) {
      throw StateError('Unlock the ledger before changing security settings.');
    }
  }

  Future<void> _writeConfig(SecurityConfig current) async {
    _checkOperation();
    if (current.log.length > 100) {
      current.log.removeRange(0, current.log.length - 100);
    }
    await configStore.write(current);
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    crypto.clear(_sessionBackupKey);
    _sessionBackupKey = null;
    pendingRecoveryKey = null;
    unawaited(lock(reason: 'disposed').catchError((Object _) {}));
    super.dispose();
  }

  bool deviceAuthenticationAvailable = false;
  bool databaseEncryptionVerified = false;
  DateTime? lastInteractionAt;
  String? pendingRecoveryKey;
  List<int>? _sessionBackupKey;

  List<int>? get sessionBackupKey =>
      _sessionBackupKey == null ? null : List<int>.from(_sessionBackupKey!);

  bool get isLocked => state == SecurityState.locked;
  bool get isConfigured => config != null;
  bool get recoveryRequired => config?.recoveryRequired ?? false;

  Future<void> initialize() async {
    return _busy(() async {
      state = SecurityState.loading;
      notifyListeners();
      try {
        await PrivateStoragePolicy.apply();
        _checkOperation();
        final stored = await configStore.read();
        _checkOperation();
        config = stored;
        deviceAuthenticationAvailable = await _deviceAuthAvailable();
        _checkOperation();
        final current = config;
        if (current == null) {
          final file = await encryption.databaseFile();
          if ((await file.exists() && await file.length() > 0) ||
              await File('${file.path}.plaintext-rollback').exists()) {
            throw StateError('A ledger exists without its security settings.');
          }
          _checkOperation();
          state = SecurityState.needsSetup;
        } else {
          await _validateFailureCounter(current);
          databaseEncryptionVerified = await encryption.isEncryptedAtRest();
          _checkOperation();
          state = SecurityState.locked;
        }
        error = null;
      } on PrivateStorageException catch (exception) {
        _checkOperation();
        error = exception.toString();
        state = SecurityState.error;
      } catch (_) {
        _checkOperation();
        error =
            'Local security settings could not be read. Restore a backup or '
            'reset local data if the file is damaged.';
        state = SecurityState.error;
      }
      notifyListeners();
    });
  }

  String? validateCredential(CredentialType type, String value) {
    if (type == CredentialType.pin) {
      if (!RegExp(r'^\d{6,}$').hasMatch(value)) {
        return 'Use at least 6 digits.';
      }
    } else if (value.length < 10) {
      return 'Use at least 10 characters; a longer passphrase is recommended.';
    }
    return null;
  }

  String? pinWarning(String value) {
    if (RegExp(r'^(\d)\1+$').hasMatch(value) ||
        '01234567890'.contains(value) ||
        '09876543210'.contains(value) ||
        value == '123456' ||
        value == '654321') {
      return 'This PIN is easy to guess. You can continue, but a less obvious '
          'PIN provides better protection against offline guessing.';
    }
    return null;
  }

  Future<SetupResult> setup({
    required CredentialType credentialType,
    required String credential,
    required bool recoveryConfirmed,
    required int autoLockSeconds,
    bool enableQuickUnlock = false,
  }) async {
    final validation = validateCredential(credentialType, credential);
    if (validation != null) throw ArgumentError(validation);
    if (config != null) throw StateError('App lock is already configured.');
    return _busy(() async {
      await _requireFreshInstallation();
      final pending = await _pendingRestoreFile();
      if (await pending.exists() ||
          await File('${pending.path}.previous').exists()) {
        throw StateError(
          'An interrupted restore exists. Choose Restore a backup again.',
        );
      }
      return _configureLedger(
        ledgerKey: crypto.randomBytes(32),
        ledgerId: const Uuid().v4(),
        credentialType: credentialType,
        credential: credential,
        autoLockSeconds: autoLockSeconds,
        enableQuickUnlock: enableQuickUnlock,
      );
    });
  }

  Future<void> _requireFreshInstallation() async {
    final file = await encryption.databaseFile();
    if (config != null ||
        await configStore.read() != null ||
        (await file.exists() && await file.length() > 0) ||
        await File('${file.path}.plaintext-rollback').exists()) {
      throw StateError(
        'A local ledger already exists. Unlock it before restoring.',
      );
    }
  }

  Future<File> _pendingRestoreFile() async =>
      File('${(await encryption.databaseFile()).path}.restore-pending.jnbak');

  /// Recover on a fresh installation, without the old PIN or OS secret store.
  Future<SetupResult> restoreFreshInstallation({
    required String path,
    required String recoveryKey,
    required CredentialType credentialType,
    required String credential,
    int autoLockSeconds = 300,
  }) async {
    final validation = validateCredential(credentialType, credential);
    if (validation != null) throw ArgumentError(validation);
    return _busy(() async {
      await _requireFreshInstallation();
      final recovered = await EncryptedBackupService.recoverFromPath(
        path,
        recoveryKey,
      );
      try {
        // Rehearse typed imports before persisting any installation state.
        final rehearsal = AppDatabase.forTesting(NativeDatabase.memory());
        try {
          await rehearsal.replaceFromSnapshot(recovered.preview.snapshot);
        } finally {
          await rehearsal.close();
        }
        await AtomicFile.write(
          await _pendingRestoreFile(),
          jsonEncode(recovered.envelope),
          beforeCommit: _checkOperation,
        );
        return await _configureLedger(
          ledgerKey: List<int>.from(recovered.ledgerKey),
          ledgerId: recovered.ledgerId,
          credentialType: credentialType,
          credential: credential,
          autoLockSeconds: autoLockSeconds,
        );
      } finally {
        recovered.clear();
      }
    });
  }

  Future<SetupResult> _configureLedger({
    required List<int> ledgerKey,
    required String ledgerId,
    required CredentialType credentialType,
    required String credential,
    required int autoLockSeconds,
    bool enableQuickUnlock = false,
  }) async {
    List<int>? primaryDerived;
    List<int>? recoveryDerived;
    try {
      final recoveryKey = crypto.generateRecoveryKey();
      final primaryKdf = _newKdfParameters();
      final recoveryKdf = _newKdfParameters();
      primaryDerived = await crypto.deriveWrappingKey(credential, primaryKdf);
      recoveryDerived = await crypto.deriveWrappingKey(
        crypto.normalizeRecoveryKey(recoveryKey),
        recoveryKdf,
      );
      final next = SecurityConfig(
        ledgerId: ledgerId,
        credentialType: credentialType,
        primaryKdf: primaryKdf,
        primaryWrapper: await crypto.wrapLedgerKey(ledgerKey, primaryDerived),
        recoveryKdf: recoveryKdf,
        recoveryWrapper: await crypto.wrapLedgerKey(ledgerKey, recoveryDerived),
        recoveryConfirmed: false,
        autoLockSeconds: autoLockSeconds,
      );
      next.log.add(SecurityEvent('security_setup', clock().toUtc()));
      await _sealFailureCounter(next);

      // Persist wrappers before migration. A crash can then be resumed with
      // the entered credential instead of orphaning an encrypted database.
      await _writeConfig(next);
      config = next;
      _checkOperation();
      await encryption.prepareEncryptedDatabase(ledgerKey);
      databaseEncryptionVerified = await encryption.isEncryptedAtRest();
      if (!databaseEncryptionVerified) {
        throw const DatabaseEncryptionException(
          'Database encryption could not be verified.',
        );
      }
      if (enableQuickUnlock) {
        final accepted = await localAuthentication.authenticate(
          localizedReason: 'Enable device authentication for JustNumbers',
          sensitiveTransaction: true,
        );
        if (accepted) await _enableQuickUnlock(ledgerKey);
      }
      _checkOperation();
      pendingRecoveryKey = recoveryKey;
      await _openSession(ledgerKey, nextState: SecurityState.confirmRecovery);
      return SetupResult(recoveryKey: recoveryKey, warning: recoveryWarning);
    } finally {
      crypto.clear(primaryDerived);
      crypto.clear(recoveryDerived);
      crypto.clear(ledgerKey);
    }
  }

  Future<void> finishRecoveryConfirmation({required bool confirmed}) async {
    if (state != SecurityState.confirmRecovery ||
        pendingRecoveryKey == null ||
        appController == null ||
        busy) {
      throw StateError('Unlock the ledger before confirming recovery.');
    }
    await _busy(() async {
      final current = config!;
      current.recoveryConfirmed = confirmed;
      current.log.add(
        SecurityEvent(
          confirmed ? 'recovery_key_confirmed' : 'recovery_key_unconfirmed',
          clock().toUtc(),
        ),
      );
      try {
        await _writeConfig(current);
      } catch (_) {
        current.recoveryConfirmed = false;
        rethrow;
      }
      // A lifecycle lock may have occurred while the save was in progress.
      if (state != SecurityState.confirmRecovery || appController == null) {
        return;
      }
      pendingRecoveryKey = null;
      state = SecurityState.unlocked;
      lastInteractionAt = clock();
    });
  }

  Future<UnlockResult> unlock(String credential) async {
    if (appController != null) {
      return UnlockResult.failure('The ledger is already open.');
    }
    final current = config;
    if (current == null) {
      return UnlockResult.failure('App lock has not been configured.');
    }
    final remaining = retryAfter;
    if (remaining > Duration.zero) {
      return UnlockResult.failure(
        'Too many attempts. Try again after the displayed delay, or use a '
        'recovery method.',
        remaining,
      );
    }
    if (current.recoveryRequired) {
      return UnlockResult.failure(
        'Use the recovery key or device authentication to continue.',
      );
    }
    return _busy(() async {
      final derived = await crypto.deriveWrappingKey(
        credential,
        current.primaryKdf,
      );
      var credentialAccepted = false;
      try {
        final key = await crypto.unwrapLedgerKey(
          current.primaryWrapper,
          derived,
        );
        credentialAccepted = true;
        try {
          await encryption.prepareEncryptedDatabase(key);
          await _recordSuccess('unlock_success');
          await _openSession(key);
          return UnlockResult.ok();
        } finally {
          crypto.clear(key);
        }
      } catch (_) {
        _checkOperation();
        if (credentialAccepted) {
          return UnlockResult.failure(
            'The credential was accepted, but the encrypted database could not be opened. Restore a verified backup or keep the file for repair.',
          );
        }
        await _recordFailure();
        return UnlockResult.failure(
          current.credentialType == CredentialType.pin
              ? 'Incorrect PIN. Try again.'
              : 'Incorrect passphrase. Try again.',
          retryAfter,
        );
      } finally {
        crypto.clear(derived);
      }
    });
  }

  Future<UnlockResult> unlockWithRecovery(String recoveryKey) async {
    if (appController != null) {
      return UnlockResult.failure('The ledger is already open.');
    }
    final current = config;
    if (current == null) {
      return UnlockResult.failure('Recovery is not configured.');
    }
    if (retryAfter > Duration.zero) {
      return UnlockResult.failure(
        'Too many attempts. Wait before trying again.',
        retryAfter,
      );
    }
    return _busy(() async {
      final derived = await crypto.deriveWrappingKey(
        crypto.normalizeRecoveryKey(recoveryKey),
        current.recoveryKdf,
      );
      var recoveryAccepted = false;
      try {
        final key = await crypto.unwrapLedgerKey(
          current.recoveryWrapper,
          derived,
        );
        recoveryAccepted = true;
        try {
          await encryption.prepareEncryptedDatabase(key);
          await _recordSuccess('recovery_unlock');
          await _openSession(key);
          return UnlockResult.ok();
        } finally {
          crypto.clear(key);
        }
      } catch (_) {
        _checkOperation();
        if (recoveryAccepted) {
          return UnlockResult.failure(
            'The recovery key was accepted, but the encrypted database could not be opened.',
          );
        }
        await _recordFailure();
        return UnlockResult.failure('The recovery key was not accepted.');
      } finally {
        crypto.clear(derived);
      }
    });
  }

  Future<UnlockResult> unlockWithDeviceAuthentication() async {
    if (appController != null) {
      return UnlockResult.failure('The ledger is already open.');
    }
    return _busy(() async {
      final current = config;
      if (current == null || !current.quickUnlockEnabled) {
        return UnlockResult.failure('Device authentication is not enabled.');
      }
      try {
        final accepted = await localAuthentication.authenticate(
          localizedReason: 'Unlock your local JustNumbers ledger',
          biometricOnly: false,
          sensitiveTransaction: true,
        );
        _checkOperation();
        if (!accepted) {
          return UnlockResult.failure('Device authentication was cancelled.');
        }
        final encoded = await secretStore.read(_quickLedgerKeyName);
        _checkOperation();
        if (encoded == null) {
          current.quickUnlockEnabled = false;
          await _writeConfig(current);
          return UnlockResult.failure(
            'Device authentication is no longer available. Unlock using your '
            'PIN, password, or recovery key.',
          );
        }
        final key = base64Decode(encoded);
        try {
          await encryption.verifyKey(key);
          await _recordSuccess('device_unlock');
          await _openSession(key);
          return UnlockResult.ok();
        } finally {
          crypto.clear(key);
        }
      } catch (_) {
        return UnlockResult.failure(
          'Device authentication is unavailable. Use your PIN, password, or '
          'recovery key.',
        );
      }
    });
  }

  Future<void> lock({String reason = 'manual'}) async {
    if (_lockDone != null) return _lockDone!.future;
    final done = Completer<void>();
    _lockDone = done;
    _generation++;
    final active = appController;
    appController = null;
    state = SecurityState.locked;
    lastInteractionAt = null;
    pendingRecoveryKey = null;
    crypto.clear(_sessionBackupKey);
    _sessionBackupKey = null;
    if (busy) {
      // Some platforms cannot dismiss a prompt; the generation check still
      // rejects a late authentication result on every platform.
      unawaited(
        localAuthentication.stopAuthentication().catchError(
          (Object _) => false,
        ),
      );
    }
    notifyListeners();
    try {
      // Hide immediately; drain cancelled work before another unlock/reset.
      await Future.wait([
        if (_operationDone != null) _operationDone!.future,
        if (active != null) active.closeDatabase().whenComplete(active.dispose),
      ]);
      if (!_disposed) await _appendEvent('lock', reason);
    } finally {
      _lockDone = null;
      done.complete();
      notifyListeners();
    }
  }

  void registerUserInteraction() {
    if (state == SecurityState.unlocked) lastInteractionAt = clock();
  }

  Future<void> evaluateAutomaticLock() async {
    final current = config;
    final last = lastInteractionAt;
    if (state != SecurityState.unlocked || current == null || last == null) {
      return;
    }
    if (!current.appLockEnabled || current.autoLockSeconds <= 0) return;
    if (clock().difference(last).inSeconds >= current.autoLockSeconds) {
      await lock(reason: 'inactivity');
    }
  }

  Future<void> handleBackground({
    bool minimized = false,
    bool sleepOrSession = false,
  }) async {
    final current = config;
    if (state != SecurityState.unlocked || current == null) return;
    if (!current.appLockEnabled) return;
    if (sleepOrSession && current.lockOnSleep) {
      await lock(reason: 'background');
      return;
    }
    final startsAutoLockDelay =
        current.lockOnBackground || (minimized && current.lockWhenMinimized);
    if (!startsAutoLockDelay) return;
    if (current.autoLockSeconds == 0) {
      await lock(reason: 'background');
    } else if (current.autoLockSeconds > 0) {
      lastInteractionAt = clock();
    }
  }

  Future<void> setQuickUnlock(bool enabled, String credential) async {
    return _busy(() async {
      _requireUnlocked();
      final key = await _authenticateAndUnwrap(credential);
      try {
        if (enabled) {
          final accepted = await localAuthentication.authenticate(
            localizedReason: 'Enable device authentication for JustNumbers',
            sensitiveTransaction: true,
          );
          _checkOperation();
          if (!accepted) {
            throw StateError('Device authentication was cancelled.');
          }
          await _enableQuickUnlock(key);
        } else {
          await secretStore.delete(_quickLedgerKeyName);
          _checkOperation();
          config!.quickUnlockEnabled = false;
          await _appendEvent('device_authentication_disabled');
        }
      } finally {
        crypto.clear(key);
      }
    });
  }

  Future<void> changeCredential({
    required String currentCredential,
    required CredentialType newType,
    required String newCredential,
  }) async {
    return _busy(() async {
      _requireUnlocked();
      final validation = validateCredential(newType, newCredential);
      if (validation != null) throw ArgumentError(validation);
      final current = config!;
      final ledgerKey = await _authenticateAndUnwrap(currentCredential);
      final nextKdf = _newKdfParameters();
      List<int>? nextDerived;
      try {
        nextDerived = await crypto.deriveWrappingKey(newCredential, nextKdf);
        final nextWrapper = await crypto.wrapLedgerKey(ledgerKey, nextDerived);
        final verified = await crypto.unwrapLedgerKey(nextWrapper, nextDerived);
        crypto.clear(verified);
        _checkOperation();
        final oldKdf = current.primaryKdf;
        final oldWrapper = current.primaryWrapper;
        final oldType = current.credentialType;
        current.primaryKdf = nextKdf;
        current.primaryWrapper = nextWrapper;
        current.credentialType = newType;
        current.log.add(SecurityEvent('credential_changed', clock().toUtc()));
        try {
          await _writeConfig(current);
        } catch (_) {
          current.primaryKdf = oldKdf;
          current.primaryWrapper = oldWrapper;
          current.credentialType = oldType;
          rethrow;
        }
      } finally {
        crypto.clear(nextDerived);
        crypto.clear(ledgerKey);
      }
    });
  }

  Future<String> regenerateRecoveryKey(String credential) async {
    return _busy(() async {
      _requireUnlocked();
      final current = config!;
      final ledgerKey = await _authenticateAndUnwrap(credential);
      final recoveryKey = crypto.generateRecoveryKey();
      final kdf = _newKdfParameters();
      List<int>? derived;
      try {
        derived = await crypto.deriveWrappingKey(
          crypto.normalizeRecoveryKey(recoveryKey),
          kdf,
        );
        final wrapper = await crypto.wrapLedgerKey(ledgerKey, derived);
        _checkOperation();
        final oldConfirmed = current.recoveryConfirmed;
        final oldKdf = current.recoveryKdf;
        final oldWrapper = current.recoveryWrapper;
        current.recoveryKdf = kdf;
        current.recoveryWrapper = wrapper;
        current.recoveryConfirmed = false;
        current.log.add(
          SecurityEvent('recovery_key_regenerated', clock().toUtc()),
        );
        try {
          await _writeConfig(current);
        } catch (_) {
          current.recoveryKdf = oldKdf;
          current.recoveryWrapper = oldWrapper;
          current.recoveryConfirmed = oldConfirmed;
          rethrow;
        }
        notifyListeners();
        return recoveryKey;
      } finally {
        crypto.clear(derived);
        crypto.clear(ledgerKey);
      }
    });
  }

  Future<bool> testRecoveryKey(String value) async {
    return _busy(() async {
      _requireUnlocked();
      final current = config!;
      List<int>? key;
      try {
        key = await _authenticateAndUnwrap(value, recovery: true);
        _checkOperation();
        current.recoveryConfirmed = true;
        await _appendEvent('recovery_key_tested');
        return true;
      } catch (_) {
        _checkOperation();
        return false;
      } finally {
        crypto.clear(key);
      }
    });
  }

  Future<String> prepareRecoveryDocument(String recoveryKey) async {
    return _busy(() async {
      _requireUnlocked();
      final current = config;
      if (current == null) {
        throw StateError(
          'Unlock the ledger before exporting a recovery document.',
        );
      }
      final session = appController;
      void check() {
        if (state != SecurityState.unlocked ||
            session == null ||
            !identical(appController, session) ||
            !identical(config, current)) {
          throw StateError(
            'Unlock the ledger before exporting a recovery document.',
          );
        }
      }

      check();
      final key = await _authenticateAndUnwrap(recoveryKey, recovery: true);
      crypto.clear(key);
      check();
      final created = clock().toLocal();
      final document =
          '''JustNumbers local recovery document

Recovery key: $recoveryKey
Created: ${created.toIso8601String()}
Ledger identifier: ${current.ledgerId}

Use this key from “Recovery options” on the JustNumbers lock screen. This
document contains no balances, transactions, PIN, password, or device keys.

Security warning: Anyone who has this recovery key and a copy of your
encrypted database or compatible encrypted backup may be able to access your
financial records. Store it separately from your devices.

No account is required. JustNumbers cannot reset your credential or recover
records without recovery material you control.
''';
      return document;
    });
  }

  Future<void> exportRecoveryDocument(String path, String recoveryKey) async {
    final session = appController;
    final document = await prepareRecoveryDocument(recoveryKey);
    final file = await configStore.recoveryDocumentFile(path);
    await AtomicFile.write(
      file,
      document,
      beforeCommit: () {
        if (state != SecurityState.unlocked ||
            session == null ||
            !identical(appController, session)) {
          throw StateError(
            'Export cancelled because the unlocked session ended.',
          );
        }
      },
    );
  }

  Future<void> updateAutoLock(int seconds) async {
    return _busy(() async {
      _requireUnlocked();
      if (seconds < -1 || seconds > 86400) {
        throw ArgumentError(
          'Auto-lock delay must be between -1 and 86400 seconds.',
        );
      }
      config!.autoLockSeconds = seconds;
      await _writeConfig(config!);
      notifyListeners();
    });
  }

  Future<void> updateScreenCaptureProtection(bool enabled) async {
    return _busy(() async {
      _requireUnlocked();
      config!.screenCaptureProtectionEnabled = enabled;
      await _appendEvent(
        enabled
            ? 'screen_capture_protection_enabled'
            : 'screen_capture_protection_disabled',
      );
      notifyListeners();
    });
  }

  Future<void> updateLifecycleSettings({
    bool? lockWhenMinimized,
    bool? lockOnBackground,
    bool? lockOnSleep,
  }) async {
    return _busy(() async {
      _requireUnlocked();
      final current = config!;
      if (lockWhenMinimized != null) {
        current.lockWhenMinimized = lockWhenMinimized;
      }
      if (lockOnBackground != null) current.lockOnBackground = lockOnBackground;
      if (lockOnSleep != null) current.lockOnSleep = lockOnSleep;
      await _writeConfig(current);
      notifyListeners();
    });
  }

  Future<void> setAppLockEnabled(bool enabled, String credential) async {
    return _busy(() async {
      _requireUnlocked();
      final key = await _authenticateAndUnwrap(credential);
      crypto.clear(key);
      config!.appLockEnabled = enabled;
      await _appendEvent(enabled ? 'app_lock_enabled' : 'app_lock_disabled');
      notifyListeners();
    });
  }

  Future<void> clearSecurityLog() async {
    return _busy(() async {
      _requireUnlocked();
      config!.log.clear();
      await _writeConfig(config!);
      notifyListeners();
    });
  }

  Future<void> destructiveReset(String confirmation) async {
    if (confirmation != 'DELETE LOCAL DATA') {
      throw ArgumentError('Type DELETE LOCAL DATA exactly.');
    }
    await lock(reason: 'reset');
    return _busy(() async {
      final active = appController;
      appController = null;
      state = SecurityState.loading;
      notifyListeners();
      if (active != null) {
        await active.closeDatabase();
        active.dispose();
      }
      pendingRecoveryKey = null;
      crypto.clear(_sessionBackupKey);
      _sessionBackupKey = null;
      await secretStore.delete(_quickLedgerKeyName);
      await secretStore.delete(_failureMacKeyName);
      final pending = await _pendingRestoreFile();
      for (final suffix in ['', '.previous', '.part']) {
        final file = File('${pending.path}$suffix');
        if (await file.exists()) await file.delete();
      }
      await encryption.deleteLocalDatabase();
      await configStore.delete();
      config = null;
      databaseEncryptionVerified = false;
      state = SecurityState.needsSetup;
      notifyListeners();
    });
  }

  Duration get retryAfter {
    final until = config?.blockedUntilUtc;
    if (until == null) return Duration.zero;
    final difference = until.difference(clock().toUtc());
    if (difference <= Duration.zero) return Duration.zero;
    return difference > const Duration(minutes: 15)
        ? const Duration(minutes: 15)
        : difference;
  }

  KdfParameters _newKdfParameters() => crypto.newKdfParameters(
    memoryKiB: Platform.isAndroid || Platform.isIOS ? 32768 : 65536,
  );
  Future<void> _openSession(
    List<int> key, {
    SecurityState nextState = SecurityState.unlocked,
  }) async {
    _checkOperation();
    final databaseFile = await encryption.databaseFile();
    _checkOperation();
    final backupKey = hashes.Hmac(
      hashes.sha256,
      key,
    ).convert(utf8.encode('justnumbers-backup-key-v1')).bytes;
    final database = AppDatabase.secure(key, file: databaseFile);
    final controller = AppController(database);
    try {
      _checkOperation();
      await _resumePendingRestore(database, backupKey);
      if (await database.getSetting('ledger_id') == null) {
        await database.setSetting('ledger_id', config!.ledgerId);
      }
      await controller.initialize();
      if (controller.error != null) throw StateError(controller.error!);
      _checkOperation();
      crypto.clear(_sessionBackupKey);
      _sessionBackupKey = backupKey;
      appController = controller;
      state = nextState;
      lastInteractionAt = clock();
      notifyListeners();
    } catch (_) {
      crypto.clear(backupKey);
      await controller.closeDatabase();
      controller.dispose();
      rethrow;
    }
  }

  Future<void> _resumePendingRestore(
    AppDatabase database,
    List<int> backupKey,
  ) async {
    final pending = await _pendingRestoreFile();
    if (!await pending.exists() &&
        !await File('${pending.path}.previous').exists()) {
      return;
    }
    final service = EncryptedBackupService(
      database: database,
      encryptionKey: List<int>.of(backupKey),
      ledgerId: config!.ledgerId,
    );
    late final BackupPreview preview;
    try {
      preview = await service.validatePath(pending.path);
    } finally {
      await service.close();
    }
    final token = hashes.sha256.convert(await pending.readAsBytes()).toString();
    await database.transaction(() async {
      if (await database.getSetting('completed_restore_id') != token) {
        await database.replaceFromSnapshot(preview.snapshot);
        await database.setSetting('completed_restore_id', token);
      }
    });
    // The marker and import commit together. Reopening after a crash here will
    // remove the staging file without repeating the financial changes.
    for (final suffix in ['', '.previous', '.part']) {
      final file = File('${pending.path}$suffix');
      if (await file.exists()) await file.delete();
    }
  }

  void _checkAttemptAllowed({bool recovery = false}) {
    _checkOperation();
    if (retryAfter > Duration.zero) {
      throw StateError(
        'Too many attempts. Wait ${retryAfter.inSeconds + 1} seconds before trying again.',
      );
    }
    if (!recovery && config!.recoveryRequired) {
      throw StateError(
        'Lock the app and use your recovery key or device authentication.',
      );
    }
  }

  Future<List<int>> _authenticateAndUnwrap(
    String credential, {
    bool recovery = false,
  }) async {
    _requireUnlocked();
    _checkAttemptAllowed(recovery: recovery);
    final current = config!;
    final derived = await crypto.deriveWrappingKey(
      recovery ? crypto.normalizeRecoveryKey(credential) : credential,
      recovery ? current.recoveryKdf : current.primaryKdf,
    );
    List<int>? key;
    try {
      _checkOperation();
      try {
        key = await crypto.unwrapLedgerKey(
          recovery ? current.recoveryWrapper : current.primaryWrapper,
          derived,
        );
      } catch (_) {
        _checkOperation();
        await _recordFailure();
        throw StateError(
          recovery
              ? 'The recovery key is incorrect.'
              : current.credentialType == CredentialType.pin
              ? 'The current PIN is incorrect.'
              : 'The current passphrase is incorrect.',
        );
      }
      _checkOperation();
      await _recordSuccess('settings_authentication');
      _checkOperation();
      final acceptedKey = key;
      key = null;
      return acceptedKey;
    } finally {
      crypto.clear(key);
      crypto.clear(derived);
    }
  }

  Future<void> _enableQuickUnlock(List<int> ledgerKey) async {
    _checkOperation();
    final wasEnabled = config!.quickUnlockEnabled;
    await secretStore.write(_quickLedgerKeyName, base64Encode(ledgerKey));
    try {
      _checkOperation();
      config!.quickUnlockEnabled = true;
      await _appendEvent('device_authentication_enabled');
    } catch (_) {
      config!.quickUnlockEnabled = wasEnabled;
      if (!wasEnabled) await secretStore.delete(_quickLedgerKeyName);
      rethrow;
    }
    notifyListeners();
  }

  Future<bool> _deviceAuthAvailable() async {
    try {
      return await localAuthentication.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<void> _recordFailure() async {
    _checkOperation();
    final current = config!;
    current.failedAttempts = (current.failedAttempts + 1).clamp(1, 100);
    final attempts = current.failedAttempts;
    var delaySeconds = 0;
    if (attempts >= 9) {
      delaySeconds = min(900, 30 * pow(2, min(attempts - 9, 5)).toInt());
    } else if (attempts >= 6) {
      delaySeconds = pow(2, attempts - 5).toInt();
    }
    current.blockedUntilUtc = delaySeconds == 0
        ? null
        : clock().toUtc().add(Duration(seconds: delaySeconds));
    if (attempts >= 12) current.recoveryRequired = true;
    current.log.add(SecurityEvent('unlock_failed', clock().toUtc()));
    await _sealFailureCounter(current);
    await _writeConfig(current);
    notifyListeners();
  }

  Future<void> _recordSuccess(String event) async {
    _checkOperation();
    final current = config!;
    current.failedAttempts = 0;
    current.blockedUntilUtc = null;
    current.recoveryRequired = false;
    current.log.add(SecurityEvent(event, clock().toUtc()));
    await _sealFailureCounter(current);
    await _writeConfig(current);
  }

  Future<void> _appendEvent(String type, [String? detail]) async {
    _checkOperation();
    final current = config;
    if (current == null) return;
    current.log.add(SecurityEvent(type, clock().toUtc(), detail));
    if (current.log.length > 100) {
      current.log.removeRange(0, current.log.length - 100);
    }
    await _writeConfig(current);
  }

  Future<void> _validateFailureCounter(SecurityConfig current) async {
    var encoded = await secretStore.read(_failureMacKeyName);
    if (encoded == null) {
      encoded = base64Encode(crypto.randomBytes(32));
      await secretStore.write(_failureMacKeyName, encoded);
      if (current.failedCounterMac.isNotEmpty) {
        current.failedAttempts = max(current.failedAttempts, 9);
        current.recoveryRequired = false;
      }
      await _sealFailureCounter(current);
      await _writeConfig(current);
      return;
    }
    final expected = _failureMac(current, base64Decode(encoded));
    if (!_constantTimeEquals(expected, current.failedCounterMac)) {
      current.failedAttempts = max(current.failedAttempts, 9);
      current.blockedUntilUtc = null;
      await _sealFailureCounter(current);
      await _writeConfig(current);
    }
  }

  Future<void> _sealFailureCounter(SecurityConfig current) async {
    var encoded = await secretStore.read(_failureMacKeyName);
    if (encoded == null) {
      encoded = base64Encode(crypto.randomBytes(32));
      await secretStore.write(_failureMacKeyName, encoded);
    }
    current.failedCounterMac = _failureMac(current, base64Decode(encoded));
  }

  String _failureMac(SecurityConfig current, List<int> key) {
    final payload = utf8.encode(
      '${current.ledgerId}|${current.failedAttempts}|'
      '${current.blockedUntilUtc?.toUtc().toIso8601String() ?? ''}|'
      '${current.recoveryRequired}',
    );
    return base64Encode(hashes.Hmac(hashes.sha256, key).convert(payload).bytes);
  }

  bool _constantTimeEquals(String left, String right) {
    final a = utf8.encode(left);
    final b = utf8.encode(right);
    var difference = a.length ^ b.length;
    final length = min(a.length, b.length);
    for (var index = 0; index < length; index++) {
      difference |= a[index] ^ b[index];
    }
    return difference == 0;
  }

  Future<T> _busy<T>(Future<T> Function() operation) async {
    if (busy || _lockDone != null || _disposed) {
      throw StateError('Another security operation is in progress.');
    }
    busy = true;
    final done = Completer<void>();
    _operationDone = done;
    error = null;
    notifyListeners();
    try {
      return await runZoned(() async {
        final result = await operation();
        _checkOperation();
        return result;
      }, zoneValues: {_operationZoneKey: _generation});
    } catch (_) {
      if (!_disposed) {
        error = 'The security operation could not be completed safely.';
      }
      rethrow;
    } finally {
      busy = false;
      _operationDone = null;
      done.complete();
      notifyListeners();
    }
  }
}
