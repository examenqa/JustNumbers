import 'package:flutter_test/flutter_test.dart';

import 'support/production_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'refresh requests during a refresh are serialized without losing data',
    () async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      try {
        var requested = false;
        fixture.app.addListener(() {
          if (fixture.app.loading && !requested) {
            requested = true;
            fixture.app.reload();
          }
        });
        await Future.wait([fixture.app.reload(), fixture.app.reload()]);
        expect(requested, isTrue);
        expect(fixture.app.loading, isFalse);
        expect(fixture.app.error, isNull);
        expect(fixture.app.accounts.single.name, 'Fixture bank');
      } finally {
        await fixture.dispose();
      }
    },
  );
  test(
    'lock drains queued refresh and never restores cleared ledger state',
    () async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      try {
        final refresh = fixture.app.reload();
        await fixture.security.lock();
        await refresh;
        expect(fixture.security.appController, isNull);
        expect(fixture.app.accounts, isEmpty);
        expect(fixture.app.snapshot, isNull);
        expect(fixture.app.categories, isEmpty);
      } finally {
        await fixture.dispose();
      }
    },
  );
}
