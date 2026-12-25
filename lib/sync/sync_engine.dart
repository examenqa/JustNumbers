import 'dart:convert';

import 'package:crypto/crypto.dart' as hashes;

import '../data/database.dart';
import 'models.dart';

final class SyncApplyResult {
  const SyncApplyResult({
    required this.applied,
    required this.ignored,
    required this.conflicts,
    required this.checkpoint,
  });

  final int applied;
  final int ignored;
  final int conflicts;
  final int checkpoint;
}

final class SyncEngine {
  const SyncEngine(this.database);

  static const protocolVersion = 1;
  static const recordSchemaVersion = 4;

  final AppDatabase database;

  Future<SyncBatch> createBatch(String peerDeviceId) async {
    final peer = await _requireTrustedPeer(peerDeviceId);
    final sourceDeviceId = await database.ensureDevice();
    final ledgerId = await database.ensureLedgerId();
    if (peer.ledgerId != ledgerId) {
      throw StateError('The device belongs to another ledger.');
    }
    final checkpoint = await database.checkpointFor(peerDeviceId);
    final changes = await database.changesForPeer(peerDeviceId);
    return SyncBatch(
      protocolVersion: protocolVersion,
      schemaVersion: recordSchemaVersion,
      ledgerId: ledgerId,
      sourceDeviceId: sourceDeviceId,
      destinationDeviceId: peerDeviceId,
      checkpoint: checkpoint?.localSequence ?? 0,
      acknowledgedRemoteSequence: checkpoint?.remoteSequence ?? 0,
      maxSequence: changes.isEmpty
          ? checkpoint?.localSequence ?? 0
          : changes.last.sequence,
      changes: changes,
    );
  }

  Future<SyncApplyResult> applyBatch(
    SyncBatch batch, {
    required String sessionId,
    required String method,
  }) async {
    final startedAt = DateTime.now().toUtc();
    await _validateBatch(batch, sessionId);
    var applied = 0;
    var ignored = 0;
    var conflicts = 0;
    try {
      await database.transaction(() async {
        if (await database.hasProcessedSession(sessionId)) {
          throw const FormatException('This sync session was already applied.');
        }
        for (final change in batch.changes) {
          final local = await database.readSyncRecord(
            change.recordType,
            change.recordId,
          );
          if (local == null) {
            await database.applyIncomingChange(
              change,
              sourceDeviceId: batch.sourceDeviceId,
            );
            applied++;
            continue;
          }
          final localVector = VersionVector.fromJson(
            local['versionVectorJson'],
          );
          switch (localVector.compare(change.vector)) {
            case VectorRelation.dominated:
              await database.applyIncomingChange(
                change,
                sourceDeviceId: batch.sourceDeviceId,
              );
              applied++;
            case VectorRelation.concurrent:
              if (await database.mergeRecurringProgress(local, change)) {
                applied++;
                break;
              }
              await database.storeSyncConflict(
                peerDeviceId: batch.sourceDeviceId,
                remote: change,
                localPayload: local,
              );
              conflicts++;
            case VectorRelation.equal:
            case VectorRelation.dominates:
              ignored++;
          }
        }
        await database.validateLoanPaymentLinks();
        final previous = await database.checkpointFor(batch.sourceDeviceId);
        final maxLamport = batch.changes.fold<int>(
          previous?.remoteLamport ?? 0,
          (value, change) => change.lamport > value ? change.lamport : value,
        );
        await database.updateCheckpoint(
          peerDeviceId: batch.sourceDeviceId,
          localSequence:
              batch.acknowledgedRemoteSequence > (previous?.localSequence ?? 0)
              ? batch.acknowledgedRemoteSequence
              : previous?.localSequence ?? 0,
          remoteSequence: batch.maxSequence,
          remoteLamport: maxLamport,
        );
        await database.markSessionProcessed(sessionId, batch.sourceDeviceId);
        await database.recordSyncHistory(
          peerDeviceId: batch.sourceDeviceId,
          method: method,
          direction: 'import',
          status: 'success',
          changeCount: applied,
          conflictCount: conflicts,
          startedAt: startedAt,
        );
      });
      return SyncApplyResult(
        applied: applied,
        ignored: ignored,
        conflicts: conflicts,
        checkpoint: batch.maxSequence,
      );
    } catch (_) {
      await database.recordSyncHistory(
        peerDeviceId: batch.sourceDeviceId,
        method: method,
        direction: 'import',
        status: 'failed',
        changeCount: 0,
        conflictCount: 0,
        errorCode: 'batch_rejected',
        startedAt: startedAt,
      );
      rethrow;
    }
  }

  Future<void> acknowledgeExport(
    String peerDeviceId,
    SyncBatch batch, {
    required String method,
  }) async {
    final checkpoint = await database.checkpointFor(peerDeviceId);
    await database.updateCheckpoint(
      peerDeviceId: peerDeviceId,
      localSequence: batch.maxSequence,
      remoteSequence: checkpoint?.remoteSequence ?? 0,
      remoteLamport: checkpoint?.remoteLamport ?? 0,
    );
    await database.recordSyncHistory(
      peerDeviceId: peerDeviceId,
      method: method,
      direction: 'export',
      status: 'success',
      changeCount: batch.changes.length,
      conflictCount: 0,
    );
  }

  Future<void> _validateBatch(SyncBatch batch, String sessionId) async {
    if (batch.protocolVersion != protocolVersion ||
        !{2, 3, recordSchemaVersion}.contains(batch.schemaVersion)) {
      throw const FormatException('Unsupported sync protocol or schema.');
    }
    final localDeviceId = await database.ensureDevice();
    final ledgerId = await database.ensureLedgerId();
    if (batch.destinationDeviceId != localDeviceId) {
      throw const FormatException('This sync is intended for another device.');
    }
    if (batch.ledgerId != ledgerId) {
      throw const FormatException('This sync belongs to another ledger.');
    }
    await _requireTrustedPeer(batch.sourceDeviceId);
    if (await database.hasProcessedSession(sessionId)) {
      throw const FormatException('This sync session was already applied.');
    }
    var priorSequence = batch.checkpoint;
    for (final change in batch.changes) {
      if (!{2, 3, recordSchemaVersion}.contains(change.schemaVersion) ||
          change.sequence <= priorSequence ||
          change.recordId.isEmpty ||
          change.payload['id'] != change.recordId ||
          change.payload['versionVectorJson'] != change.vector.encode() ||
          change.payload['contentHash'] != change.contentHash ||
          _hashPayload(change.payload) != change.contentHash) {
        throw const FormatException('A sync record failed validation.');
      }
      priorSequence = change.sequence;
    }
    if (priorSequence != batch.maxSequence) {
      throw const FormatException('The sync checkpoint is inconsistent.');
    }
  }

  Future<TrustedDevice> _requireTrustedPeer(String peerDeviceId) async {
    final peer = await database.getTrustedDevice(peerDeviceId);
    if (peer == null ||
        peer.trustStatus != 'trusted' ||
        peer.revokedAt != null) {
      throw StateError('The source device is not trusted.');
    }
    return peer;
  }

  String _hashPayload(Map<String, Object?> payload) {
    final content = Map<String, Object?>.from(payload)..remove('contentHash');
    return hashes.sha256
        .convert(utf8.encode(canonicalJson(content)))
        .toString();
  }
}
