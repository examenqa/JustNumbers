import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

final class DatabaseEncryptionException implements Exception {
  const DatabaseEncryptionException(this.message);
  final String message;
  @override
  String toString() => message;
}

final class DatabaseEncryptionService {
  DatabaseEncryptionService({this._documentsDirectory});

  Directory? _documentsDirectory;

  Future<Directory> _directory() async {
    final current = _documentsDirectory;
    if (current != null) return current;
    final resolved = await getApplicationDocumentsDirectory();
    _documentsDirectory = resolved;
    return resolved;
  }

  Future<File> databaseFile() async =>
      File(p.join((await _directory()).path, 'justnumbers.sqlite'));

  static String hexKey(List<int> key) =>
      key.map((value) => value.toRadixString(16).padLeft(2, '0')).join();

  static String _literal(String value) => "'${value.replaceAll("'", "''")}'";

  static void configureConnection(Database database, List<int> ledgerKey) {
    database.execute('PRAGMA cipher_log_level = NONE');
    database.execute('PRAGMA key = "x\'${hexKey(ledgerKey)}\'"');
    final version = database.select('PRAGMA cipher_version');
    if (version.isEmpty || version.first.values.firstOrNull == null) {
      throw const DatabaseEncryptionException(
        'The bundled database engine does not provide SQLCipher.',
      );
    }
    database.execute('PRAGMA cipher_memory_security = ON');
    database.execute('PRAGMA foreign_keys = ON');
    database.execute('PRAGMA temp_store = MEMORY');
    database.execute('PRAGMA journal_mode = WAL');
    database.select('SELECT count(*) FROM sqlite_master');
  }

  Future<bool> isEncryptedAtRest() async {
    final file = await databaseFile();
    if (!await file.exists() || await file.length() < 16) return false;
    final bytes = await file
        .openRead(0, 16)
        .fold<List<int>>(<int>[], (all, part) => all..addAll(part));
    return String.fromCharCodes(bytes) != 'SQLite format 3\u0000';
  }

  Future<void> prepareEncryptedDatabase(List<int> ledgerKey) async {
    final source = await databaseFile();
    await source.parent.create(recursive: true);
    await _repairInterruptedMigration(source);
    if (!await source.exists() || await source.length() == 0) {
      _createAndVerify(source, ledgerKey);
      return;
    }
    if (await isEncryptedAtRest()) {
      await verifyKey(ledgerKey);
      return;
    }
    await _migratePlaintext(source, ledgerKey);
  }

  Future<void> _repairInterruptedMigration(File source) async {
    final rollback = File('${source.path}.plaintext-rollback');
    final target = File('${source.path}.encrypted-part');
    if (!await source.exists() && await rollback.exists()) {
      await rollback.rename(source.path);
    }
    if (await target.exists()) await target.delete();
  }

  void _createAndVerify(File destination, List<int> ledgerKey) {
    final database = sqlite3.open(destination.path);
    try {
      configureConnection(database, ledgerKey);
      database.execute(
        'CREATE TABLE IF NOT EXISTS __encryption_probe('
        'id INTEGER PRIMARY KEY, created_at TEXT NOT NULL)',
      );
      database.execute('DROP TABLE __encryption_probe');
      final integrity = database.select('PRAGMA cipher_integrity_check');
      if (integrity.isNotEmpty) {
        throw const DatabaseEncryptionException(
          'The encrypted database failed its integrity check.',
        );
      }
    } finally {
      database.close();
    }
  }

  Future<void> _migratePlaintext(File source, List<int> ledgerKey) async {
    final target = File('${source.path}.encrypted-part');
    final rollback = File('${source.path}.plaintext-rollback');
    if (await target.exists()) await target.delete();
    final database = sqlite3.open(source.path);
    try {
      database.execute('PRAGMA cipher_log_level = NONE');
      final cipher = database.select('PRAGMA cipher_version');
      if (cipher.isEmpty) {
        throw const DatabaseEncryptionException(
          'SQLCipher is unavailable; the plaintext database was not changed.',
        );
      }
      database.execute(
        'ATTACH DATABASE ${_literal(target.path)} AS encrypted '
        'KEY "x\'${hexKey(ledgerKey)}\'"',
      );
      database.select("SELECT sqlcipher_export('encrypted')");
      database.execute(
        'PRAGMA encrypted.user_version = ${database.userVersion}',
      );
      database.execute('DETACH DATABASE encrypted');
    } catch (_) {
      if (await target.exists()) await target.delete();
      rethrow;
    } finally {
      database.close();
    }

    _verifyFile(target, ledgerKey);
    if (await rollback.exists()) await rollback.delete();
    await source.rename(rollback.path);
    try {
      await target.rename(source.path);
      await verifyKey(ledgerKey);
      await rollback.delete();
    } catch (_) {
      if (await source.exists()) await source.delete();
      if (await rollback.exists()) await rollback.rename(source.path);
      rethrow;
    }
  }

  void _verifyFile(File file, List<int> ledgerKey) {
    final database = sqlite3.open(file.path);
    try {
      configureConnection(database, ledgerKey);
      final integrity = database.select('PRAGMA cipher_integrity_check');
      if (integrity.isNotEmpty) {
        throw const DatabaseEncryptionException(
          'The migrated database failed its integrity check.',
        );
      }
    } finally {
      database.close();
    }
  }

  Future<void> verifyKey(List<int> ledgerKey) async {
    final file = await databaseFile();
    _verifyFile(file, ledgerKey);
  }

  Future<void> deleteLocalDatabase() async {
    final file = await databaseFile();
    for (final suffix in [
      '',
      '-wal',
      '-shm',
      '-journal',
      '.encrypted-part',
      '.plaintext-rollback',
    ]) {
      final candidate = File('${file.path}$suffix');
      if (await candidate.exists()) await candidate.delete();
    }
  }
}
