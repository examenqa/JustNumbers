import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/file_export_service.dart';
import 'package:justnumbers/core/atomic_file.dart';
import 'package:justnumbers/core/report_csv.dart';
import 'package:justnumbers/security/screen_capture_protection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('spreadsheet-safe report fields', () {
    for (final value in [
      '=1+1',
      '+1+1',
      '-1+1',
      '@SUM(1,1)',
      '\u0001=1+1',
      '\u001f@SUM(1,1)',
      '+SUM(A1)',
      '-2+3',
      '@SUM(A1)',
      ' \t=1',
      '\ufeff=1',
      '\tplain',
      '\rplain',
      '\nplain',
    ]) {
      test('neutralizes ${jsonEncode(value)}', () {
        expect(ReportCsv.text(value), startsWith('"\''));
      });
    }
    test('preserves Unicode, quoting and line breaks as one quoted cell', () {
      expect(ReportCsv.text('₹ café, "tea"\nfood'), '"₹ café, ""tea""\nfood"');
      expect(ReportCsv.text('\u0000=1'), '"\' =1"');
      expect(ReportCsv.text('Groceries'), '"Groceries"');
    });
    test('amounts remain exact numeric cells including negative expenses', () {
      expect(ReportCsv.amount(-12345), '-123.45');
      expect(ReportCsv.amount(1), '0.01');
      expect(ReportCsv.amount(0), '0.00');
      expect(ReportCsv.amount(9007199254740991), '90071992547409.91');
    });
  });

  group('export provider contract', () {
    late Directory dir;
    setUp(
      () async => dir = await Directory.systemTemp.createTemp(
        'justnumbers-export-test-',
      ),
    );
    tearDown(() async => dir.delete(recursive: true));
    Future<String?> save(
      FileExportService service, {
      bool Function()? active,
    }) => service.saveText(
      title: 'Test export',
      fileName: 'report.csv',
      extension: 'csv',
      content: '₹ private',
      isSessionActive: active,
    );
    test(
      'desktop appends extension and replaces an existing complete file',
      () async {
        final file = File('${dir.path}/report.csv');
        await file.writeAsString('old');
        final service = FileExportService(
          nativeWritesBytes: false,
          picker:
              ({
                required title,
                required fileName,
                required extension,
                bytes,
              }) async {
                expect(bytes, isNull);
                return '${dir.path}/report';
              },
        );
        expect(await save(service), file.path);
        expect(await file.readAsString(), '₹ private');
        expect(await dir.list().length, 1);
      },
    );
    test(
      'mobile passes UTF-8 bytes and leaves provider URI unchanged',
      () async {
        Uint8List? supplied;
        final service = FileExportService(
          nativeWritesBytes: true,
          picker:
              ({
                required title,
                required fileName,
                required extension,
                bytes,
              }) async {
                supplied = bytes;
                expect(utf8.decode(bytes!), '₹ private');
                return 'content://documents/export/1';
              },
        );
        expect(await save(service), 'content://documents/export/1');
        expect(supplied, everyElement(0));
        expect(await dir.list().length, 0);
      },
    );
    test('cancellation produces no file', () async {
      final service = FileExportService(
        nativeWritesBytes: false,
        picker: ({
          required title,
          required fileName,
          required extension,
          bytes,
        }) async => null,
      );
      expect(await save(service), isNull);
      expect(await dir.list().length, 0);
    });
    test(
      'provider exception propagates and clears native byte buffer',
      () async {
        Uint8List? supplied;
        final service = FileExportService(
          nativeWritesBytes: true,
          picker:
              ({
                required title,
                required fileName,
                required extension,
                bytes,
              }) async {
                supplied = bytes;
                throw PlatformException(code: 'denied');
              },
        );
        await expectLater(save(service), throwsA(isA<PlatformException>()));
        expect(supplied, everyElement(0));
      },
    );
    test('lock while desktop picker is open does not replace output', () async {
      final file = File('${dir.path}/report.csv');
      await file.writeAsString('original');
      var active = true;
      final service = FileExportService(
        nativeWritesBytes: false,
        picker:
            ({
              required title,
              required fileName,
              required extension,
              bytes,
            }) async {
              active = false;
              return file.path;
            },
      );
      await expectLater(save(service, active: () => active), throwsStateError);
      expect(await file.readAsString(), 'original');
    });
    test('inactive session never opens a picker', () async {
      final service = FileExportService(
        picker:
            ({
              required title,
              required fileName,
              required extension,
              bytes,
            }) async {
              fail('Locked session opened picker');
            },
      );
      await expectLater(save(service, active: () => false), throwsStateError);
    });
    test(
      'guard after staging preserves existing output and removes staging file',
      () async {
        final file = File('${dir.path}/report.csv');
        await file.writeAsString('original');
        var checks = 0;
        await expectLater(
          AtomicFile.write(
            file,
            'secret',
            beforeCommit: () {
              if (++checks == 2) throw StateError('locked');
            },
          ),
          throwsStateError,
        );
        expect(await file.readAsString(), 'original');
        expect(await File('${file.path}.part').exists(), isFalse);
      },
    );
  });

  group('capture status reflects OS response', () {
    const channel = MethodChannel('app.justnumbers/screen_capture_protection');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));
    test('accepted, rejected and unavailable are distinct', () async {
      messenger.setMockMethodCallHandler(channel, (_) async => true);
      expect(await ScreenCaptureProtection.setEnabled(true), isTrue);
      expect(
        ScreenCaptureProtection.status.value,
        CaptureProtectionState.enabled,
      );
      await ScreenCaptureProtection.setEnabled(false);
      expect(
        ScreenCaptureProtection.status.value,
        CaptureProtectionState.disabled,
      );
      messenger.setMockMethodCallHandler(channel, (_) async => false);
      expect(await ScreenCaptureProtection.setEnabled(true), isFalse);
      expect(
        ScreenCaptureProtection.status.value,
        CaptureProtectionState.failed,
      );
      messenger.setMockMethodCallHandler(channel, null);
      await ScreenCaptureProtection.setEnabled(true);
      expect(
        ScreenCaptureProtection.status.value,
        CaptureProtectionState.unsupported,
      );
    });
    test(
      'requests are serialized and stale completion cannot override latest',
      () async {
        final first = Completer<bool>();
        final calls = <bool>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call.arguments as bool);
          return calls.length == 1 ? first.future : true;
        });
        final enabling = ScreenCaptureProtection.setEnabled(true);
        final disabling = ScreenCaptureProtection.setEnabled(false);
        await Future<void>.delayed(Duration.zero);
        expect(calls, [true]);
        first.complete(true);
        await enabling;
        await disabling;
        expect(calls, [true, false]);
        expect(
          ScreenCaptureProtection.status.value,
          CaptureProtectionState.disabled,
        );
      },
    );
  });
}
