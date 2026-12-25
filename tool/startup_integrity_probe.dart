// Opt-in diagnosis only. No production code, private ledger or accepted A output
// is modified. Used by both the Flutter test and Windows profile entry points.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/data/ledger_read_models.dart';
import 'package:justnumbers/data/ledger_reader.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:path/path.dart' as p;

const _tables = {
  'account': 'accounts',
  'category': 'categories',
  'transaction': 'ledger_entries',
  'transaction_split': 'transaction_splits',
  'recurring_template': 'recurring_templates',
  'loan': 'loans',
  'planning_item': 'planning_items',
};
final _asOf = DateTime(2026, 9, 18);
void _require(bool value, String message) {
  if (!value) throw StateError(message);
}

Future<String> _hash(File f) async =>
    (await sha256.bind(f.openRead()).first).toString();
void _noLinks(String path) {
  var current = p.absolute(path);
  while (true) {
    _require(
      FileSystemEntity.typeSync(current, followLinks: false) !=
          FileSystemEntityType.link,
      'Linked path refused: $current',
    );
    final parent = p.dirname(current);
    if (parent == current) break;
    current = parent;
  }
}

Future<void> _newJson(File f, Object data) async {
  _noLinks(f.path);
  _require(!f.existsSync(), 'Refusing existing output ${f.path}');
  await f.parent.create(recursive: true);
  await f.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(data)}\n',
    flush: true,
  );
}

class _Stats {
  int calls = 0, rows = 0, maxRows = 0, micros = 0;
  void add(int us, int count) {
    calls++;
    rows += count;
    micros += us;
    if (count > maxRows) maxRows = count;
  }

  Map<String, Object> json() => {
    'calls': calls,
    'returnedRows': rows,
    'maximumRows': maxRows,
    'awaitedMs': micros / 1000,
  };
}

class _Trace extends QueryInterceptor {
  String stage = 'unmeasured';
  final Map<String, Map<String, _Stats>> stages = {};
  // Fixed SQL shapes only. Arguments and financial values are never retained.
  final Map<String, String> _shapeCache = {};
  final Map<String, String> examples = {};
  final Map<String, Object> windows = {};
  int maxIds = 0, maxJournal = 0, examinedIds = 0;
  String shape(String sql) => _shapeCache.putIfAbsent(sql, () {
    _require(_shapeCache.length < 200, 'Unexpected profiling SQL cardinality');
    final s = sql
        .toLowerCase()
        .replaceAll('"', '')
        .replaceAll(RegExp(r'\s+'), ' ');
    final String label;
    if (s.startsWith('select id from ')) {
      label = 'keyset_ids';
    } else if (s.contains('from sync_journal_entries') &&
        s.contains('payload_json')) {
      label = 'journal_payload';
    } else if (s.startsWith('select * from sync_journal_entries')) {
      label = 'journal_payload';
    } else if (s.contains('select exists')) {
      label = 'journal_exists';
    } else if (s.startsWith('select * from app_settings')) {
      label = 'settings_read';
    } else if (s.startsWith('select *') && s.contains('where id = ?')) {
      label = 'record_payload';
    } else if (s.startsWith('update ') && s.contains('content_hash=')) {
      label = 'hash_write';
    } else if (s.startsWith('update ') && s.contains('version_vector_json=')) {
      label = 'vector_write';
    } else if (s.startsWith('insert into app_settings')) {
      label = 'settings_write';
    } else if (s.startsWith('insert into sync_journal_entries')) {
      label = 'journal_insert';
    } else if (s.startsWith('select ') || s.startsWith('with ')) {
      label = 'other_select';
    } else {
      label = 'other_statement';
    }
    examples.putIfAbsent(label, () => sql);
    return label;
  });
  void record(String label, int us, int rows) {
    if (stage == 'unmeasured') return;
    stages
        .putIfAbsent(stage, () => {})
        .putIfAbsent(label, _Stats.new)
        .add(us, rows);
  }

