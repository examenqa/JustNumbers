import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../security/database_encryption.dart';
import '../core/posting_policy.dart';
import '../core/loan_calculator.dart';
import '../sync/models.dart';
import 'ledger_read_functions.dart';
import 'sql_ledger_reader.dart';

part 'database.g.dart';

final class BaselineIntegrityException implements Exception {
  const BaselineIntegrityException(this.code, this.recordType, this.recordId);
  final String code;
  final String recordType;
  final String recordId;
  @override
  String toString() =>
      'Ledger preparation stopped because its sync history is incomplete. '
      'Restore a known-good backup or seek recovery assistance.';
}

QueryExecutor _openEncryptedDatabase(List<int> ledgerKey, File? location) =>
    LazyDatabase(() async {
      final file =
          location ??
          File(
            p.join(
              (await getApplicationDocumentsDirectory()).path,
              'justnumbers.sqlite',
            ),
          );
      return NativeDatabase.createInBackground(
        file,
        readPool: 0,
        setup: (database) {
          DatabaseEncryptionService.configureConnection(database, ledgerKey);
          registerLedgerReadFunctions(database);
        },
      );
    });

mixin SyncColumns on Table {
  TextColumn get createdByDevice => text()();
  TextColumn get modifiedByDevice => text()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get modifiedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncSchemaVersion => integer().withDefault(const Constant(2))();
  TextColumn get versionVectorJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get contentHash => text().withDefault(const Constant(''))();
}

class Accounts extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get type => text()();
  IntColumn get openingBalanceMinor =>
      integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  TextColumn get description => text().nullable()();
  BoolColumn get included => boolean().withDefault(const Constant(true))();
  TextColumn get status => text().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Categories extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get parentId => text().nullable()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class LedgerEntries extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  DateTimeColumn get occurredAt => dateTime()();
  IntColumn get amountMinor => integer()();
  TextColumn get accountId => text()();
  TextColumn get destinationAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get notes => text().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get status => text().withDefault(const Constant('cleared'))();
  TextColumn get recurringSeriesId => text().nullable()();
  TextColumn get loanPaymentId => text().nullable()();
  IntColumn get loanPrincipalMinor => integer().nullable()();
  IntColumn get loanInterestMinor => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TransactionSplits extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get transactionId => text()();
  TextColumn get categoryId => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get description => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RecurringTemplates extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get name => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get accountId => text()();
  TextColumn get categoryId => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  DateTimeColumn get nextDueDate => dateTime()();
  TextColumn get ruleJson => text()();
  TextColumn get reminderJson => text().withDefault(const Constant('{}'))();
  BoolColumn get autoCreatePending =>
      boolean().withDefault(const Constant(true))();
  TextColumn get status => text().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Loans extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get lender => text().withDefault(const Constant(''))();
  IntColumn get principalMinor => integer()();
  DateTimeColumn get startDate => dateTime()();
  RealColumn get annualRatePercent => real()();
  IntColumn get months => integer()();
  IntColumn get emiMinor => integer()();
  IntColumn get dueDay => integer()();
  TextColumn get interestMethod => text()();
  IntColumn get feesMinor => integer().withDefault(const Constant(0))();
  IntColumn get outstandingMinor => integer()();
  TextColumn get notes => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TrustedDevices extends Table {
  TextColumn get deviceId => text()();
  TextColumn get ledgerId => text()();
  TextColumn get displayName => text()();
  TextColumn get deviceType => text()();
  TextColumn get signingPublicKey => text()();
  TextColumn get exchangePublicKey => text()();
  DateTimeColumn get pairedAt => dateTime()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  TextColumn get permissionsJson =>
      text().withDefault(const Constant('{"read":true,"write":true}'))();
  TextColumn get methodsJson =>
      text().withDefault(const Constant('["local_network","file"]'))();
  TextColumn get trustStatus => text().withDefault(const Constant('trusted'))();
  DateTimeColumn get revokedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}

class SyncJournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get localSequence => integer().unique()();
  IntColumn get lamport => integer()();
  TextColumn get recordType => text()();
  TextColumn get recordId => text()();
  TextColumn get operation => text()();
  IntColumn get recordSchemaVersion => integer()();
  TextColumn get versionVectorJson => text()();
  TextColumn get baseHash => text().nullable()();
  TextColumn get contentHash => text()();
  TextColumn get changedFieldsJson => text()();
  TextColumn get payloadJson => text()();
  TextColumn get appliedFromDevice => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class SyncCheckpoints extends Table {
  TextColumn get peerDeviceId => text()();
  IntColumn get localSequence => integer().withDefault(const Constant(0))();
  IntColumn get remoteSequence => integer().withDefault(const Constant(0))();
  IntColumn get remoteLamport => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {peerDeviceId};
}

