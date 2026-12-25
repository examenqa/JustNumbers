import 'package:drift/drift.dart';
import 'package:justnumbers/data/database.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Reconstructed schema-v1 DDL, derived from AppDatabase's supported from<2,
/// from<3 and from<4 migrations. No current journal/hash metadata is stripped.
/// Schema parity and migration values are verified in ledger_backfill_test.
const legacyTableTypes = {
  'account': 'accounts',
  'category': 'categories',
  'transaction': 'ledger_entries',
  'transaction_split': 'transaction_splits',
  'recurring_template': 'recurring_templates',
  'loan': 'loans',
  'planning_item': 'planning_items',
};

void createLegacyBaselineFixture(
  sqlite.Database db, {
  int entryCount = 1,
  int relatedCount = 1,
}) {
  if (entryCount < relatedCount || relatedCount < 1) {
    throw ArgumentError('Invalid fixture counts');
  }
  const common = '''id TEXT NOT NULL PRIMARY KEY,
created_by_device TEXT NOT NULL,modified_by_device TEXT NOT NULL,
revision INTEGER NOT NULL DEFAULT 1,created_at INTEGER NOT NULL,
modified_at INTEGER NOT NULL,deleted_at INTEGER''';
  const definitions = {
    'accounts': '''name TEXT NOT NULL,type TEXT NOT NULL,opening_balance_minor INTEGER NOT NULL DEFAULT 0,
currency TEXT NOT NULL DEFAULT 'INR',description TEXT,included INTEGER NOT NULL DEFAULT 1,
status TEXT NOT NULL DEFAULT 'active' ''',
    'categories': '''kind TEXT NOT NULL,parent_id TEXT,name TEXT NOT NULL,
sort_order INTEGER NOT NULL DEFAULT 0,hidden INTEGER NOT NULL DEFAULT 0,
status TEXT NOT NULL DEFAULT 'active' ''',
    'ledger_entries': '''kind TEXT NOT NULL,occurred_at INTEGER NOT NULL,amount_minor INTEGER NOT NULL,
account_id TEXT NOT NULL,destination_account_id TEXT,category_id TEXT,
description TEXT NOT NULL DEFAULT '',notes TEXT,tags_json TEXT NOT NULL DEFAULT '[]',
status TEXT NOT NULL DEFAULT 'cleared',recurring_series_id TEXT,loan_payment_id TEXT''',
    'transaction_splits':
        '''transaction_id TEXT NOT NULL,category_id TEXT NOT NULL,
amount_minor INTEGER NOT NULL,description TEXT''',
    'recurring_templates':
        '''kind TEXT NOT NULL,name TEXT NOT NULL,amount_minor INTEGER NOT NULL,
account_id TEXT NOT NULL,category_id TEXT,start_date INTEGER NOT NULL,end_date INTEGER,
next_due_date INTEGER NOT NULL,rule_json TEXT NOT NULL,reminder_json TEXT NOT NULL DEFAULT '{}',
auto_create_pending INTEGER NOT NULL DEFAULT 1,status TEXT NOT NULL DEFAULT 'active' ''',
    'loans': '''name TEXT NOT NULL,lender TEXT NOT NULL DEFAULT '',principal_minor INTEGER NOT NULL,
start_date INTEGER NOT NULL,annual_rate_percent REAL NOT NULL,months INTEGER NOT NULL,
emi_minor INTEGER NOT NULL,due_day INTEGER NOT NULL,interest_method TEXT NOT NULL,
fees_minor INTEGER NOT NULL DEFAULT 0,outstanding_minor INTEGER NOT NULL,notes TEXT,
status TEXT NOT NULL DEFAULT 'active' ''',
  };
  for (final table in definitions.entries) {
    db.execute('CREATE TABLE ${table.key} ($common,${table.value})');
  }
  db.execute(
    'CREATE TABLE app_settings (key TEXT NOT NULL PRIMARY KEY,value TEXT NOT NULL)',
  );
  db.execute("INSERT INTO app_settings VALUES ('device_id','legacy-device')");
  final stamp = DateTime(2026, 1, 1).millisecondsSinceEpoch ~/ 1000;
  void insert(String table, String type, int i, Map<String, Object?> fields) {
    final values = <String, Object?>{
      'id': '$type-${i.toString().padLeft(6, '0')}',
      'created_by_device': 'legacy-device',
      'modified_by_device': 'legacy-device',
      'created_at': stamp,
      'modified_at': stamp,
      ...fields,
    };
    db.execute(
      'INSERT INTO $table (${values.keys.join(',')}) VALUES '
      '(${List.filled(values.length, '?').join(',')})',
      values.values.toList(),
    );
  }

  for (var i = 0; i < relatedCount; i++) {
    final suffix = i.toString().padLeft(6, '0');
    insert('accounts', 'account', i, {
      'name': 'Legacy bank $i',
      'type': 'bank',
      'opening_balance_minor': 10000,
    });
    insert('categories', 'category', i, {
      'kind': 'expense',
      'name': 'Legacy category $i',
    });
    insert('loans', 'loan', i, {
      'name': 'Legacy loan $i',
      'principal_minor': 100000,
      'start_date': stamp,
      'annual_rate_percent': 0.0,
      'months': 12,
      'emi_minor': 10000,
      'due_day': 10,
      'interest_method': 'reducing',
      'outstanding_minor': 100000,
    });
    insert('recurring_templates', 'recurring_template', i, {
      'kind': 'expense',
      'name': 'Legacy template $i',
      'amount_minor': 100,
      'account_id': 'account-$suffix',
      'category_id': 'category-$suffix',
      'start_date': stamp,
      'next_due_date': stamp,
      'rule_json': '{"frequency":"monthly"}',
      'auto_create_pending': 0,
      'status': 'paused',
    });
  }
  for (var start = 0; start < entryCount; start += 100) {
    db.execute('BEGIN');
    try {
      for (var i = start; i < entryCount && i < start + 100; i++) {
        final suffix = (i % relatedCount).toString().padLeft(6, '0');
        insert('ledger_entries', 'transaction', i, {
          'kind': 'expense',
          'occurred_at': stamp,
          'amount_minor': 100,
          'account_id': 'account-$suffix',
          'category_id': 'category-$suffix',
          'description': 'Legacy transaction $i',
        });
      }
      db.execute('COMMIT');
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }
  for (var i = 0; i < relatedCount; i++) {
    final suffix = i.toString().padLeft(6, '0');
    insert('transaction_splits', 'transaction_split', i, {
      'transaction_id': 'transaction-$suffix',
      'category_id': 'category-$suffix',
      'amount_minor': 100,
    });
  }
  db.execute('PRAGMA user_version = 1');
}

/// Current planning legacy-state fixture; never claimed to exist in schema v1.
Future<void> addLegacyPlanning(AppDatabase db, {int count = 1}) async {
  for (var start = 0; start < count; start += 100) {
    await db.transaction(() async {
      for (var i = start; i < count && i < start + 100; i++) {
        await db
            .into(db.planningItems)
            .insert(
              PlanningItemsCompanion.insert(
                id: 'planning_item-${i.toString().padLeft(6, '0')}',
                kind: 'goal',
                name: 'Goal $i',
                amountMinor: 1000,
                createdByDevice: 'legacy-device',
                modifiedByDevice: 'legacy-device',
                createdAt: DateTime(2026, 1, 1),
                modifiedAt: DateTime(2026, 1, 1),
                versionVectorJson: const Value('{}'),
              ),
            );
      }
    });
  }
}
