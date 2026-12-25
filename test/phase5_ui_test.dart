import 'package:justnumbers/application/file_picker_gateway.dart';

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/core/money.dart';

import 'support/production_app_harness.dart';

class ExportTestPicker extends FilePickerGateway {
  int calls = 0;
  Future<String?> Function()? result;
  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    calls++;
    return result?.call();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);
  setUpAll(() => FilePickerGateway.platform = ExportTestPicker());
  testWidgets('production refresh retains active search and selected page', (
    tester,
  ) async {
    final fixture = await ProductionAppHarness.create(withAccount: true);
    await fixture.mount(tester);
    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();
    final search = find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          w.decoration?.hintText == 'Search descriptions, accounts, categories',
    );
    await tester.enterText(search, 'fresh');
    await fixture.app.addEntry(
      kind: 'income',
      amount: const Money(12345),
      accountId: fixture.app.accounts.single.id,
      description: 'fresh payment',
      occurredAt: fixture.app.currentTime,
    );
    await tester.pumpAndSettle();
    expect(find.text('fresh payment'), findsOneWidget);
    expect(find.text('fresh'), findsOneWidget);
    await fixture.app.deleteEntry(
      (await fixture.app.database.getEntries()).single.id,
    );
    await tester.pumpAndSettle();
    expect(find.text('fresh payment'), findsNothing);
    expect(find.text('fresh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final scenario in ['cancel', 'provider error', 'lock']) {
    testWidgets('production report export handles $scenario', (tester) async {
      final previous = FilePickerGateway.platform;
      final picker = ExportTestPicker();
      FilePickerGateway.platform = picker;
      addTearDown(() => FilePickerGateway.platform = previous);
      final fixture = await ProductionAppHarness.create(withAccount: true);
      await fixture.app.addEntry(
        kind: 'income',
        amount: const Money(100),
        accountId: fixture.app.accounts.single.id,
        description: 'Report fixture',
        occurredAt: fixture.app.currentTime,
      );
      await fixture.mount(tester);
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export CSV'));
      await tester.pumpAndSettle();
      expect(find.text('Export an unencrypted report?'), findsOneWidget);
      expect(picker.calls, 0);
      if (scenario == 'cancel') {
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(picker.calls, 0);
      } else {
        final completion = Completer<String?>();
        picker.result = scenario == 'lock'
            ? () => completion.future
            : () async => throw PlatformException(code: 'denied');
        await tester.tap(find.widgetWithText(FilledButton, 'Export CSV'));
        await tester.pumpAndSettle();
        expect(picker.calls, 1);
        if (scenario == 'lock') {
          await fixture.security.lock();
          await tester.pumpAndSettle();
          completion.complete('not-written.csv');
          await tester.pumpAndSettle();
          expect(find.textContaining('Report exported to'), findsNothing);
          expect(find.text('Export an unencrypted report?'), findsNothing);
        } else {
          expect(find.textContaining('Report export failed:'), findsOneWidget);
          expect(
            tester
                .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Export CSV'),
                )
                .onPressed,
            isNotNull,
          );
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
  for (final scale in [1.0, 2.0]) {
    testWidgets('mobile primary pages fit at text scale $scale', (
      tester,
    ) async {
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        debugPrint(details.toString());
        oldHandler?.call(details);
      };
      addTearDown(() => FlutterError.onError = oldHandler);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final fixture = await ProductionAppHarness.create();
      await fixture.mount(tester, size: const Size(360, 640));
      expect(tester.takeException(), isNull, reason: 'Home');
      for (final page in [
        'Transactions',
        'Recurring',
        'Loans',
        'Reports',
        'Accounts',
        'Planning',
      ]) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
        final destination = find.descendant(
          of: find.byType(Drawer),
          matching: find.text(page),
        );
        await tester.scrollUntilVisible(
          destination,
          80,
          scrollable: find.descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(destination);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: page);
        if (page == 'Loans') {
          await tester.tap(find.text('EMI calculator').first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'EMI calculator');
        }
      }
    });
  }
}
