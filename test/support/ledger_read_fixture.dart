import 'package:drift/native.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';
import 'package:justnumbers/data/ledger_reader.dart';
import 'package:justnumbers/data/sql_ledger_reader.dart';

typedef ReadFixture = ({AppDatabase db, LedgerReader reader, String accountId});

Future<ReadFixture> createReadFixture() async {
  final db = AppDatabase.forTesting(
    NativeDatabase.memory(setup: registerLedgerReadFunctions),
  );
  await db.seedDefaults();
  await db.addAccount(
    name: 'CAFÉ bank',
    type: 'bank',
    openingBalanceMinor: 10000,
  );
  return (
    db: db,
    reader: SqlLedgerReader(db),
    accountId: (await db.getActiveAccounts()).single.id,
  );
}

Future<void> addReadEntry(
  ReadFixture f,
  String description, {
  String kind = 'expense',
  int amount = 100,
  DateTime? date,
  String status = 'cleared',
  String? categoryId,
}) => f.db.addEntry(
  kind: kind,
  occurredAt: date ?? DateTime(2026, 9, 18),
  amountMinor: amount,
  accountId: f.accountId,
  categoryId: categoryId,
  description: description,
  status: status,
);
