import 'package:justnumbers/application/file_picker_gateway.dart';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as hashes;
import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'session_operations.dart';

import '../core/atomic_file.dart';
import '../data/database.dart';
import '../security/security_crypto.dart';
import '../security/security_store.dart';
import '../sync/models.dart';
import 'file_export_service.dart';

final class BackupPreview {
  const BackupPreview({
    required this.path,
    required this.createdAt,
    required this.accountCount,
    required this.transactionCount,
    required this.snapshot,
  });
  final String path;
  final DateTime createdAt;
  final int accountCount;
  final int transactionCount;
  final Map<String, Object?> snapshot;
}

/// Short-lived recovery material. Always call clear() after installing or cancelling.
final class RecoveredBackup {
  RecoveredBackup(this.envelope, this.ledgerKey, this.preview);
  final Map<String, dynamic> envelope;
  final List<int> ledgerKey;
  final BackupPreview preview;
  String get ledgerId => envelope['ledgerId'] as String;
  void clear() => SecurityCrypto().clear(ledgerKey);
}

final class EncryptedBackupService {
  EncryptedBackupService({
    required this.database,
    required this.encryptionKey,
    required this.ledgerId,
    this.recoveryConfig,
    this.backupDirectory,
    this.isSessionActive,
    this.useDatabaseLedgerId = false,
    this.exporter = const FileExportService(),
    this.safetyBackupLimit = 10,
  }) : operations = SessionOperations(isSessionActive) {
    if (safetyBackupLimit < 2 || safetyBackupLimit > 50) {
      throw ArgumentError.value(safetyBackupLimit, 'safetyBackupLimit');
    }
  }
  final SessionOperations operations;
  final int safetyBackupLimit;
  String? retentionWarning;

  /// This service owns the supplied mutable key; callers must not reuse it.
  Future<void> close() async {
    await operations.close();
    SecurityCrypto().clear(encryptionKey);
  }

  final AppDatabase database;
  final List<int> encryptionKey;
  final String ledgerId;
  final SecurityConfig? recoveryConfig;
  final Directory? backupDirectory;
  final bool Function()? isSessionActive;
  // Pairing changes the logical ledger, not this installation's wrapping key.
  // Production v3 backups use the logical ID; v2 retains its legacy key domain.
  final bool useDatabaseLedgerId;
  final FileExportService exporter;

  static const format = 'justnumbers-encrypted-backup-v2';
  static const recoverableFormat = 'justnumbers-encrypted-backup-v3';
  static const schemaVersion = 4;
  static const maxFileBytes = 64 * 1024 * 1024;

  static List<int> backupKey(List<int> ledgerKey) => hashes.Hmac(
    hashes.sha256,
    ledgerKey,
  ).convert(utf8.encode('justnumbers-backup-key-v1')).bytes;

  void _checkSession() => operations.check();

  Future<String?> createManualBackup() async {
    _checkSession();
    final encoded = await encodeBackup();
    _checkSession();
    return exporter.saveText(
      title: 'Save encrypted JustNumbers backup',
      fileName:
          'justnumbers-${DateTime.now().toIso8601String().substring(0, 10)}.jnbak',
      extension: 'jnbak',
      content: encoded,
      isSessionActive: () => operations.active,
    );
  }

  Future<String> createSafetyBackup() async {
    return operations.run(() async {
      final folder =
          backupDirectory ??
          Directory(
            p.join(
              (await getApplicationDocumentsDirectory()).path,
              'JustNumbers',
              'Backups',
            ),
          );
      await folder.create(recursive: true);
      final path = p.join(
        folder.path,
        'safety-${DateTime.now().microsecondsSinceEpoch}-${const Uuid().v4()}.jnbak',
      );
      await writeBackup(path);
      await validatePath(path);
      await _pruneSafetyBackups(folder, path);
      return path;
    });
  }