  Future<T> call<T>(String label, Future<T> Function() f) async {
    final w = Stopwatch()..start();
    try {
      return await f();
    } finally {
      record(label, w.elapsedMicroseconds, 0);
    }
  }

  Future<T> window<T>(String name, Future<T> Function() action) async {
    final previous = stage;
    stage = name;
    final start = ProcessInfo.currentRss;
    var peak = start, samples = 1;
    final timer = Timer.periodic(const Duration(milliseconds: 5), (_) {
      final rss = ProcessInfo.currentRss;
      if (rss > peak) peak = rss;
      samples++;
    });
    final w = Stopwatch()..start();
    try {
      return await action();
    } finally {
      w.stop();
      timer.cancel();
      final end = ProcessInfo.currentRss;
      windows[name] = {
        'elapsedMs': w.elapsedMicroseconds / 1000,
        'startingRssBytes': start,
        'peakRssBytes': peak > end ? peak : end,
        'endingRssBytes': end,
        'sampleIntervalMs': 5,
        'samples': samples,
      };
      stage = previous;
    }
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor e,
    String sql,
    List<Object?> args,
  ) async {
    final w = Stopwatch()..start();
    final rows = await e.runSelect(sql, args);
    final us = w.elapsedMicroseconds;
    if (stage != 'unmeasured') {
      final label = shape(sql);
      record(label, us, rows.length);
      if (label == 'keyset_ids' && stage == 'integrity') {
        _require(rows.length <= 100, 'Integrity ID bound');
        examinedIds += rows.length;
        if (rows.length > maxIds) maxIds = rows.length;
      }
      if (label == 'journal_payload') {
        _require(rows.length <= 1, 'Matching journal bound');
        if (rows.length > maxJournal) maxJournal = rows.length;
      }
    }
    return rows;
  }

  @override
  TransactionExecutor beginTransaction(QueryExecutor e) {
    record('begin_transaction', 0, 0);
    return e.beginTransaction();
  }

  @override
  Future<void> commitTransaction(TransactionExecutor e) =>
      call('commit', e.send);
  @override
  Future<void> rollbackTransaction(TransactionExecutor e) =>
      call('rollback', e.rollback);
  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) =>
      call(shape(s), () => e.runInsert(s, a));
  @override
  Future<int> runUpdate(QueryExecutor e, String s, List<Object?> a) =>
      call(shape(s), () => e.runUpdate(s, a));
  @override
  Future<int> runDelete(QueryExecutor e, String s, List<Object?> a) =>
      call(shape(s), () => e.runDelete(s, a));
  @override
  Future<void> runCustom(QueryExecutor e, String s, List<Object?> a) =>
      call(shape(s), () => e.runCustom(s, a));
}

class _Database extends AppDatabase {
  _Database(super.executor, this.trace) : super.forTesting();
  final _Trace trace;
  int committed = 0, maxBatch = 0;
  @override
  Future<void> backfillSyncBaseline({
    bool Function()? isCancelled,
    void Function(int)? onProgress,
  }) => trace.window(
    'integrity',
    () => super.backfillSyncBaseline(
      isCancelled: isCancelled,
      onProgress: (n) {
        final batch = n - committed;
        _require(batch > 0 && batch <= 100, 'Committed batch bound');
        if (batch > maxBatch) maxBatch = batch;
        committed = n;
        onProgress?.call(n);
      },
    ),
  );
  @override
  Future<void> seedDefaults() =>
      trace.window('seed_defaults', super.seedDefaults);
  @override
  Future<void> materializeDueRecurring({DateTime? through}) => trace.window(
    'recurring',
    () => super.materializeDueRecurring(through: through),
  );
}

