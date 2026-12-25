import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

// Synthetic, publicly keyed compatibility fixture, never a real ledger.
void main() {
  final file = File('test/fixtures/sqlcipher-4.17.0.sqlite');
  if (file.existsSync()) {
    throw StateError('Keep the original compatibility fixture.');
  }
  file.parent.createSync(recursive: true);
  final db = sqlite3.open(file.path);
  try {
    db.execute('PRAGMA cipher_log_level = NONE');
    db.execute('PRAGMA key = "x\'${List.filled(32, '11').join()}\'"');
    final version = db
        .select('PRAGMA cipher_version')
        .single
        .values
        .single
        .toString();
    if (!version.startsWith('4.17.0')) {
      throw StateError('Expected old SQLCipher 4.17.0, got $version');
    }
    db.execute(
      'CREATE TABLE compatibility_probe (id INTEGER PRIMARY KEY, note TEXT NOT NULL)',
    );
    db.execute(
      "INSERT INTO compatibility_probe VALUES (1, 'Synthetic compatibility fixture; no private data')",
    );
    stdout.writeln(
      'Created public-key SQLCipher 4.17.0 compatibility fixture.',
    );
    stdout.writeln(db.select('PRAGMA cipher_provider'));
    stdout.writeln(db.select('PRAGMA cipher_provider_version'));
  } finally {
    db.close();
  }
}