  Future<String> encodeBackup() async {
    return operations.run(() async {
      _checkSession();
      if (encryptionKey.length != 32) {
        throw StateError('An unlocked 256-bit backup key is required.');
      }
      final snapshot = await database.exportSnapshot();
      final recovery = recoveryConfig;
      final header = <String, dynamic>{
        'format': recovery == null ? format : recoverableFormat,
        'ledgerId': useDatabaseLedgerId
            ? (snapshot['settings'] as List).cast<Map>().firstWhere(
                (s) => s['key'] == 'ledger_id',
              )['value']
            : ledgerId,
        'createdAt': snapshot['createdAt'],
        'schemaVersion': schemaVersion,
        'algorithm': 'aes-256-gcm',
        if (recovery != null)
          'recovery': {
            'kdf': recovery.recoveryKdf.toJson(),
            'wrapper': recovery.recoveryWrapper.toJson(),
          },
      };
      final plaintext = utf8.encode(jsonEncode(snapshot));
      late final SecretBox box;
      try {
        final headerBytes = utf8
            .encode(
              jsonEncode({
                ...header,
                'nonce': base64Encode(List<int>.filled(12, 0)),
                'cipherText': '',
                'mac': base64Encode(List<int>.filled(16, 0)),
              }),
            )
            .length;
        if (headerBytes + ((plaintext.length + 2) ~/ 3) * 4 > maxFileBytes) {
          throw const FormatException(
            'Backup exceeds the supported 64 MiB size.',
          );
        }
        box = await AesGcm.with256bits().encrypt(
          plaintext,
          secretKey: SecretKey(encryptionKey),
          aad: _aad(header),
        );
      } finally {
        SecurityCrypto().clear(plaintext);
      }
      final encoded = jsonEncode({
        ...header,
        'nonce': base64Encode(box.nonce),
        'cipherText': base64Encode(box.cipherText),
        'mac': base64Encode(box.mac.bytes),
      });
      if (utf8.encode(encoded).length > maxFileBytes) {
        throw const FormatException(
          'Backup exceeds the supported 64 MiB size.',
        );
      }
      // Authenticate our own completed artifact before replacing any existing file.
      await _decrypt(
        jsonDecode(encoded) as Map<String, dynamic>,
        encryptionKey,
      );
      _checkSession();
      return encoded;
    });
  }

  Future<void> writeBackup(String path) async {
    return operations.run(() async {
      final encoded = await encodeBackup();
      _checkSession();
      await AtomicFile.write(File(path), encoded, beforeCommit: _checkSession);
    });
  }

  Future<BackupPreview?> chooseAndValidate() async {
    _checkSession();
    final selection = await FilePickerGateway.platform.pickFiles(
      dialogTitle: 'Choose an encrypted JustNumbers backup',
      type: FileType.custom,
      allowedExtensions: ['jnbak'],
      withData: false,
    );
    _checkSession();
    final path = selection?.files.single.path;
    return path == null ? null : validatePath(path);
  }

  static Future<Map<String, dynamic>> readEnvelope(String path) async {
    final file = File(path);
    for (final candidate in [file, File('$path.previous')]) {
      if (await candidate.exists() && await candidate.length() > maxFileBytes) {
        throw const FormatException(
          'Backup exceeds the supported 64 MiB size.',
        );
      }
    }
    final content = await AtomicFile.read(file, maxBytes: maxFileBytes);
    if (content == null) throw const FormatException('Backup file is missing.');
    final envelope = jsonDecode(content) as Map<String, dynamic>;
    _validateEnvelope(envelope);
    return envelope;
  }

  static void _validateEnvelope(Map<String, dynamic> e) {
    if (!{format, recoverableFormat}.contains(e['format']) ||
        e['algorithm'] != 'aes-256-gcm') {
      throw const FormatException(
        'This is not a supported encrypted JustNumbers backup.',
      );
    }
    if (e['ledgerId'] is! String ||
        (e['ledgerId'] as String).isEmpty ||
        e['schemaVersion'] is! int ||
        (e['schemaVersion'] as int) < 1 ||
        (e['schemaVersion'] as int) > schemaVersion) {
      throw const FormatException('Unsupported backup ledger or schema.');
    }
    DateTime.parse(e['createdAt'] as String);
    if (base64Decode(e['nonce'] as String).length != 12 ||
        base64Decode(e['mac'] as String).length != 16) {
      throw const FormatException('Invalid backup authentication fields.');
    }
  }

  static Future<Map<String, Object?>> _decrypt(
    Map<String, dynamic> e,
    List<int> key,
  ) async {
    _validateEnvelope(e);
    try {
      final clear = await AesGcm.with256bits().decrypt(
        SecretBox(
          base64Decode(e['cipherText'] as String),
          nonce: base64Decode(e['nonce'] as String),
          mac: Mac(base64Decode(e['mac'] as String)),
        ),
        secretKey: SecretKey(key),
        aad: _aad(e),
      );
      try {
        return Map<String, Object?>.from(jsonDecode(utf8.decode(clear)) as Map);
      } finally {
        SecurityCrypto().clear(clear);
      }
    } catch (_) {
      throw const FormatException(
        'The backup could not be authenticated. Check the recovery key or file.',
      );
    }
  }

  static BackupPreview _preview(
    String path,
    Map<String, dynamic> e,
    Map<String, Object?> snapshot,
  ) => BackupPreview(
    path: path,
    createdAt: DateTime.parse(e['createdAt'] as String),
    accountCount: (snapshot['accounts'] as List).length,
    transactionCount: (snapshot['transactions'] as List).length,
    snapshot: snapshot,
  );

