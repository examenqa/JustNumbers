import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/core/planning.dart';
import 'package:justnumbers/core/posting_policy.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/presentation/pages/home_transactions.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support/production_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  test('new native engine reads and writes an old SQLCipher fixture', () async {
    final folder = await Directory.systemTemp.createTemp(
      'justnumbers-cipher-compat-',
    );
    final file = await File('test/fixtures/sqlcipher-4.17.0.sqlite')
        .copy('${folder.path}/copy.sqlite');
    final db = sqlite3.open(file.path);
    try {
      DatabaseEncryptionService.configureConnection(db, List.filled(32, 17));
      expect(
        db.select('SELECT note FROM compatibility_probe').single['note'],
        'Synthetic compatibility fixture; no private data',
      );
      db.execute(
        "INSERT INTO compatibility_probe VALUES (2, 'New engine write')",
      );
      expect(db.select('PRAGMA integrity_check').single.values.single, 'ok');
    } finally {
      db.close();
    }
    final reopened = sqlite3.open(file.path);
    try {
      DatabaseEncryptionService.configureConnection(
        reopened,
        List.filled(32, 17),
      );
      expect(
        reopened
            .select('SELECT count(*) AS n FROM compatibility_probe')
            .single['n'],
        2,
      );
    } finally {
      reopened.close();
      await folder.delete(recursive: true);
    }
  });

  test('prepared posting/month predicates preserve UTC and local calendar semantics', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.addAccount(name: 'Test', type: 'bank', openingBalanceMinor: 0);
      await db.addEntry(
        kind: 'expense',
        description: 'Posting predicate fixture',
        occurredAt: DateTime(2026, 9, 19),
        amountMinor: 100,
        accountId: (await db.getActiveAccounts()).single.id,
      );
      final sample = (await db.getEntries()).single;
      for (final asOf in [
        DateTime(2026, 9, 19, 8),
        DateTime.utc(2026, 9, 19, 23),
        DateTime(2028, 2, 29),
        DateTime(2026, 12, 31),
      ]) {
        final prepared = PostingPolicy.postedThrough(asOf);
        final inMonth = PostingPolicy.inMonth(asOf);
        for (final utc in [false, true]) {
          for (var offset = -35; offset <= 35; offset++) {
            final base = asOf.add(Duration(days: offset));
            final date = utc
                ? DateTime.utc(base.year, base.month, base.day, 23, 59)
                : DateTime(base.year, base.month, base.day, 23, 59);
            for (final status in ['cleared', 'pending', 'skipped']) {
              final entry = sample.copyWith(occurredAt: date, status: status);
              final expected =
                  status == 'cleared' &&
                  !PostingPolicy.day(date).isAfter(PostingPolicy.day(asOf));
              expect(prepared(entry), expected);
              expect(
                inMonth(date),
                date.year == asOf.year && date.month == asOf.month,
              );
            }
          }
        }
      }
      expect(
        PostingPolicy.postedThrough(DateTime(2026, 9, 19))(
          sample.copyWith(deletedAt: Value(DateTime.now())),
        ),
        isFalse,
      );
    } finally {
      await db.close();
    }
  });

  test('single-pass category totals match individual budgets', () async {
    final fixture = await ProductionAppHarness.create(withAccount: true);
    try {
      final db = fixture.app.database;
      final categories = fixture.app.categories
          .where((c) => c.kind == 'expense')
          .take(3)
          .toList();
      for (var i = 0; i < 12; i++) {
        await db.addEntry(
          kind: 'expense',
          description: 'Budget total fixture',
          occurredAt: fixture.app.currentTime,
          amountMinor: 100,
          accountId: fixture.app.accounts.single.id,
          categoryId: categories[i % 3].id,
          status: i < 9 ? 'cleared' : 'pending',
        );
      }
      await fixture.app.reload();
      final totals = PlanningMath.spentByCategory(
        await db.getEntries(),
        fixture.app.currentTime,
        asOf: fixture.app.currentTime,
      );
      expect(totals.values, everyElement(300));
      for (final category in categories) {
        expect(
          PlanningMath.spent(
            await db.getEntries(),
            category.id,
            fixture.app.currentTime,
            asOf: fixture.app.currentTime,
          ),
          300,
        );
      }
    } finally {
      await fixture.dispose();
    }
  });

  testWidgets(
    '101 stored transactions use bounded pages and searching resets pagination',
    (tester) async {
      final fixture = await ProductionAppHarness.create(withAccount: true);
      for (var i = 0; i < 101; i++) {
        await fixture.app.database.addEntry(
          kind: 'expense',
          occurredAt: fixture.app.currentTime.subtract(Duration(minutes: i)),
          amountMinor: 100,
          accountId: fixture.app.accounts.single.id,
          description: 'Record $i',
        );
      }
      await fixture.app.reload();
      final first = await fixture.app.readLedger((r) => r.entriesPage());
      expect(first.rows, hasLength(50));
      expect(first.totalCount, 101);
      await fixture.mount(tester);
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      expect(find.text('Record 0'), findsOneWidget);
      await tester.tap(find.byTooltip('Next transaction page'));
      await tester.pumpAndSettle();
      expect(find.text('Record 0'), findsNothing);
      expect(find.text('Record 50'), findsOneWidget);
      final search = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText ==
                'Search descriptions, accounts, categories',
      );
      await tester.enterText(search, 'Record 100');
      await tester.pumpAndSettle();
      expect(find.byType(EntryTile), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EntryTile),
          matching: find.text('Record 100'),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Next transaction page'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
