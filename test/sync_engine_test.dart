import 'dart:convert';

import 'package:crypto/crypto.dart' as hashes;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/sync/models.dart';
import 'package:justnumbers/sync/sync_engine.dart';

void main() {
  late AppDatabase a;
  late AppDatabase b;

  setUp(() async {
    a = AppDatabase.forTesting(NativeDatabase.memory());
    b = AppDatabase.forTesting(NativeDatabase.memory());
    await a.setSetting('device_id', 'device-a');
    await b.setSetting('device_id', 'device-b');
    await a.setSetting('ledger_id', 'ledger');
    await b.setSetting('ledger_id', 'ledger');
    await a.trustDevice(
      deviceId: 'device-b',
      ledgerId: 'ledger',
      displayName: 'B',
      deviceType: 'android',
      signingPublicKey: base64Encode(List<int>.filled(32, 2)),
      exchangePublicKey: base64Encode(List<int>.filled(32, 3)),
    );
    await b.trustDevice(
      deviceId: 'device-a',
      ledgerId: 'ledger',
      displayName: 'A',
      deviceType: 'windows',
      signingPublicKey: base64Encode(List<int>.filled(32, 4)),
      exchangePublicKey: base64Encode(List<int>.filled(32, 5)),
    );
  });

  tearDown(() async {
    await a.close();
    await b.close();
  });

  test('applies a valid incremental batch and rejects replay', () async {
    await a.addAccount(name: 'Cash', type: 'cash', openingBalanceMinor: 10000);
    final batch = await SyncEngine(a).createBatch('device-b');
    final result = await SyncEngine(
      b,
    ).applyBatch(batch, sessionId: 'session-one-12345', method: 'test');
    expect(result.applied, 1);
    expect((await b.getActiveAccounts()).single.name, 'Cash');
    await expectLater(
      SyncEngine(
        b,
      ).applyBatch(batch, sessionId: 'session-one-12345', method: 'test'),
      throwsFormatException,
    );
  });

  test('planning goals sync updates and deletion across devices', () async {
    await a.savePlanningItem(
      kind: 'goal',
      name: 'Laptop',
      amountMinor: 100000,
      savedMinor: 25000,
      monthlyContributionMinor: 5000,
    );
    final initial = await SyncEngine(a).createBatch('device-b');
    await SyncEngine(
      b,
    ).applyBatch(initial, sessionId: 'plan-create', method: 'test');
    await SyncEngine(a).acknowledgeExport('device-b', initial, method: 'test');
    expect((await b.getPlanningItems()).single.savedMinor, 25000);
    final item = (await a.getPlanningItems()).single;
    await a.savePlanningItem(
      id: item.id,
      kind: 'goal',
      name: 'Laptop',
      amountMinor: 100000,
      savedMinor: 30000,
    );
    final edited = await SyncEngine(a).createBatch('device-b');
    await SyncEngine(
      b,
    ).applyBatch(edited, sessionId: 'plan-edit', method: 'test');
    await SyncEngine(a).acknowledgeExport('device-b', edited, method: 'test');
    expect((await b.getPlanningItems()).single.savedMinor, 30000);
    await a.deletePlanningItem((await a.getPlanningItems()).single);
    await SyncEngine(b).applyBatch(
      await SyncEngine(a).createBatch('device-b'),
      sessionId: 'plan-delete',
      method: 'test',
    );
    expect(await b.getPlanningItems(), isEmpty);
  });

  test(
    'independently created category budgets conflict instead of duplicating',
    () async {
      await a.seedDefaults();
      await a.backfillSyncBaseline();
      final seed = await SyncEngine(a).createBatch('device-b');
      await SyncEngine(
        b,
      ).applyBatch(seed, sessionId: 'budget-seed', method: 'test');
      await SyncEngine(a).acknowledgeExport('device-b', seed, method: 'test');
      final category = (await a.getVisibleCategories('expense')).first;
      await a.savePlanningItem(
        kind: 'budget',
        name: category.name,
        amountMinor: 10000,
        categoryId: category.id,
      );
      await b.savePlanningItem(
        kind: 'budget',
        name: category.name,
        amountMinor: 20000,
        categoryId: category.id,
      );
      final result = await SyncEngine(b).applyBatch(
        await SyncEngine(a).createBatch('device-b'),
        sessionId: 'budget-conflict',
        method: 'test',
      );
      expect(result.conflicts, 1);
      expect(await b.getPlanningItems(), hasLength(1));
      expect((await b.getPlanningItems()).single.amountMinor, 20000);
    },
  );

  test('tampered batch rolls back without partial writes', () async {
    await a.addAccount(name: 'One', type: 'cash', openingBalanceMinor: 1);
    await a.addAccount(name: 'Two', type: 'bank', openingBalanceMinor: 2);
    final valid = await SyncEngine(a).createBatch('device-b');
    final changes = [...valid.changes];
    final bad = changes[1];
    changes[1] = SyncChange(
      sequence: bad.sequence,
      lamport: bad.lamport,
      recordType: bad.recordType,
      recordId: bad.recordId,
      operation: bad.operation,
      schemaVersion: bad.schemaVersion,
      vector: bad.vector,
      baseHash: bad.baseHash,
      contentHash: '00',
      changedFields: bad.changedFields,
      payload: bad.payload,
    );
    final tampered = SyncBatch(
      protocolVersion: valid.protocolVersion,
      schemaVersion: valid.schemaVersion,
      ledgerId: valid.ledgerId,
      sourceDeviceId: valid.sourceDeviceId,
      destinationDeviceId: valid.destinationDeviceId,
      checkpoint: valid.checkpoint,
      acknowledgedRemoteSequence: valid.acknowledgedRemoteSequence,
      maxSequence: valid.maxSequence,
      changes: changes,
    );
    await expectLater(
      SyncEngine(
        b,
      ).applyBatch(tampered, sessionId: 'session-two-12345', method: 'test'),
      throwsFormatException,
    );
    expect(await b.getActiveAccounts(), isEmpty);
  });

  test('concurrent versions are stored as conflicts and local wins', () async {
    await a.addAccount(name: 'Cash', type: 'cash', openingBalanceMinor: 1);
    final original = (await SyncEngine(
      a,
    ).createBatch('device-b')).changes.single;
    final payload = Map<String, Object?>.from(original.payload);
    payload['versionVectorJson'] = VersionVector({'device-a': 1}).encode();
    final first = SyncBatch(
      protocolVersion: 1,
      schemaVersion: 2,
      ledgerId: 'ledger',
      sourceDeviceId: 'device-a',
      destinationDeviceId: 'device-b',
      checkpoint: 0,
      acknowledgedRemoteSequence: 0,
      maxSequence: 1,
      changes: [original],
    );
    await SyncEngine(
      b,
    ).applyBatch(first, sessionId: 'session-three-123', method: 'test');
    await (b.update(
      b.accounts,
    )..where((row) => row.id.equals(original.recordId))).write(
      AccountsCompanion(
        name: const Value('Local edit'),
        versionVectorJson: Value(
          VersionVector({'device-a': 1, 'device-b': 1}).encode(),
        ),
      ),
    );
    final remotePayload = Map<String, Object?>.from(original.payload);
    remotePayload['name'] = 'Remote edit';
    remotePayload['versionVectorJson'] = VersionVector({
      'device-a': 2,
    }).encode();
    final hashInput = Map<String, Object?>.from(remotePayload)
      ..remove('contentHash');
    final remoteHash = hashes.sha256
        .convert(utf8.encode(canonicalJson(hashInput)))
        .toString();
    remotePayload['contentHash'] = remoteHash;
    final concurrent = SyncChange(
      sequence: 2,
      lamport: 2,
      recordType: original.recordType,
      recordId: original.recordId,
      operation: 'upsert',
      schemaVersion: 2,
      vector: VersionVector({'device-a': 2}),
      baseHash: original.contentHash,
      contentHash: remoteHash,
      changedFields: const {'name'},
      payload: remotePayload,
    );
    final result = await SyncEngine(b).applyBatch(
      SyncBatch(
        protocolVersion: 1,
        schemaVersion: 2,
        ledgerId: 'ledger',
        sourceDeviceId: 'device-a',
        destinationDeviceId: 'device-b',
        checkpoint: 1,
        acknowledgedRemoteSequence: 0,
        maxSequence: 2,
        changes: [concurrent],
      ),
      sessionId: 'session-four-1234',
      method: 'test',
    );
    expect(result.conflicts, 1);
    expect(await b.unresolvedConflictCount(), 1);
    expect((await b.getActiveAccounts()).single.name, 'Local edit');
    final conflict = (await b.getUnresolvedConflicts()).single;
    await b.resolveSyncConflict(conflict.id, 'local');
    expect(await b.unresolvedConflictCount(), 0);
    expect((await b.getActiveAccounts()).single.name, 'Local edit');
  });
}