  Future<BackupPreview> validatePath(String path) async {
    return operations.run(() async {
      _checkSession();
      final e = await readEnvelope(path);
      _checkSession();
      final logicalId = useDatabaseLedgerId
          ? await database.ensureLedgerId()
          : ledgerId;
      if (e['ledgerId'] != logicalId &&
          !(e['format'] == format && e['ledgerId'] == ledgerId)) {
        throw const FormatException(
          'This backup belongs to a different ledger.',
        );
      }
      final snapshot = await _decrypt(e, encryptionKey);
      database.validateSnapshot(snapshot);
      _checkSession();
      return _preview(path, e, snapshot);
    });
  }

  /// No local configuration, database, or OS key store is required to authenticate.
  static Future<RecoveredBackup> recoverFromPath(
    String path,
    String recoveryKey,
  ) async {
    final e = await readEnvelope(path);
    if (e['format'] != recoverableFormat) {
      throw const FormatException(
        'This older backup requires the original unlocked installation.',
      );
    }
    final recovery = Map<String, dynamic>.from(e['recovery'] as Map);
    final kdf = KdfParameters.fromJson(
      Map<String, dynamic>.from(recovery['kdf'] as Map),
    );
    if (kdf.salt.length != 16 ||
        kdf.memoryKiB < 512 ||
        kdf.memoryKiB > 65536 ||
        kdf.iterations < 1 ||
        kdf.iterations > 6 ||
        kdf.parallelism < 1 ||
        kdf.parallelism > 4) {
      throw const FormatException(
        'Unsupported recovery derivation parameters.',
      );
    }
    final wrapper = EncryptedKeyWrapper.fromJson(
      Map<String, dynamic>.from(recovery['wrapper'] as Map),
    );
    if (wrapper.nonce.length != 12 ||
        wrapper.mac.length != 16 ||
        wrapper.cipherText.length != 32) {
      throw const FormatException('Invalid recovery wrapper.');
    }
    final crypto = SecurityCrypto();
    final derived = await crypto.deriveWrappingKey(
      crypto.normalizeRecoveryKey(recoveryKey),
      kdf,
    );
    List<int>? key;
    List<int>? sessionKey;
    try {
      key = await crypto.unwrapLedgerKey(wrapper, derived);
      sessionKey = backupKey(key);
      final snapshot = await _decrypt(e, sessionKey);
      return RecoveredBackup(e, key, _preview(path, e, snapshot));
    } catch (_) {
      crypto.clear(key);
      throw const FormatException(
        'The backup or recovery key could not be authenticated.',
      );
    } finally {
      crypto.clear(derived);
      crypto.clear(sessionKey);
    }
  }

  Future<String> restore(BackupPreview preview) async {
    return operations.run(() async {
      _checkSession();
      final checked = await validatePath(preview.path);
      if (canonicalJson(checked.snapshot) != canonicalJson(preview.snapshot)) {
        throw StateError(
          'The backup changed. Select it again before restoring.',
        );
      }
      final safetyPath = await createSafetyBackup();
      _checkSession();
      await database.transaction(() async {
        _checkSession();
        await database.replaceFromSnapshot(checked.snapshot);
        _checkSession();
      });
      return safetyPath;
    });
  }

  Future<void> _pruneSafetyBackups(Directory folder, String newest) async {
    // Authenticate candidates before deleting anything. Foreign, manual,
    // malformed, temporary and symlink files never enter this retention set.
    final candidates = <({File file, DateTime modified})>[];
    final names = RegExp(r'^safety-\d+(?:-[0-9a-f-]{36})?\.jnbak$');
    await for (final entity in folder.list(followLinks: false)) {
      _checkSession();
      if (entity is! File || !names.hasMatch(p.basename(entity.path))) continue;
      try {
        await validatePath(entity.path);
        candidates.add((
          file: entity,
          modified: (await entity.stat()).modified,
        ));
      } catch (_) {
        _checkSession();
        // Keep anything that cannot be verified with this installation's key.
      }
    }
    candidates.sort((a, b) {
      if (p.equals(p.absolute(a.file.path), p.absolute(newest))) return -1;
      if (p.equals(p.absolute(b.file.path), p.absolute(newest))) return 1;
      final byTime = b.modified.compareTo(a.modified);
      return byTime != 0
          ? byTime
          : p.basename(b.file.path).compareTo(p.basename(a.file.path));
    });
    for (final candidate in candidates.skip(safetyBackupLimit)) {
      _checkSession();
      try {
        await candidate.file.delete();
      } on FileSystemException {
        retentionWarning = 'Some older safety backups could not be removed.';
      }
    }
  }

  static List<int> _aad(Map<String, dynamic> e) => utf8.encode(
    e['format'] == format
        ? '$format|${e['ledgerId']}|${e['createdAt']}|${e['schemaVersion']}'
        : canonicalJson({
            'format': e['format'],
            'ledgerId': e['ledgerId'],
            'createdAt': e['createdAt'],
            'schemaVersion': e['schemaVersion'],
            'algorithm': e['algorithm'],
            'recovery': e['recovery'],
          }),
  );
}
