import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/database.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/security_crypto.dart';
import 'package:justnumbers/security/security_store.dart';

void main() {
  late SecurityCrypto crypto;
  late MemoryConfigStore configStore;
  late MemorySecuritySecretStore secretStore;
  late SecurityController controller;
  late DateTime now;

  setUp(() {
    crypto = SecurityCrypto();
    configStore = MemoryConfigStore();
    secretStore = MemorySecuritySecretStore();
    now = DateTime.utc(2026, 8, 2, 1);
    controller = SecurityController(
      crypto: crypto,
      configStore: configStore,
      secretStore: secretStore,
      clock: () => now,
    );
  });

  Future<SecurityConfig> configFor(
    String credential, {
    CredentialType type = CredentialType.pin,
  }) async {
    final ledgerKey = List<int>.generate(32, (index) => index);
    final primaryKdf = KdfParameters(
      salt: List<int>.filled(16, 2),
      memoryKiB: 512,
      iterations: 1,
    );
    final recoveryKdf = KdfParameters(
      salt: List<int>.filled(16, 3),
      memoryKiB: 512,
      iterations: 1,
    );
    final primary = await crypto.deriveWrappingKey(credential, primaryKdf);
    final recovery = await crypto.deriveWrappingKey(
      '00112233445566778899AABBCCDDEEFF',
      recoveryKdf,
    );
    return SecurityConfig(
      ledgerId: 'ledger-test',
      credentialType: type,
      primaryKdf: primaryKdf,
      primaryWrapper: await crypto.wrapLedgerKey(ledgerKey, primary),
      recoveryKdf: recoveryKdf,
      recoveryWrapper: await crypto.wrapLedgerKey(ledgerKey, recovery),
      recoveryConfirmed: true,
    );
  }

  test(
    'late native authentication cannot reopen a locked session or overlap',
    () async {
      final auth = DelayedAuthentication();
      final security = SecurityController(
        configStore: configStore,
        secretStore: secretStore,
        localAuthentication: auth,
      );
      security.config = await configFor('735190')
        ..quickUnlockEnabled = true;
      security.state = SecurityState.locked;
      final unlocking = security.unlockWithDeviceAuthentication();
      final cancelled = expectLater(unlocking, throwsStateError);
      await auth.entered.future;
      await expectLater(
        security.unlockWithDeviceAuthentication(),
        throwsStateError,
      );
      final locking = security.lock();
      expect(security.state, SecurityState.locked);
      auth.result.complete(true);
      await cancelled;
      await locking;
      expect(auth.stops, 1);
      expect(security.appController, isNull);
      expect(security.sessionBackupKey, isNull);
      expect(security.config!.quickUnlockEnabled, isTrue);
      security.dispose();
    },
  );

  test('PIN and passphrase policy supports long and Unicode credentials', () {
    expect(
      controller.validateCredential(CredentialType.pin, '12345'),
      isNotNull,
    );
    expect(controller.validateCredential(CredentialType.pin, '123456'), isNull);
    expect(
      controller.validateCredential(CredentialType.pin, '12345678901234567890'),
      isNull,
    );
    expect(
      controller.validateCredential(CredentialType.passphrase, 'short'),
      isNotNull,
    );
    expect(
      controller.validateCredential(
        CredentialType.passphrase,
        'निजी धन passphrase 🔐',
      ),
      isNull,
    );
    expect(controller.pinWarning('123456'), isNotNull);
    expect(controller.pinWarning('777777'), isNotNull);
  });

  test(
    'recovery document authenticates without changing wrappers and rejects locked export',
    () async {
      final app = AppController(
        AppDatabase.forTesting(NativeDatabase.memory()),
      );
      try {
        controller.config = await configFor('735190');
        controller.appController = app;
        controller.state = SecurityState.unlocked;
        final original = controller.config!.recoveryWrapper.toJson().toString();
        const key = '00112233445566778899AABBCCDDEEFF';
        final document = await controller.prepareRecoveryDocument(key);
        expect(document, contains(key));
        expect(document, contains('ledger-test'));
        expect(document, isNot(contains('735190')));
        expect(
          controller.config!.recoveryWrapper.toJson().toString(),
          original,
        );
        expect(controller.config!.log.last.type, 'settings_authentication');
        await expectLater(
          controller.prepareRecoveryDocument('wrong'),
          throwsStateError,
        );
        controller.state = SecurityState.locked;
        await expectLater(
          controller.prepareRecoveryDocument(key),
          throwsStateError,
        );
      } finally {
        controller.appController = null;
        await app.closeDatabase();
        app.dispose();
        controller.dispose();
      }
    },
  );

  test(
    'wrong credential message uses the configured credential name',
    () async {
      controller.config = await configFor('735190');
      configStore.value = controller.config;
      controller.state = SecurityState.locked;

      final pinResult = await controller.unlock('000000');
      expect(pinResult.message, 'Incorrect PIN. Try again.');

      controller.config = await configFor(
        'a correct private passphrase',
        type: CredentialType.passphrase,
      );
      configStore.value = controller.config;
      controller.state = SecurityState.locked;

      final passphraseResult = await controller.unlock('wrong passphrase');
      expect(passphraseResult.message, 'Incorrect passphrase. Try again.');
    },
  );

  test('failed attempts persist and progressively delay retries', () async {
    controller.config = await configFor('735190');
    configStore.value = controller.config;
    controller.state = SecurityState.locked;

    for (var attempt = 1; attempt <= 5; attempt++) {
      final result = await controller.unlock('000000');
      expect(result.success, isFalse);
      expect(result.retryAfter, Duration.zero);
    }
    final sixth = await controller.unlock('000000');
    expect(sixth.success, isFalse);
    expect(sixth.retryAfter, greaterThan(Duration.zero));
    expect(configStore.value!.failedAttempts, 6);

    now = now.add(const Duration(minutes: 1));
    final seventh = await controller.unlock('000000');
    expect(seventh.retryAfter, greaterThan(const Duration(seconds: 2)));
    expect(configStore.value!.log.last.type, 'unlock_failed');
  });

  test('automatic lock uses meaningful interaction time only', () async {
    controller.config = await configFor('735190')
      ..autoLockSeconds = 60;
    configStore.value = controller.config;
    controller.state = SecurityState.unlocked;
    controller.lastInteractionAt = now;

    now = now.add(const Duration(seconds: 59));
    await controller.evaluateAutomaticLock();
    expect(controller.state, SecurityState.unlocked);

    controller.registerUserInteraction();
    now = now.add(const Duration(seconds: 59));
    await controller.evaluateAutomaticLock();
    expect(controller.state, SecurityState.unlocked);

    now = now.add(const Duration(seconds: 2));
    await controller.evaluateAutomaticLock();
    expect(controller.state, SecurityState.locked);
  });

  test('background focus loss starts the configured grace period', () async {
    controller.config = await configFor('735190')
      ..autoLockSeconds = 60
      ..lockOnBackground = true;
    configStore.value = controller.config;
    controller.state = SecurityState.unlocked;
    controller.lastInteractionAt = now.subtract(const Duration(minutes: 10));

    await controller.handleBackground();
    expect(controller.state, SecurityState.unlocked);
    expect(controller.lastInteractionAt, now);

    now = now.add(const Duration(seconds: 59));
    await controller.evaluateAutomaticLock();
    expect(controller.state, SecurityState.unlocked);

    now = now.add(const Duration(seconds: 2));
    await controller.evaluateAutomaticLock();
    expect(controller.state, SecurityState.locked);
  });

  test(
    'immediate background locking remains an explicit delay option',
    () async {
      controller.config = await configFor('735190')
        ..autoLockSeconds = 0
        ..lockOnBackground = true;
      configStore.value = controller.config;
      controller.state = SecurityState.unlocked;

      await controller.handleBackground();

      expect(controller.state, SecurityState.locked);
    },
  );
  test('screen capture protection defaults on and persists opt out', () async {
    controller.config = await configFor('735190');
    configStore.value = controller.config;
    final app = AppController(AppDatabase.forTesting(NativeDatabase.memory()));
    controller.appController = app;
    controller.state = SecurityState.unlocked;
    addTearDown(() async {
      controller.appController = null;
      await app.closeDatabase();
      app.dispose();
      controller.dispose();
    });

    expect(controller.config!.screenCaptureProtectionEnabled, isTrue);

    await controller.updateScreenCaptureProtection(false);

    expect(configStore.value!.screenCaptureProtectionEnabled, isFalse);
    expect(
      configStore.value!.log.last.type,
      'screen_capture_protection_disabled',
    );
    final restored = SecurityConfig.fromJson(configStore.value!.toJson());
    expect(restored.screenCaptureProtectionEnabled, isFalse);
  });

  test('settings and recovery attempts share persisted throttling', () async {
    controller.config = await configFor('735190');
    final app = AppController(AppDatabase.forTesting(NativeDatabase.memory()));
    controller.appController = app;
    controller.state = SecurityState.unlocked;
    for (var i = 0; i < 6; i++) {
      await expectLater(
        controller.setAppLockEnabled(false, 'wrong'),
        throwsStateError,
      );
    }
    expect(controller.config!.failedAttempts, 6);
    expect(controller.config!.appLockEnabled, isTrue);
    await expectLater(
      controller.setAppLockEnabled(false, '735190'),
      throwsStateError,
    );
    expect(await controller.testRecoveryKey('bad'), isFalse);
    expect(controller.config!.failedAttempts, 6);
    await controller.lock();
    final recovery = await controller.unlockWithRecovery('bad');
    expect(recovery.retryAfter, greaterThan(Duration.zero));
    expect(controller.config!.failedAttempts, 6);
    controller.dispose();
  });

  test('lock cancels a settings authentication and drains its save', () async {
    controller.config = await configFor('735190');
    final app = AppController(AppDatabase.forTesting(NativeDatabase.memory()));
    controller.appController = app;
    controller.state = SecurityState.unlocked;
    final entered = Completer<void>();
    final release = Completer<void>();
    configStore.beforeWrite = () async {
      if (!entered.isCompleted) {
        entered.complete();
        await release.future;
      }
    };
    final change = controller.setAppLockEnabled(false, '735190');
    final rejected = expectLater(change, throwsStateError);
    await entered.future;
    final locking = controller.lock();
    expect(controller.state, SecurityState.locked);
    expect(controller.appController, isNull);
    await expectLater(controller.unlock('735190'), throwsStateError);
    release.complete();
    await rejected;
    await locking;
    expect(controller.config!.appLockEnabled, isTrue);
    expect(controller.state, SecurityState.locked);
    expect(controller.busy, isFalse);
    controller.dispose();
  });
}

class DelayedAuthentication extends LocalAuthentication {
  final entered = Completer<void>();
  final result = Completer<bool>();
  var stops = 0;
  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) {
    entered.complete();
    return result.future;
  }

  @override
  Future<bool> stopAuthentication() async {
    stops++;
    return false;
  }
}

final class MemoryConfigStore implements SecurityConfigStore {
  SecurityConfig? value;
  Future<void> Function()? beforeWrite;

  @override
  Future<SecurityConfig?> read() async => value;

  @override
  Future<void> write(SecurityConfig config) async {
    await beforeWrite?.call();
    value = config;
  }

  @override
  Future<void> delete() async => value = null;

  @override
  Future<File> recoveryDocumentFile(String requestedPath) async =>
      File(requestedPath);
}