class _Reader implements LedgerReader {
  _Reader(this.db, this.trace);
  final AppDatabase db;
  final _Trace trace;
  @override
  Future<ReloadSnapshot> reloadSnapshot(DateTime asOf) =>
      trace.window('snapshot', () => SqlLedgerReader(db).reloadSnapshot(asOf));
  // AppController.initialize only requests reloadSnapshot; do not substitute
  // invented summaries for any other operation in a future expanded probe.
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<Map<String, Object?>> _state(AppDatabase db) async {
  Future<int> scalar(String s) async =>
      (await db.customSelect(s).getSingle()).data.values.single as int;
  final result = <String, Object?>{};
  for (final table in _tables.values) {
    result[table] =
        (await db
                .customSelect(
                  "SELECT COUNT(*) AS n, SUM(CASE WHEN content_hash='' THEN 1 ELSE 0 END) AS missing, SUM(CASE WHEN version_vector_json='{}' THEN 1 ELSE 0 END) AS empty_vectors, SUM(CASE WHEN deleted_at IS NOT NULL THEN 1 ELSE 0 END) AS deleted FROM $table",
                )
                .getSingle())
            .data;
  }
  result['journals'] = await scalar(
    'SELECT COUNT(*) FROM sync_journal_entries',
  );
  result['sequence'] = await db.getSetting('sync_sequence');
  result['lamport'] = await db.getSetting('sync_lamport');
  result['amountSum'] = await scalar(
    'SELECT COALESCE(SUM(amount_minor),0) FROM ledger_entries',
  );
  result['postedExpense'] = await scalar(
    "SELECT COALESCE(SUM(amount_minor),0) FROM ledger_entries WHERE kind='expense' AND status='cleared' AND deleted_at IS NULL",
  );
  result['uniqueSequences'] = await scalar(
    'SELECT COUNT(DISTINCT local_sequence) FROM sync_journal_entries',
  );
  return result;
}

class _Digest implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest d) => value = d;
  @override
  void close() {}
}

