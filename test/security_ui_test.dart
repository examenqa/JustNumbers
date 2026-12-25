import 'dart:io';

import 'package:flutter/material.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/presentation/security_gate.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/security_crypto.dart';
import 'package:justnumbers/security/security_store.dart';

void main() {
  testWidgets(
    'first-use screen explains offline protection and recovery limits',
    (tester) async {
      final controller = SecurityController(
        configStore: _MemoryConfigStore(),
        secretStore: MemorySecuritySecretStore(),
      )..state = SecurityState.needsSetup;

      await tester.pumpWidget(SecurityApp(controller: controller));

      expect(find.text('Protect your local ledger'), findsOneWidget);
      expect(find.textContaining('not sent to us'), findsOneWidget);
      expect(find.textContaining('cannot reset your PIN'), findsOneWidget);
      expect(find.text('PIN'), findsOneWidget);
      expect(find.text('Passphrase'), findsOneWidget);
      expect(find.text('Confirm PIN'), findsOneWidget);
      expect(find.text('Confirm passphrase'), findsNothing);

      await tester.tap(find.text('Passphrase'));
      await tester.pump();

      expect(find.text('Confirm PIN'), findsNothing);
      expect(find.text('Confirm passphrase'), findsOneWidget);
      expect(find.text('Encrypt and protect this ledger'), findsOneWidget);
    },
  );

  testWidgets(
    'locked screen exposes recovery and reset but no financial data',
    (tester) async {
      final controller =
          SecurityController(
              configStore: _MemoryConfigStore(),
              secretStore: MemorySecuritySecretStore(),
            )
            ..config = _config()
            ..state = SecurityState.locked;

      await tester.pumpWidget(SecurityApp(controller: controller));

      expect(find.text('JustNumbers is locked'), findsOneWidget);
      expect(find.text('Recovery options'), findsOneWidget);
      expect(find.text('Delete local data and start again'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.textContaining('balance'), findsNothing);
      expect(find.textContaining('transaction'), findsNothing);
    },
  );

  testWidgets('privacy shield contains no ledger details', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyShield()));
    expect(find.text('Financial details hidden'), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('ordinary focus loss does not show the background shield', (
    tester,
  ) async {
    final controller =
        SecurityController(
            configStore: _MemoryConfigStore(),
            secretStore: MemorySecuritySecretStore(),
          )
          ..config = _config()
          ..state = SecurityState.locked;

    await tester.pumpWidget(SecurityApp(controller: controller));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();

    expect(find.text('JustNumbers is locked'), findsOneWidget);
    expect(find.text('Financial details hidden'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(find.text('Financial details hidden'), findsOneWidget);
  });
  testWidgets('locking dismisses an active form above the ledger', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1266, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.forTesting(NativeDatabase.memory());
    await database.seedDefaults();
    final appController = AppController(database);
    await database.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalanceMinor: 0,
    );
    await appController.reload();
    final securityController =
        SecurityController(
            configStore: _MemoryConfigStore(),
            secretStore: MemorySecuritySecretStore(),
          )
          ..config = _config()
          ..appController = appController
          ..state = SecurityState.unlocked;

    await tester.pumpWidget(SecurityApp(controller: securityController));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add account').first);
    await tester.pumpAndSettle();

    expect(find.text('Where is the money held or owed?'), findsOneWidget);
    expect(find.text('JustNumbers is locked'), findsNothing);

    await securityController.lock(reason: 'test');
    await tester.pumpAndSettle();

    expect(find.text('JustNumbers is locked'), findsOneWidget);
    expect(find.text('Where is the money held or owed?'), findsNothing);
    expect(find.text('Add account'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    securityController.dispose();
  });
}

SecurityConfig _config() {
  final kdf = KdfParameters(
    salt: List<int>.filled(16, 1),
    memoryKiB: 512,
    iterations: 1,
  );
  const wrapper = EncryptedKeyWrapper(
    nonce: [1, 2, 3],
    cipherText: [4, 5, 6],
    mac: [7, 8, 9],
  );
  return SecurityConfig(
    ledgerId: 'ledger-test',
    credentialType: CredentialType.pin,
    primaryKdf: kdf,
    primaryWrapper: wrapper,
    recoveryKdf: kdf,
    recoveryWrapper: wrapper,
    recoveryConfirmed: true,
  );
}

final class _MemoryConfigStore implements SecurityConfigStore {
  SecurityConfig? value;

  @override
  Future<SecurityConfig?> read() async => value;

  @override
  Future<void> write(SecurityConfig config) async => value = config;

  @override
  Future<void> delete() async => value = null;

  @override
  Future<File> recoveryDocumentFile(String requestedPath) async =>
      File(requestedPath);
}
