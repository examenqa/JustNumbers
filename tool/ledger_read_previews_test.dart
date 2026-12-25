import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/presentation/security_gate.dart';

import '../test/support/production_app_harness.dart';
import '../test/support/controller_test_host.dart';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    for (final (family, path) in [
      ('Roboto', 'C:/Windows/Fonts/segoeui.ttf'),
      ('Ahem', 'C:/Windows/Fonts/segoeui.ttf'),
      (
        'MaterialIcons',
        '.toolchains/flutter-3.47.2/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ),
    ]) {
      final bytes = await File(path).readAsBytes();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  testWidgets('synthetic bounded-read screen previews', (tester) async {
    final f = await ProductionAppHarness.create(withAccount: true);
    final db = f.app.database;
    final account = f.app.accounts.single.id;
    final category = f.app.categories.firstWhere((c) => c.kind == 'expense');
    await db.addEntry(
      kind: 'income',
      occurredAt: DateTime(2026, 9, 1),
      amountMinor: 800000,
      accountId: account,
      description: 'Freelance project',
    );
    await db.addEntry(
      kind: 'expense',
      occurredAt: DateTime(2026, 9, 2),
      amountMinor: 125000,
      accountId: account,
      categoryId: category.id,
      description: 'Household spending',
    );
    await db.savePlanningItem(
      kind: 'budget',
      name: 'Household budget',
      categoryId: category.id,
      amountMinor: 200000,
    );
    await db.addLoan(
      name: 'Education loan',
      lender: 'Example lender',
      principalMinor: 1000000,
      startDate: DateTime(2026, 9, 1),
      annualRatePercent: 0,
      months: 10,
      emiMinor: 100000,
      dueDay: 10,
      interestMethod: 'reducing',
    );
    await f.app.reload();
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(f.dispose);
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      ControllerTestHost(
        onDispose: () => unawaited(tester.runAsync(f.app.closeDatabase)),
        child: RepaintBoundary(
          key: boundaryKey,
          child: SecurityApp(controller: f.security),
        ),
      ),
    );
    await tester.pumpAndSettle();
    const run = String.fromEnvironment('LEDGER_PREVIEW_RUN');
    if (run.isNotEmpty && !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(run)) {
      throw ArgumentError(
        'Preview run must be a single named child directory.',
      );
    }
    final directory = Directory(
      'build/ledger-read-previews${run.isEmpty ? '' : '/$run'}',
    );
    await tester.runAsync(() => directory.create(recursive: true));
    for (final page in [
      'Home',
      'Transactions',
      'Reports',
      'Planning',
      'Loans',
      'Accounts',
    ]) {
      // The initial Home screen has both a navigation label and a page title.
      if (page != 'Home') await tester.tap(find.text(page));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final picture = await boundary.toImage(pixelRatio: 1);
        final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
        final output = File('${directory.path}/${page.toLowerCase()}.png');
        if (await output.exists()) {
          throw StateError(
            'Preview already exists; choose a new LEDGER_PREVIEW_RUN.',
          );
        }
        await output.writeAsBytes(bytes!.buffer.asUint8List());
        picture.dispose();
      });
    }
  });
}
