// Opt-in Deliverable A acceptance. Synthetic SQLCipher files only; no app data.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/data/ledger_read_models.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';
import 'package:justnumbers/core/loan_schedule.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../test/support/ledger_read_contract.dart';
import '../test/support/legacy_baseline_fixture.dart';
import '../test/support/recording_query_executor.dart';

part 'ledger_loan_scale.dart';

final _key = List<int>.filled(32, 73); // Public synthetic fixture key.
final _asOf = DateTime(2026, 9, 18);
const _payments = 1000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bounded ledger acceptance (explicit synthetic workload)', () async {
    final config = _Config();
    if (config.loanScale) {
      await _loanScale(config);
    } else if (config.mode == 'prepare') {
      await _prepare(config);
    } else {
      await _measure(config);
    }
  }, timeout: const Timeout(Duration(hours: 3)));
}

final class _Config {
  _Config() {
    if (!{'prepare', 'measure', 'interrupt', 'resume'}.contains(mode) ||
        !{'reads', 'baseline'}.contains(family) ||
        !{10000, 100000}.contains(size) ||
        (family != 'baseline' && {'interrupt', 'resume'}.contains(mode))) {
      throw ArgumentError('Explicit valid LEDGER_MODE/FAMILY/SIZE required.');
    }
    final root = p.normalize(p.absolute('build/ledger-read-fixtures'));
    const child = String.fromEnvironment('LEDGER_FIXTURE_DIR');
    if (loanScale &&
        (family != 'reads' ||
            size != 100000 ||
            child.isEmpty ||
            !{'prepare', 'measure'}.contains(mode))) {
      throw ArgumentError(
        '100k loan scale uses reads, a named fixture child, and prepare/measure.',
      );
    }
    if (child.isNotEmpty &&
        !RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_-]*$').hasMatch(child)) {
      throw ArgumentError(
        'LEDGER_FIXTURE_DIR must be a named child, not a path.',
      );
    }
    directory = child.isEmpty ? root : p.join(root, child);
    _checkNoLinks(directory);
    source = File(
      p.join(
        directory,
        '${family == 'reads' ? 'ledger' : 'legacy-prebaseline'}-$size.sqlite',
      ),
    );
    _checkNoLinks(source.path);
    _checkNoLinks(manifest.path);
    if (mode != 'prepare') {
      const requested = String.fromEnvironment('BENCHMARK_OUTPUT');
      final path = p.normalize(p.absolute(requested));
      if (requested.isEmpty ||
          !p.isWithin(p.absolute('.docs'), path) ||
          p.extension(path) != '.json') {
        throw ArgumentError('Explicit new JSON output inside .docs required.');
      }
      _checkNoLinks(path);
      output = File(path);
      _refuseExisting(output!);
    }
  }
  final mode = const String.fromEnvironment(
    'LEDGER_MODE',
    defaultValue: 'measure',
  );
  final family = const String.fromEnvironment('LEDGER_FAMILY');
  final size = const int.fromEnvironment('LEDGER_SIZE');
  final loanScale = const bool.fromEnvironment('LEDGER_LOAN_SCALE');
  late final String directory;
  late final File source;
  File? output;
  File get manifest => File('${source.path}.json');
}

void _checkNoLinks(String path) {
  var current = path;
  while (true) {
    if (FileSystemEntity.typeSync(current, followLinks: false) ==
        FileSystemEntityType.link) {
      throw ArgumentError('Fixture/output paths must not traverse links.');
    }
    final parent = p.dirname(current);
    if (parent == current) break;
    current = parent;
  }
}

void _refuseExisting(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw StateError('Refusing to overwrite ${file.path}');
  }
}

Future<void> _json(File file, Object data) async {
  _refuseExisting(file);
  await file.parent.create(recursive: true);
  await file.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(data)}\n',
    flush: true,
  );
}

Future<String> _digest(File file) async =>
    (await sha256.bind(file.openRead()).first).toString();

