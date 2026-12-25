import 'dart:io';
import 'dart:async';

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show QueryInterceptor, ApplyInterceptor;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/data/ledger_reader.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';
import 'package:justnumbers/presentation/security_gate.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/security_crypto.dart';
import 'package:justnumbers/security/security_store.dart';

import 'controller_test_host.dart';

/// In-memory stores only. Never falls through to OS credential storage.
class TestSecurityConfigStore implements SecurityConfigStore {
  SecurityConfig? value;
  @override
  Future<SecurityConfig?> read() async => value;
  @override
  Future<void> write(SecurityConfig config) async => value = config;
  @override
  Future<void> delete() async => value = null;
  @override
  Future<File> recoveryDocumentFile(String path) async =>
      throw UnsupportedError(
        'No recovery-document filesystem in this fixture.',
      );
}

/// Placeholder wrappers are only for an already-unlocked UI fixture.
/// Authentication/crypto tests must use real wrappers instead.
SecurityConfig testSecurityConfig() {
  final kdf = KdfParameters(
    salt: List.filled(16, 1),
    memoryKiB: 512,
    iterations: 1,
  );
  final wrapper = EncryptedKeyWrapper(
    nonce: List.filled(12, 1),
    cipherText: List.filled(32, 2),
    mac: List.filled(16, 3),
  );
  return SecurityConfig(
    ledgerId: 'fixture-ledger',
    credentialType: CredentialType.pin,
    primaryKdf: kdf,
    primaryWrapper: wrapper,
    recoveryKdf: kdf,
    recoveryWrapper: wrapper,
    recoveryConfirmed: true,
  );
}

Future<void> loadTestFonts() async {
  // Use the real Windows UI font where available. Other hosts still enforce
  // layout constraints using Flutter's test font; no golden baseline is changed.
  final font = File('C:/Windows/Fonts/segoeui.ttf');
  if (await font.exists()) {
    final loader = FontLoader('Segoe UI');
    loader.addFont(font.readAsBytes().then(ByteData.sublistView));
    await loader.load();
  }
}

Finder textField(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

/// Same SecurityApp widget as main.dart, with isolated unlocked-session state.
/// This exercises routing, modal stacking, lifecycle and controller wiring.
/// It does NOT claim to exercise native authentication or first-use encryption.
class ProductionAppHarness {
  ProductionAppHarness._(this.app, this.security);
  final AppController app;
  final SecurityController security;
  bool _disposed = false;

  static Future<ProductionAppHarness> create({
    bool withAccount = false,
    LedgerReader Function(LedgerReader)? readerFactory,
    QueryInterceptor? interceptor,
  }) async {
    final native = NativeDatabase.memory(setup: registerLedgerReadFunctions);
    final db = AppDatabase.forTesting(
      interceptor == null ? native : native.interceptWith(interceptor),
    );
    final app = AppController(
      db,
      clock: () => DateTime(2026, 9, 18, 12),
      reader: readerFactory?.call(SqlLedgerReader(db)),
    );
    try {
      await app.initialize();
      if (app.error != null) throw StateError(app.error!);
      if (withAccount) {
        await db.addAccount(
          name: 'Fixture bank',
          type: 'bank',
          openingBalanceMinor: 100000,
        );
        await app.reload();
      }
      final security =
          SecurityController(
              configStore: TestSecurityConfigStore(),
              secretStore: MemorySecuritySecretStore(),
              clock: () => DateTime(2026, 9, 18, 12),
            )
            ..config = testSecurityConfig()
            ..appController = app
            ..state = SecurityState.unlocked;
      return ProductionAppHarness._(app, security);
    } catch (_) {
      await app.closeDatabase();
      app.dispose();
      rethrow;
    }
  }

  Future<void> mount(
    WidgetTester tester, {
    Size size = const Size(1440, 1024),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await dispose();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(app.closeDatabase)),
        child: SecurityApp(controller: security),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final alreadyClosedByLock = security.appController == null;
    if (!alreadyClosedByLock) {
      await app.closeDatabase();
      app.dispose();
      security.appController = null;
    }
    security.dispose();
  }
}
