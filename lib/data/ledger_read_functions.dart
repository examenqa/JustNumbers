import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Preserve Dart's Unicode lowercase semantics on the database isolate.
void registerLedgerReadFunctions(sqlite.Database database) {
  database.createFunction(
    functionName: 'jn_lower',
    argumentCount: const sqlite.AllowedArgumentCount(1),
    deterministic: true,
    directOnly: true,
    function: (args) => (args[0] as String).toLowerCase(),
  );
}