AppDatabase _open(File file, RecordingQueries recorder) =>
    AppDatabase.forTesting(
      NativeDatabase.createInBackground(
        file,
        readPool: 0,
        setup: (db) {
          DatabaseEncryptionService.configureConnection(db, _key);
          registerLedgerReadFunctions(db);
        },
      ).interceptWith(recorder),
    );

Future<int> _scalar(AppDatabase db, String sql) async =>
    (await db.customSelect(sql).getSingle()).data.values.single as int;

Future<Map<String, Object?>> _state(AppDatabase db) async {
  final counts = <String, int>{};
  final missing = <String, int>{};
  final emptyVectors = <String, int>{};
  final tombstones = <String, int>{};
  for (final entry in legacyTableTypes.entries) {
    counts[entry.key] = await _scalar(
      db,
      'SELECT COUNT(*) FROM ${entry.value}',
    );
    missing[entry.key] = await _scalar(
      db,
      "SELECT COUNT(*) FROM ${entry.value} WHERE content_hash=''",
    );
    emptyVectors[entry.key] = await _scalar(
      db,
      "SELECT COUNT(*) FROM ${entry.value} WHERE version_vector_json='{}'",
    );
    tombstones[entry.key] = await _scalar(
      db,
      'SELECT COUNT(*) FROM ${entry.value} WHERE deleted_at IS NOT NULL',
    );
  }
  return {
    'schema': await _scalar(db, 'PRAGMA user_version'),
    'counts': counts,
    'missingHashes': missing,
    'emptyVectors': emptyVectors,
    'tombstones': tombstones,
    'journals': await _scalar(db, 'SELECT COUNT(*) FROM sync_journal_entries'),
    'sequence': await db.getSetting('sync_sequence'),
    'lamport': await db.getSetting('sync_lamport'),
    'amountSum': await _scalar(
      db,
      'SELECT COALESCE(SUM(amount_minor),0) FROM ledger_entries',
    ),
    'postedExpense': await _scalar(
      db,
      "SELECT COALESCE(SUM(amount_minor),0) FROM ledger_entries WHERE kind='expense' AND deleted_at IS NULL AND status='cleared'",
    ),
    'brokenReferences': await _scalar(
      db,
      'SELECT COUNT(*) FROM ledger_entries e LEFT JOIN accounts a ON a.id=e.account_id LEFT JOIN categories c ON c.id=e.category_id WHERE a.id IS NULL OR (e.category_id IS NOT NULL AND c.id IS NULL)',
    ),
    'invalidLegacySplits': await _scalar(
      db,
      'SELECT COUNT(*) FROM transaction_splits s LEFT JOIN ledger_entries e ON e.id=s.transaction_id LEFT JOIN categories c ON c.id=s.category_id WHERE e.id IS NULL OR c.id IS NULL',
    ),
    'pending': await _scalar(
      db,
      "SELECT COUNT(*) FROM ledger_entries WHERE status='pending'",
    ),
  };
}

int _sum(Object? value) =>
    (value as Map).values.cast<int>().fold(0, (a, b) => a + b);