class SyncConflicts extends Table {
  TextColumn get id => text()();
  TextColumn get peerDeviceId => text()();
  TextColumn get recordType => text()();
  TextColumn get recordId => text()();
  TextColumn get basePayloadJson => text().nullable()();
  TextColumn get localPayloadJson => text()();
  TextColumn get remotePayloadJson => text()();
  TextColumn get differingFieldsJson => text()();
  TextColumn get status => text().withDefault(const Constant('unresolved'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ProcessedSyncSessions extends Table {
  TextColumn get sessionId => text()();
  TextColumn get sourceDeviceId => text()();
  DateTimeColumn get processedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId};
}

class SyncHistoryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get peerDeviceId => text()();
  TextColumn get method => text()();
  TextColumn get direction => text()();
  TextColumn get status => text()();
  IntColumn get changeCount => integer().withDefault(const Constant(0))();
  IntColumn get conflictCount => integer().withDefault(const Constant(0))();
  TextColumn get errorCode => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class PlanningItems extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get amountMinor => integer()();
  IntColumn get savedMinor => integer().withDefault(const Constant(0))();
  IntColumn get monthlyContributionMinor =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime().nullable()();
  TextColumn get categoryId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    LedgerEntries,
    TransactionSplits,
    RecurringTemplates,
    Loans,
    PlanningItems,
    AppSettings,
    TrustedDevices,
    SyncJournalEntries,
    SyncCheckpoints,
    SyncConflicts,
    ProcessedSyncSessions,
    SyncHistoryEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase.secure(List<int> ledgerKey, {File? file})
    : super(_openEncryptedDatabase(List<int>.from(ledgerKey), file));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 4) {
        await migrator.addColumn(
          ledgerEntries,
          ledgerEntries.loanPrincipalMinor,
        );
        await migrator.addColumn(
          ledgerEntries,
          ledgerEntries.loanInterestMinor,
        );
      }
      if (from < 3) {
        await migrator.createTable(planningItems);
      }
      if (from < 2) {
        await migrator.addColumn(accounts, accounts.syncSchemaVersion);
        await migrator.addColumn(accounts, accounts.versionVectorJson);
        await migrator.addColumn(accounts, accounts.contentHash);
        await migrator.addColumn(categories, categories.syncSchemaVersion);
        await migrator.addColumn(categories, categories.versionVectorJson);
        await migrator.addColumn(categories, categories.contentHash);
        await migrator.addColumn(
          ledgerEntries,
          ledgerEntries.syncSchemaVersion,
        );
        await migrator.addColumn(
          ledgerEntries,
          ledgerEntries.versionVectorJson,
        );
        await migrator.addColumn(ledgerEntries, ledgerEntries.contentHash);
        await migrator.addColumn(
          transactionSplits,
          transactionSplits.syncSchemaVersion,
        );
        await migrator.addColumn(
          transactionSplits,
          transactionSplits.versionVectorJson,
        );
        await migrator.addColumn(
          transactionSplits,
          transactionSplits.contentHash,
        );
        await migrator.addColumn(
          recurringTemplates,
          recurringTemplates.syncSchemaVersion,
        );
        await migrator.addColumn(
          recurringTemplates,
          recurringTemplates.versionVectorJson,
        );
        await migrator.addColumn(
          recurringTemplates,
          recurringTemplates.contentHash,
        );
        await migrator.addColumn(loans, loans.syncSchemaVersion);
        await migrator.addColumn(loans, loans.versionVectorJson);
        await migrator.addColumn(loans, loans.contentHash);
        await migrator.createTable(trustedDevices);
        await migrator.createTable(syncJournalEntries);
        await migrator.createTable(syncCheckpoints);
        await migrator.createTable(syncConflicts);
        await migrator.createTable(processedSyncSessions);
        await migrator.createTable(syncHistoryEntries);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement(
        'CREATE INDEX IF NOT EXISTS ledger_active_date_id '
        'ON ledger_entries(occurred_at DESC,id DESC) WHERE deleted_at IS NULL',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS ledger_loan_date_id '
        'ON ledger_entries(loan_payment_id,occurred_at,id) '
        'WHERE loan_payment_id IS NOT NULL AND deleted_at IS NULL',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS journal_record_version '
        'ON sync_journal_entries(record_type,record_id,content_hash,local_sequence DESC)',
      );
    },
  );

  Future<List<PlanningItem>> getPlanningItems() =>
      (select(planningItems)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([(row) => OrderingTerm.asc(row.name)]))
          .get();

  void validatePlanningItem(PlanningItem item) {
    if (!{'goal', 'budget'}.contains(item.kind) ||
        item.name.trim().isEmpty ||
        item.name.length > 80 ||
        item.amountMinor <= 0 ||
        item.amountMinor > 100000000000000 ||
        item.savedMinor > 100000000000000 ||
        item.monthlyContributionMinor > 100000000000000 ||
        item.savedMinor < 0 ||
        item.monthlyContributionMinor < 0 ||
        (item.kind == 'budget' && item.categoryId == null)) {
      throw const FormatException(
        'Enter a name, positive target or limit, and non-negative savings. Budgets need an expense category.',
      );
    }
  }

  Future<void> savePlanningItem({
    String? id,
    required String kind,
    required String name,
    required int amountMinor,
    int savedMinor = 0,
    int monthlyContributionMinor = 0,
    DateTime? targetDate,
    String? categoryId,
    bool deleted = false,
  }) => transaction(() async {
    final effectiveId =
        id ?? (kind == 'budget' ? 'budget-$categoryId' : const Uuid().v4());
    final current = id == null
        ? await (select(
            planningItems,
          )..where((row) => row.id.equals(effectiveId))).getSingleOrNull()
        : await (select(
            planningItems,
          )..where((row) => row.id.equals(id))).getSingle();
    if (id == null && current != null && current.deletedAt == null) {
      throw const FormatException(
        'This category already has a budget. Edit its existing limit.',
      );
    }
    if (current != null &&
        (current.kind != kind ||
            (kind == 'budget' && current.categoryId != categoryId))) {
      throw const FormatException(
        'Create a new plan to change its category or type.',
      );
    }
    final device = await ensureDevice();
    await ensureLedgerId();
    final now = DateTime.now().toUtc();
    final vector = VersionVector.fromJson(current?.versionVectorJson ?? '{}')
        .increment(device);
    var item = PlanningItem(
      id: effectiveId,
      kind: kind,
      name: name.trim(),
      amountMinor: amountMinor,
      savedMinor: savedMinor,
      monthlyContributionMinor: monthlyContributionMinor,
      targetDate: targetDate,
      categoryId: categoryId,
      createdByDevice: current?.createdByDevice ?? device,
      modifiedByDevice: device,
      revision: (current?.revision ?? 0) + 1,
      createdAt: current?.createdAt ?? now,
      modifiedAt: now,
      deletedAt: deleted ? now : null,
      syncSchemaVersion: 3,
      versionVectorJson: vector.encode(),
      contentHash: '',
    );
    validatePlanningItem(item);
    if (kind == 'budget' && !deleted) {
      final category =
          await (select(categories)..where(
                (row) =>
                    row.id.equals(categoryId!) &
                    row.kind.equals('expense') &
                    row.deletedAt.isNull(),
              ))
              .getSingleOrNull();
      if (category == null) {
        throw const FormatException('Choose an expense category.');
      }
      final duplicate =
          await (select(planningItems)..where(
                (row) =>
                    row.kind.equals('budget') &
                    row.categoryId.equals(categoryId!) &
                    row.deletedAt.isNull() &
                    row.id.equals(item.id).not(),
              ))
              .getSingleOrNull();
      if (duplicate != null) {
        throw const FormatException(
          'This category already has a budget. Edit its existing limit.',
        );
      }
    }
    item = item.copyWith(contentHash: _recordHash(item.toJson()));
    await into(planningItems).insertOnConflictUpdate(item);
    final stamp = await _nextSyncStamp();
    await _appendJournal(
      localSequence: stamp.sequence,
      lamport: stamp.lamport,
      recordType: 'planning_item',
      recordId: item.id,
      operation: deleted ? 'delete' : 'upsert',
      vector: vector,
      baseHash: current?.contentHash,
      contentHash: item.contentHash,
      changedFields: {'*'},
      payload: item.toJson(),
    );
  });

  Future<void> deletePlanningItem(PlanningItem item) => savePlanningItem(
    id: item.id,
    kind: item.kind,
    name: item.name,
    amountMinor: item.amountMinor,
    savedMinor: item.savedMinor,
    monthlyContributionMinor: item.monthlyContributionMinor,
    targetDate: item.targetDate,
    categoryId: item.categoryId,
    deleted: true,
  );

  Future<String> ensureDevice() async {
    final current = await (select(
      appSettings,
    )..where((row) => row.key.equals('device_id'))).getSingleOrNull();
    if (current != null) return current.value;
    final value = const Uuid().v4();
    await into(appSettings)
        .insert(AppSettingsCompanion.insert(key: 'device_id', value: value));
    return value;
  }

  Future<String> ensureLedgerId() async {
    final current = await (select(
      appSettings,
    )..where((row) => row.key.equals('ledger_id'))).getSingleOrNull();
    if (current != null) return current.value;
    final value = const Uuid().v4();
    await into(appSettings)
        .insert(AppSettingsCompanion.insert(key: 'ledger_id', value: value));
    return value;
  }

  Future<String?> getSetting(String key) async => (await (select(
    appSettings,
  )..where((row) => row.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setSetting(String key, String value) => into(
    appSettings,
  ).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

  Future<({int sequence, int lamport})> _nextSyncStamp({
    int observedLamport = 0,
  }) async {
    final sequence = int.parse(await getSetting('sync_sequence') ?? '0') + 1;
    final currentLamport = int.parse(await getSetting('sync_lamport') ?? '0');
    final lamport =
        (currentLamport > observedLamport ? currentLamport : observedLamport) +
        1;
    await setSetting('sync_sequence', sequence.toString());
    await setSetting('sync_lamport', lamport.toString());
    return (sequence: sequence, lamport: lamport);
  }

  String _recordHash(Map<String, Object?> payload) {
    final hashable = Map<String, Object?>.from(payload)..remove('contentHash');
    return crypto.sha256
        .convert(utf8.encode(canonicalJson(hashable)))
        .toString();
  }

  Future<void> _appendJournal({
    required int localSequence,
    required int lamport,
    required String recordType,
    required String recordId,
    required String operation,
    required VersionVector vector,
    required String? baseHash,
    required String contentHash,
    required Set<String> changedFields,
    required Map<String, Object?> payload,
    String? appliedFromDevice,
  }) => into(syncJournalEntries).insert(
    SyncJournalEntriesCompanion.insert(
      localSequence: localSequence,
      lamport: lamport,
      recordType: recordType,
      recordId: recordId,
      operation: operation,
      recordSchemaVersion: schemaVersion,
      versionVectorJson: vector.encode(),
      baseHash: Value(baseHash),
      contentHash: contentHash,
      changedFieldsJson: jsonEncode(changedFields.toList()..sort()),
      payloadJson: canonicalJson(payload),
      appliedFromDevice: Value(appliedFromDevice),
      createdAt: DateTime.now().toUtc(),
    ),
  );

  Future<List<TrustedDevice>> getTrustedDevices() => (select(
    trustedDevices,
  )..orderBy([(row) => OrderingTerm.asc(row.displayName)])).get();

  Future<TrustedDevice?> getTrustedDevice(String deviceId) => (select(
    trustedDevices,
  )..where((row) => row.deviceId.equals(deviceId))).getSingleOrNull();

  Future<void> trustDevice({
    required String deviceId,
    required String ledgerId,
    required String displayName,
    required String deviceType,
    required String signingPublicKey,
    required String exchangePublicKey,
  }) => into(trustedDevices).insertOnConflictUpdate(
    TrustedDevicesCompanion.insert(
      deviceId: deviceId,
      ledgerId: ledgerId,
      displayName: displayName,
      deviceType: deviceType,
      signingPublicKey: signingPublicKey,
      exchangePublicKey: exchangePublicKey,
      pairedAt: DateTime.now().toUtc(),
      trustStatus: const Value('trusted'),
      revokedAt: const Value(null),
    ),
  );

  Future<void> renameTrustedDevice(String deviceId, String displayName) async {
    final name = displayName.trim();
    if (name.isEmpty) throw ArgumentError('Device name cannot be empty.');
    await (update(trustedDevices)
          ..where((row) => row.deviceId.equals(deviceId)))
        .write(TrustedDevicesCompanion(displayName: Value(name)));
  }

  Future<int> pendingSyncChangeCount() async {
    final peers = (await getTrustedDevices())
        .where(
          (device) =>
              device.trustStatus == 'trusted' && device.revokedAt == null,
        )
        .toList();
    if (peers.isEmpty) return 0;
    var minimumAcknowledged = 1 << 62;
    for (final peer in peers) {
      final checkpoint = await checkpointFor(peer.deviceId);
      final acknowledged = checkpoint?.localSequence ?? 0;
      if (acknowledged < minimumAcknowledged) {
        minimumAcknowledged = acknowledged;
      }
    }
    final count = syncJournalEntries.localSequence.count();
    final row =
        await (selectOnly(syncJournalEntries)
              ..addColumns([count])
              ..where(
                syncJournalEntries.localSequence.isBiggerThanValue(
                  minimumAcknowledged,
                ),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<bool> hasPendingSyncChangesFor(String deviceId) async {
    final row = await customSelect(
      'SELECT EXISTS(SELECT 1 FROM sync_journal_entries WHERE local_sequence>?) AS present',
      variables: [
        Variable<int>((await checkpointFor(deviceId))?.localSequence ?? 0),
      ],
    ).getSingle();
    return row.read<bool>('present');
  }

  Future<void> revokeDevice(String deviceId) async {
    await (update(
      trustedDevices,
    )..where((row) => row.deviceId.equals(deviceId))).write(
      TrustedDevicesCompanion(
        trustStatus: const Value('revoked'),
        revokedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<int> unresolvedConflictCount() async {
    final count = syncConflicts.id.count();
    final row =
        await (selectOnly(syncConflicts)
              ..addColumns([count])
              ..where(syncConflicts.status.equals('unresolved')))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<List<SyncConflict>> getUnresolvedConflicts() =>
      (select(syncConflicts)
            ..where((row) => row.status.equals('unresolved'))
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .get();

  Future<void> resolveSyncConflict(String conflictId, String resolution) =>
      transaction(() async {
        if (resolution != 'local' && resolution != 'remote') {
          throw ArgumentError('Resolution must be local or remote.');
        }
        final conflict = await (select(
          syncConflicts,
        )..where((row) => row.id.equals(conflictId))).getSingle();
        if (conflict.status != 'unresolved') return;
        final local = await readSyncRecord(
          conflict.recordType,
          conflict.recordId,
        );
        if (local == null) {
          throw StateError('The local conflict record no longer exists.');
        }
        final remote = Map<String, Object?>.from(
          jsonDecode(conflict.remotePayloadJson) as Map,
        );
        final chosen = Map<String, Object?>.from(
          resolution == 'local' ? local : remote,
        );
        final device = await ensureDevice();
        final vector = VersionVector.fromJson(local['versionVectorJson'])
            .merge(VersionVector.fromJson(remote['versionVectorJson']))
            .increment(device);
        chosen['versionVectorJson'] = vector.encode();
        chosen['syncSchemaVersion'] = schemaVersion;
        chosen['revision'] = ((chosen['revision'] as num?)?.toInt() ?? 0) + 1;
        chosen['modifiedByDevice'] = device;
        chosen['modifiedAt'] = DateTime.now().toUtc().toIso8601String();
        chosen.remove('contentHash');
        final hash = _recordHash(chosen);
        chosen['contentHash'] = hash;
        await applyIncomingChange(
          SyncChange(
            sequence: 0,
            lamport: 0,
            recordType: conflict.recordType,
            recordId: conflict.recordId,
            operation: 'upsert',
            schemaVersion: schemaVersion,
            vector: vector,
            baseHash: null,
            contentHash: hash,
            changedFields: {'*'},
            payload: chosen,
          ),
          sourceDeviceId: conflict.peerDeviceId,
        );
        await (update(
          syncConflicts,
        )..where((row) => row.id.equals(conflictId))).write(
          SyncConflictsCompanion(
            status: const Value('resolved'),
            resolvedAt: Value(DateTime.now().toUtc()),
          ),
        );
      });
  Future<List<SyncHistoryEntry>> getSyncHistory() =>
      (select(syncHistoryEntries)
            ..orderBy([(row) => OrderingTerm.desc(row.startedAt)])
            ..limit(50))
          .get();

  Future<bool> hasProcessedSession(String sessionId) async =>
      await (select(
        processedSyncSessions,
      )..where((row) => row.sessionId.equals(sessionId))).getSingleOrNull() !=
      null;

  Future<void> markSessionProcessed(String sessionId, String sourceDeviceId) =>
      into(processedSyncSessions).insert(
        ProcessedSyncSessionsCompanion.insert(
          sessionId: sessionId,
          sourceDeviceId: sourceDeviceId,
          processedAt: DateTime.now().toUtc(),
        ),
      );

  Future<SyncCheckpoint?> checkpointFor(String peerDeviceId) => (select(
    syncCheckpoints,
  )..where((row) => row.peerDeviceId.equals(peerDeviceId))).getSingleOrNull();

  Future<void> updateCheckpoint({
    required String peerDeviceId,
    required int localSequence,
    required int remoteSequence,
    required int remoteLamport,
  }) => into(syncCheckpoints).insertOnConflictUpdate(
    SyncCheckpointsCompanion.insert(
      peerDeviceId: peerDeviceId,
      localSequence: Value(localSequence),
      remoteSequence: Value(remoteSequence),
      remoteLamport: Value(remoteLamport),
      updatedAt: DateTime.now().toUtc(),
    ),
  );

  Future<List<SyncChange>> changesForPeer(String peerDeviceId) async {
    final checkpoint = await checkpointFor(peerDeviceId);
    final after = checkpoint?.localSequence ?? 0;
    final rows =
        await (select(syncJournalEntries)
              ..where((row) => row.localSequence.isBiggerThanValue(after))
              ..orderBy([(row) => OrderingTerm.asc(row.localSequence)]))
            .get();
    return rows
        .map(
          (row) => SyncChange(
            sequence: row.localSequence,
            lamport: row.lamport,
            recordType: row.recordType,
            recordId: row.recordId,
            operation: row.operation,
            schemaVersion: row.recordSchemaVersion,
            vector: VersionVector.fromJson(row.versionVectorJson),
            baseHash: row.baseHash,
            contentHash: row.contentHash,
            changedFields: (jsonDecode(row.changedFieldsJson) as List<dynamic>)
                .cast<String>()
                .toSet(),
            payload: Map<String, Object?>.from(
              jsonDecode(row.payloadJson) as Map,
            ),
          ),
        )
        .toList();
  }

  static const _baselineTables = {
    'account': 'accounts',
    'category': 'categories',
    'transaction': 'ledger_entries',
    'transaction_split': 'transaction_splits',
    'recurring_template': 'recurring_templates',
    'loan': 'loans',
    'planning_item': 'planning_items',
  };

  Future<void> backfillSyncBaseline({
    bool Function()? isCancelled,
    void Function(int completed)? onProgress,
  }) async {
    void checkCancelled() {
      if (isCancelled?.call() ?? false) {
        throw StateError('Preparation cancelled');
      }
    }

    checkCancelled();
    final device = await ensureDevice();
    await ensureLedgerId();
    var completed = 0;
    for (final table in _baselineTables.entries) {
      String? cursor;
      while (true) {
        checkCancelled();
        final batch = await transaction(() async {
          final ids = await customSelect(
            'SELECT id FROM ${table.value} '
            '${cursor == null ? '' : 'WHERE id > ? '}ORDER BY id ASC LIMIT 100',
            variables: [if (cursor != null) Variable<String>(cursor)],
          ).get();
          for (final idRow in ids) {
            checkCancelled();
            final id = idRow.read<String>('id');
            final payload = (await readSyncRecord(table.key, id))!;
            await _prepareBaselineRecord(
              table.key,
              table.value,
              id,
              payload,
              device,
            );
          }
          checkCancelled();
          return (
            count: ids.length,
            lastId: ids.isEmpty ? null : ids.last.read<String>('id'),
          );
        });
        if (batch.count == 0) break;
        cursor = batch.lastId;
        completed += batch.count;
        onProgress?.call(completed);
      }
    }
  }

  Future<void> _prepareBaselineRecord(
    String type,
    String table,
    String id,
    Map<String, Object?> payload,
    String device,
  ) async {
    BaselineIntegrityException invalid() =>
        BaselineIntegrityException('invalid_baseline', type, id);
    final encodedVector = payload['versionVectorJson'] as String;
    final Object? rawVector;
    try {
      rawVector = jsonDecode(encodedVector);
    } catch (_) {
      throw invalid();
    }
    if (rawVector is! Map<String, dynamic> ||
        rawVector.entries.any(
          (e) => e.key.isEmpty || e.value is! int || (e.value as int) <= 0,
        )) {
      throw invalid();
    }
    final vector = VersionVector.fromJson(rawVector);
    final hash = payload['contentHash'] as String;
    if (hash.isEmpty) {
      final exists = (await customSelect(
        'SELECT EXISTS(SELECT 1 FROM sync_journal_entries '
        'WHERE record_type=? AND record_id=?) AS present',
        variables: [Variable<String>(type), Variable<String>(id)],
      ).getSingle()).read<int>('present');
      if (exists != 0 || vector.values.isNotEmpty) throw invalid();
      final baselineVector = VersionVector.empty().increment(device);
      // Only metadata changes: preserve the established financial/tombstone payload.
      await customUpdate(
        'UPDATE $table SET version_vector_json=? WHERE id=?',
        variables: [
          Variable<String>(baselineVector.encode()),
          Variable<String>(id),
        ],
      );
      final updated = (await readSyncRecord(type, id))!;
      final contentHash = _recordHash(updated);
      updated['contentHash'] = contentHash;
      await customUpdate(
        'UPDATE $table SET content_hash=? WHERE id=?',
        variables: [Variable<String>(contentHash), Variable<String>(id)],
      );
      final stamp = await _nextSyncStamp();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: type,
        recordId: id,
        operation: 'upsert',
        vector: baselineVector,
        baseHash: null,
        contentHash: contentHash,
        changedFields: {'*'},
        payload: updated,
      );
      return;
    }
    if (vector.values.isEmpty || !RegExp(r'^[0-9a-f]{64}$').hasMatch(hash)) {
      throw invalid();
    }
    final journal =
        await (select(syncJournalEntries)
              ..where(
                (j) =>
                    j.recordType.equals(type) &
                    j.recordId.equals(id) &
                    j.contentHash.equals(hash),
              )
              ..orderBy([(j) => OrderingTerm.desc(j.localSequence)])
              ..limit(1))
            .getSingleOrNull();
    if (journal == null) {
      throw BaselineIntegrityException('missing_journal', type, id);
    }
    try {
      final original = Map<String, dynamic>.from(
        jsonDecode(journal.payloadJson) as Map,
      );
      if (journal.recordSchemaVersion < 2 ||
          journal.recordSchemaVersion > schemaVersion ||
          original['contentHash'] != hash ||
          _recordHash(original) != hash ||
          VersionVector.fromJson(journal.versionVectorJson).encode() !=
              vector.encode() ||
          VersionVector.fromJson(original['versionVectorJson']).encode() !=
              vector.encode() ||
          !_baselinePayloadMatches(type, original, payload)) {
        throw invalid();
      }
    } on BaselineIntegrityException {
      rethrow;
    } catch (_) {
      throw invalid();
    }
  }

  bool _baselinePayloadMatches(
    String type,
    Map<String, dynamic> original,
    Map<String, Object?> current,
  ) {
    // Decode supported older schemas using generated defaults (e.g. pre-v4
    // nullable loan allocations), but authenticate the original payload first.
    final decoded = switch (type) {
      'account' => Account.fromJson(original).toJson(),
      'category' => Category.fromJson(original).toJson(),
      'transaction' => LedgerEntry.fromJson(original).toJson(),
      'transaction_split' => TransactionSplit.fromJson(original).toJson(),
      'recurring_template' => RecurringTemplate.fromJson(original).toJson(),
      'loan' => Loan.fromJson(original).toJson(),
      'planning_item' => PlanningItem.fromJson(original).toJson(),
      _ => throw ArgumentError.value(type),
    };
    // Drift's integer DateTime columns persist seconds; journal timestamps can
    // contain milliseconds. Compare their persisted representations, not a new hash.
    for (final key in [
      'createdAt',
      'modifiedAt',
      'deletedAt',
      'occurredAt',
      'startDate',
      'endDate',
      'nextDueDate',
      'targetDate',
    ]) {
      if (decoded[key] case final int value) {
        decoded[key] = (value ~/ 1000) * 1000;
      }
    }
    return canonicalJson(decoded) == canonicalJson(current);
  }

  Future<void> seedDefaults() => transaction(() async {
    await ensureDevice();
    final now = DateTime.utc(2000);
    const income = [
      'Salary',
      'Business income',
      'Rent received',
      'Interest',
      'Dividend',
      'Pension',
      'Refund',
      'Gift',
      'Sale of asset',
      'Freelance income',
      'Commission',
      'Custom',
    ];
    const expense = [
      'Groceries',
      'Food and dining',
      'Housing',
      'Rent',
      'Utilities',
      'Electricity',
      'Water',
      'Internet',
      'Mobile',
      'Transport',
      'Fuel',
      'Vehicle maintenance',
      'Healthcare',
      'Medicines',
      'Education',
      'Insurance',
      'Loan repayment',
      'Credit-card payment',
      'Entertainment',
      'Shopping',
      'Taxes',
      'Business expenses',
      'Family support',
      'Repairs and maintenance',
      'Travel',
      'Subscriptions',
      'Personal care',
      'Custom',
    ];
    for (final group in [('income', income), ('expense', expense)]) {
      for (final entry in group.$2.indexed) {
        final name = entry.$2;
        final id = const Uuid().v5(
          Namespace.url.value,
          'justnumbers/category/v1/${group.$1}/$name',
        );
        final existing = await (select(
          categories,
        )..where((c) => c.id.equals(id))).getSingleOrNull();
        // A user's edit or tombstone of a built-in category is authoritative.
        if (existing == null) {
          await into(categories).insert(
            CategoriesCompanion.insert(
              id: id,
              kind: group.$1,
              name: name,
              sortOrder: Value(entry.$1),
              createdByDevice: 'defaults-v1',
              modifiedByDevice: 'defaults-v1',
              createdAt: now,
              modifiedAt: now,
              versionVectorJson: const Value('{"defaults-v1":1}'),
            ),
          );
          final row = (await (select(
            categories,
          )..where((c) => c.id.equals(id))).getSingle()).toJson();
          await _saveFinancialRecord('category', row, increment: false);
        }
        // Repair untouched legacy seeds without deleting linked financial data.
        final legacy =
            await (select(categories)..where(
                  (c) =>
                      c.kind.equals(group.$1) &
                      c.name.equals(name) &
                      c.id.equals(id).not() &
                      c.revision.equals(1) &
                      c.deletedAt.isNull() &
                      c.hidden.equals(false) &
                      c.parentId.isNull(),
                ))
                .get();
        for (final old in legacy) {
          for (final type in [
            'transaction',
            'transaction_split',
            'recurring_template',
            'planning_item',
          ]) {
            // Re-key only a bounded batch. Updated rows leave this predicate,
            // so every iteration advances without retaining previous payloads.
            final table = _baselineTables[type]!;
            while (true) {
              final ids = await customSelect(
                'SELECT id FROM $table WHERE category_id=? ORDER BY id LIMIT 100',
                variables: [Variable<String>(old.id)],
              ).get();
              if (ids.isEmpty) break;
              for (final item in ids) {
                final row = Map<String, dynamic>.from(
                  (await readSyncRecord(type, item.read<String>('id')))!,
                );
                row['categoryId'] = id;
                await _saveFinancialRecord(type, row);
              }
            }
          }
          final row = old.toJson()
            ..['deletedAt'] = DateTime.now().toUtc().millisecondsSinceEpoch;
          await _saveFinancialRecord('category', row);
        }
      }
    }
  });

  /// Persist repairs as ordinary versioned changes, never as unjournaled SQL.
  Future<void> _saveFinancialRecord(
    String type,
    Map<String, dynamic> payload, {
    bool increment = true,
  }) async {
    final device = await ensureDevice();
    final stamp = await _nextSyncStamp();
    final baseHash = payload['contentHash'] as String?;
    var vector = VersionVector.fromJson(payload['versionVectorJson']);
    if (increment) {
      vector = vector.increment(device);
      payload['modifiedByDevice'] = device;
      payload['modifiedAt'] = DateTime.now().toUtc().millisecondsSinceEpoch;
      payload['revision'] = (payload['revision'] as int) + 1;
    }
    payload['versionVectorJson'] = vector.encode();
    payload['syncSchemaVersion'] = schemaVersion;
    payload['contentHash'] = _recordHash(payload);
    await applyIncomingChange(
      SyncChange(
        sequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: type,
        recordId: payload['id'] as String,
        operation: payload['deletedAt'] == null ? 'upsert' : 'delete',
        schemaVersion: schemaVersion,
        vector: vector,
        baseHash: baseHash,
        contentHash: payload['contentHash'] as String,
        changedFields: {'*'},
        payload: payload,
      ),
      sourceDeviceId: device,
    );
  }

  Future<List<Account>> getActiveAccounts() =>
      (select(accounts)
            ..where(
              (row) => row.deletedAt.isNull() & row.status.equals('active'),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.name)]))
          .get();

  Future<List<Category>> getVisibleCategories(String kind) =>
      (select(categories)
            ..where(
              (row) =>
                  row.kind.equals(kind) &
                  row.deletedAt.isNull() &
                  row.hidden.equals(false) &
                  row.status.equals('active'),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
          .get();

  /// Includes hidden categories, whose names still label older entries.
  Future<List<Category>> getAllCategories() =>
      (select(categories)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([
              (row) => OrderingTerm.asc(row.sortOrder),
              (row) => OrderingTerm.asc(row.name),
            ]))
          .get();

  /// Adds a category, or renames the one with [id].
  Future<void> saveCategory({
    String? id,
    required String kind,
    required String name,
  }) => transaction(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 80) {
      throw const FormatException('Enter a name of up to 80 characters.');
    }
    if (!{'income', 'expense'}.contains(kind)) {
      throw const FormatException('Categories are for income or expenses.');
    }
    final siblings = (await getAllCategories())
        .where((row) => row.kind == kind)
        .toList();
    final same = siblings
        .where(
          (row) =>
              row.id != id && row.name.toLowerCase() == trimmed.toLowerCase(),
        )
        .firstOrNull;
    if (same != null) {
      throw FormatException(
        same.hidden
            ? 'A hidden category has this name. Show it again instead.'
            : 'This category already exists.',
      );
    }
    if (id != null) {
      final current = siblings.where((row) => row.id == id).firstOrNull;
      if (current == null) {
        throw const FormatException('This category no longer exists.');
      }
      if (current.name == trimmed) return;
      await _saveFinancialRecord(
        'category',
        current.copyWith(name: trimmed).toJson(),
      );
      return;
    }
    await ensureLedgerId();
    final device = await ensureDevice();
    final now = DateTime.now().toUtc();
    final last = siblings.fold(
      -1,
      (value, row) => row.sortOrder > value ? row.sortOrder : value,
    );
    await _saveFinancialRecord(
      'category',
      Category(
        id: const Uuid().v4(),
        kind: kind,
        name: trimmed,
        sortOrder: last + 1,
        hidden: false,
        status: 'active',
        createdByDevice: device,
        modifiedByDevice: device,
        // Saved as revision 2. Startup merges untouched revision-1 rows that
        // share a built-in name, which must never absorb a user's category.
        revision: 1,
        createdAt: now,
        modifiedAt: now,
        syncSchemaVersion: schemaVersion,
        versionVectorJson: '{}',
        contentHash: '',
      ).toJson(),
    );
  });

  /// Hiding keeps the category on existing entries but stops offering it.
  Future<void> setCategoryHidden(String id, bool hidden) =>
      transaction(() async {
        final current = await (select(
          categories,
        )..where((row) => row.id.equals(id))).getSingle();
        if (current.hidden == hidden) return;
        if (hidden) {
          final remaining = await getVisibleCategories(current.kind);
          if (remaining.length <= 1) {
            throw const FormatException('Keep at least one category visible.');
          }
        }
        await _saveFinancialRecord(
          'category',
          current.copyWith(hidden: hidden).toJson(),
        );
      });

  /// Whether a confirmed entry was added on, or is dated, the local [day].
  Future<bool> hasEntryRecordedOn(DateTime day) async {
    final start = Variable<DateTime>(DateTime(day.year, day.month, day.day));
    final end = Variable<DateTime>(DateTime(day.year, day.month, day.day + 1));
    final row = await customSelect(
      "SELECT EXISTS(SELECT 1 FROM ledger_entries WHERE deleted_at IS NULL AND status='cleared' AND ((occurred_at>=? AND occurred_at<?) OR (created_at>=? AND created_at<?))) AS present",
      variables: [start, end, start, end],
    ).getSingle();
    return row.read<bool>('present');
  }

  Future<List<LedgerEntry>> getEntries() =>
      (select(ledgerEntries)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([(row) => OrderingTerm.desc(row.occurredAt)]))
          .get();

  Future<List<RecurringTemplate>> getRecurring() =>
      (select(recurringTemplates)
            ..where((row) => row.deletedAt.isNull())
            ..orderBy([(row) => OrderingTerm.asc(row.nextDueDate)]))
          .get();

  Future<List<Loan>> getLoans({
    DateTime? asOf,
    List<LedgerEntry>? knownEntries,
  }) async {
    if (knownEntries == null) {
      return SqlLedgerReader(this).reconciledLoans(asOf ?? DateTime.now());
    }
    final rows =
        await (select(loans)
              ..where((row) => row.deletedAt.isNull())
              ..orderBy([(row) => OrderingTerm.asc(row.dueDay)]))
            .get();
    if (rows.isEmpty) return const [];
    final entries = knownEntries;
    final when = asOf ?? DateTime.now();
    final posted = PostingPolicy.postedThrough(when);
    final principalByLoan = <String, int>{};
    for (final entry in entries) {
      final loanId = entry.loanPaymentId;
      if (loanId != null && posted(entry)) {
        principalByLoan.update(
          loanId,
          (value) => value + (entry.loanPrincipalMinor ?? 0),
          ifAbsent: () => entry.loanPrincipalMinor ?? 0,
        );
      }
    }
    // Stored outstandingMinor is the opening balance, not a mutable cache.
    // Allocations stay with each payment even when older payments are corrected.
    return rows.map((loan) {
      final paid = principalByLoan[loan.id] ?? 0;
      final balance = loan.outstandingMinor - paid;
      return loan.copyWith(
        outstandingMinor: balance,
        status: balance < 0
            ? 'overpaid'
            : balance == 0
            ? 'paid'
            : 'active',
      );
    }).toList();
  }

  Future<void> addLoan({
    required String name,
    required String lender,
    required int principalMinor,
    required DateTime startDate,
    required double annualRatePercent,
    required int months,
    required int emiMinor,
    required int dueDay,
    required String interestMethod,
    int feesMinor = 0,
    int? outstandingMinor,
    String? notes,
  }) async {
    if (name.trim().isEmpty) throw ArgumentError('Loan name is required.');
    LoanCalculator.validate(principalMinor, annualRatePercent, months);
    if (!{'flat', 'reducing'}.contains(interestMethod) || feesMinor < 0) {
      throw ArgumentError('Invalid loan method or fees.');
    }
    if (principalMinor <= 0) {
      throw ArgumentError('Principal must be greater than zero.');
    }
    if (months <= 0) throw ArgumentError('Duration must be at least a month.');
    if (emiMinor <= 0) throw ArgumentError('EMI must be greater than zero.');
    if (dueDay < 1 || dueDay > 31) {
      throw ArgumentError('Due day must be between 1 and 31.');
    }
    final currentOutstanding = outstandingMinor ?? principalMinor;
    if (currentOutstanding < 0 || currentOutstanding > principalMinor) {
      throw ArgumentError(
        'Outstanding balance must be between zero and principal.',
      );
    }
    await transaction(() async {
      final device = await ensureDevice();
      await ensureLedgerId();
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.empty().increment(device);
      final now = DateTime.now().toUtc();
      final id = const Uuid().v4();
      await into(loans).insert(
        LoansCompanion.insert(
          id: id,
          name: name.trim(),
          lender: Value(lender.trim()),
          principalMinor: principalMinor,
          startDate: startDate,
          annualRatePercent: annualRatePercent,
          months: months,
          emiMinor: emiMinor,
          dueDay: dueDay,
          interestMethod: interestMethod,
          feesMinor: Value(feesMinor),
          outstandingMinor: currentOutstanding,
          notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
          status: Value(currentOutstanding == 0 ? 'paid' : 'active'),
          createdByDevice: device,
          modifiedByDevice: device,
          createdAt: now,
          modifiedAt: now,
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        loans,
      )..where((item) => item.id.equals(id))).getSingle();
      final hash = _recordHash(row.toJson());
      await (update(loans)..where((item) => item.id.equals(id))).write(
        LoansCompanion(contentHash: Value(hash)),
      );
      row = await (select(
        loans,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'loan',
        recordId: id,
        operation: 'upsert',
        vector: vector,
        baseHash: null,
        contentHash: hash,
        changedFields: {'*'},
        payload: row.toJson(),
      );
    });
  }

  Future<void> updateLoanOutstanding(String id, int outstandingMinor) =>
      transaction(() async {
        // Legacy opening-balance adjustment only. Never overwrite a balance
        // derived from linked payments (including deleted payment history).
        final payment =
            await (select(ledgerEntries)
                  ..where((e) => e.loanPaymentId.equals(id))
                  ..limit(1))
                .getSingleOrNull();
        if (payment != null) {
          throw StateError(
            'Correct the linked repayment records instead of overwriting the loan balance.',
          );
        }
        final current = await (select(
          loans,
        )..where((row) => row.id.equals(id))).getSingle();
        final device = await ensureDevice();
        final stamp = await _nextSyncStamp();
        final vector = VersionVector.fromJson(current.versionVectorJson)
            .increment(device);
        final now = DateTime.now().toUtc();
        final balance = outstandingMinor.clamp(0, current.principalMinor);
        await (update(loans)..where((row) => row.id.equals(id))).write(
          LoansCompanion(
            outstandingMinor: Value(balance),
            status: Value(balance == 0 ? 'paid' : 'active'),
            modifiedAt: Value(now),
            modifiedByDevice: Value(device),
            revision: Value(current.revision + 1),
            versionVectorJson: Value(vector.encode()),
          ),
        );
        var row = await (select(
          loans,
        )..where((item) => item.id.equals(id))).getSingle();
        final hash = _recordHash(row.toJson());
        await (update(loans)..where((item) => item.id.equals(id))).write(
          LoansCompanion(contentHash: Value(hash)),
        );
        row = await (select(
          loans,
        )..where((item) => item.id.equals(id))).getSingle();
        await _appendJournal(
          localSequence: stamp.sequence,
          lamport: stamp.lamport,
          recordType: 'loan',
          recordId: id,
          operation: 'upsert',
          vector: vector,
          baseHash: current.contentHash.isEmpty ? null : current.contentHash,
          contentHash: hash,
          changedFields: {'outstandingMinor', 'status'},
          payload: row.toJson(),
        );
      });

  Future<void> recordLoanPayment({
    required String loanId,
    required DateTime paidAt,
    required int amountMinor,
    required String accountId,
    required String description,
    int? interestMinor,
    DateTime? asOf,
  }) => transaction(() async {
    final today = asOf ?? DateTime.now();
    final loan = (await getLoans(asOf: paidAt))
        .where((l) => l.id == loanId)
        .firstOrNull;
    if (loan == null || loan.outstandingMinor <= 0) {
      throw StateError('No outstanding loan to repay.');
    }
    if (PostingPolicy.day(paidAt).isBefore(PostingPolicy.day(loan.startDate)) ||
        PostingPolicy.day(paidAt).isAfter(PostingPolicy.day(today))) {
      throw ArgumentError(
        'Payment date must be between the loan start and today.',
      );
    }
    final interest =
        interestMinor ??
        ((loan.interestMethod == 'flat'
                    ? loan.principalMinor
                    : loan.outstandingMinor) *
                loan.annualRatePercent /
                1200)
            .round();
    final principal = amountMinor - interest;
    final currentLoan = (await getLoans(asOf: today))
        .firstWhere((l) => l.id == loanId);
    if (interest < 0 ||
        principal < 0 ||
        amountMinor <= 0 ||
        principal > currentLoan.outstandingMinor) {
      throw ArgumentError(
        'Interest must be between zero and the payment; principal cannot exceed the remaining loan balance.',
      );
    }
    // The linked cash entry is the source of truth. The loan row retains its
    // opening outstanding balance; concurrent payments never overwrite it.
    final repaymentCategory =
        await (select(categories)
              ..where(
                (c) =>
                    c.kind.equals('expense') &
                    c.name.equals('Loan repayment') &
                    c.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    await addEntry(
      kind: 'expense',
      occurredAt: paidAt,
      amountMinor: amountMinor,
      accountId: accountId,
      description: description,
      categoryId: repaymentCategory?.id,
      loanPaymentId: loanId,
      loanPrincipalMinor: principal,
      loanInterestMinor: interest,
    );
  });

  Future<void> addRecurringTemplate({
    required String kind,
    required String name,
    required int amountMinor,
    required String accountId,
    String? categoryId,
    required DateTime startDate,
    required String frequency,
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('A name is required.');
    }
    if (amountMinor <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }
    if (!{'income', 'expense'}.contains(kind)) {
      throw ArgumentError('Recurring entries must be income or expenses.');
    }
    if (!{'weekly', 'monthly', 'yearly'}.contains(frequency)) {
      throw ArgumentError('Choose a supported frequency.');
    }
    await transaction(() async {
      final device = await ensureDevice();
      await ensureLedgerId();
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.empty().increment(device);
      final now = DateTime.now().toUtc();
      final id = const Uuid().v4();
      await into(recurringTemplates).insert(
        RecurringTemplatesCompanion.insert(
          id: id,
          kind: kind,
          name: name.trim(),
          amountMinor: amountMinor,
          accountId: accountId,
          categoryId: Value(categoryId),
          startDate: startDate,
          nextDueDate: startDate,
          ruleJson: jsonEncode({
            'frequency': frequency,
            'interval': 1,
            'anchorDay': startDate.day,
            'anchorMonth': startDate.month,
            'utcOffsetMinutes': startDate.timeZoneOffset.inMinutes,
          }),
          reminderJson: const Value('{"daysBefore":3}'),
          createdByDevice: device,
          modifiedByDevice: device,
          createdAt: now,
          modifiedAt: now,
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        recurringTemplates,
      )..where((item) => item.id.equals(id))).getSingle();
      final hash = _recordHash(row.toJson());
      await (update(recurringTemplates)..where((item) => item.id.equals(id)))
          .write(RecurringTemplatesCompanion(contentHash: Value(hash)));
      row = await (select(
        recurringTemplates,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'recurring_template',
        recordId: id,
        operation: 'upsert',
        vector: vector,
        baseHash: null,
        contentHash: hash,
        changedFields: {'*'},
        payload: row.toJson(),
      );
    });
  }

  Future<void> updateRecurringTemplate({
    required String id,
    required String kind,
    required String name,
    required int amountMinor,
    required String accountId,
    String? categoryId,
    required DateTime nextDueDate,
    required String frequency,
  }) async {
    _validateRecurringTemplate(
      kind: kind,
      name: name,
      amountMinor: amountMinor,
      frequency: frequency,
    );
    await transaction(() async {
      final current = await (select(
        recurringTemplates,
      )..where((row) => row.id.equals(id))).getSingle();
      final device = await ensureDevice();
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.fromJson(current.versionVectorJson)
          .increment(device);
      final now = DateTime.now().toUtc();
      await (update(
        recurringTemplates,
      )..where((row) => row.id.equals(id))).write(
        RecurringTemplatesCompanion(
          kind: Value(kind),
          name: Value(name.trim()),
          amountMinor: Value(amountMinor),
          accountId: Value(accountId),
          categoryId: Value(categoryId),
          nextDueDate: Value(nextDueDate),
          ruleJson: Value(
            jsonEncode({
              'frequency': frequency,
              'interval': 1,
              'anchorDay':
                  nextDueDate == current.nextDueDate &&
                      frequency ==
                          (jsonDecode(current.ruleJson) as Map)['frequency']
                  ? (jsonDecode(current.ruleJson) as Map)['anchorDay'] ??
                        current.startDate.day
                  : nextDueDate.day,
              'anchorMonth':
                  nextDueDate == current.nextDueDate &&
                      frequency ==
                          (jsonDecode(current.ruleJson) as Map)['frequency']
                  ? (jsonDecode(current.ruleJson) as Map)['anchorMonth'] ??
                        current.startDate.month
                  : nextDueDate.month,
              'utcOffsetMinutes': nextDueDate == current.nextDueDate
                  ? (jsonDecode(current.ruleJson) as Map)['utcOffsetMinutes'] ??
                        current.startDate.timeZoneOffset.inMinutes
                  : nextDueDate.timeZoneOffset.inMinutes,
            }),
          ),
          status: Value(current.status == 'paused' ? 'paused' : 'active'),
          modifiedAt: Value(now),
          modifiedByDevice: Value(device),
          revision: Value(current.revision + 1),
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        recurringTemplates,
      )..where((item) => item.id.equals(id))).getSingle();
      final hash = _recordHash(row.toJson());
      await (update(recurringTemplates)..where((item) => item.id.equals(id)))
          .write(RecurringTemplatesCompanion(contentHash: Value(hash)));
      row = await (select(
        recurringTemplates,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'recurring_template',
        recordId: id,
        operation: 'upsert',
        vector: vector,
        baseHash: current.contentHash.isEmpty ? null : current.contentHash,
        contentHash: hash,
        changedFields: {
          'kind',
          'name',
          'amountMinor',
          'accountId',
          'categoryId',
          'nextDueDate',
          'ruleJson',
          'status',
        },
        payload: row.toJson(),
      );
    });
  }

  Future<void> setRecurringStatus(String id, String status) async {
    if (!{'active', 'paused'}.contains(status)) {
      throw ArgumentError('Recurring status must be active or paused.');
    }
    await transaction(() async {
      final current = await (select(
        recurringTemplates,
      )..where((row) => row.id.equals(id))).getSingle();
      await _writeRecurringStatus(current, status);
    });
  }

  Future<void> softDeleteRecurringTemplate(String id) async {
    await transaction(() async {
      final current = await (select(
        recurringTemplates,
      )..where((row) => row.id.equals(id))).getSingle();
      final device = await ensureDevice();
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.fromJson(current.versionVectorJson)
          .increment(device);
      final now = DateTime.now().toUtc();
      await (update(
        recurringTemplates,
      )..where((row) => row.id.equals(id))).write(
        RecurringTemplatesCompanion(
          deletedAt: Value(now),
          modifiedAt: Value(now),
          modifiedByDevice: Value(device),
          revision: Value(current.revision + 1),
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        recurringTemplates,
      )..where((item) => item.id.equals(id))).getSingle();
      final hash = _recordHash(row.toJson());
      await (update(recurringTemplates)..where((item) => item.id.equals(id)))
          .write(RecurringTemplatesCompanion(contentHash: Value(hash)));
      row = await (select(
        recurringTemplates,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'recurring_template',
        recordId: id,
        operation: 'delete',
        vector: vector,
        baseHash: current.contentHash.isEmpty ? null : current.contentHash,
        contentHash: hash,
        changedFields: {'deletedAt'},
        payload: row.toJson(),
      );
    });
  }

  Future<void> materializeDueRecurring({
    DateTime? through,
  }) => transaction(() async {
    final limit = through ?? DateTime.now();
    final templates = await getRecurring();
    for (final template in templates.where((item) => item.status == 'active')) {
      var due = template.nextDueDate;
      var created = 0;
      while (!due.isAfter(limit) && created < 120) {
        if (template.endDate != null && due.isAfter(template.endDate!)) break;
        final existing =
            await (select(ledgerEntries)
                  ..where(
                    (row) =>
                        row.recurringSeriesId.equals(template.id) &
                        row.occurredAt.equals(due),
                  )
                  ..limit(1))
                .getSingleOrNull();
        if (existing == null) {
          await addEntry(
            kind: template.kind,
            occurredAt: due,
            amountMinor: template.amountMinor,
            accountId: template.accountId,
            categoryId: template.categoryId,
            description: template.name,
            status: 'pending',
            recurringSeriesId: template.id,
          );
        }
        due = nextRecurringDate(due, template);
        created++;
      }
      if (due != template.nextDueDate) {
        await _advanceRecurringTemplate(template, due);
      }
    }
  });

  static DateTime nextRecurringDate(DateTime date, RecurringTemplate template) {
    final rule = jsonDecode(template.ruleJson) as Map<String, dynamic>;
    final interval = (rule['interval'] as num?)?.toInt() ?? 1;
    if (interval < 1 || interval > 1200) {
      throw const FormatException('Invalid recurrence interval.');
    }
    final anchor = (rule['anchorDay'] as int?) ?? template.startDate.day;
    // Keep the schedule's original offset across devices. Calendar arithmetic
    // must not change because a receiving device has a different local zone.
    final offset = Duration(
      minutes:
          (rule['utcOffsetMinutes'] as int?) ??
          template.startDate.timeZoneOffset.inMinutes,
    );
    final wall = date.toUtc().add(offset);
    final next = switch (rule['frequency']) {
      'weekly' => DateTime.utc(wall.year, wall.month, wall.day + 7 * interval),
      'yearly' => _clampedDate(
        wall.year + interval,
        (rule['anchorMonth'] as int?) ?? template.startDate.month,
        anchor,
      ),
      'monthly' => _clampedDate(wall.year, wall.month + interval, anchor),
      _ => throw const FormatException('Unsupported recurrence frequency.'),
    };
    return next.subtract(offset);
  }

  static DateTime _clampedDate(int year, int month, int day) {
    final normalized = DateTime.utc(year, month);
    final lastDay = DateTime.utc(normalized.year, normalized.month + 1, 0).day;
    return DateTime.utc(
      normalized.year,
      normalized.month,
      day.clamp(1, lastDay),
      normalized.hour,
      normalized.minute,
    );
  }

  Future<void> _advanceRecurringTemplate(
    RecurringTemplate current,
    DateTime nextDueDate,
  ) => transaction(() async {
    final device = await ensureDevice();
    final stamp = await _nextSyncStamp();
    final vector = VersionVector.fromJson(current.versionVectorJson)
        .increment(device);
    final now = DateTime.now().toUtc();
    final completed =
        current.endDate != null && nextDueDate.isAfter(current.endDate!);
    await (update(
      recurringTemplates,
    )..where((row) => row.id.equals(current.id))).write(
      RecurringTemplatesCompanion(
        nextDueDate: Value(nextDueDate),
        status: Value(completed ? 'completed' : 'active'),
        modifiedAt: Value(now),
        modifiedByDevice: Value(device),
        revision: Value(current.revision + 1),
        versionVectorJson: Value(vector.encode()),
      ),
    );
    var row = await (select(
      recurringTemplates,
    )..where((item) => item.id.equals(current.id))).getSingle();
    final hash = _recordHash(row.toJson());
    await (update(recurringTemplates)
          ..where((item) => item.id.equals(current.id)))
        .write(RecurringTemplatesCompanion(contentHash: Value(hash)));
    row = await (select(
      recurringTemplates,
    )..where((item) => item.id.equals(current.id))).getSingle();
    await _appendJournal(
      localSequence: stamp.sequence,
      lamport: stamp.lamport,
      recordType: 'recurring_template',
      recordId: current.id,
      operation: 'upsert',
      vector: vector,
      baseHash: current.contentHash.isEmpty ? null : current.contentHash,
      contentHash: hash,
      changedFields: {'nextDueDate', 'status'},
      payload: row.toJson(),
    );
  });

  void _validateRecurringTemplate({
    required String kind,
    required String name,
    required int amountMinor,
    required String frequency,
  }) {
    if (name.trim().isEmpty) throw ArgumentError('A name is required.');
    if (amountMinor <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }
    if (!{'income', 'expense'}.contains(kind)) {
      throw ArgumentError('Recurring entries must be income or expenses.');
    }
    if (!{'weekly', 'monthly', 'yearly'}.contains(frequency)) {
      throw ArgumentError('Choose a supported frequency.');
    }
  }

  Future<void> _writeRecurringStatus(
    RecurringTemplate current,
    String status,
  ) async {
    final device = await ensureDevice();
    final stamp = await _nextSyncStamp();
    final vector = VersionVector.fromJson(current.versionVectorJson)
        .increment(device);
    final now = DateTime.now().toUtc();
    await (update(
      recurringTemplates,
    )..where((row) => row.id.equals(current.id))).write(
      RecurringTemplatesCompanion(
        status: Value(status),
        modifiedAt: Value(now),
        modifiedByDevice: Value(device),
        revision: Value(current.revision + 1),
        versionVectorJson: Value(vector.encode()),
      ),
    );
    var row = await (select(
      recurringTemplates,
    )..where((item) => item.id.equals(current.id))).getSingle();
    final hash = _recordHash(row.toJson());
    await (update(recurringTemplates)
          ..where((item) => item.id.equals(current.id)))
        .write(RecurringTemplatesCompanion(contentHash: Value(hash)));
    row = await (select(
      recurringTemplates,
    )..where((item) => item.id.equals(current.id))).getSingle();
    await _appendJournal(
      localSequence: stamp.sequence,
      lamport: stamp.lamport,
      recordType: 'recurring_template',
      recordId: current.id,
      operation: 'upsert',
      vector: vector,
      baseHash: current.contentHash.isEmpty ? null : current.contentHash,
      contentHash: hash,
      changedFields: {'status'},
      payload: row.toJson(),
    );
  }

  Future<void> addAccount({
    required String name,
    required String type,
    required int openingBalanceMinor,
  }) => transaction(() async {
    final device = await ensureDevice();
    await ensureLedgerId();
    final stamp = await _nextSyncStamp();
    final vector = VersionVector.empty().increment(device);
    final now = DateTime.now().toUtc();
    final id = const Uuid().v4();
    await into(accounts).insert(
      AccountsCompanion.insert(
        id: id,
        name: name.trim(),
        type: type,
        openingBalanceMinor: Value(openingBalanceMinor),
        createdByDevice: device,
        modifiedByDevice: device,
        createdAt: now,
        modifiedAt: now,
        versionVectorJson: Value(vector.encode()),
      ),
    );
    var row = await (select(
      accounts,
    )..where((item) => item.id.equals(id))).getSingle();
    final hash = _recordHash(row.toJson());
    await (update(accounts)..where((item) => item.id.equals(id))).write(
      AccountsCompanion(contentHash: Value(hash)),
    );
    row = await (select(
      accounts,
    )..where((item) => item.id.equals(id))).getSingle();
    await _appendJournal(
      localSequence: stamp.sequence,
      lamport: stamp.lamport,
      recordType: 'account',
      recordId: id,
      operation: 'upsert',
      vector: vector,
      baseHash: null,
      contentHash: hash,
      changedFields: {'*'},
      payload: row.toJson(),
    );
  });

  Future<void> updateAccount({
    required String id,
    required String name,
    required String type,
    required int openingBalanceMinor,
    required bool included,
  }) async {
    if (name.trim().isEmpty) throw ArgumentError('Account name is required.');
    await transaction(() async {
      final current = await (select(
        accounts,
      )..where((row) => row.id.equals(id))).getSingle();
      final device = await ensureDevice();
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.fromJson(current.versionVectorJson)
          .increment(device);
      final now = DateTime.now().toUtc();
      await (update(accounts)..where((row) => row.id.equals(id))).write(
        AccountsCompanion(
          name: Value(name.trim()),
          type: Value(type),
          openingBalanceMinor: Value(openingBalanceMinor),
          included: Value(included),
          modifiedAt: Value(now),
          modifiedByDevice: Value(device),
          revision: Value(current.revision + 1),
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        accounts,
      )..where((item) => item.id.equals(id))).getSingle();
      final hash = _recordHash(row.toJson());
      await (update(accounts)..where((item) => item.id.equals(id))).write(
        AccountsCompanion(contentHash: Value(hash)),
      );
      row = await (select(
        accounts,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'account',
        recordId: id,
        operation: 'upsert',
        vector: vector,
        baseHash: current.contentHash.isEmpty ? null : current.contentHash,
        contentHash: hash,
        changedFields: {'name', 'type', 'openingBalanceMinor', 'included'},
        payload: row.toJson(),
      );
    });
  }

  Future<void> _validateEntryAccounts(
    String kind,
    String accountId,
    String? destination,
    String? categoryId,
  ) async {
    if (!{'income', 'expense', 'transfer'}.contains(kind)) {
      throw ArgumentError('Unsupported transaction type.');
    }
    final account = await (select(
      accounts,
    )..where((a) => a.id.equals(accountId))).getSingleOrNull();
    if (account == null ||
        account.deletedAt != null ||
        account.status != 'active') {
      throw ArgumentError('Choose an active account.');
    }
    if (kind == 'transfer') {
      final target = await (select(
        accounts,
      )..where((a) => a.id.equals(destination ?? ''))).getSingleOrNull();
      if (target == null ||
          target.deletedAt != null ||
          target.status != 'active' ||
          target.id == accountId ||
          target.currency != account.currency) {
        throw ArgumentError(
          'Choose a different active account in the same currency.',
        );
      }
    } else if (destination != null) {
      throw ArgumentError('Only transfers have a destination account.');
    }
    if (categoryId != null) {
      final category = await (select(
        categories,
      )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
      if (category == null ||
          category.deletedAt != null ||
          category.kind != kind) {
        throw ArgumentError('Choose a category matching the transaction type.');
      }
    }
  }

  void validateLoanPayment(LedgerEntry entry) {
    if (entry.loanPaymentId == null) {
      if (entry.loanPrincipalMinor != null || entry.loanInterestMinor != null) {
        throw const FormatException('Payment allocation requires a loan.');
      }
      return;
    }
    if (entry.kind != 'expense' ||
        entry.status != 'cleared' ||
        entry.loanPrincipalMinor == null ||
        entry.loanInterestMinor == null ||
        entry.loanPrincipalMinor! < 0 ||
        entry.loanInterestMinor! < 0 ||
        entry.loanPrincipalMinor! + entry.loanInterestMinor! !=
            entry.amountMinor) {
      throw const FormatException('Invalid loan payment allocation.');
    }
  }

  Future<void> validateLoanPaymentLinks() async {
    final savedLoans = {
      for (final loan in await select(loans).get()) loan.id: loan,
    };
    String? lastId;
    while (true) {
      final query = select(ledgerEntries)
        ..where((e) => e.loanPaymentId.isNotNull())
        ..orderBy([(e) => OrderingTerm.asc(e.id)])
        ..limit(100);
      if (lastId != null) query.where((e) => e.id.isBiggerThanValue(lastId!));
      final rows = await query.get();
      if (rows.isEmpty) break;
      for (final entry in rows) {
        validateLoanPayment(entry);
        _validateLoanReference(entry, savedLoans[entry.loanPaymentId]);
      }
      lastId = rows.last.id;
    }
  }

  void _validateLoanReference(LedgerEntry entry, Loan? loan) {
    if (loan == null ||
        PostingPolicy.day(entry.occurredAt)
            .isBefore(PostingPolicy.day(loan.startDate))) {
      throw const FormatException(
        'A repayment references a missing loan or precedes its start.',
      );
    }
  }

  Future<void> addEntry({
    required String kind,
    required DateTime occurredAt,
    required int amountMinor,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required String description,
    String status = 'cleared',
    String? recurringSeriesId,
    String? loanPaymentId,
    int? loanPrincipalMinor,
    int? loanInterestMinor,
  }) async {
    if (amountMinor <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }
    if (!{'cleared', 'pending', 'skipped', 'cancelled'}.contains(status)) {
      throw ArgumentError('Unsupported transaction status.');
    }
    if (kind == 'transfer' &&
        (destinationAccountId == null || destinationAccountId == accountId)) {
      throw ArgumentError('Choose a different destination account.');
    }
    await transaction(() async {
      var device = await ensureDevice();
      await ensureLedgerId();
      await _validateEntryAccounts(
        kind,
        accountId,
        destinationAccountId,
        categoryId,
      );
      final id = recurringSeriesId == null
          ? const Uuid().v4()
          : const Uuid().v5(
              Namespace.url.value,
              'justnumbers/occurrence/v1/$recurringSeriesId/${occurredAt.toUtc().millisecondsSinceEpoch}',
            );
      if (await (select(
            ledgerEntries,
          )..where((r) => r.id.equals(id))).getSingleOrNull() !=
          null) {
        return;
      }
      if (recurringSeriesId != null) {
        // Independent generation is the same logical event, not two edits.
        // A different template payload gets a different vector origin and
        // therefore remains a genuine conflict requiring user resolution.
        device =
            'occurrence:${crypto.sha256.convert(utf8.encode(canonicalJson({'id': id, 'kind': kind, 'amount': amountMinor, 'account': accountId, 'category': categoryId, 'description': description.trim(), 'status': status})))}';
      }
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.empty().increment(device);
      final now = recurringSeriesId == null
          ? DateTime.now().toUtc()
          : occurredAt.toUtc();
      await into(ledgerEntries).insert(
        LedgerEntriesCompanion.insert(
          id: id,
          kind: kind,
          occurredAt: occurredAt,
          amountMinor: amountMinor,
          accountId: accountId,
          destinationAccountId: Value(destinationAccountId),
          categoryId: Value(categoryId),
          description: Value(description.trim()),
          status: Value(status),
          recurringSeriesId: Value(recurringSeriesId),
          loanPaymentId: Value(loanPaymentId),
          loanPrincipalMinor: Value(loanPrincipalMinor),
          loanInterestMinor: Value(loanInterestMinor),
          createdByDevice: device,
          modifiedByDevice: device,
          createdAt: now,
          modifiedAt: now,
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        ledgerEntries,
      )..where((item) => item.id.equals(id))).getSingle();
      validateLoanPayment(row);
      if (row.loanPaymentId != null) {
        // This mutation only introduces one link. Sync imports still validate
        // all links in bounded batches (restores have snapshot validation).
        // A single insert must not
        // repeatedly hydrate the existing payment history.
        final loan = await (select(
          loans,
        )..where((l) => l.id.equals(row.loanPaymentId!))).getSingleOrNull();
        _validateLoanReference(row, loan);
      }
      final hash = _recordHash(row.toJson());
      await (update(ledgerEntries)..where((item) => item.id.equals(id))).write(
        LedgerEntriesCompanion(contentHash: Value(hash)),
      );
      row = await (select(
        ledgerEntries,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'transaction',
        recordId: id,
        operation: 'upsert',
        vector: vector,
        baseHash: null,
        contentHash: hash,
        changedFields: {'*'},
        payload: row.toJson(),
      );
    });
  }

  Future<void> updateEntry({
    required String id,
    required String kind,
    required DateTime occurredAt,
    required int amountMinor,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required String description,
  }) async {
    if (amountMinor <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }
    if (kind == 'transfer' &&
        (destinationAccountId == null || destinationAccountId == accountId)) {
      throw ArgumentError('Choose a different destination account.');
    }
    await transaction(() async {
      final current = await (select(
        ledgerEntries,
      )..where((row) => row.id.equals(id))).getSingle();
      if (current.deletedAt != null) {
        throw StateError('This transaction was deleted.');
      }
      if (current.loanPaymentId != null &&
          (kind != current.kind ||
              amountMinor != current.amountMinor ||
              occurredAt != current.occurredAt)) {
        throw StateError(
          'To change a repayment amount or date, delete it and record the corrected payment in Loans.',
        );
      }
      await _validateEntryAccounts(
        kind,
        accountId,
        destinationAccountId,
        categoryId,
      );
      final device = await ensureDevice();
      final stamp = await _nextSyncStamp();
      final vector = VersionVector.fromJson(current.versionVectorJson)
          .increment(device);
      final now = DateTime.now().toUtc();
      await (update(ledgerEntries)..where((row) => row.id.equals(id))).write(
        LedgerEntriesCompanion(
          kind: Value(kind),
          occurredAt: Value(occurredAt),
          amountMinor: Value(amountMinor),
          accountId: Value(accountId),
          destinationAccountId: Value(destinationAccountId),
          categoryId: Value(categoryId),
          description: Value(description.trim()),
          modifiedAt: Value(now),
          modifiedByDevice: Value(device),
          revision: Value(current.revision + 1),
          versionVectorJson: Value(vector.encode()),
        ),
      );
      var row = await (select(
        ledgerEntries,
      )..where((item) => item.id.equals(id))).getSingle();
      final hash = _recordHash(row.toJson());
      await (update(ledgerEntries)..where((item) => item.id.equals(id))).write(
        LedgerEntriesCompanion(contentHash: Value(hash)),
      );
      row = await (select(
        ledgerEntries,
      )..where((item) => item.id.equals(id))).getSingle();
      await _appendJournal(
        localSequence: stamp.sequence,
        lamport: stamp.lamport,
        recordType: 'transaction',
        recordId: id,
        operation: 'upsert',
        vector: vector,
        baseHash: current.contentHash.isEmpty ? null : current.contentHash,
        contentHash: hash,
        changedFields: {
          'kind',
          'occurredAt',
          'amountMinor',
          'accountId',
          'destinationAccountId',
          'categoryId',
          'description',
        },
        payload: row.toJson(),
      );
    });
  }

  Future<void> updateEntryStatus(String id, String status) =>
      transaction(() async {
        if (!{'cleared', 'skipped'}.contains(status)) {
          throw ArgumentError('Unsupported transaction status.');
        }
        final current = await (select(
          ledgerEntries,
        )..where((row) => row.id.equals(id))).getSingle();
        if (current.deletedAt != null) {
          throw StateError('This transaction was deleted.');
        }
        if (current.loanPaymentId != null) {
          throw StateError(
            'Delete and re-record loan repayments instead of changing their status.',
          );
        }
        final device = await ensureDevice();
        final stamp = await _nextSyncStamp();
        final vector = VersionVector.fromJson(current.versionVectorJson)
            .increment(device);
        final now = DateTime.now().toUtc();
        await (update(ledgerEntries)..where((row) => row.id.equals(id))).write(
          LedgerEntriesCompanion(
            status: Value(status),
            modifiedAt: Value(now),
            modifiedByDevice: Value(device),
            revision: Value(current.revision + 1),
            versionVectorJson: Value(vector.encode()),
          ),
        );
        var row = await (select(
          ledgerEntries,
        )..where((item) => item.id.equals(id))).getSingle();
        final hash = _recordHash(row.toJson());
        await (update(ledgerEntries)..where((item) => item.id.equals(id)))
            .write(LedgerEntriesCompanion(contentHash: Value(hash)));
        row = await (select(
          ledgerEntries,
        )..where((item) => item.id.equals(id))).getSingle();
        await _appendJournal(
          localSequence: stamp.sequence,
          lamport: stamp.lamport,
          recordType: 'transaction',
          recordId: id,
          operation: 'upsert',
          vector: vector,
          baseHash: current.contentHash.isEmpty ? null : current.contentHash,
          contentHash: hash,
          changedFields: {'status'},
          payload: row.toJson(),
        );
      });
  Future<void> softDeleteEntry(String id) => transaction(() async {
    final current = await (select(
      ledgerEntries,
    )..where((row) => row.id.equals(id))).getSingle();
    final device = await ensureDevice();
    final stamp = await _nextSyncStamp();
    final vector = VersionVector.fromJson(current.versionVectorJson)
        .increment(device);
    final now = DateTime.now().toUtc();
    await (update(ledgerEntries)..where((row) => row.id.equals(id))).write(
      LedgerEntriesCompanion(
        deletedAt: Value(now),
        modifiedAt: Value(now),
        modifiedByDevice: Value(device),
        revision: Value(current.revision + 1),
        versionVectorJson: Value(vector.encode()),
      ),
    );
    var row = await (select(
      ledgerEntries,
    )..where((item) => item.id.equals(id))).getSingle();
    final hash = _recordHash(row.toJson());
    await (update(ledgerEntries)..where((item) => item.id.equals(id))).write(
      LedgerEntriesCompanion(contentHash: Value(hash)),
    );
    row = await (select(
      ledgerEntries,
    )..where((item) => item.id.equals(id))).getSingle();
    await _appendJournal(
      localSequence: stamp.sequence,
      lamport: stamp.lamport,
      recordType: 'transaction',
      recordId: id,
      operation: 'delete',
      vector: vector,
      baseHash: current.contentHash.isEmpty ? null : current.contentHash,
      contentHash: hash,
      changedFields: {'deletedAt'},
      payload: row.toJson(),
    );
  });
  Future<Map<String, Object?>?> readSyncRecord(
    String recordType,
    String recordId,
  ) async {
    switch (recordType) {
      case 'planning_item':
        return (await (select(
              planningItems,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      case 'account':
        return (await (select(
              accounts,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      case 'category':
        return (await (select(
              categories,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      case 'transaction':
        return (await (select(
              ledgerEntries,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      case 'transaction_split':
        return (await (select(
              transactionSplits,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      case 'recurring_template':
        return (await (select(
              recurringTemplates,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      case 'loan':
        return (await (select(
              loans,
            )..where((row) => row.id.equals(recordId))).getSingleOrNull())
            ?.toJson();
      default:
        throw FormatException('Unsupported record type: $recordType');
    }
  }

  Future<void> applyIncomingChange(
    SyncChange change, {
    required String sourceDeviceId,
  }) async {
    final payload = Map<String, dynamic>.from(change.payload);
    switch (change.recordType) {
      case 'planning_item':
        final item = PlanningItem.fromJson(payload);
        validatePlanningItem(item);
        await into(planningItems)
            .insertOnConflictUpdate(item.toCompanion(false));
      case 'account':
        await into(
          accounts,
        ).insertOnConflictUpdate(Account.fromJson(payload).toCompanion(false));
      case 'category':
        await into(
          categories,
        ).insertOnConflictUpdate(Category.fromJson(payload).toCompanion(false));
      case 'transaction':
        final entry = LedgerEntry.fromJson(payload);
        validateLoanPayment(entry);
        await into(ledgerEntries)
            .insertOnConflictUpdate(entry.toCompanion(false));
      case 'transaction_split':
        await into(transactionSplits).insertOnConflictUpdate(
          TransactionSplit.fromJson(payload).toCompanion(false),
        );
      case 'recurring_template':
        await into(recurringTemplates).insertOnConflictUpdate(
          RecurringTemplate.fromJson(payload).toCompanion(false),
        );
      case 'loan':
        await into(loans)
            .insertOnConflictUpdate(Loan.fromJson(payload).toCompanion(false));
      default:
        throw FormatException('Unsupported record type: ${change.recordType}');
    }
    final stamp = await _nextSyncStamp(observedLamport: change.lamport);
    await _appendJournal(
      localSequence: stamp.sequence,
      lamport: stamp.lamport,
      recordType: change.recordType,
      recordId: change.recordId,
      operation: change.operation,
      vector: change.vector,
      baseHash: change.baseHash,
      contentHash: change.contentHash,
      changedFields: change.changedFields,
      payload: change.payload,
      appliedFromDevice: sourceDeviceId,
    );
  }

  /// Progress is a derived cursor, not a user edit. Merge only when all schedule
  /// configuration is identical; pause/edit/delete disagreements remain conflicts.
  Future<bool> mergeRecurringProgress(
    Map<String, Object?> local,
    SyncChange remote,
  ) async {
    if (remote.recordType != 'recurring_template' ||
        local['deletedAt'] != null ||
        remote.payload['deletedAt'] != null) {
      return false;
    }
    if (!{'active', 'completed'}.contains(local['status']) ||
        !{'active', 'completed'}.contains(remote.payload['status'])) {
      return false;
    }
    Map<String, Object?> configuration(Map<String, Object?> row) => Map.of(row)
      ..removeWhere(
        (key, _) => {
          'modifiedByDevice',
          'modifiedAt',
          'revision',
          'versionVectorJson',
          'contentHash',
          'syncSchemaVersion',
          'nextDueDate',
          'status',
        }.contains(key),
      );
    if (canonicalJson(configuration(local)) !=
        canonicalJson(configuration(remote.payload))) {
      return false;
    }
    final chosen = Map<String, dynamic>.from(
      (local['nextDueDate'] as num) >= (remote.payload['nextDueDate'] as num)
          ? local
          : remote.payload,
    );
    chosen['versionVectorJson'] = VersionVector.fromJson(
      local['versionVectorJson'],
    ).merge(remote.vector).encode();
    await _saveFinancialRecord('recurring_template', chosen);
    return true;
  }

  Future<void> storeSyncConflict({
    required String peerDeviceId,
    required SyncChange remote,
    required Map<String, Object?> localPayload,
  }) => into(syncConflicts).insert(
    SyncConflictsCompanion.insert(
      id: const Uuid().v4(),
      peerDeviceId: peerDeviceId,
      recordType: remote.recordType,
      recordId: remote.recordId,
      basePayloadJson: const Value(null),
      localPayloadJson: canonicalJson(localPayload),
      remotePayloadJson: canonicalJson(remote.payload),
      differingFieldsJson: jsonEncode(
        _differingFields(localPayload, remote.payload),
      ),
      createdAt: DateTime.now().toUtc(),
    ),
  );

  List<String> _differingFields(
    Map<String, Object?> local,
    Map<String, Object?> remote,
  ) {
    final fields = <String>[];
    for (final key in {...local.keys, ...remote.keys}) {
      if (canonicalJson(local[key]) != canonicalJson(remote[key])) {
        fields.add(key);
      }
    }
    fields.sort();
    return fields;
  }

  Future<void> recordSyncHistory({
    required String peerDeviceId,
    required String method,
    required String direction,
    required String status,
    required int changeCount,
    required int conflictCount,
    String? errorCode,
    DateTime? startedAt,
  }) => into(syncHistoryEntries).insert(
    SyncHistoryEntriesCompanion.insert(
      id: const Uuid().v4(),
      peerDeviceId: peerDeviceId,
      method: method,
      direction: direction,
      status: status,
      changeCount: Value(changeCount),
      conflictCount: Value(conflictCount),
      errorCode: Value(errorCode),
      startedAt: startedAt ?? DateTime.now().toUtc(),
      completedAt: Value(DateTime.now().toUtc()),
    ),
  );
  void validateSnapshot(Map<String, Object?> snapshot) {
    if (snapshot['format'] != 'justnumbers-backup-v1' ||
        !{2, 3, 4}.contains(snapshot['schemaVersion'])) {
      throw const FormatException('Unsupported backup format or schema.');
    }
    // Missing or duplicate sections must never silently erase financial rows.
    final parsers = <String, void Function(Map<String, dynamic>)>{
      'accounts': (row) {
        Account.fromJson(row);
      },
      'categories': (row) {
        Category.fromJson(row);
      },
      'transactions': (row) {
        validateLoanPayment(LedgerEntry.fromJson(row));
      },
      'splits': (row) {
        TransactionSplit.fromJson(row);
      },
      'recurring': (row) {
        RecurringTemplate.fromJson(row);
      },
      'loans': (row) {
        Loan.fromJson(row);
      },
      if ((snapshot['schemaVersion'] as int) >= 3)
        'planning': (row) {
          PlanningItem.fromJson(row);
        },
    };
    for (final section in parsers.entries) {
      final rows = snapshot[section.key];
      if (rows is! List) {
        throw FormatException('Missing backup section: ${section.key}.');
      }
      final ids = <String>{};
      for (final value in rows) {
        final row = Map<String, dynamic>.from(value as Map);
        final id = row['id'];
        if (id is! String || id.isEmpty || !ids.add(id)) {
          throw FormatException(
            'Invalid or duplicate identifier in ${section.key}.',
          );
        }
        section.value(row);
      }
    }
    final accountRows = (snapshot['accounts'] as List<dynamic>? ?? const []);
    for (final row in snapshot['planning'] as List<dynamic>? ?? const []) {
      validatePlanningItem(
        PlanningItem.fromJson(Map<String, dynamic>.from(row as Map)),
      );
    }
    final accountIds = accountRows
        .map((row) => (row as Map<String, dynamic>)['id'] as String)
        .toSet();
    final categoryRows = (snapshot['categories'] as List<dynamic>? ?? const []);
    final categoryIds = categoryRows
        .map((row) => (row as Map<String, dynamic>)['id'] as String)
        .toSet();
    final entryIds = (snapshot['transactions'] as List)
        .map((row) => (row as Map)['id'] as String)
        .toSet();
    final loanRows = {
      for (final value in snapshot['loans'] as List)
        (value as Map)['id']: Loan.fromJson(Map<String, dynamic>.from(value)),
    };
    for (final value in snapshot['transactions'] as List) {
      final entry = LedgerEntry.fromJson(
        Map<String, dynamic>.from(value as Map),
      );
      if (entry.loanPaymentId != null) {
        final loan = loanRows[entry.loanPaymentId];
        if (loan == null ||
            PostingPolicy.day(entry.occurredAt)
                .isBefore(PostingPolicy.day(loan.startDate))) {
          throw const FormatException(
            'A repayment references a missing loan or precedes its start.',
          );
        }
      }
    }
    for (final value in snapshot['splits'] as List) {
      final row = value as Map;
      if (!entryIds.contains(row['transactionId']) ||
          !categoryIds.contains(row['categoryId'])) {
        throw const FormatException(
          'A split references a missing transaction or category.',
        );
      }
    }
    for (final value in snapshot['recurring'] as List) {
      final row = value as Map;
      if (!accountIds.contains(row['accountId']) ||
          (row['categoryId'] != null &&
              !categoryIds.contains(row['categoryId']))) {
        throw const FormatException(
          'A recurring schedule references a missing account or category.',
        );
      }
    }
    for (final value
        in snapshot['transactions'] as List<dynamic>? ?? const []) {
      final row = value as Map<String, dynamic>;
      if (!accountIds.contains(row['accountId'])) {
        throw const FormatException(
          'A transaction references a missing account.',
        );
      }
      final destination = row['destinationAccountId'];
      if (destination != null && !accountIds.contains(destination)) {
        throw const FormatException('A transfer references a missing account.');
      }
      final category = row['categoryId'];
      if (category != null && !categoryIds.contains(category)) {
        throw const FormatException(
          'A transaction references a missing category.',
        );
      }
    }
  }

  /// Restore financial state as NEW local changes. Never rewind device identity,
  /// trust/revocations, checkpoints, replay protection or local sequence counters.
  Future<void> replaceFromSnapshot(Map<String, Object?> snapshot) async {
    validateSnapshot(snapshot);
    await transaction(() async {
      final current = await exportSnapshot();
      final device = await ensureDevice();
      if (await getSetting('ledger_id') == null) {
        final settings = (snapshot['settings'] as List).cast<Map>();
        final ledger = settings
            .where((s) => s['key'] == 'ledger_id')
            .firstOrNull;
        if (ledger != null) {
          await setSetting('ledger_id', ledger['value'] as String);
        }
      }
      await ensureLedgerId();
      const types = {
        'accounts': 'account',
        'categories': 'category',
        'loans': 'loan',
        'recurring': 'recurring_template',
        'transactions': 'transaction',
        'splits': 'transaction_split',
        'planning': 'planning_item',
      };
      for (final type in types.entries) {
        Map<String, Map<String, Object?>> rows(Map<String, Object?> data) => {
          for (final row in (data[type.key] as List? ?? const []))
            (row as Map)['id'] as String: Map<String, Object?>.from(row),
        };
        final old = rows(current);
        final restored = rows(snapshot);
        for (final id in {...restored.keys, ...old.keys}) {
          final before = old[id];
          final desired = restored[id];
          final chosen = Map<String, Object?>.from(desired ?? before!);
          final vector = VersionVector.fromJson(before?['versionVectorJson'])
              .merge(VersionVector.fromJson(desired?['versionVectorJson']))
              .increment(device);
          chosen['versionVectorJson'] = vector.encode();
          chosen['syncSchemaVersion'] = schemaVersion;
          final beforeRevision = (before?['revision'] as num?)?.toInt() ?? 0;
          final desiredRevision = (desired?['revision'] as num?)?.toInt() ?? 0;
          chosen['revision'] =
              (beforeRevision > desiredRevision
                  ? beforeRevision
                  : desiredRevision) +
              1;
          chosen['modifiedByDevice'] = device;
          chosen['modifiedAt'] = DateTime.now().toUtc().toIso8601String();
          if (desired == null) chosen['deletedAt'] = chosen['modifiedAt'];
          chosen['contentHash'] = _recordHash(chosen);
          await applyIncomingChange(
            SyncChange(
              sequence: 0,
              lamport: 0,
              recordType: type.value,
              recordId: id,
              operation: chosen['deletedAt'] == null ? 'upsert' : 'delete',
              schemaVersion: schemaVersion,
              vector: vector,
              baseHash: before?['contentHash'] as String?,
              contentHash: chosen['contentHash'] as String,
              changedFields: {'*'},
              payload: chosen,
            ),
            sourceDeviceId: device,
          );
        }
      }
      await (update(
        syncConflicts,
      )..where((row) => row.status.equals('unresolved'))).write(
        SyncConflictsCompanion(
          status: const Value('superseded_by_restore'),
          resolvedAt: Value(DateTime.now().toUtc()),
        ),
      );
    });
  }

  Future<Map<String, Object?>> exportSnapshot() => transaction(
    () async => {
      'format': 'justnumbers-backup-v1',
      'schemaVersion': schemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'settings': (await select(
        appSettings,
      ).get()).map((e) => e.toJson()).toList(),
      'accounts': (await select(
        accounts,
      ).get()).map((e) => e.toJson()).toList(),
      'categories': (await select(
        categories,
      ).get()).map((e) => e.toJson()).toList(),
      'transactions': (await select(
        ledgerEntries,
      ).get()).map((e) => e.toJson()).toList(),
      'splits': (await select(
        transactionSplits,
      ).get()).map((e) => e.toJson()).toList(),
      'recurring': (await select(
        recurringTemplates,
      ).get()).map((e) => e.toJson()).toList(),
      'loans': (await select(loans).get()).map((e) => e.toJson()).toList(),
      'planning': (await select(
        planningItems,
      ).get()).map((e) => e.toJson()).toList(),
      'trustedDevices': (await select(
        trustedDevices,
      ).get()).map((e) => e.toJson()).toList(),
      'syncJournal': (await select(
        syncJournalEntries,
      ).get()).map((e) => e.toJson()).toList(),
      'syncCheckpoints': (await select(
        syncCheckpoints,
      ).get()).map((e) => e.toJson()).toList(),
      'syncConflicts': (await select(
        syncConflicts,
      ).get()).map((e) => e.toJson()).toList(),
      'processedSyncSessions': (await select(
        processedSyncSessions,
      ).get()).map((e) => e.toJson()).toList(),
      'syncHistory': (await select(
        syncHistoryEntries,
      ).get()).map((e) => e.toJson()).toList(),
    },
  );

  Future<String> exportSnapshotJson() async =>
      const JsonEncoder.withIndent('  ').convert(await exportSnapshot());
}
