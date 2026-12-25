import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/security/private_storage_policy.dart';
import 'package:justnumbers/security/security_controller.dart';
import 'package:justnumbers/security/device_secret_storage.dart';
import 'package:xml/xml.dart';
import 'support/production_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  test(
    'Android backup and transfer rules exclude every app storage domain',
    () {
      final manifest = XmlDocument.parse(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      );
      final app = manifest.findAllElements('application').single;
      expect(app.getAttribute('android:allowBackup'), 'false');
      expect(
        app.getAttribute('android:fullBackupContent'),
        '@xml/backup_rules',
      );
      expect(
        app.getAttribute('android:dataExtractionRules'),
        '@xml/data_extraction_rules',
      );
      const domains = {
        'root',
        'file',
        'database',
        'sharedpref',
        'external',
        'device_root',
        'device_file',
        'device_database',
        'device_sharedpref',
      };
      for (final (file, sections) in [
        ('backup_rules.xml', ['full-backup-content']),
        ('data_extraction_rules.xml', ['cloud-backup', 'device-transfer']),
      ]) {
        final doc = XmlDocument.parse(
          File('android/app/src/main/res/xml/$file').readAsStringSync(),
        );
        expect(doc.findAllElements('include'), isEmpty);
        for (final section in sections) {
          final excludes = doc
              .findAllElements(section)
              .single
              .findElements('exclude')
              .toList();
          expect(
            excludes.map((e) => e.getAttribute('domain')).toSet(),
            domains,
          );
          expect(excludes.every((e) => e.getAttribute('path') == '.'), isTrue);
        }
      }
    },
  );
  test(
    'iOS plist dictionaries contain paired unique keys with usage descriptions',
    () {
      final doc = XmlDocument.parse(
        File('ios/Runner/Info.plist').readAsStringSync(),
      );
      for (final dict in doc.findAllElements('dict')) {
        final children = dict.childElements.toList();
        expect(children.length.isEven, isTrue);
        final keys = <String>{};
        for (var i = 0; i < children.length; i += 2) {
          expect(children[i].name.local, 'key');
          expect(children[i + 1].name.local, isNot('key'));
          expect(keys.add(children[i].innerText), isTrue);
        }
      }
      final top = doc.rootElement.findElements('dict').single;
      expect(
        top.findElements('key').map((e) => e.innerText),
        containsAll([
          'NSLocalNetworkUsageDescription',
          'NSCameraUsageDescription',
          'NSFaceIDUsageDescription',
        ]),
      );
    },
  );
  test('iOS secret storage is non-synchronizing and device-bound', () {
    expect(
      deviceSecretStorage.iOptions.toMap()['accessibility'],
      'unlocked_this_device',
    );
    expect(deviceSecretStorage.iOptions.toMap()['synchronizable'], 'false');
  });
  group('iOS storage policy fails closed', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(
      () => messenger.setMockMethodCallHandler(
        PrivateStoragePolicy.channel,
        null,
      ),
    );
    test('successful OS confirmation allows storage initialization', () async {
      messenger.setMockMethodCallHandler(PrivateStoragePolicy.channel, (
        call,
      ) async {
        expect(call.method, 'excludeFromBackup');
        return true;
      });
      await PrivateStoragePolicy.apply(isIOS: true);
    });
    test(
      'missing bridge or refused OS policy rejects storage initialization',
      () async {
        await expectLater(
          PrivateStoragePolicy.apply(isIOS: true),
          throwsA(isA<PrivateStorageException>()),
        );
        messenger.setMockMethodCallHandler(
          PrivateStoragePolicy.channel,
          (_) async => false,
        );
        await expectLater(
          PrivateStoragePolicy.apply(isIOS: true),
          throwsA(isA<PrivateStorageException>()),
        );
        messenger.setMockMethodCallHandler(
          PrivateStoragePolicy.channel,
          (_) async => throw PlatformException(code: 'denied'),
        );
        await expectLater(
          PrivateStoragePolicy.apply(isIOS: true),
          throwsA(isA<PrivateStorageException>()),
        );
      },
    );
    test('other platforms do not call the iOS bridge', () async {
      messenger.setMockMethodCallHandler(
        PrivateStoragePolicy.channel,
        (_) async => fail('Unexpected native call'),
      );
      await PrivateStoragePolicy.apply(isIOS: false);
    });
  });

  Future<void> event(WidgetTester tester, String name) async {
    final done = Completer<void>();
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'app.justnumbers/session_events',
      const StandardMethodCodec().encodeMethodCall(MethodCall(name)),
      (_) => done.complete(),
    );
    await done.future;
    await tester.pumpAndSettle();
  }

  for (final name in ['sessionLocked', 'suspend']) {
    testWidgets('native $name dismisses active forms and keeps resume locked', (
      tester,
    ) async {
      final fixture = await ProductionAppHarness.create();
      await fixture.mount(tester);
      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add account').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await event(tester, name);
      expect(fixture.security.state, SecurityState.locked);
      expect(find.byType(AlertDialog), findsNothing);
      await event(tester, 'resumed');
      expect(fixture.security.state, SecurityState.locked);
      expect(fixture.security.appController, isNull);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'native sleep honors disabled immediate lock without exposing data while suspended',
    (tester) async {
      final fixture = await ProductionAppHarness.create();
      fixture.security.config!.lockOnSleep = false;
      await fixture.mount(tester);
      await event(tester, 'suspend');
      expect(fixture.security.state, SecurityState.unlocked);
      expect(find.text('Your ledger at a glance'), findsNothing);
      await event(tester, 'resumed');
      expect(find.text('Your ledger at a glance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