Future<void> _prepare(_Config c) async {
  _refuseExisting(c.source);
  _refuseExisting(c.manifest);
  await Directory(c.directory).create(recursive: true);
  final watch = Stopwatch()..start();
  final provenance = <String, Object?>{};
  if (c.family == 'baseline') {
    final original = File(p.join(c.directory, 'legacy-v1-${c.size}.sqlite'));
    _refuseExisting(original);
    final native = sqlite.sqlite3.open(original.path);
    try {
      DatabaseEncryptionService.configureConnection(native, _key);
      createLegacyBaselineFixture(
        native,
        entryCount: c.size,
        relatedCount: 201,
      );
      // Old-schema tombstones; no current hash/journal metadata is ever removed.
      native.execute(
        'UPDATE ledger_entries SET deleted_at=1767225600 WHERE id=?',
        ['transaction-000000'],
      );
      native.execute(
        'UPDATE transaction_splits SET deleted_at=1767225600 WHERE id=?',
        ['transaction_split-000000'],
      );
      native.execute("UPDATE ledger_entries SET status='pending' WHERE id=?", [
        'transaction-000001',
      ]);
      native.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    } finally {
      native.close();
    }
    provenance.addAll({
      'originalSchema': 1,
      'originalFile': original.path,
      'originalSha256': await _digest(original),
      'ddlSource': 'test/support/legacy_baseline_fixture.dart',
      'ddlSourceSha256': await _digest(
        File('test/support/legacy_baseline_fixture.dart'),
      ),
      'migration': 'AppDatabase supported v1-to-v4; no seedDefaults/controller/backfill in prepare',
    });
    await original.copy(c.source.path);
  }
  final recorder = RecordingQueries();
  final db = _open(c.source, recorder);
  late Map<String, Object?> state;
  late String financialDigest;
  Map<String, Object?>? expected;
  try {
    if (c.family == 'reads') {
      expected = await _seedReads(db, c.size);
      await db.backfillSyncBaseline();
      await db.validateLoanPaymentLinks();
    }
    state = await _state(db); // Forces the real migration, without preparation.
    expect(state['schema'], 4);
    expect(state['brokenReferences'], 0);
    expect(state['invalidLegacySplits'], 0);
    if (c.family == 'baseline') {
      expect(_sum(state['missingHashes']), c.size + 5 * 201);
      expect(_sum(state['emptyVectors']), c.size + 5 * 201);
      expect(state['journals'], 0);
      expect(state['sequence'], isNull);
      expect(state['lamport'], isNull);
      expect(state['amountSum'], c.size * 100);
      expect(state['postedExpense'], (c.size - 2) * 100);
      expect(state['pending'], 1);
      expect((state['counts'] as Map)['planning_item'], 0);
    } else {
      expect(_sum(state['missingHashes']), 0);
      expect(_sum(state['emptyVectors']), 0);
    }
    financialDigest = await _financialDigest(db);
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  } finally {
    await db.close();
  }
  await _json(c.manifest, {
    'family': c.family,
    'size': c.size,
    'fileSha256': await _digest(c.source),
    'state': state,
    'financialPayloadSha256': financialDigest,
    'expected': expected,
    'provenance': provenance,
    'generationMs': watch.elapsedMilliseconds,
    'correctnessPassed': true,
  });
}

