import 'package:justnumbers/application/file_picker_gateway.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../application/encrypted_backup_service.dart';
import '../application/session_operations.dart';
import '../data/database.dart';
import '../application/file_export_service.dart';
import 'crypto_service.dart';
import 'models.dart';
import 'sync_engine.dart';

final class SyncImportResult {
  const SyncImportResult({
    required this.sourceDeviceName,
    required this.result,
    this.safetyBackupPath,
  });

  final String sourceDeviceName;
  final SyncApplyResult result;
  final String? safetyBackupPath;
}

final class SyncFileService {
  SyncFileService({
    required this.database,
    required this.identityStore,
    required this.engine,
    required this.backupService,
    this.isSessionActive,
    this.exporter = const FileExportService(),
  }) : operations = SessionOperations(isSessionActive);

  final SessionOperations operations;
  Future<void> close() => operations.close();

  final AppDatabase database;
  final DeviceIdentityStore identityStore;
  final SyncEngine engine;
  final EncryptedBackupService backupService;
  final bool Function()? isSessionActive;
  final FileExportService exporter;
  static const maxFileBytes = 16 * 1024 * 1024;
  void _checkActive() => operations.check();

  Future<String?> exportFor(String peerDeviceId) async {
    _checkActive();
    final prepared = await operations.run(() async {
      final peer = await _trustedPeer(peerDeviceId);
      final deviceId = await database.ensureDevice();
      final identity = await identityStore.loadOrCreate(deviceId);
      final ledgerId = await database.ensureLedgerId();
      final batch = await engine.createBatch(peerDeviceId);
      final envelope = await SyncCryptography.encryptSyncFile(
        sender: identity,
        recipient: peer,
        ledgerId: ledgerId,
        payload: batch.toJson(),
      );
      final encoded = canonicalJson(envelope);
      if (utf8.encode(encoded).length > maxFileBytes) {
        throw const FormatException('Sync file exceeds 16 MiB.');
      }
      _checkActive();
      return (encoded: encoded, count: batch.changes.length);
    });
    final path = await exporter.saveText(
      title: 'Save encrypted sync file',
      fileName:
          'justnumbers-${DateTime.now().millisecondsSinceEpoch}.finance-sync',
      extension: 'finance-sync',
      content: prepared.encoded,
      isSessionActive: () => operations.active,
    );
    if (path == null) return null;
    _checkActive();
    await operations.run(
      () => database.recordSyncHistory(
        peerDeviceId: peerDeviceId,
        method: 'file',
        direction: 'export',
        status: 'created',
        changeCount: prepared.count,
        conflictCount: 0,
      ),
    );
    return path;
  }

  Future<SyncImportResult?> chooseAndImport() async {
    _checkActive();
    final selection = await FilePickerGateway.platform.pickFiles(
      dialogTitle: 'Choose an encrypted JustNumbers sync file',
      type: FileType.custom,
      allowedExtensions: const ['finance-sync'],
      withData: false,
    );
    _checkActive();
    final path = selection?.files.single.path;
    return path == null ? null : importPath(path);
  }

  Future<SyncImportResult> importPath(String path) async {
    return operations.run(() async {
      _checkActive();
      final file = File(path);
      if (await file.length() > maxFileBytes) {
        throw const FormatException('Sync file exceeds 16 MiB.');
      }
      final buffer = BytesBuilder(copy: false);
      await for (final chunk in file.openRead()) {
        _checkActive();
        if (buffer.length + chunk.length > maxFileBytes) {
          throw const FormatException('Sync file exceeds 16 MiB.');
        }
        buffer.add(chunk);
      }
      _checkActive();
      final decoded = jsonDecode(utf8.decode(buffer.takeBytes()));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid sync file.');
      }
      final sourceDeviceId = decoded['sourceDeviceId'] as String?;
      final sessionId = decoded['sessionId'] as String?;
      if (sourceDeviceId == null ||
          sessionId == null ||
          sessionId.length < 12) {
        throw const FormatException('Invalid sync file header.');
      }
      if (await database.hasProcessedSession(sessionId)) {
        throw const FormatException('This sync file was already imported.');
      }
      final peerRow = await database.getTrustedDevice(sourceDeviceId);
      if (peerRow == null ||
          peerRow.trustStatus != 'trusted' ||
          peerRow.revokedAt != null) {
        throw StateError('The sync file is from an untrusted device.');
      }
      final peer = _keys(peerRow);
      final localDeviceId = await database.ensureDevice();
      final identity = await identityStore.loadOrCreate(localDeviceId);
      final ledgerId = await database.ensureLedgerId();
      final clear = await SyncCryptography.decryptSyncFile(
        recipient: identity,
        sender: peer,
        expectedLedgerId: ledgerId,
        envelope: decoded,
      );
      final batch = SyncBatch.fromJson(Map<String, dynamic>.from(clear));
      if (batch.sourceDeviceId != sourceDeviceId) {
        throw const FormatException('Sync sender mismatch.');
      }
      String? safetyBackup;
      final hasSuccessfulSync = (await database.getSyncHistory()).any(
        (entry) => entry.status == 'success',
      );
      if (!hasSuccessfulSync || batch.changes.length >= 250) {
        safetyBackup = await backupService.createSafetyBackup();
      }
      _checkActive();
      final result = await database.transaction(() async {
        _checkActive();
        await _trustedPeer(sourceDeviceId);
        final result = await engine.applyBatch(
          batch,
          sessionId: sessionId,
          method: 'file',
        );
        _checkActive();
        return result;
      });
      return SyncImportResult(
        sourceDeviceName: peerRow.displayName,
        result: result,
        safetyBackupPath: safetyBackup,
      );
    });
  }

  Future<TrustedPeerKeys> _trustedPeer(String deviceId) async {
    final row = await database.getTrustedDevice(deviceId);
    if (row == null || row.trustStatus != 'trusted' || row.revokedAt != null) {
      throw StateError('The destination device is not trusted.');
    }
    return _keys(row);
  }

  TrustedPeerKeys _keys(TrustedDevice row) => TrustedPeerKeys(
    deviceId: row.deviceId,
    ledgerId: row.ledgerId,
    signingPublicKey: base64Decode(row.signingPublicKey),
    exchangePublicKey: base64Decode(row.exchangePublicKey),
    revoked: row.trustStatus == 'revoked' || row.revokedAt != null,
  );
}
