import 'package:justnumbers/application/file_picker_gateway.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:file_picker/file_picker.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/presentation/security_gate.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/security_store.dart';
import 'support/production_app_harness.dart';

class _BackupPicker extends FilePickerGateway {
  _BackupPicker(this.path);
  final String path;
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => FilePickerResult([
    PlatformFile(name: 'ui-backup.jnbak', path: path, size: 1),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  testWidgets(
    'production setup confirmation, recovery unlock and fresh backup restore',
    (tester) async {
      final root = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('justnumbers-recovery-ui-'),
      ))!;
      final security = SecurityController(
        configStore: FileSecurityConfigStore(
          directory: Directory('${root.path}/config'),
        ),
        secretStore: MemorySecuritySecretStore(),
        encryption: DatabaseEncryptionService(
          documentsDirectory: Directory('${root.path}/data'),
        ),
      );
      final fresh = SecurityController(
        configStore: FileSecurityConfigStore(
          directory: Directory('${root.path}/fresh-config'),
        ),
        secretStore: MemorySecuritySecretStore(),
        encryption: DatabaseEncryptionService(
          documentsDirectory: Directory('${root.path}/fresh-data'),
        ),
      );
      tester.view.physicalSize = const Size(1440, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          if (security.appController != null) await security.lock();
          security.dispose();
          if (fresh.appController != null) await fresh.lock();
          fresh.dispose();
          await root.delete(recursive: true);
        });
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.runAsync(security.initialize);
      await tester.pumpWidget(SecurityApp(controller: security));
      await tester.pumpAndSettle();
      expect(find.text('Restore a backup'), findsOneWidget);
      await tester.enterText(textField('PIN (at least 6 digits)'), '735190');
      await tester.enterText(textField('Confirm PIN'), '735190');
      Future<void> waitFor(SecurityState state) async {
        final limit = DateTime.now().add(const Duration(seconds: 30));
        while (security.busy || security.state != state) {
          if (DateTime.now().isAfter(limit)) {
            fail('Expected $state, got ${security.state}: ${security.error}');
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }

      await tester.runAsync(() async {
        await tester.tap(find.text('Encrypt and protect this ledger'));
        await waitFor(SecurityState.confirmRecovery);
      });
      await tester.pumpAndSettle();
      expect(find.text('Save your recovery key'), findsOneWidget);
      expect(find.text('Your ledger at a glance'), findsNothing);
      final key = security.pendingRecoveryKey!;
      await tester.enterText(
        textField('Re-enter the complete recovery key'),
        'wrong',
      );
      await tester.tap(find.text('Confirm and continue'));
      await tester.pumpAndSettle();
      expect(find.text('The recovery key does not match.'), findsOneWidget);
      expect(security.state, SecurityState.confirmRecovery);
      await tester.enterText(
        textField('Re-enter the complete recovery key'),
        key,
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Confirm and continue'));
        await waitFor(SecurityState.unlocked);
      });
      await tester.pumpAndSettle();
      expect(find.text('Save your recovery key'), findsNothing);
      await tester.runAsync(() => security.lock());
      await tester.pumpAndSettle();
      await tester.runAsync(() => tester.tap(find.text('Recovery options')));
      await tester.pumpAndSettle();
      await tester.enterText(textField('Recovery key'), key);
      await tester.runAsync(() async {
        await tester.tap(find.text('Recover'));
        await waitFor(SecurityState.unlocked);
      });
      await tester.pumpAndSettle();
      expect(find.text('JustNumbers is locked'), findsNothing);
      expect(tester.takeException(), isNull);

      final path = '${root.path}/ui-backup.jnbak';
      await tester.runAsync(() async {
        await security.appController!.database.addAccount(
          name: 'UI recovery bank',
          type: 'checking',
          openingBalanceMinor: 55000,
        );
        await EncryptedBackupService(
          database: security.appController!.database,
          encryptionKey: security.sessionBackupKey!,
          ledgerId: security.config!.ledgerId,
          recoveryConfig: security.config,
        ).writeBackup(path);
        await fresh.initialize();
      });
      FilePickerGateway.platform = _BackupPicker(path);
      await tester.pumpWidget(
        SecurityApp(key: const ValueKey('fresh-install'), controller: fresh),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore a backup'));
      await tester.pumpAndSettle();
      expect(find.text('Selected backup: ui-backup.jnbak'), findsOneWidget);
      await tester.enterText(textField('Backup recovery key'), key);
      await tester.enterText(textField('PIN (at least 6 digits)'), '826491');
      await tester.enterText(textField('Confirm PIN'), '826491');
      await tester.ensureVisible(find.text('Restore and set new lock'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Restore and set new lock'));
        final limit = DateTime.now().add(const Duration(seconds: 30));
        while (fresh.busy || fresh.state != SecurityState.confirmRecovery) {
          if (DateTime.now().isAfter(limit)) {
            fail('Fresh restore failed: ${fresh.error}');
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
      expect(find.text('Save your recovery key'), findsOneWidget);
      expect(fresh.appController!.accounts.single.name, 'UI recovery bank');
      expect(fresh.pendingRecoveryKey, isNot(key));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Copy with warning'));
      await tester.pumpAndSettle();
      expect(find.text('Copy recovery key?'), findsOneWidget);
      await tester.runAsync(() => fresh.lock(reason: 'recovery-interrupted'));
      await tester.pumpAndSettle();
      expect(fresh.pendingRecoveryKey, isNull);
      expect(find.text('Copy recovery key?'), findsNothing);
      expect(find.text('Save your recovery key'), findsNothing);
      expect(find.text('JustNumbers is locked'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