Future<Map<String, Object?>> _seedReads(AppDatabase db, int count) async {
  await db.setSetting('device_id', 'synthetic-read-device');
  await db.setSetting('ledger_id', 'synthetic-read-ledger');
  await db.seedDefaults();
  for (var i = 0; i < 20; i++) {
    await db.addAccount(
      name: 'Bank $i',
      type: 'bank',
      openingBalanceMinor: 100000,
    );
  }
  final accounts = await db.getActiveAccounts();
  final expense = (await db.getVisibleCategories('expense')).first;
  final income = (await db.getVisibleCategories('income')).first;
  var expectedIncome = 0, expectedExpense = 0, reportCount = 0;
  var monthIncome = 0, monthExpense = 0;
  var historyIncome = 0, historyExpense = 0, historySamples = 0;
  for (var start = 0; start < count; start += 100) {
    await db.transaction(() async {
      for (var i = start; i < count && i < start + 100; i++) {
        final kind = i % 10 == 0
            ? 'income'
            : i % 10 == 1
            ? 'transfer'
            : 'expense';
        final amount = 100 + i % 17;
        final pending = i % 31 == 0;
        final occurredAt = DateTime(2026, 1, 1).add(Duration(days: i % 260));
        await db.addEntry(
          kind: kind,
          amountMinor: amount,
          occurredAt: DateTime(2026, 1, 1).add(Duration(days: i % 260)),
          accountId: accounts[i % 20].id,
          destinationAccountId: kind == 'transfer'
              ? accounts[(i + 1) % 20].id
              : null,
          categoryId: kind == 'transfer'
              ? null
              : kind == 'income'
              ? income.id
              : expense.id,
          status: pending ? 'pending' : 'cleared',
          description: 'Synthetic CAFÉ literal %_ row $i',
        );
        if (!pending && kind != 'transfer') {
          reportCount++;
          if (kind == 'income') {
            expectedIncome += amount;
          } else {
            expectedExpense += amount;
          }
          if (occurredAt.month == 9) {
            if (kind == 'income') {
              monthIncome += amount;
            } else {
              monthExpense += amount;
            }
          }
          if (occurredAt.month >= 6 && occurredAt.month <= 8) {
            historySamples++;
            if (kind == 'income') {
              historyIncome += amount;
            } else {
              historyExpense += amount;
            }
          }
        }
      }
    });
  }
  // Both are pending (0 and 31), so editing/deleting does not alter posted totals.
  for (final i in [0, 31]) {
    final rows = await db
        .customSelect(
          'SELECT id FROM ledger_entries WHERE description=? LIMIT 1',
          variables: [Variable<String>('Synthetic CAFÉ literal %_ row $i')],
        )
        .getSingle();
    final id = rows.read<String>('id');
    if (i == 0) {
      await db.updateEntry(
        id: id,
        kind: 'income',
        occurredAt: DateTime(2026, 1, 1),
        amountMinor: 100,
        accountId: accounts.first.id,
        categoryId: income.id,
        description: 'Corrected CAFÉ literal %_',
      );
    } else {
      await db.softDeleteEntry(id);
    }
  }
  await db.addLoan(
    name: 'High-payment-count synthetic loan',
    lender: 'Fixture',
    principalMinor: 1000000,
    startDate: DateTime(2026, 1, 1),
    annualRatePercent: 0,
    months: 120,
    emiMinor: 10000,
    dueDay: 10,
    interestMethod: 'reducing',
  );
  final loan = (await db.getLoans(asOf: _asOf)).single;
  for (var start = 0; start < _payments; start += 100) {
    await db.transaction(() async {
      for (var i = start; i < start + 100; i++) {
        await db.recordLoanPayment(
          loanId: loan.id,
          paidAt: DateTime(2026, 9, 1),
          amountMinor: 101,
          interestMinor: 1,
          accountId: accounts.first.id,
          description: 'Synthetic repayment $i',
          asOf: _asOf,
        );
      }
    });
  }
  await db.addRecurringTemplate(
    kind: 'expense',
    name: 'Future synthetic recurring',
    amountMinor: 500,
    accountId: accounts.first.id,
    categoryId: expense.id,
    startDate: DateTime(2027, 1, 1),
    frequency: 'monthly',
  );
  await db.savePlanningItem(
    kind: 'budget',
    name: 'Synthetic budget',
    amountMinor: 10000,
    categoryId: expense.id,
  );
  return {
    'baseEntries': count,
    'extraLoanPayments': _payments,
    'activeEntries': count + _payments - 1,
    'income': expectedIncome,
    'expense': expectedExpense + _payments * 101,
    'reportCount': reportCount + _payments,
    'loanId': loan.id,
    'principalPaid': _payments * 100,
    'cashPaid': _payments * 101,
    'monthIncome': monthIncome,
    'monthExpense': monthExpense + _payments * 101,
    'historyIncomeAverage': (historyIncome / 3).round(),
    'historyExpenseAverage': (historyExpense / 3).round(),
    'historySamples': historySamples,
  };
}

Future<Map<String, Object?>> _window(Future<void> Function() action) async {
  final start = ProcessInfo.currentRss;
  var peak = start, samples = 1;
  final sampler = Timer.periodic(const Duration(milliseconds: 5), (_) {
    final rss = ProcessInfo.currentRss;
    if (rss > peak) peak = rss;
    samples++;
  });
  final watch = Stopwatch()..start();
  try {
    await action();
  } finally {
    watch.stop();
    sampler.cancel();
  }
  final end = ProcessInfo.currentRss;
  if (end > peak) peak = end;
  return {
    'elapsedMs': watch.elapsedMicroseconds / 1000,
    'startingRssBytes': start,
    'sampledPeakRssBytes': peak,
    'endingRssBytes': end,
    'sampleIntervalMs': 5,
    'samples': samples,
    'includesDatabaseIsolate': true,
  };
}