Future<String> _financialDigest(AppDatabase db) async {
  final target = _Digest();
  final sink = sha256.startChunkedConversion(target);
  for (final table in _tables.values) {
    String? cursor;
    while (true) {
      final rows = await db
          .customSelect(
            'SELECT * FROM $table ${cursor == null ? '' : 'WHERE id > ? '}ORDER BY id LIMIT 100',
            variables: [if (cursor != null) Variable<String>(cursor)],
          )
          .get();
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
  return target.value.toString();
}

Future<void> profileStartup({
  required String label,
  required int size,
  required String mode,
  required String environment,
  bool direct = false,
  String? previous,
  int? cacheKiB,
}) async {
  _require(RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(label), 'Named run required');
  _require({10000, 100000}.contains(size), '10k or 100k required');
  _require(
    cacheKiB == null || cacheKiB == 32768,
    'Only the bounded 32MiB cache control is supported',
  );
  _require(
    {'initialized', 'legacy', 'interrupt', 'resume', 'repeat'}.contains(mode),
    'Invalid mode',
  );
  final root = p.absolute('build/startup-integrity-fixtures');
  final dir = Directory(p.join(root, label));
  final output = File(p.absolute('.docs/startup-integrity/$label.json'));
  _noLinks(dir.path);
  _noLinks(output.path);
  _require(
    !dir.existsSync() && !output.existsSync(),
    'Run exists; use a new label',
  );
  final legacy = {'legacy', 'interrupt', 'resume'}.contains(mode);
  final acceptedSource = File(
    p.absolute(
      'build/ledger-read-fixtures/${legacy ? 'legacy-prebaseline' : 'ledger'}-$size.sqlite',
    ),
  );
  _noLinks(acceptedSource.path);
  final acceptedManifest = jsonDecode(
    await File('${acceptedSource.path}.json').readAsString(),
  ) as Map;
  final acceptedHash = await _hash(acceptedSource);
  _require(
    acceptedHash == acceptedManifest['fileSha256'],
    'Accepted source changed',
  );
  if (legacy) {
    final provenance = acceptedManifest['provenance'] as Map;
    _require(
      await _hash(File(provenance['originalFile'] as String)) ==
          provenance['originalSha256'],
      'Legacy source provenance',
    );
    _require(
      await _hash(File(provenance['ddlSource'] as String)) ==
          provenance['ddlSourceSha256'],
      'Legacy DDL provenance',
    );
  }
  await dir.create(recursive: true);
  late File copy;
  Map? prior;
  if ({'resume', 'repeat'}.contains(mode)) {
    _require(
      previous != null && RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(previous),
      'Named previous run required',
    );
    final priorFile = File(
      p.absolute('.docs/startup-integrity/$previous.json'),
    );
    _noLinks(priorFile.path);
    prior = jsonDecode(await priorFile.readAsString()) as Map;
    _require(
      prior['correctnessPassed'] == true &&
          prior['size'] == size &&
          prior['acceptedSourceSha256'] == acceptedHash,
      'Prior run mismatch',
    );
    _require(
      prior['mode'] == (mode == 'resume' ? 'interrupt' : 'initialized'),
      'Prior run type mismatch',
    );
    copy = File(prior['workingCopy'] as String);
    _noLinks(copy.path);
    _require(
      p.isWithin(root, copy.absolute.path),
      'Previous copy outside synthetic root',
    );
    _require(
      await _hash(copy) == prior['workingCopySha256'],
      'Prior copy changed',
    );
  } else {
    copy = await acceptedSource.copy(p.join(dir.path, 'ledger.sqlite'));
  }
  final trace = _Trace();
  void setup(dynamic native) {
    DatabaseEncryptionService.configureConnection(
      native,
      List<int>.filled(32, 73),
    );
    registerLedgerReadFunctions(native);
    if (cacheKiB != null) native.execute('PRAGMA cache_size=-$cacheKiB');
  }

  final executor = direct
      ? NativeDatabase(copy, setup: setup)
      : NativeDatabase.createInBackground(copy, readPool: 0, setup: setup);
  final db = _Database(executor.interceptWith(trace), trace);
  AppController? app;
  final result = <String, Object?>{
    'label': label,
    'size': size,
    'mode': mode,
    'environment': environment,
    'connection': direct
        ? 'same-isolate diagnostic control'
        : 'production-style background isolate',
    'processId': pid,
    'startedAtUtc': DateTime.now().toUtc().toIso8601String(),
    'acceptedSourceSha256': acceptedHash,
    'workingCopy': copy.path,
    'previous': previous,
    'cacheKiBControl': cacheKiB,
    'correctnessPassed': false,
  };
  try {
    result['schema'] = await trace.window(
      'open_schema_indexes',
      () async => (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
    );
    final before = await _state(db);
    if (prior != null) {
      _require(
        jsonEncode(before) == jsonEncode(prior['after']),
        'Resume state differs',
      );
    }
    final digest = await _financialDigest(db);
    result['before'] = before;
    final cancel = mode == 'interrupt';
    await trace.window('controller_or_preparation_total', () async {
      if (legacy) {
        try {
          await db.backfillSyncBaseline(
            isCancelled: () => cancel && db.committed >= 100,
          );
          _require(!cancel, 'Cancellation not observed');
        } on StateError catch (e) {
          if (!cancel || e.message != 'Preparation cancelled') rethrow;
          _require(db.committed == 100, 'Cancellation boundary');
        }
      } else {
        app = AppController(db, clock: () => _asOf, reader: _Reader(db, trace));
        await app!.initialize();
        _require(
          app!.error == null && app!.snapshot != null,
          'Controller startup failed: ${app!.error}',
        );
        _require(app!.snapshot!.home.recent.length == 7, 'Home bound');
      }
    });
    final after = await _state(db);
    result['after'] = after;
    _require(await _financialDigest(db) == digest, 'Financial payload changed');
    result['unchangedFinancialPayloadSha256'] = digest;
    if (!legacy) {
      _require(
        jsonEncode(before) == jsonEncode(after),
        'Initialized/no-op startup mutated state',
      );
    } else {
      final total = _tables.values.fold<int>(
        0,
        (n, t) => n + ((after[t] as Map)['n'] as int),
      );
      final expected = cancel ? 100 : total;
      _require(
        after['journals'] == expected &&
            after['uniqueSequences'] == expected &&
            after['sequence'] == '$expected' &&
            after['lamport'] == '$expected',
        'Baseline journal/stamp continuity',
      );
      for (final table in _tables.values) {
        final row = after[table] as Map;
        _require(
          row['n'] == (before[table] as Map)['n'] &&
              row['deleted'] == (before[table] as Map)['deleted'],
          'Counts/tombstones changed',
        );
        if (!cancel) {
          _require(
            (row['missing'] ?? 0) == 0 && (row['empty_vectors'] ?? 0) == 0,
            'Incomplete baseline',
          );
        }
      }
    }
    // Diagnostic extra, outside the actual startup interval: not falsely
    // attributed to normal startup, which does not call this full validator.
    await trace.window(
      'postcheck_link_validation',
      db.validateLoanPaymentLinks,
    );
    final firstId =
        (await db
                .customSelect(
                  'SELECT id FROM ledger_entries ORDER BY id LIMIT 1',
                )
                .getSingle())
            .read<String>('id');
    result['connectionPragmas'] = {
      for (final name in ['cache_size', 'page_size', 'page_count'])
        name: (await db.customSelect('PRAGMA $name').getSingle())
            .data
            .values
            .single,
    };
    result['queryPlans'] = {
      'ids':
          (await db
                  .customSelect(
                    'EXPLAIN QUERY PLAN SELECT id FROM ledger_entries WHERE id > ? ORDER BY id LIMIT 100',
                    variables: [Variable<String>(firstId)],
                  )
                  .get())
              .map((r) => r.data)
              .toList(),
      'record':
          (await db
                  .customSelect(
                    'EXPLAIN QUERY PLAN SELECT * FROM ledger_entries WHERE id=?',
                    variables: [Variable<String>(firstId)],
                  )
                  .get())
              .map((r) => r.data)
              .toList(),
      'journal':
          (await db
                  .customSelect(
                    'EXPLAIN QUERY PLAN SELECT * FROM sync_journal_entries WHERE record_type=? AND record_id=? AND content_hash=? ORDER BY local_sequence DESC LIMIT 1',
                    variables: [
                      const Variable<String>('transaction'),
                      Variable<String>(firstId),
                      const Variable<String>('synthetic-probe'),
                    ],
                  )
                  .get())
              .map((r) => r.data)
              .toList(),
    };
    result.addAll({
      'windows': trace.windows,
      'queriesByStage': {
        for (final s in trace.stages.entries)
          s.key: {for (final q in s.value.entries) q.key: q.value.json()},
      },
      'sqlExamples': trace.examples,
      'maximumIdBatch': trace.maxIds,
      'maximumCommittedBatch': db.maxBatch,
      'matchingJournalMaximum': trace.maxJournal,
      'examinedIds': trace.examinedIds,
      'committedExamined': db.committed,
      'correctnessPassed': true,
      'notes': [
        'Query awaited time includes database execution, cipher reads, IPC and scheduling; it is not pure SQLite CPU.',
        'Residual time includes Dart decode/hash/model/loop work, allocations, GC and probe overhead; it is not pure hash CPU.',
        '5ms RSS sampling can miss short peaks; process RSS includes the database isolate.',
        'Fixture copy/hash/preflight/digest/postchecks are excluded from startup. OS cache is not cold.',
        'No full SQL-shape allow-list runs in this timing probe; accepted A tests remain separate.',
      ],
    });
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  } finally {
    if (app != null) {
      await app!.closeDatabase();
      app!.dispose();
    } else {
      await db.close();
    }
  }
  _require(
    await _hash(acceptedSource) == acceptedHash,
    'Accepted fixture modified',
  );
  result['workingCopySha256'] = await _hash(copy);
  await _newJson(output, result);
}
