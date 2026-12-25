import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/presentation/security_gate.dart';
import 'package:justnumbers/security/security_controller.dart';

import 'support/production_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  testWidgets(
    'production Accounts form can be cancelled without creating data',
    (tester) async {
      final fixture = await ProductionAppHarness.create();
      await fixture.mount(tester);
      expect(find.byType(SecurityApp), findsOneWidget);
      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add account').first);
      await tester.pumpAndSettle();
      await tester.enterText(textField('Account name'), 'Unsaved account');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await fixture.app.database.getActiveAccounts(), isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'production Transactions action opens a transaction form, not account setup',
    (tester) async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      await fixture.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add entry').first);
      await tester.pumpAndSettle();
      expect(textField('Amount'), findsOneWidget);
      expect(textField('Account name'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await fixture.app.database.getEntries(), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'production lock removes an active form and clears loaded ledger data',
    (tester) async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      await fixture.mount(tester);
      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add account').first);
      await tester.pumpAndSettle();
      await tester.enterText(textField('Account name'), 'Private draft');
      await fixture.security.lock(reason: 'phase-one-test');
      await tester.pumpAndSettle();
      expect(fixture.security.state, SecurityState.locked);
      expect(find.text('JustNumbers is locked'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Private draft'), findsNothing);
      expect(find.text('Fixture bank'), findsNothing);
      expect(fixture.app.accounts, isEmpty);
      expect(fixture.app.snapshot, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