Future<void> _measure(_Config c) async {
  final manifest =
      jsonDecode(await c.manifest.readAsString()) as Map<String, dynamic>;
  expect(manifest['correctnessPassed'], true);
  expect(manifest['family'], c.family);
  expect(manifest['size'], c.size);
  final sourceHash = await _digest(c.source);
  expect(sourceHash, manifest['fileSha256']);
  if (c.family == 'baseline') {
    final provenance = manifest['provenance'] as Map;
    final original = File(p.join(c.directory, 'legacy-v1-${c.size}.sqlite'));
    _checkNoLinks(original.path);
    expect(provenance['originalSchema'], 1);
    expect(provenance['originalFile'], original.path);
    expect(await _digest(original), provenance['originalSha256']);
    expect(
      await _digest(File('test/support/legacy_baseline_fixture.dart')),
      provenance['ddlSourceSha256'],
    );
  }
  final copyWatch = Stopwatch()..start();
  final restartDir = p.join(c.directory, 'restart-${c.size}');
  final restartManifest = File(p.join(restartDir, 'interrupted.json'));
  late final File copy;
  Map<String, dynamic>? restart;
  if (c.mode == 'resume') {
    _checkNoLinks(restartDir);
    _checkNoLinks(restartManifest.path);
    restart = jsonDecode(
      await restartManifest.readAsString(),
    ) as Map<String, dynamic>;
    expect(restart['sourceSha256'], sourceHash);
    copy = File(p.join(restartDir, 'interrupted.sqlite'));
    _checkNoLinks(copy.path);
    expect(await _digest(copy), restart['interruptedSha256']);
  } else {
    final Directory directory;
    if (c.mode == 'interrupt') {
      if (Directory(restartDir).existsSync()) {
        throw StateError('Restart directory already exists');
      }
      directory = await Directory(restartDir).create();
    } else {
      directory = await Directory(c.directory)
          .createTemp('measurement-${c.family}-${c.size}-');
    }
    copy = await c.source.copy(
      p.join(
        directory.path,
        c.mode == 'interrupt' ? 'interrupted.sqlite' : 'measure.sqlite',
      ),
    );
  }
  final copyMs = copyWatch.elapsedMilliseconds;
  final recorder = RecordingQueries();
  final db = _open(copy, recorder);
  final measurements = <String, Object?>{};
  final artifact = <String, Object?>{
    'family': c.family,
    'mode': c.mode,
    'size': c.size,
    'sourceSha256': sourceHash,
    'fixtureManifest': c.manifest.path,
    'workingCopy': copy.path,
    'copyOrResumeVerificationMs': copyMs,
    'measurements': measurements,
    'correctnessPassed': false,
    'timingKind': 'Flutter test JIT/debug; no latency threshold',
  };
  var completed = 0, maxBatch = 0;
  AppController? controller;
  final examinedByType = <String, int>{};
  try {
    final before = await _state(db);
    final financialDigest =
        manifest['financialPayloadSha256'] as String? ??
        await _financialDigest(db);
    artifact['financialFingerprintPreflightRequired'] =
        manifest['financialPayloadSha256'] == null;
    expect(before, restart?['state'] ?? manifest['state']);
    artifact['preconditions'] = before;
    final dimensions = before['counts'] as Map;
    final contract = LedgerReadContract(
      accounts: dimensions['account'] as int,
      categories: dimensions['category'] as int,
      loans: dimensions['loan'] as int,
    );
    recorder.onSelect = (r) {
      contract.check(r);
      for (final table in legacyTableTypes.entries) {
        if (LedgerReadContract.normalize(r.sql)
            .startsWith('select id from ${table.value} ')) {
          expect(r.rowCount, lessThanOrEqualTo(100));
          examinedByType.update(
            table.key,
            (n) => n + r.rowCount,
            ifAbsent: () => r.rowCount,
          );
        }
      }
    };
    recorder.enabled = true;
    recorder.scope = c.family == 'reads'
        ? 'initializedControllerStartup'
        : 'legacyBaselinePreparation';
    var cancelled = false;
    void progress(int n) {
      final batch = n - completed;
      if (batch == 0) return;
      expect(batch, inInclusiveRange(1, 100));
      if (batch > maxBatch) maxBatch = batch;
      completed = n;
      if (c.mode == 'interrupt') cancelled = true;
    }

    final preparation = await _window(() async {
      try {
        if (c.family == 'reads') {
          final app = controller = AppController(db, clock: () => _asOf);
          void observedProgress() => progress(app.preparationCompleted);
          app.addListener(observedProgress);
          try {
            await app.initialize();
          } finally {
            app.removeListener(observedProgress);
          }
          expect(app.error, isNull);
          expect(app.snapshot, isNotNull);
        } else {
          await db.backfillSyncBaseline(
            isCancelled: () => cancelled,
            onProgress: progress,
          );
        }
        expect(c.mode, isNot('interrupt'));
      } on StateError catch (e) {
        if (c.mode != 'interrupt' || e.message != 'Preparation cancelled') {
          rethrow;
        }
        expect(completed, 100); // First table has 201 accounts in this fixture.
      }
    });
    measurements[recorder.scope] = preparation;
    artifact['committedExamined'] = completed;
    artifact['examinedByType'] = Map.of(examinedByType);
    artifact['maximumCommittedBatch'] = maxBatch;
    recorder.enabled = false;
    final after = await _state(db);
    artifact['postconditions'] = after;
    expect(await _financialDigest(db), financialDigest);
    artifact['unchangedFinancialPayloadSha256'] = financialDigest;
    for (final key in [
      'schema',
      'counts',
      'tombstones',
      'amountSum',
      'postedExpense',
      'brokenReferences',
      'invalidLegacySplits',
      'pending',
    ]) {
      expect(after[key], before[key], reason: key);
    }
    if (c.family == 'baseline') {
      final total = _sum(before['counts']);
      final journals = c.mode == 'interrupt' ? completed : total;
      expect(after['journals'], journals);
      expect(after['sequence'], '$journals');
      expect(after['lamport'], '$journals');
      expect(_sum(after['missingHashes']), total - journals);
      expect(_sum(after['emptyVectors']), total - journals);
      expect(
        await _scalar(
          db,
          'SELECT COUNT(DISTINCT local_sequence) FROM sync_journal_entries',
        ),
        journals,
      );
      expect(
        await _scalar(
          db,
          'SELECT COUNT(*) FROM (SELECT record_type,record_id,content_hash,version_vector_json FROM sync_journal_entries GROUP BY record_type,record_id,content_hash,version_vector_json HAVING COUNT(*)<>1)',
        ),
        0,
      );
      final byType = <String, int>{};
      for (final type in legacyTableTypes.keys) {
        byType[type] = await _scalar(
          db,
          "SELECT COUNT(*) FROM sync_journal_entries WHERE record_type='$type'",
        );
        expect(
          byType[type],
          c.mode == 'interrupt'
              ? (type == 'account' ? 100 : 0)
              : dimensions[type],
        );
      }
      artifact['journalCountByType'] = byType;
      if (c.mode != 'interrupt') {
        // Deliberately more dimension groups than a transaction page. This is
        // a different fixture shape, not a pure before/after speed comparison.
        recorder.enabled = true;
        recorder.scope = 'metadata201DimensionReloadAndReport';
        measurements[recorder.scope] = await _window(() async {
          final reader = SqlLedgerReader(db);
          final snapshot = await reader.reloadSnapshot(_asOf);
          expect(snapshot.accounts.length, 201);
          expect(snapshot.categories.length, 201);
          expect(
            snapshot.home.facts.combinedBalanceMinor,
            2010000 - (c.size - 2) * 100,
          );
          final report = await reader.reportSummary(ReportRange.all, _asOf);
          expect(report.expenseMinor, (c.size - 2) * 100);
          expect(report.expensesByDisplayName.length, 201);
          final budget = await reader.budgetSpending(
            DateTime(2026, 1, 1),
            _asOf,
          );
          expect(budget.length, 201);
          expect(
            budget.values.fold<int>(0, (a, b) => a + b),
            (c.size - 2) * 100,
          );
        });
        recorder.enabled = false;
      }
    } else {
      expect(after, before);
      final reader = SqlLedgerReader(db);
      final expected = manifest['expected'] as Map;
      recorder.enabled = true;
      Future<void> measure(String name, Future<void> Function() action) async {
        recorder.scope = name;
        measurements[name] = await _window(action);
      }

      await measure('warmReload', () async {
        await controller!.reload();
        expect(controller!.error, isNull);
        final snapshot = controller!.snapshot!;
        expect(snapshot.home.totalEntries, expected['activeEntries']);
        expect(snapshot.home.recent.length, 7);
        expect(
          snapshot.home.facts.incomeThisMonthMinor,
          expected['monthIncome'],
        );
        expect(
          snapshot.home.facts.expensesThisMonthMinor,
          expected['monthExpense'],
        );
        expect(
          snapshot.home.facts.combinedBalanceMinor,
          2000000 + (expected['income'] as int) - (expected['expense'] as int),
        );
      });
      await measure('page0', () async {
        expect((await reader.entriesPage()).rows.length, 50);
      });
      await measure('deepPage', () async {
        final page = await reader.entriesPage(
          page: ((expected['activeEntries'] as int) - 1) ~/ 50,
        );
        expect(
          page.rows.length,
          ((expected['activeEntries'] as int) - 1) % 50 + 1,
        );
      });
      await measure('unicodeLiteralSearch', () async {
        final page = await reader.entriesPage(query: 'café literal %_');
        expect(page.matchedCount, c.size - 1);
        expect(page.rows.length, 50);
      });
      await measure('allTimeReport', () async {
        final report = await reader.reportSummary(ReportRange.all, _asOf);
        expect(report.incomeMinor, expected['income']);
        expect(report.expenseMinor, expected['expense']);
        expect(report.entryCount, expected['reportCount']);
      });
      await measure('budgetSummary', () async {
        final spending = await reader.budgetSpending(_asOf, _asOf);
        expect(
          spending.values.fold<int>(0, (a, b) => a + b),
          expected['monthExpense'],
        );
      });
      await measure('estimates', () async {
        final estimate = await reader.estimate(_asOf);
        expect(estimate.incomeMinor, expected['historyIncomeAverage']);
        expect(estimate.expenseMinor, expected['historyExpenseAverage']);
        expect(estimate.samples, expected['historySamples']);
      });
      await measure('loan1000Payments', () async {
        final totals = (await reader.loanPaymentTotals(
          _asOf,
        ))[expected['loanId']]!;
        expect(totals.principalMinor, expected['principalPaid']);
        expect(totals.cashMinor, expected['cashPaid']);
        expect(
          (await reader.reconciledLoans(_asOf)).single.outstandingMinor,
          1000000 - (expected['principalPaid'] as int),
        );
      });
      recorder.enabled = false;
    }
    if (c.mode != 'interrupt') {
      // Bounded production integrity check authenticates canonical payloads,
      // vectors and current records, one matching journal at a time.
      final postWatch = Stopwatch()..start();
      recorder.enabled = true;
      recorder.scope = 'postValidationNoOp';
      await db.backfillSyncBaseline();
      recorder.enabled = false;
      expect(await _state(db), after);
      artifact['postValidationMsExcluded'] = postWatch.elapsedMilliseconds;
      artifact['canonicalIntegrityAndNoOpPassed'] = true;
    }
    artifact['maxRawRows'] = contract.maxRawRows;
    artifact['maxJournalPayloadRows'] = contract.maxJournalRows;
    artifact['maxRowsByScope'] = contract.maxByScope;
    artifact['observedSelectCount'] = recorder.selectCount;
    artifact['retainedDiagnosticObservations'] = recorder.selects.length;
    expect(contract.maxRawRows, lessThanOrEqualTo(50));
    expect(contract.maxJournalRows, lessThanOrEqualTo(1));
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    artifact['correctnessPassed'] = true;
  } finally {
    if (controller != null) {
      await controller!.closeDatabase();
      controller!.dispose();
    } else {
      await db.close();
    }
  }
  if (c.mode == 'interrupt') {
    await _json(restartManifest, {
      'sourceSha256': sourceHash,
      'interruptedSha256': await _digest(copy),
      'committed': completed,
      'state': artifact['postconditions'],
      'attempt': artifact,
    });
    artifact['expectedCancellation'] = true;
    artifact['separateMidBatchFault'] = await _faultAndRestart(c);
  }
  expect(await _digest(c.source), sourceHash);
  artifact['workingCopyBytes'] = await copy.length();
  artifact['sourceUnchanged'] = true;
  await _json(c.output!, artifact);
}

Future<Map<String, Object?>> _faultAndRestart(_Config c) async {
  final directory = await Directory(c.directory)
      .createTemp('injected-fault-${c.size}-');
  final file = await c.source.copy(p.join(directory.path, 'fault.sqlite'));
  final recorder = RecordingQueries();
  final db = _open(file, recorder);
  try {
    final before = await _state(db);
    final originalFinancialDigest = await _financialDigest(db);
    var inserts = 0;
    recorder.beforeWrite = (sql, args) {
      if (sql.startsWith('INSERT INTO "sync_journal_entries"') &&
          ++inserts == 3) {
        throw StateError('Synthetic mid-batch journal failure');
      }
    };
    final failure = await _window(() async {
      await expectLater(
        db.backfillSyncBaseline(),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'cause',
            'Synthetic mid-batch journal failure',
          ),
        ),
      );
    });
    expect(inserts, 3);
    expect(
      await _state(db),
      before,
    ); // Vectors, hashes, journals and stamps roll back.
    expect(await _financialDigest(db), originalFinancialDigest);
    recorder.beforeWrite = null;
    final restart = await _window(db.backfillSyncBaseline);
    final after = await _state(db);
    expect(_sum(after['missingHashes']), 0);
    expect(_sum(after['emptyVectors']), 0);
    expect(after['journals'], _sum(before['counts']));
    expect(after['sequence'], '${_sum(before['counts'])}');
    expect(after['lamport'], '${_sum(before['counts'])}');
    for (final key in [
      'counts',
      'tombstones',
      'amountSum',
      'postedExpense',
      'brokenReferences',
      'invalidLegacySplits',
    ]) {
      expect(after[key], before[key]);
    }
    await db.backfillSyncBaseline();
    expect(await _state(db), after);
    expect(await _financialDigest(db), originalFinancialDigest);
    return {
      'faultKind': 'injected third journal insert, not cancellation',
      'failedAttempt': failure,
      'restart': restart,
      'rollbackVerified': true,
      'canonicalIntegrityAndNoOpPassed': true,
      'workingCopy': file.path,
    };
  } finally {
    await db.close();
  }
}

// Independent bounded verification of every financial field and tombstone,
// excluding only the three baseline metadata columns that are allowed to change.
Future<String> _financialDigest(AppDatabase db) async {
  final result = _DigestSink();
  final sink = sha256.startChunkedConversion(result);
  for (final table in legacyTableTypes.values) {
    String? cursor;
    while (true) {
      final rows = await db
          .customSelect(
            'SELECT * FROM $table '
            '${cursor == null ? '' : 'WHERE id > ? '}ORDER BY id ASC LIMIT 100',
            variables: [if (cursor != null) Variable<String>(cursor)],
          )
          .get();
      expect(rows.length, lessThanOrEqualTo(100));
      if (rows.isEmpty) break;
      for (final row in rows) {
        final fields = Map<String, Object?>.from(row.data)
          ..remove('content_hash')
          ..remove('version_vector_json')
          ..remove('sync_schema_version');
        sink.add(utf8.encode('$table:${jsonEncode(fields)}\n'));
      }
      cursor = rows.last.read<String>('id');
    }
  }
  sink.close();
  return result.value.toString();
}

final class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}
