// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingBalanceMinorMeta =
      const VerificationMeta('openingBalanceMinor');
  @override
  late final GeneratedColumn<int> openingBalanceMinor = GeneratedColumn<int>(
    'opening_balance_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _includedMeta = const VerificationMeta(
    'included',
  );
  @override
  late final GeneratedColumn<bool> included = GeneratedColumn<bool>(
    'included',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("included" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    name,
    type,
    openingBalanceMinor,
    currency,
    description,
    included,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('opening_balance_minor')) {
      context.handle(
        _openingBalanceMinorMeta,
        openingBalanceMinor.isAcceptableOrUnknown(
          data['opening_balance_minor']!,
          _openingBalanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('included')) {
      context.handle(
        _includedMeta,
        included.isAcceptableOrUnknown(data['included']!, _includedMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      openingBalanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      included: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}included'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String name;
  final String type;
  final int openingBalanceMinor;
  final String currency;
  final String? description;
  final bool included;
  final String status;
  const Account({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalanceMinor,
    required this.currency,
    this.description,
    required this.included,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['opening_balance_minor'] = Variable<int>(openingBalanceMinor);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['included'] = Variable<bool>(included);
    map['status'] = Variable<String>(status);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      name: Value(name),
      type: Value(type),
      openingBalanceMinor: Value(openingBalanceMinor),
      currency: Value(currency),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      included: Value(included),
      status: Value(status),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      openingBalanceMinor: serializer.fromJson<int>(
        json['openingBalanceMinor'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
      description: serializer.fromJson<String?>(json['description']),
      included: serializer.fromJson<bool>(json['included']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'openingBalanceMinor': serializer.toJson<int>(openingBalanceMinor),
      'currency': serializer.toJson<String>(currency),
      'description': serializer.toJson<String?>(description),
      'included': serializer.toJson<bool>(included),
      'status': serializer.toJson<String>(status),
    };
  }

  Account copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? name,
    String? type,
    int? openingBalanceMinor,
    String? currency,
    Value<String?> description = const Value.absent(),
    bool? included,
    String? status,
  }) => Account(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    openingBalanceMinor: openingBalanceMinor ?? this.openingBalanceMinor,
    currency: currency ?? this.currency,
    description: description.present ? description.value : this.description,
    included: included ?? this.included,
    status: status ?? this.status,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      openingBalanceMinor: data.openingBalanceMinor.present
          ? data.openingBalanceMinor.value
          : this.openingBalanceMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      description: data.description.present
          ? data.description.value
          : this.description,
      included: data.included.present ? data.included.value : this.included,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('openingBalanceMinor: $openingBalanceMinor, ')
          ..write('currency: $currency, ')
          ..write('description: $description, ')
          ..write('included: $included, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    name,
    type,
    openingBalanceMinor,
    currency,
    description,
    included,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.openingBalanceMinor == this.openingBalanceMinor &&
          other.currency == this.currency &&
          other.description == this.description &&
          other.included == this.included &&
          other.status == this.status);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> openingBalanceMinor;
  final Value<String> currency;
  final Value<String?> description;
  final Value<bool> included;
  final Value<String> status;
  final Value<int> rowid;
  const AccountsCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.openingBalanceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.description = const Value.absent(),
    this.included = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String name,
    required String type,
    this.openingBalanceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.description = const Value.absent(),
    this.included = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       name = Value(name),
       type = Value(type);
  static Insertable<Account> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? openingBalanceMinor,
    Expression<String>? currency,
    Expression<String>? description,
    Expression<bool>? included,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (openingBalanceMinor != null)
        'opening_balance_minor': openingBalanceMinor,
      if (currency != null) 'currency': currency,
      if (description != null) 'description': description,
      if (included != null) 'included': included,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? openingBalanceMinor,
    Value<String>? currency,
    Value<String?>? description,
    Value<bool>? included,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalanceMinor: openingBalanceMinor ?? this.openingBalanceMinor,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      included: included ?? this.included,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (openingBalanceMinor.present) {
      map['opening_balance_minor'] = Variable<int>(openingBalanceMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (included.present) {
      map['included'] = Variable<bool>(included.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('openingBalanceMinor: $openingBalanceMinor, ')
          ..write('currency: $currency, ')
          ..write('description: $description, ')
          ..write('included: $included, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    parentId,
    name,
    sortOrder,
    hidden,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String kind;
  final String? parentId;
  final String name;
  final int sortOrder;
  final bool hidden;
  final String status;
  const Category({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.kind,
    this.parentId,
    required this.name,
    required this.sortOrder,
    required this.hidden,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['hidden'] = Variable<bool>(hidden);
    map['status'] = Variable<String>(status);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      kind: Value(kind),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      hidden: Value(hidden),
      status: Value(status),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'parentId': serializer.toJson<String?>(parentId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'hidden': serializer.toJson<bool>(hidden),
      'status': serializer.toJson<String>(status),
    };
  }

  Category copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? kind,
    Value<String?> parentId = const Value.absent(),
    String? name,
    int? sortOrder,
    bool? hidden,
    String? status,
  }) => Category(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    parentId: parentId.present ? parentId.value : this.parentId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    hidden: hidden ?? this.hidden,
    status: status ?? this.status,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('hidden: $hidden, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    parentId,
    name,
    sortOrder,
    hidden,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.parentId == this.parentId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.hidden == this.hidden &&
          other.status == this.status);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> kind;
  final Value<String?> parentId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> hidden;
  final Value<String> status;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.parentId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.hidden = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String kind,
    this.parentId = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
    this.hidden = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       kind = Value(kind),
       name = Value(name);
  static Insertable<Category> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? parentId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? hidden,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (parentId != null) 'parent_id': parentId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (hidden != null) 'hidden': hidden,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? kind,
    Value<String?>? parentId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<bool>? hidden,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      hidden: hidden ?? this.hidden,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('hidden: $hidden, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerEntriesTable extends LedgerEntries
    with TableInfo<$LedgerEntriesTable, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationAccountIdMeta =
      const VerificationMeta('destinationAccountId');
  @override
  late final GeneratedColumn<String> destinationAccountId =
      GeneratedColumn<String>(
        'destination_account_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cleared'),
  );
  static const VerificationMeta _recurringSeriesIdMeta = const VerificationMeta(
    'recurringSeriesId',
  );
  @override
  late final GeneratedColumn<String> recurringSeriesId =
      GeneratedColumn<String>(
        'recurring_series_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _loanPaymentIdMeta = const VerificationMeta(
    'loanPaymentId',
  );
  @override
  late final GeneratedColumn<String> loanPaymentId = GeneratedColumn<String>(
    'loan_payment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loanPrincipalMinorMeta =
      const VerificationMeta('loanPrincipalMinor');
  @override
  late final GeneratedColumn<int> loanPrincipalMinor = GeneratedColumn<int>(
    'loan_principal_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loanInterestMinorMeta = const VerificationMeta(
    'loanInterestMinor',
  );
  @override
  late final GeneratedColumn<int> loanInterestMinor = GeneratedColumn<int>(
    'loan_interest_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    occurredAt,
    amountMinor,
    accountId,
    destinationAccountId,
    categoryId,
    description,
    notes,
    tagsJson,
    status,
    recurringSeriesId,
    loanPaymentId,
    loanPrincipalMinor,
    loanInterestMinor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('destination_account_id')) {
      context.handle(
        _destinationAccountIdMeta,
        destinationAccountId.isAcceptableOrUnknown(
          data['destination_account_id']!,
          _destinationAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('recurring_series_id')) {
      context.handle(
        _recurringSeriesIdMeta,
        recurringSeriesId.isAcceptableOrUnknown(
          data['recurring_series_id']!,
          _recurringSeriesIdMeta,
        ),
      );
    }
    if (data.containsKey('loan_payment_id')) {
      context.handle(
        _loanPaymentIdMeta,
        loanPaymentId.isAcceptableOrUnknown(
          data['loan_payment_id']!,
          _loanPaymentIdMeta,
        ),
      );
    }
    if (data.containsKey('loan_principal_minor')) {
      context.handle(
        _loanPrincipalMinorMeta,
        loanPrincipalMinor.isAcceptableOrUnknown(
          data['loan_principal_minor']!,
          _loanPrincipalMinorMeta,
        ),
      );
    }
    if (data.containsKey('loan_interest_minor')) {
      context.handle(
        _loanInterestMinorMeta,
        loanInterestMinor.isAcceptableOrUnknown(
          data['loan_interest_minor']!,
          _loanInterestMinorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      destinationAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_account_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      recurringSeriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurring_series_id'],
      ),
      loanPaymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loan_payment_id'],
      ),
      loanPrincipalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_principal_minor'],
      ),
      loanInterestMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_interest_minor'],
      ),
    );
  }

  @override
  $LedgerEntriesTable createAlias(String alias) {
    return $LedgerEntriesTable(attachedDatabase, alias);
  }
}

class LedgerEntry extends DataClass implements Insertable<LedgerEntry> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String kind;
  final DateTime occurredAt;
  final int amountMinor;
  final String accountId;
  final String? destinationAccountId;
  final String? categoryId;
  final String description;
  final String? notes;
  final String tagsJson;
  final String status;
  final String? recurringSeriesId;
  final String? loanPaymentId;
  final int? loanPrincipalMinor;
  final int? loanInterestMinor;
  const LedgerEntry({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.kind,
    required this.occurredAt,
    required this.amountMinor,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    required this.description,
    this.notes,
    required this.tagsJson,
    required this.status,
    this.recurringSeriesId,
    this.loanPaymentId,
    this.loanPrincipalMinor,
    this.loanInterestMinor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || destinationAccountId != null) {
      map['destination_account_id'] = Variable<String>(destinationAccountId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || recurringSeriesId != null) {
      map['recurring_series_id'] = Variable<String>(recurringSeriesId);
    }
    if (!nullToAbsent || loanPaymentId != null) {
      map['loan_payment_id'] = Variable<String>(loanPaymentId);
    }
    if (!nullToAbsent || loanPrincipalMinor != null) {
      map['loan_principal_minor'] = Variable<int>(loanPrincipalMinor);
    }
    if (!nullToAbsent || loanInterestMinor != null) {
      map['loan_interest_minor'] = Variable<int>(loanInterestMinor);
    }
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      kind: Value(kind),
      occurredAt: Value(occurredAt),
      amountMinor: Value(amountMinor),
      accountId: Value(accountId),
      destinationAccountId: destinationAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationAccountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      description: Value(description),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      tagsJson: Value(tagsJson),
      status: Value(status),
      recurringSeriesId: recurringSeriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringSeriesId),
      loanPaymentId: loanPaymentId == null && nullToAbsent
          ? const Value.absent()
          : Value(loanPaymentId),
      loanPrincipalMinor: loanPrincipalMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(loanPrincipalMinor),
      loanInterestMinor: loanInterestMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(loanInterestMinor),
    );
  }

  factory LedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEntry(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      accountId: serializer.fromJson<String>(json['accountId']),
      destinationAccountId: serializer.fromJson<String?>(
        json['destinationAccountId'],
      ),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      description: serializer.fromJson<String>(json['description']),
      notes: serializer.fromJson<String?>(json['notes']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      status: serializer.fromJson<String>(json['status']),
      recurringSeriesId: serializer.fromJson<String?>(
        json['recurringSeriesId'],
      ),
      loanPaymentId: serializer.fromJson<String?>(json['loanPaymentId']),
      loanPrincipalMinor: serializer.fromJson<int?>(json['loanPrincipalMinor']),
      loanInterestMinor: serializer.fromJson<int?>(json['loanInterestMinor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'accountId': serializer.toJson<String>(accountId),
      'destinationAccountId': serializer.toJson<String?>(destinationAccountId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'description': serializer.toJson<String>(description),
      'notes': serializer.toJson<String?>(notes),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'status': serializer.toJson<String>(status),
      'recurringSeriesId': serializer.toJson<String?>(recurringSeriesId),
      'loanPaymentId': serializer.toJson<String?>(loanPaymentId),
      'loanPrincipalMinor': serializer.toJson<int?>(loanPrincipalMinor),
      'loanInterestMinor': serializer.toJson<int?>(loanInterestMinor),
    };
  }

  LedgerEntry copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? kind,
    DateTime? occurredAt,
    int? amountMinor,
    String? accountId,
    Value<String?> destinationAccountId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    String? description,
    Value<String?> notes = const Value.absent(),
    String? tagsJson,
    String? status,
    Value<String?> recurringSeriesId = const Value.absent(),
    Value<String?> loanPaymentId = const Value.absent(),
    Value<int?> loanPrincipalMinor = const Value.absent(),
    Value<int?> loanInterestMinor = const Value.absent(),
  }) => LedgerEntry(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    occurredAt: occurredAt ?? this.occurredAt,
    amountMinor: amountMinor ?? this.amountMinor,
    accountId: accountId ?? this.accountId,
    destinationAccountId: destinationAccountId.present
        ? destinationAccountId.value
        : this.destinationAccountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    description: description ?? this.description,
    notes: notes.present ? notes.value : this.notes,
    tagsJson: tagsJson ?? this.tagsJson,
    status: status ?? this.status,
    recurringSeriesId: recurringSeriesId.present
        ? recurringSeriesId.value
        : this.recurringSeriesId,
    loanPaymentId: loanPaymentId.present
        ? loanPaymentId.value
        : this.loanPaymentId,
    loanPrincipalMinor: loanPrincipalMinor.present
        ? loanPrincipalMinor.value
        : this.loanPrincipalMinor,
    loanInterestMinor: loanInterestMinor.present
        ? loanInterestMinor.value
        : this.loanInterestMinor,
  );
  LedgerEntry copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerEntry(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      destinationAccountId: data.destinationAccountId.present
          ? data.destinationAccountId.value
          : this.destinationAccountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      description: data.description.present
          ? data.description.value
          : this.description,
      notes: data.notes.present ? data.notes.value : this.notes,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      status: data.status.present ? data.status.value : this.status,
      recurringSeriesId: data.recurringSeriesId.present
          ? data.recurringSeriesId.value
          : this.recurringSeriesId,
      loanPaymentId: data.loanPaymentId.present
          ? data.loanPaymentId.value
          : this.loanPaymentId,
      loanPrincipalMinor: data.loanPrincipalMinor.present
          ? data.loanPrincipalMinor.value
          : this.loanPrincipalMinor,
      loanInterestMinor: data.loanInterestMinor.present
          ? data.loanInterestMinor.value
          : this.loanInterestMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntry(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('accountId: $accountId, ')
          ..write('destinationAccountId: $destinationAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('description: $description, ')
          ..write('notes: $notes, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('status: $status, ')
          ..write('recurringSeriesId: $recurringSeriesId, ')
          ..write('loanPaymentId: $loanPaymentId, ')
          ..write('loanPrincipalMinor: $loanPrincipalMinor, ')
          ..write('loanInterestMinor: $loanInterestMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    occurredAt,
    amountMinor,
    accountId,
    destinationAccountId,
    categoryId,
    description,
    notes,
    tagsJson,
    status,
    recurringSeriesId,
    loanPaymentId,
    loanPrincipalMinor,
    loanInterestMinor,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEntry &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.occurredAt == this.occurredAt &&
          other.amountMinor == this.amountMinor &&
          other.accountId == this.accountId &&
          other.destinationAccountId == this.destinationAccountId &&
          other.categoryId == this.categoryId &&
          other.description == this.description &&
          other.notes == this.notes &&
          other.tagsJson == this.tagsJson &&
          other.status == this.status &&
          other.recurringSeriesId == this.recurringSeriesId &&
          other.loanPaymentId == this.loanPaymentId &&
          other.loanPrincipalMinor == this.loanPrincipalMinor &&
          other.loanInterestMinor == this.loanInterestMinor);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> kind;
  final Value<DateTime> occurredAt;
  final Value<int> amountMinor;
  final Value<String> accountId;
  final Value<String?> destinationAccountId;
  final Value<String?> categoryId;
  final Value<String> description;
  final Value<String?> notes;
  final Value<String> tagsJson;
  final Value<String> status;
  final Value<String?> recurringSeriesId;
  final Value<String?> loanPaymentId;
  final Value<int?> loanPrincipalMinor;
  final Value<int?> loanInterestMinor;
  final Value<int> rowid;
  const LedgerEntriesCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.accountId = const Value.absent(),
    this.destinationAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.description = const Value.absent(),
    this.notes = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.recurringSeriesId = const Value.absent(),
    this.loanPaymentId = const Value.absent(),
    this.loanPrincipalMinor = const Value.absent(),
    this.loanInterestMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String kind,
    required DateTime occurredAt,
    required int amountMinor,
    required String accountId,
    this.destinationAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.description = const Value.absent(),
    this.notes = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.recurringSeriesId = const Value.absent(),
    this.loanPaymentId = const Value.absent(),
    this.loanPrincipalMinor = const Value.absent(),
    this.loanInterestMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       kind = Value(kind),
       occurredAt = Value(occurredAt),
       amountMinor = Value(amountMinor),
       accountId = Value(accountId);
  static Insertable<LedgerEntry> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<DateTime>? occurredAt,
    Expression<int>? amountMinor,
    Expression<String>? accountId,
    Expression<String>? destinationAccountId,
    Expression<String>? categoryId,
    Expression<String>? description,
    Expression<String>? notes,
    Expression<String>? tagsJson,
    Expression<String>? status,
    Expression<String>? recurringSeriesId,
    Expression<String>? loanPaymentId,
    Expression<int>? loanPrincipalMinor,
    Expression<int>? loanInterestMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (accountId != null) 'account_id': accountId,
      if (destinationAccountId != null)
        'destination_account_id': destinationAccountId,
      if (categoryId != null) 'category_id': categoryId,
      if (description != null) 'description': description,
      if (notes != null) 'notes': notes,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (status != null) 'status': status,
      if (recurringSeriesId != null) 'recurring_series_id': recurringSeriesId,
      if (loanPaymentId != null) 'loan_payment_id': loanPaymentId,
      if (loanPrincipalMinor != null)
        'loan_principal_minor': loanPrincipalMinor,
      if (loanInterestMinor != null) 'loan_interest_minor': loanInterestMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? kind,
    Value<DateTime>? occurredAt,
    Value<int>? amountMinor,
    Value<String>? accountId,
    Value<String?>? destinationAccountId,
    Value<String?>? categoryId,
    Value<String>? description,
    Value<String?>? notes,
    Value<String>? tagsJson,
    Value<String>? status,
    Value<String?>? recurringSeriesId,
    Value<String?>? loanPaymentId,
    Value<int?>? loanPrincipalMinor,
    Value<int?>? loanInterestMinor,
    Value<int>? rowid,
  }) {
    return LedgerEntriesCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      occurredAt: occurredAt ?? this.occurredAt,
      amountMinor: amountMinor ?? this.amountMinor,
      accountId: accountId ?? this.accountId,
      destinationAccountId: destinationAccountId ?? this.destinationAccountId,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      tagsJson: tagsJson ?? this.tagsJson,
      status: status ?? this.status,
      recurringSeriesId: recurringSeriesId ?? this.recurringSeriesId,
      loanPaymentId: loanPaymentId ?? this.loanPaymentId,
      loanPrincipalMinor: loanPrincipalMinor ?? this.loanPrincipalMinor,
      loanInterestMinor: loanInterestMinor ?? this.loanInterestMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (destinationAccountId.present) {
      map['destination_account_id'] = Variable<String>(
        destinationAccountId.value,
      );
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (recurringSeriesId.present) {
      map['recurring_series_id'] = Variable<String>(recurringSeriesId.value);
    }
    if (loanPaymentId.present) {
      map['loan_payment_id'] = Variable<String>(loanPaymentId.value);
    }
    if (loanPrincipalMinor.present) {
      map['loan_principal_minor'] = Variable<int>(loanPrincipalMinor.value);
    }
    if (loanInterestMinor.present) {
      map['loan_interest_minor'] = Variable<int>(loanInterestMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('accountId: $accountId, ')
          ..write('destinationAccountId: $destinationAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('description: $description, ')
          ..write('notes: $notes, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('status: $status, ')
          ..write('recurringSeriesId: $recurringSeriesId, ')
          ..write('loanPaymentId: $loanPaymentId, ')
          ..write('loanPrincipalMinor: $loanPrincipalMinor, ')
          ..write('loanInterestMinor: $loanInterestMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionSplitsTable extends TransactionSplits
    with TableInfo<$TransactionSplitsTable, TransactionSplit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionSplitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    transactionId,
    categoryId,
    amountMinor,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_splits';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionSplit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionSplit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionSplit(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $TransactionSplitsTable createAlias(String alias) {
    return $TransactionSplitsTable(attachedDatabase, alias);
  }
}

class TransactionSplit extends DataClass
    implements Insertable<TransactionSplit> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String transactionId;
  final String categoryId;
  final int amountMinor;
  final String? description;
  const TransactionSplit({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.transactionId,
    required this.categoryId,
    required this.amountMinor,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['category_id'] = Variable<String>(categoryId);
    map['amount_minor'] = Variable<int>(amountMinor);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  TransactionSplitsCompanion toCompanion(bool nullToAbsent) {
    return TransactionSplitsCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      transactionId: Value(transactionId),
      categoryId: Value(categoryId),
      amountMinor: Value(amountMinor),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory TransactionSplit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionSplit(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'categoryId': serializer.toJson<String>(categoryId),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'description': serializer.toJson<String?>(description),
    };
  }

  TransactionSplit copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? transactionId,
    String? categoryId,
    int? amountMinor,
    Value<String?> description = const Value.absent(),
  }) => TransactionSplit(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    categoryId: categoryId ?? this.categoryId,
    amountMinor: amountMinor ?? this.amountMinor,
    description: description.present ? description.value : this.description,
  );
  TransactionSplit copyWithCompanion(TransactionSplitsCompanion data) {
    return TransactionSplit(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionSplit(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    transactionId,
    categoryId,
    amountMinor,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionSplit &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.categoryId == this.categoryId &&
          other.amountMinor == this.amountMinor &&
          other.description == this.description);
}

class TransactionSplitsCompanion extends UpdateCompanion<TransactionSplit> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String> categoryId;
  final Value<int> amountMinor;
  final Value<String?> description;
  final Value<int> rowid;
  const TransactionSplitsCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionSplitsCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String transactionId,
    required String categoryId,
    required int amountMinor,
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       transactionId = Value(transactionId),
       categoryId = Value(categoryId),
       amountMinor = Value(amountMinor);
  static Insertable<TransactionSplit> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? categoryId,
    Expression<int>? amountMinor,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (categoryId != null) 'category_id': categoryId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionSplitsCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? transactionId,
    Value<String>? categoryId,
    Value<int>? amountMinor,
    Value<String?>? description,
    Value<int>? rowid,
  }) {
    return TransactionSplitsCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      categoryId: categoryId ?? this.categoryId,
      amountMinor: amountMinor ?? this.amountMinor,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionSplitsCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringTemplatesTable extends RecurringTemplates
    with TableInfo<$RecurringTemplatesTable, RecurringTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDueDateMeta = const VerificationMeta(
    'nextDueDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueDate = GeneratedColumn<DateTime>(
    'next_due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ruleJsonMeta = const VerificationMeta(
    'ruleJson',
  );
  @override
  late final GeneratedColumn<String> ruleJson = GeneratedColumn<String>(
    'rule_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderJsonMeta = const VerificationMeta(
    'reminderJson',
  );
  @override
  late final GeneratedColumn<String> reminderJson = GeneratedColumn<String>(
    'reminder_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _autoCreatePendingMeta = const VerificationMeta(
    'autoCreatePending',
  );
  @override
  late final GeneratedColumn<bool> autoCreatePending = GeneratedColumn<bool>(
    'auto_create_pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_create_pending" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    name,
    amountMinor,
    accountId,
    categoryId,
    startDate,
    endDate,
    nextDueDate,
    ruleJson,
    reminderJson,
    autoCreatePending,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('next_due_date')) {
      context.handle(
        _nextDueDateMeta,
        nextDueDate.isAcceptableOrUnknown(
          data['next_due_date']!,
          _nextDueDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextDueDateMeta);
    }
    if (data.containsKey('rule_json')) {
      context.handle(
        _ruleJsonMeta,
        ruleJson.isAcceptableOrUnknown(data['rule_json']!, _ruleJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleJsonMeta);
    }
    if (data.containsKey('reminder_json')) {
      context.handle(
        _reminderJsonMeta,
        reminderJson.isAcceptableOrUnknown(
          data['reminder_json']!,
          _reminderJsonMeta,
        ),
      );
    }
    if (data.containsKey('auto_create_pending')) {
      context.handle(
        _autoCreatePendingMeta,
        autoCreatePending.isAcceptableOrUnknown(
          data['auto_create_pending']!,
          _autoCreatePendingMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTemplate(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      nextDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_date'],
      )!,
      ruleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_json'],
      )!,
      reminderJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_json'],
      )!,
      autoCreatePending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_create_pending'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $RecurringTemplatesTable createAlias(String alias) {
    return $RecurringTemplatesTable(attachedDatabase, alias);
  }
}

class RecurringTemplate extends DataClass
    implements Insertable<RecurringTemplate> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String kind;
  final String name;
  final int amountMinor;
  final String accountId;
  final String? categoryId;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime nextDueDate;
  final String ruleJson;
  final String reminderJson;
  final bool autoCreatePending;
  final String status;
  const RecurringTemplate({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.kind,
    required this.name,
    required this.amountMinor,
    required this.accountId,
    this.categoryId,
    required this.startDate,
    this.endDate,
    required this.nextDueDate,
    required this.ruleJson,
    required this.reminderJson,
    required this.autoCreatePending,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['next_due_date'] = Variable<DateTime>(nextDueDate);
    map['rule_json'] = Variable<String>(ruleJson);
    map['reminder_json'] = Variable<String>(reminderJson);
    map['auto_create_pending'] = Variable<bool>(autoCreatePending);
    map['status'] = Variable<String>(status);
    return map;
  }

  RecurringTemplatesCompanion toCompanion(bool nullToAbsent) {
    return RecurringTemplatesCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      amountMinor: Value(amountMinor),
      accountId: Value(accountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      nextDueDate: Value(nextDueDate),
      ruleJson: Value(ruleJson),
      reminderJson: Value(reminderJson),
      autoCreatePending: Value(autoCreatePending),
      status: Value(status),
    );
  }

  factory RecurringTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTemplate(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      accountId: serializer.fromJson<String>(json['accountId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      nextDueDate: serializer.fromJson<DateTime>(json['nextDueDate']),
      ruleJson: serializer.fromJson<String>(json['ruleJson']),
      reminderJson: serializer.fromJson<String>(json['reminderJson']),
      autoCreatePending: serializer.fromJson<bool>(json['autoCreatePending']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'accountId': serializer.toJson<String>(accountId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'nextDueDate': serializer.toJson<DateTime>(nextDueDate),
      'ruleJson': serializer.toJson<String>(ruleJson),
      'reminderJson': serializer.toJson<String>(reminderJson),
      'autoCreatePending': serializer.toJson<bool>(autoCreatePending),
      'status': serializer.toJson<String>(status),
    };
  }

  RecurringTemplate copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? kind,
    String? name,
    int? amountMinor,
    String? accountId,
    Value<String?> categoryId = const Value.absent(),
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    DateTime? nextDueDate,
    String? ruleJson,
    String? reminderJson,
    bool? autoCreatePending,
    String? status,
  }) => RecurringTemplate(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    amountMinor: amountMinor ?? this.amountMinor,
    accountId: accountId ?? this.accountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    nextDueDate: nextDueDate ?? this.nextDueDate,
    ruleJson: ruleJson ?? this.ruleJson,
    reminderJson: reminderJson ?? this.reminderJson,
    autoCreatePending: autoCreatePending ?? this.autoCreatePending,
    status: status ?? this.status,
  );
  RecurringTemplate copyWithCompanion(RecurringTemplatesCompanion data) {
    return RecurringTemplate(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
      ruleJson: data.ruleJson.present ? data.ruleJson.value : this.ruleJson,
      reminderJson: data.reminderJson.present
          ? data.reminderJson.value
          : this.reminderJson,
      autoCreatePending: data.autoCreatePending.present
          ? data.autoCreatePending.value
          : this.autoCreatePending,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTemplate(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('ruleJson: $ruleJson, ')
          ..write('reminderJson: $reminderJson, ')
          ..write('autoCreatePending: $autoCreatePending, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    name,
    amountMinor,
    accountId,
    categoryId,
    startDate,
    endDate,
    nextDueDate,
    ruleJson,
    reminderJson,
    autoCreatePending,
    status,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTemplate &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.amountMinor == this.amountMinor &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.nextDueDate == this.nextDueDate &&
          other.ruleJson == this.ruleJson &&
          other.reminderJson == this.reminderJson &&
          other.autoCreatePending == this.autoCreatePending &&
          other.status == this.status);
}

class RecurringTemplatesCompanion extends UpdateCompanion<RecurringTemplate> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<int> amountMinor;
  final Value<String> accountId;
  final Value<String?> categoryId;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<DateTime> nextDueDate;
  final Value<String> ruleJson;
  final Value<String> reminderJson;
  final Value<bool> autoCreatePending;
  final Value<String> status;
  final Value<int> rowid;
  const RecurringTemplatesCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.ruleJson = const Value.absent(),
    this.reminderJson = const Value.absent(),
    this.autoCreatePending = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringTemplatesCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String kind,
    required String name,
    required int amountMinor,
    required String accountId,
    this.categoryId = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
    required DateTime nextDueDate,
    required String ruleJson,
    this.reminderJson = const Value.absent(),
    this.autoCreatePending = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       kind = Value(kind),
       name = Value(name),
       amountMinor = Value(amountMinor),
       accountId = Value(accountId),
       startDate = Value(startDate),
       nextDueDate = Value(nextDueDate),
       ruleJson = Value(ruleJson);
  static Insertable<RecurringTemplate> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<int>? amountMinor,
    Expression<String>? accountId,
    Expression<String>? categoryId,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? nextDueDate,
    Expression<String>? ruleJson,
    Expression<String>? reminderJson,
    Expression<bool>? autoCreatePending,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
      if (ruleJson != null) 'rule_json': ruleJson,
      if (reminderJson != null) 'reminder_json': reminderJson,
      if (autoCreatePending != null) 'auto_create_pending': autoCreatePending,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringTemplatesCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<int>? amountMinor,
    Value<String>? accountId,
    Value<String?>? categoryId,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<DateTime>? nextDueDate,
    Value<String>? ruleJson,
    Value<String>? reminderJson,
    Value<bool>? autoCreatePending,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return RecurringTemplatesCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      amountMinor: amountMinor ?? this.amountMinor,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      ruleJson: ruleJson ?? this.ruleJson,
      reminderJson: reminderJson ?? this.reminderJson,
      autoCreatePending: autoCreatePending ?? this.autoCreatePending,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<DateTime>(nextDueDate.value);
    }
    if (ruleJson.present) {
      map['rule_json'] = Variable<String>(ruleJson.value);
    }
    if (reminderJson.present) {
      map['reminder_json'] = Variable<String>(reminderJson.value);
    }
    if (autoCreatePending.present) {
      map['auto_create_pending'] = Variable<bool>(autoCreatePending.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTemplatesCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('ruleJson: $ruleJson, ')
          ..write('reminderJson: $reminderJson, ')
          ..write('autoCreatePending: $autoCreatePending, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, Loan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lenderMeta = const VerificationMeta('lender');
  @override
  late final GeneratedColumn<String> lender = GeneratedColumn<String>(
    'lender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _principalMinorMeta = const VerificationMeta(
    'principalMinor',
  );
  @override
  late final GeneratedColumn<int> principalMinor = GeneratedColumn<int>(
    'principal_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _annualRatePercentMeta = const VerificationMeta(
    'annualRatePercent',
  );
  @override
  late final GeneratedColumn<double> annualRatePercent =
      GeneratedColumn<double>(
        'annual_rate_percent',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _monthsMeta = const VerificationMeta('months');
  @override
  late final GeneratedColumn<int> months = GeneratedColumn<int>(
    'months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emiMinorMeta = const VerificationMeta(
    'emiMinor',
  );
  @override
  late final GeneratedColumn<int> emiMinor = GeneratedColumn<int>(
    'emi_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interestMethodMeta = const VerificationMeta(
    'interestMethod',
  );
  @override
  late final GeneratedColumn<String> interestMethod = GeneratedColumn<String>(
    'interest_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feesMinorMeta = const VerificationMeta(
    'feesMinor',
  );
  @override
  late final GeneratedColumn<int> feesMinor = GeneratedColumn<int>(
    'fees_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _outstandingMinorMeta = const VerificationMeta(
    'outstandingMinor',
  );
  @override
  late final GeneratedColumn<int> outstandingMinor = GeneratedColumn<int>(
    'outstanding_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    name,
    lender,
    principalMinor,
    startDate,
    annualRatePercent,
    months,
    emiMinor,
    dueDay,
    interestMethod,
    feesMinor,
    outstandingMinor,
    notes,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Loan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lender')) {
      context.handle(
        _lenderMeta,
        lender.isAcceptableOrUnknown(data['lender']!, _lenderMeta),
      );
    }
    if (data.containsKey('principal_minor')) {
      context.handle(
        _principalMinorMeta,
        principalMinor.isAcceptableOrUnknown(
          data['principal_minor']!,
          _principalMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalMinorMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('annual_rate_percent')) {
      context.handle(
        _annualRatePercentMeta,
        annualRatePercent.isAcceptableOrUnknown(
          data['annual_rate_percent']!,
          _annualRatePercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_annualRatePercentMeta);
    }
    if (data.containsKey('months')) {
      context.handle(
        _monthsMeta,
        months.isAcceptableOrUnknown(data['months']!, _monthsMeta),
      );
    } else if (isInserting) {
      context.missing(_monthsMeta);
    }
    if (data.containsKey('emi_minor')) {
      context.handle(
        _emiMinorMeta,
        emiMinor.isAcceptableOrUnknown(data['emi_minor']!, _emiMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_emiMinorMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('interest_method')) {
      context.handle(
        _interestMethodMeta,
        interestMethod.isAcceptableOrUnknown(
          data['interest_method']!,
          _interestMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interestMethodMeta);
    }
    if (data.containsKey('fees_minor')) {
      context.handle(
        _feesMinorMeta,
        feesMinor.isAcceptableOrUnknown(data['fees_minor']!, _feesMinorMeta),
      );
    }
    if (data.containsKey('outstanding_minor')) {
      context.handle(
        _outstandingMinorMeta,
        outstandingMinor.isAcceptableOrUnknown(
          data['outstanding_minor']!,
          _outstandingMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outstandingMinorMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Loan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Loan(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lender'],
      )!,
      principalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_minor'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      annualRatePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}annual_rate_percent'],
      )!,
      months: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}months'],
      )!,
      emiMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emi_minor'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      interestMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interest_method'],
      )!,
      feesMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fees_minor'],
      )!,
      outstandingMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_minor'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }
}

class Loan extends DataClass implements Insertable<Loan> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String name;
  final String lender;
  final int principalMinor;
  final DateTime startDate;
  final double annualRatePercent;
  final int months;
  final int emiMinor;
  final int dueDay;
  final String interestMethod;
  final int feesMinor;
  final int outstandingMinor;
  final String? notes;
  final String status;
  const Loan({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.name,
    required this.lender,
    required this.principalMinor,
    required this.startDate,
    required this.annualRatePercent,
    required this.months,
    required this.emiMinor,
    required this.dueDay,
    required this.interestMethod,
    required this.feesMinor,
    required this.outstandingMinor,
    this.notes,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['lender'] = Variable<String>(lender);
    map['principal_minor'] = Variable<int>(principalMinor);
    map['start_date'] = Variable<DateTime>(startDate);
    map['annual_rate_percent'] = Variable<double>(annualRatePercent);
    map['months'] = Variable<int>(months);
    map['emi_minor'] = Variable<int>(emiMinor);
    map['due_day'] = Variable<int>(dueDay);
    map['interest_method'] = Variable<String>(interestMethod);
    map['fees_minor'] = Variable<int>(feesMinor);
    map['outstanding_minor'] = Variable<int>(outstandingMinor);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      name: Value(name),
      lender: Value(lender),
      principalMinor: Value(principalMinor),
      startDate: Value(startDate),
      annualRatePercent: Value(annualRatePercent),
      months: Value(months),
      emiMinor: Value(emiMinor),
      dueDay: Value(dueDay),
      interestMethod: Value(interestMethod),
      feesMinor: Value(feesMinor),
      outstandingMinor: Value(outstandingMinor),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      status: Value(status),
    );
  }

  factory Loan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Loan(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lender: serializer.fromJson<String>(json['lender']),
      principalMinor: serializer.fromJson<int>(json['principalMinor']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      annualRatePercent: serializer.fromJson<double>(json['annualRatePercent']),
      months: serializer.fromJson<int>(json['months']),
      emiMinor: serializer.fromJson<int>(json['emiMinor']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      interestMethod: serializer.fromJson<String>(json['interestMethod']),
      feesMinor: serializer.fromJson<int>(json['feesMinor']),
      outstandingMinor: serializer.fromJson<int>(json['outstandingMinor']),
      notes: serializer.fromJson<String?>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'lender': serializer.toJson<String>(lender),
      'principalMinor': serializer.toJson<int>(principalMinor),
      'startDate': serializer.toJson<DateTime>(startDate),
      'annualRatePercent': serializer.toJson<double>(annualRatePercent),
      'months': serializer.toJson<int>(months),
      'emiMinor': serializer.toJson<int>(emiMinor),
      'dueDay': serializer.toJson<int>(dueDay),
      'interestMethod': serializer.toJson<String>(interestMethod),
      'feesMinor': serializer.toJson<int>(feesMinor),
      'outstandingMinor': serializer.toJson<int>(outstandingMinor),
      'notes': serializer.toJson<String?>(notes),
      'status': serializer.toJson<String>(status),
    };
  }

  Loan copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? name,
    String? lender,
    int? principalMinor,
    DateTime? startDate,
    double? annualRatePercent,
    int? months,
    int? emiMinor,
    int? dueDay,
    String? interestMethod,
    int? feesMinor,
    int? outstandingMinor,
    Value<String?> notes = const Value.absent(),
    String? status,
  }) => Loan(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    name: name ?? this.name,
    lender: lender ?? this.lender,
    principalMinor: principalMinor ?? this.principalMinor,
    startDate: startDate ?? this.startDate,
    annualRatePercent: annualRatePercent ?? this.annualRatePercent,
    months: months ?? this.months,
    emiMinor: emiMinor ?? this.emiMinor,
    dueDay: dueDay ?? this.dueDay,
    interestMethod: interestMethod ?? this.interestMethod,
    feesMinor: feesMinor ?? this.feesMinor,
    outstandingMinor: outstandingMinor ?? this.outstandingMinor,
    notes: notes.present ? notes.value : this.notes,
    status: status ?? this.status,
  );
  Loan copyWithCompanion(LoansCompanion data) {
    return Loan(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lender: data.lender.present ? data.lender.value : this.lender,
      principalMinor: data.principalMinor.present
          ? data.principalMinor.value
          : this.principalMinor,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      annualRatePercent: data.annualRatePercent.present
          ? data.annualRatePercent.value
          : this.annualRatePercent,
      months: data.months.present ? data.months.value : this.months,
      emiMinor: data.emiMinor.present ? data.emiMinor.value : this.emiMinor,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      interestMethod: data.interestMethod.present
          ? data.interestMethod.value
          : this.interestMethod,
      feesMinor: data.feesMinor.present ? data.feesMinor.value : this.feesMinor,
      outstandingMinor: data.outstandingMinor.present
          ? data.outstandingMinor.value
          : this.outstandingMinor,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Loan(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lender: $lender, ')
          ..write('principalMinor: $principalMinor, ')
          ..write('startDate: $startDate, ')
          ..write('annualRatePercent: $annualRatePercent, ')
          ..write('months: $months, ')
          ..write('emiMinor: $emiMinor, ')
          ..write('dueDay: $dueDay, ')
          ..write('interestMethod: $interestMethod, ')
          ..write('feesMinor: $feesMinor, ')
          ..write('outstandingMinor: $outstandingMinor, ')
          ..write('notes: $notes, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    name,
    lender,
    principalMinor,
    startDate,
    annualRatePercent,
    months,
    emiMinor,
    dueDay,
    interestMethod,
    feesMinor,
    outstandingMinor,
    notes,
    status,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Loan &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.name == this.name &&
          other.lender == this.lender &&
          other.principalMinor == this.principalMinor &&
          other.startDate == this.startDate &&
          other.annualRatePercent == this.annualRatePercent &&
          other.months == this.months &&
          other.emiMinor == this.emiMinor &&
          other.dueDay == this.dueDay &&
          other.interestMethod == this.interestMethod &&
          other.feesMinor == this.feesMinor &&
          other.outstandingMinor == this.outstandingMinor &&
          other.notes == this.notes &&
          other.status == this.status);
}

class LoansCompanion extends UpdateCompanion<Loan> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> name;
  final Value<String> lender;
  final Value<int> principalMinor;
  final Value<DateTime> startDate;
  final Value<double> annualRatePercent;
  final Value<int> months;
  final Value<int> emiMinor;
  final Value<int> dueDay;
  final Value<String> interestMethod;
  final Value<int> feesMinor;
  final Value<int> outstandingMinor;
  final Value<String?> notes;
  final Value<String> status;
  final Value<int> rowid;
  const LoansCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lender = const Value.absent(),
    this.principalMinor = const Value.absent(),
    this.startDate = const Value.absent(),
    this.annualRatePercent = const Value.absent(),
    this.months = const Value.absent(),
    this.emiMinor = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.interestMethod = const Value.absent(),
    this.feesMinor = const Value.absent(),
    this.outstandingMinor = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoansCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String name,
    this.lender = const Value.absent(),
    required int principalMinor,
    required DateTime startDate,
    required double annualRatePercent,
    required int months,
    required int emiMinor,
    required int dueDay,
    required String interestMethod,
    this.feesMinor = const Value.absent(),
    required int outstandingMinor,
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       name = Value(name),
       principalMinor = Value(principalMinor),
       startDate = Value(startDate),
       annualRatePercent = Value(annualRatePercent),
       months = Value(months),
       emiMinor = Value(emiMinor),
       dueDay = Value(dueDay),
       interestMethod = Value(interestMethod),
       outstandingMinor = Value(outstandingMinor);
  static Insertable<Loan> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? lender,
    Expression<int>? principalMinor,
    Expression<DateTime>? startDate,
    Expression<double>? annualRatePercent,
    Expression<int>? months,
    Expression<int>? emiMinor,
    Expression<int>? dueDay,
    Expression<String>? interestMethod,
    Expression<int>? feesMinor,
    Expression<int>? outstandingMinor,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lender != null) 'lender': lender,
      if (principalMinor != null) 'principal_minor': principalMinor,
      if (startDate != null) 'start_date': startDate,
      if (annualRatePercent != null) 'annual_rate_percent': annualRatePercent,
      if (months != null) 'months': months,
      if (emiMinor != null) 'emi_minor': emiMinor,
      if (dueDay != null) 'due_day': dueDay,
      if (interestMethod != null) 'interest_method': interestMethod,
      if (feesMinor != null) 'fees_minor': feesMinor,
      if (outstandingMinor != null) 'outstanding_minor': outstandingMinor,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoansCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? name,
    Value<String>? lender,
    Value<int>? principalMinor,
    Value<DateTime>? startDate,
    Value<double>? annualRatePercent,
    Value<int>? months,
    Value<int>? emiMinor,
    Value<int>? dueDay,
    Value<String>? interestMethod,
    Value<int>? feesMinor,
    Value<int>? outstandingMinor,
    Value<String?>? notes,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return LoansCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      name: name ?? this.name,
      lender: lender ?? this.lender,
      principalMinor: principalMinor ?? this.principalMinor,
      startDate: startDate ?? this.startDate,
      annualRatePercent: annualRatePercent ?? this.annualRatePercent,
      months: months ?? this.months,
      emiMinor: emiMinor ?? this.emiMinor,
      dueDay: dueDay ?? this.dueDay,
      interestMethod: interestMethod ?? this.interestMethod,
      feesMinor: feesMinor ?? this.feesMinor,
      outstandingMinor: outstandingMinor ?? this.outstandingMinor,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lender.present) {
      map['lender'] = Variable<String>(lender.value);
    }
    if (principalMinor.present) {
      map['principal_minor'] = Variable<int>(principalMinor.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (annualRatePercent.present) {
      map['annual_rate_percent'] = Variable<double>(annualRatePercent.value);
    }
    if (months.present) {
      map['months'] = Variable<int>(months.value);
    }
    if (emiMinor.present) {
      map['emi_minor'] = Variable<int>(emiMinor.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (interestMethod.present) {
      map['interest_method'] = Variable<String>(interestMethod.value);
    }
    if (feesMinor.present) {
      map['fees_minor'] = Variable<int>(feesMinor.value);
    }
    if (outstandingMinor.present) {
      map['outstanding_minor'] = Variable<int>(outstandingMinor.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lender: $lender, ')
          ..write('principalMinor: $principalMinor, ')
          ..write('startDate: $startDate, ')
          ..write('annualRatePercent: $annualRatePercent, ')
          ..write('months: $months, ')
          ..write('emiMinor: $emiMinor, ')
          ..write('dueDay: $dueDay, ')
          ..write('interestMethod: $interestMethod, ')
          ..write('feesMinor: $feesMinor, ')
          ..write('outstandingMinor: $outstandingMinor, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanningItemsTable extends PlanningItems
    with TableInfo<$PlanningItemsTable, PlanningItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanningItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdByDeviceMeta = const VerificationMeta(
    'createdByDevice',
  );
  @override
  late final GeneratedColumn<String> createdByDevice = GeneratedColumn<String>(
    'created_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByDeviceMeta = const VerificationMeta(
    'modifiedByDevice',
  );
  @override
  late final GeneratedColumn<String> modifiedByDevice = GeneratedColumn<String>(
    'modified_by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncSchemaVersionMeta = const VerificationMeta(
    'syncSchemaVersion',
  );
  @override
  late final GeneratedColumn<int> syncSchemaVersion = GeneratedColumn<int>(
    'sync_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedMinorMeta = const VerificationMeta(
    'savedMinor',
  );
  @override
  late final GeneratedColumn<int> savedMinor = GeneratedColumn<int>(
    'saved_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthlyContributionMinorMeta =
      const VerificationMeta('monthlyContributionMinor');
  @override
  late final GeneratedColumn<int> monthlyContributionMinor =
      GeneratedColumn<int>(
        'monthly_contribution_minor',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    name,
    amountMinor,
    savedMinor,
    monthlyContributionMinor,
    targetDate,
    categoryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planning_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanningItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_by_device')) {
      context.handle(
        _createdByDeviceMeta,
        createdByDevice.isAcceptableOrUnknown(
          data['created_by_device']!,
          _createdByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByDeviceMeta);
    }
    if (data.containsKey('modified_by_device')) {
      context.handle(
        _modifiedByDeviceMeta,
        modifiedByDevice.isAcceptableOrUnknown(
          data['modified_by_device']!,
          _modifiedByDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedByDeviceMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_schema_version')) {
      context.handle(
        _syncSchemaVersionMeta,
        syncSchemaVersion.isAcceptableOrUnknown(
          data['sync_schema_version']!,
          _syncSchemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('saved_minor')) {
      context.handle(
        _savedMinorMeta,
        savedMinor.isAcceptableOrUnknown(data['saved_minor']!, _savedMinorMeta),
      );
    }
    if (data.containsKey('monthly_contribution_minor')) {
      context.handle(
        _monthlyContributionMinorMeta,
        monthlyContributionMinor.isAcceptableOrUnknown(
          data['monthly_contribution_minor']!,
          _monthlyContributionMinorMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanningItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanningItem(
      createdByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_device'],
      )!,
      modifiedByDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by_device'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      savedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_minor'],
      )!,
      monthlyContributionMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_contribution_minor'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
    );
  }

  @override
  $PlanningItemsTable createAlias(String alias) {
    return $PlanningItemsTable(attachedDatabase, alias);
  }
}

class PlanningItem extends DataClass implements Insertable<PlanningItem> {
  final String createdByDevice;
  final String modifiedByDevice;
  final int revision;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? deletedAt;
  final int syncSchemaVersion;
  final String versionVectorJson;
  final String contentHash;
  final String id;
  final String kind;
  final String name;
  final int amountMinor;
  final int savedMinor;
  final int monthlyContributionMinor;
  final DateTime? targetDate;
  final String? categoryId;
  const PlanningItem({
    required this.createdByDevice,
    required this.modifiedByDevice,
    required this.revision,
    required this.createdAt,
    required this.modifiedAt,
    this.deletedAt,
    required this.syncSchemaVersion,
    required this.versionVectorJson,
    required this.contentHash,
    required this.id,
    required this.kind,
    required this.name,
    required this.amountMinor,
    required this.savedMinor,
    required this.monthlyContributionMinor,
    this.targetDate,
    this.categoryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_by_device'] = Variable<String>(createdByDevice);
    map['modified_by_device'] = Variable<String>(modifiedByDevice);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['sync_schema_version'] = Variable<int>(syncSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['saved_minor'] = Variable<int>(savedMinor);
    map['monthly_contribution_minor'] = Variable<int>(monthlyContributionMinor);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    return map;
  }

  PlanningItemsCompanion toCompanion(bool nullToAbsent) {
    return PlanningItemsCompanion(
      createdByDevice: Value(createdByDevice),
      modifiedByDevice: Value(modifiedByDevice),
      revision: Value(revision),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncSchemaVersion: Value(syncSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      contentHash: Value(contentHash),
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      amountMinor: Value(amountMinor),
      savedMinor: Value(savedMinor),
      monthlyContributionMinor: Value(monthlyContributionMinor),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
    );
  }

  factory PlanningItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanningItem(
      createdByDevice: serializer.fromJson<String>(json['createdByDevice']),
      modifiedByDevice: serializer.fromJson<String>(json['modifiedByDevice']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      syncSchemaVersion: serializer.fromJson<int>(json['syncSchemaVersion']),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      savedMinor: serializer.fromJson<int>(json['savedMinor']),
      monthlyContributionMinor: serializer.fromJson<int>(
        json['monthlyContributionMinor'],
      ),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdByDevice': serializer.toJson<String>(createdByDevice),
      'modifiedByDevice': serializer.toJson<String>(modifiedByDevice),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'syncSchemaVersion': serializer.toJson<int>(syncSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'savedMinor': serializer.toJson<int>(savedMinor),
      'monthlyContributionMinor': serializer.toJson<int>(
        monthlyContributionMinor,
      ),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'categoryId': serializer.toJson<String?>(categoryId),
    };
  }

  PlanningItem copyWith({
    String? createdByDevice,
    String? modifiedByDevice,
    int? revision,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? syncSchemaVersion,
    String? versionVectorJson,
    String? contentHash,
    String? id,
    String? kind,
    String? name,
    int? amountMinor,
    int? savedMinor,
    int? monthlyContributionMinor,
    Value<DateTime?> targetDate = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
  }) => PlanningItem(
    createdByDevice: createdByDevice ?? this.createdByDevice,
    modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    contentHash: contentHash ?? this.contentHash,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    amountMinor: amountMinor ?? this.amountMinor,
    savedMinor: savedMinor ?? this.savedMinor,
    monthlyContributionMinor:
        monthlyContributionMinor ?? this.monthlyContributionMinor,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
  );
  PlanningItem copyWithCompanion(PlanningItemsCompanion data) {
    return PlanningItem(
      createdByDevice: data.createdByDevice.present
          ? data.createdByDevice.value
          : this.createdByDevice,
      modifiedByDevice: data.modifiedByDevice.present
          ? data.modifiedByDevice.value
          : this.modifiedByDevice,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncSchemaVersion: data.syncSchemaVersion.present
          ? data.syncSchemaVersion.value
          : this.syncSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      savedMinor: data.savedMinor.present
          ? data.savedMinor.value
          : this.savedMinor,
      monthlyContributionMinor: data.monthlyContributionMinor.present
          ? data.monthlyContributionMinor.value
          : this.monthlyContributionMinor,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanningItem(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('savedMinor: $savedMinor, ')
          ..write('monthlyContributionMinor: $monthlyContributionMinor, ')
          ..write('targetDate: $targetDate, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdByDevice,
    modifiedByDevice,
    revision,
    createdAt,
    modifiedAt,
    deletedAt,
    syncSchemaVersion,
    versionVectorJson,
    contentHash,
    id,
    kind,
    name,
    amountMinor,
    savedMinor,
    monthlyContributionMinor,
    targetDate,
    categoryId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanningItem &&
          other.createdByDevice == this.createdByDevice &&
          other.modifiedByDevice == this.modifiedByDevice &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncSchemaVersion == this.syncSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.contentHash == this.contentHash &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.amountMinor == this.amountMinor &&
          other.savedMinor == this.savedMinor &&
          other.monthlyContributionMinor == this.monthlyContributionMinor &&
          other.targetDate == this.targetDate &&
          other.categoryId == this.categoryId);
}

class PlanningItemsCompanion extends UpdateCompanion<PlanningItem> {
  final Value<String> createdByDevice;
  final Value<String> modifiedByDevice;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> syncSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String> contentHash;
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<int> amountMinor;
  final Value<int> savedMinor;
  final Value<int> monthlyContributionMinor;
  final Value<DateTime?> targetDate;
  final Value<String?> categoryId;
  final Value<int> rowid;
  const PlanningItemsCompanion({
    this.createdByDevice = const Value.absent(),
    this.modifiedByDevice = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.savedMinor = const Value.absent(),
    this.monthlyContributionMinor = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanningItemsCompanion.insert({
    required String createdByDevice,
    required String modifiedByDevice,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.deletedAt = const Value.absent(),
    this.syncSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    required String id,
    required String kind,
    required String name,
    required int amountMinor,
    this.savedMinor = const Value.absent(),
    this.monthlyContributionMinor = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : createdByDevice = Value(createdByDevice),
       modifiedByDevice = Value(modifiedByDevice),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt),
       id = Value(id),
       kind = Value(kind),
       name = Value(name),
       amountMinor = Value(amountMinor);
  static Insertable<PlanningItem> custom({
    Expression<String>? createdByDevice,
    Expression<String>? modifiedByDevice,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? syncSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? contentHash,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<int>? amountMinor,
    Expression<int>? savedMinor,
    Expression<int>? monthlyContributionMinor,
    Expression<DateTime>? targetDate,
    Expression<String>? categoryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdByDevice != null) 'created_by_device': createdByDevice,
      if (modifiedByDevice != null) 'modified_by_device': modifiedByDevice,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncSchemaVersion != null) 'sync_schema_version': syncSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (savedMinor != null) 'saved_minor': savedMinor,
      if (monthlyContributionMinor != null)
        'monthly_contribution_minor': monthlyContributionMinor,
      if (targetDate != null) 'target_date': targetDate,
      if (categoryId != null) 'category_id': categoryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanningItemsCompanion copyWith({
    Value<String>? createdByDevice,
    Value<String>? modifiedByDevice,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? syncSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String>? contentHash,
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<int>? amountMinor,
    Value<int>? savedMinor,
    Value<int>? monthlyContributionMinor,
    Value<DateTime?>? targetDate,
    Value<String?>? categoryId,
    Value<int>? rowid,
  }) {
    return PlanningItemsCompanion(
      createdByDevice: createdByDevice ?? this.createdByDevice,
      modifiedByDevice: modifiedByDevice ?? this.modifiedByDevice,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncSchemaVersion: syncSchemaVersion ?? this.syncSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      contentHash: contentHash ?? this.contentHash,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      amountMinor: amountMinor ?? this.amountMinor,
      savedMinor: savedMinor ?? this.savedMinor,
      monthlyContributionMinor:
          monthlyContributionMinor ?? this.monthlyContributionMinor,
      targetDate: targetDate ?? this.targetDate,
      categoryId: categoryId ?? this.categoryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdByDevice.present) {
      map['created_by_device'] = Variable<String>(createdByDevice.value);
    }
    if (modifiedByDevice.present) {
      map['modified_by_device'] = Variable<String>(modifiedByDevice.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (syncSchemaVersion.present) {
      map['sync_schema_version'] = Variable<int>(syncSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (savedMinor.present) {
      map['saved_minor'] = Variable<int>(savedMinor.value);
    }
    if (monthlyContributionMinor.present) {
      map['monthly_contribution_minor'] = Variable<int>(
        monthlyContributionMinor.value,
      );
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanningItemsCompanion(')
          ..write('createdByDevice: $createdByDevice, ')
          ..write('modifiedByDevice: $modifiedByDevice, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncSchemaVersion: $syncSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('savedMinor: $savedMinor, ')
          ..write('monthlyContributionMinor: $monthlyContributionMinor, ')
          ..write('targetDate: $targetDate, ')
          ..write('categoryId: $categoryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrustedDevicesTable extends TrustedDevices
    with TableInfo<$TrustedDevicesTable, TrustedDevice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrustedDevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ledgerIdMeta = const VerificationMeta(
    'ledgerId',
  );
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
    'ledger_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceTypeMeta = const VerificationMeta(
    'deviceType',
  );
  @override
  late final GeneratedColumn<String> deviceType = GeneratedColumn<String>(
    'device_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signingPublicKeyMeta = const VerificationMeta(
    'signingPublicKey',
  );
  @override
  late final GeneratedColumn<String> signingPublicKey = GeneratedColumn<String>(
    'signing_public_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exchangePublicKeyMeta = const VerificationMeta(
    'exchangePublicKey',
  );
  @override
  late final GeneratedColumn<String> exchangePublicKey =
      GeneratedColumn<String>(
        'exchange_public_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _pairedAtMeta = const VerificationMeta(
    'pairedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pairedAt = GeneratedColumn<DateTime>(
    'paired_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _permissionsJsonMeta = const VerificationMeta(
    'permissionsJson',
  );
  @override
  late final GeneratedColumn<String> permissionsJson = GeneratedColumn<String>(
    'permissions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{"read":true,"write":true}'),
  );
  static const VerificationMeta _methodsJsonMeta = const VerificationMeta(
    'methodsJson',
  );
  @override
  late final GeneratedColumn<String> methodsJson = GeneratedColumn<String>(
    'methods_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('["local_network","file"]'),
  );
  static const VerificationMeta _trustStatusMeta = const VerificationMeta(
    'trustStatus',
  );
  @override
  late final GeneratedColumn<String> trustStatus = GeneratedColumn<String>(
    'trust_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('trusted'),
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta(
    'revokedAt',
  );
  @override
  late final GeneratedColumn<DateTime> revokedAt = GeneratedColumn<DateTime>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    ledgerId,
    displayName,
    deviceType,
    signingPublicKey,
    exchangePublicKey,
    pairedAt,
    lastSyncAt,
    permissionsJson,
    methodsJson,
    trustStatus,
    revokedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trusted_devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrustedDevice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(
        _ledgerIdMeta,
        ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('device_type')) {
      context.handle(
        _deviceTypeMeta,
        deviceType.isAcceptableOrUnknown(data['device_type']!, _deviceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceTypeMeta);
    }
    if (data.containsKey('signing_public_key')) {
      context.handle(
        _signingPublicKeyMeta,
        signingPublicKey.isAcceptableOrUnknown(
          data['signing_public_key']!,
          _signingPublicKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signingPublicKeyMeta);
    }
    if (data.containsKey('exchange_public_key')) {
      context.handle(
        _exchangePublicKeyMeta,
        exchangePublicKey.isAcceptableOrUnknown(
          data['exchange_public_key']!,
          _exchangePublicKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exchangePublicKeyMeta);
    }
    if (data.containsKey('paired_at')) {
      context.handle(
        _pairedAtMeta,
        pairedAt.isAcceptableOrUnknown(data['paired_at']!, _pairedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pairedAtMeta);
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('permissions_json')) {
      context.handle(
        _permissionsJsonMeta,
        permissionsJson.isAcceptableOrUnknown(
          data['permissions_json']!,
          _permissionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('methods_json')) {
      context.handle(
        _methodsJsonMeta,
        methodsJson.isAcceptableOrUnknown(
          data['methods_json']!,
          _methodsJsonMeta,
        ),
      );
    }
    if (data.containsKey('trust_status')) {
      context.handle(
        _trustStatusMeta,
        trustStatus.isAcceptableOrUnknown(
          data['trust_status']!,
          _trustStatusMeta,
        ),
      );
    }
    if (data.containsKey('revoked_at')) {
      context.handle(
        _revokedAtMeta,
        revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  TrustedDevice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrustedDevice(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      ledgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      deviceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_type'],
      )!,
      signingPublicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signing_public_key'],
      )!,
      exchangePublicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exchange_public_key'],
      )!,
      pairedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paired_at'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
      permissionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissions_json'],
      )!,
      methodsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}methods_json'],
      )!,
      trustStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trust_status'],
      )!,
      revokedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}revoked_at'],
      ),
    );
  }

  @override
  $TrustedDevicesTable createAlias(String alias) {
    return $TrustedDevicesTable(attachedDatabase, alias);
  }
}

class TrustedDevice extends DataClass implements Insertable<TrustedDevice> {
  final String deviceId;
  final String ledgerId;
  final String displayName;
  final String deviceType;
  final String signingPublicKey;
  final String exchangePublicKey;
  final DateTime pairedAt;
  final DateTime? lastSyncAt;
  final String permissionsJson;
  final String methodsJson;
  final String trustStatus;
  final DateTime? revokedAt;
  const TrustedDevice({
    required this.deviceId,
    required this.ledgerId,
    required this.displayName,
    required this.deviceType,
    required this.signingPublicKey,
    required this.exchangePublicKey,
    required this.pairedAt,
    this.lastSyncAt,
    required this.permissionsJson,
    required this.methodsJson,
    required this.trustStatus,
    this.revokedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['ledger_id'] = Variable<String>(ledgerId);
    map['display_name'] = Variable<String>(displayName);
    map['device_type'] = Variable<String>(deviceType);
    map['signing_public_key'] = Variable<String>(signingPublicKey);
    map['exchange_public_key'] = Variable<String>(exchangePublicKey);
    map['paired_at'] = Variable<DateTime>(pairedAt);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    map['permissions_json'] = Variable<String>(permissionsJson);
    map['methods_json'] = Variable<String>(methodsJson);
    map['trust_status'] = Variable<String>(trustStatus);
    if (!nullToAbsent || revokedAt != null) {
      map['revoked_at'] = Variable<DateTime>(revokedAt);
    }
    return map;
  }

  TrustedDevicesCompanion toCompanion(bool nullToAbsent) {
    return TrustedDevicesCompanion(
      deviceId: Value(deviceId),
      ledgerId: Value(ledgerId),
      displayName: Value(displayName),
      deviceType: Value(deviceType),
      signingPublicKey: Value(signingPublicKey),
      exchangePublicKey: Value(exchangePublicKey),
      pairedAt: Value(pairedAt),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
      permissionsJson: Value(permissionsJson),
      methodsJson: Value(methodsJson),
      trustStatus: Value(trustStatus),
      revokedAt: revokedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(revokedAt),
    );
  }

  factory TrustedDevice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrustedDevice(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      ledgerId: serializer.fromJson<String>(json['ledgerId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      deviceType: serializer.fromJson<String>(json['deviceType']),
      signingPublicKey: serializer.fromJson<String>(json['signingPublicKey']),
      exchangePublicKey: serializer.fromJson<String>(json['exchangePublicKey']),
      pairedAt: serializer.fromJson<DateTime>(json['pairedAt']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
      permissionsJson: serializer.fromJson<String>(json['permissionsJson']),
      methodsJson: serializer.fromJson<String>(json['methodsJson']),
      trustStatus: serializer.fromJson<String>(json['trustStatus']),
      revokedAt: serializer.fromJson<DateTime?>(json['revokedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'ledgerId': serializer.toJson<String>(ledgerId),
      'displayName': serializer.toJson<String>(displayName),
      'deviceType': serializer.toJson<String>(deviceType),
      'signingPublicKey': serializer.toJson<String>(signingPublicKey),
      'exchangePublicKey': serializer.toJson<String>(exchangePublicKey),
      'pairedAt': serializer.toJson<DateTime>(pairedAt),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
      'permissionsJson': serializer.toJson<String>(permissionsJson),
      'methodsJson': serializer.toJson<String>(methodsJson),
      'trustStatus': serializer.toJson<String>(trustStatus),
      'revokedAt': serializer.toJson<DateTime?>(revokedAt),
    };
  }

  TrustedDevice copyWith({
    String? deviceId,
    String? ledgerId,
    String? displayName,
    String? deviceType,
    String? signingPublicKey,
    String? exchangePublicKey,
    DateTime? pairedAt,
    Value<DateTime?> lastSyncAt = const Value.absent(),
    String? permissionsJson,
    String? methodsJson,
    String? trustStatus,
    Value<DateTime?> revokedAt = const Value.absent(),
  }) => TrustedDevice(
    deviceId: deviceId ?? this.deviceId,
    ledgerId: ledgerId ?? this.ledgerId,
    displayName: displayName ?? this.displayName,
    deviceType: deviceType ?? this.deviceType,
    signingPublicKey: signingPublicKey ?? this.signingPublicKey,
    exchangePublicKey: exchangePublicKey ?? this.exchangePublicKey,
    pairedAt: pairedAt ?? this.pairedAt,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
    permissionsJson: permissionsJson ?? this.permissionsJson,
    methodsJson: methodsJson ?? this.methodsJson,
    trustStatus: trustStatus ?? this.trustStatus,
    revokedAt: revokedAt.present ? revokedAt.value : this.revokedAt,
  );
  TrustedDevice copyWithCompanion(TrustedDevicesCompanion data) {
    return TrustedDevice(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      deviceType: data.deviceType.present
          ? data.deviceType.value
          : this.deviceType,
      signingPublicKey: data.signingPublicKey.present
          ? data.signingPublicKey.value
          : this.signingPublicKey,
      exchangePublicKey: data.exchangePublicKey.present
          ? data.exchangePublicKey.value
          : this.exchangePublicKey,
      pairedAt: data.pairedAt.present ? data.pairedAt.value : this.pairedAt,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
      permissionsJson: data.permissionsJson.present
          ? data.permissionsJson.value
          : this.permissionsJson,
      methodsJson: data.methodsJson.present
          ? data.methodsJson.value
          : this.methodsJson,
      trustStatus: data.trustStatus.present
          ? data.trustStatus.value
          : this.trustStatus,
      revokedAt: data.revokedAt.present ? data.revokedAt.value : this.revokedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrustedDevice(')
          ..write('deviceId: $deviceId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('displayName: $displayName, ')
          ..write('deviceType: $deviceType, ')
          ..write('signingPublicKey: $signingPublicKey, ')
          ..write('exchangePublicKey: $exchangePublicKey, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('methodsJson: $methodsJson, ')
          ..write('trustStatus: $trustStatus, ')
          ..write('revokedAt: $revokedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    ledgerId,
    displayName,
    deviceType,
    signingPublicKey,
    exchangePublicKey,
    pairedAt,
    lastSyncAt,
    permissionsJson,
    methodsJson,
    trustStatus,
    revokedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrustedDevice &&
          other.deviceId == this.deviceId &&
          other.ledgerId == this.ledgerId &&
          other.displayName == this.displayName &&
          other.deviceType == this.deviceType &&
          other.signingPublicKey == this.signingPublicKey &&
          other.exchangePublicKey == this.exchangePublicKey &&
          other.pairedAt == this.pairedAt &&
          other.lastSyncAt == this.lastSyncAt &&
          other.permissionsJson == this.permissionsJson &&
          other.methodsJson == this.methodsJson &&
          other.trustStatus == this.trustStatus &&
          other.revokedAt == this.revokedAt);
}

class TrustedDevicesCompanion extends UpdateCompanion<TrustedDevice> {
  final Value<String> deviceId;
  final Value<String> ledgerId;
  final Value<String> displayName;
  final Value<String> deviceType;
  final Value<String> signingPublicKey;
  final Value<String> exchangePublicKey;
  final Value<DateTime> pairedAt;
  final Value<DateTime?> lastSyncAt;
  final Value<String> permissionsJson;
  final Value<String> methodsJson;
  final Value<String> trustStatus;
  final Value<DateTime?> revokedAt;
  final Value<int> rowid;
  const TrustedDevicesCompanion({
    this.deviceId = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.deviceType = const Value.absent(),
    this.signingPublicKey = const Value.absent(),
    this.exchangePublicKey = const Value.absent(),
    this.pairedAt = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.methodsJson = const Value.absent(),
    this.trustStatus = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrustedDevicesCompanion.insert({
    required String deviceId,
    required String ledgerId,
    required String displayName,
    required String deviceType,
    required String signingPublicKey,
    required String exchangePublicKey,
    required DateTime pairedAt,
    this.lastSyncAt = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.methodsJson = const Value.absent(),
    this.trustStatus = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       ledgerId = Value(ledgerId),
       displayName = Value(displayName),
       deviceType = Value(deviceType),
       signingPublicKey = Value(signingPublicKey),
       exchangePublicKey = Value(exchangePublicKey),
       pairedAt = Value(pairedAt);
  static Insertable<TrustedDevice> custom({
    Expression<String>? deviceId,
    Expression<String>? ledgerId,
    Expression<String>? displayName,
    Expression<String>? deviceType,
    Expression<String>? signingPublicKey,
    Expression<String>? exchangePublicKey,
    Expression<DateTime>? pairedAt,
    Expression<DateTime>? lastSyncAt,
    Expression<String>? permissionsJson,
    Expression<String>? methodsJson,
    Expression<String>? trustStatus,
    Expression<DateTime>? revokedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (displayName != null) 'display_name': displayName,
      if (deviceType != null) 'device_type': deviceType,
      if (signingPublicKey != null) 'signing_public_key': signingPublicKey,
      if (exchangePublicKey != null) 'exchange_public_key': exchangePublicKey,
      if (pairedAt != null) 'paired_at': pairedAt,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (permissionsJson != null) 'permissions_json': permissionsJson,
      if (methodsJson != null) 'methods_json': methodsJson,
      if (trustStatus != null) 'trust_status': trustStatus,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrustedDevicesCompanion copyWith({
    Value<String>? deviceId,
    Value<String>? ledgerId,
    Value<String>? displayName,
    Value<String>? deviceType,
    Value<String>? signingPublicKey,
    Value<String>? exchangePublicKey,
    Value<DateTime>? pairedAt,
    Value<DateTime?>? lastSyncAt,
    Value<String>? permissionsJson,
    Value<String>? methodsJson,
    Value<String>? trustStatus,
    Value<DateTime?>? revokedAt,
    Value<int>? rowid,
  }) {
    return TrustedDevicesCompanion(
      deviceId: deviceId ?? this.deviceId,
      ledgerId: ledgerId ?? this.ledgerId,
      displayName: displayName ?? this.displayName,
      deviceType: deviceType ?? this.deviceType,
      signingPublicKey: signingPublicKey ?? this.signingPublicKey,
      exchangePublicKey: exchangePublicKey ?? this.exchangePublicKey,
      pairedAt: pairedAt ?? this.pairedAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      permissionsJson: permissionsJson ?? this.permissionsJson,
      methodsJson: methodsJson ?? this.methodsJson,
      trustStatus: trustStatus ?? this.trustStatus,
      revokedAt: revokedAt ?? this.revokedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (deviceType.present) {
      map['device_type'] = Variable<String>(deviceType.value);
    }
    if (signingPublicKey.present) {
      map['signing_public_key'] = Variable<String>(signingPublicKey.value);
    }
    if (exchangePublicKey.present) {
      map['exchange_public_key'] = Variable<String>(exchangePublicKey.value);
    }
    if (pairedAt.present) {
      map['paired_at'] = Variable<DateTime>(pairedAt.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (permissionsJson.present) {
      map['permissions_json'] = Variable<String>(permissionsJson.value);
    }
    if (methodsJson.present) {
      map['methods_json'] = Variable<String>(methodsJson.value);
    }
    if (trustStatus.present) {
      map['trust_status'] = Variable<String>(trustStatus.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<DateTime>(revokedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrustedDevicesCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('displayName: $displayName, ')
          ..write('deviceType: $deviceType, ')
          ..write('signingPublicKey: $signingPublicKey, ')
          ..write('exchangePublicKey: $exchangePublicKey, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('methodsJson: $methodsJson, ')
          ..write('trustStatus: $trustStatus, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncJournalEntriesTable extends SyncJournalEntries
    with TableInfo<$SyncJournalEntriesTable, SyncJournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncJournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _localSequenceMeta = const VerificationMeta(
    'localSequence',
  );
  @override
  late final GeneratedColumn<int> localSequence = GeneratedColumn<int>(
    'local_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _lamportMeta = const VerificationMeta(
    'lamport',
  );
  @override
  late final GeneratedColumn<int> lamport = GeneratedColumn<int>(
    'lamport',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordTypeMeta = const VerificationMeta(
    'recordType',
  );
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
    'record_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordSchemaVersionMeta =
      const VerificationMeta('recordSchemaVersion');
  @override
  late final GeneratedColumn<int> recordSchemaVersion = GeneratedColumn<int>(
    'record_schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionVectorJsonMeta = const VerificationMeta(
    'versionVectorJson',
  );
  @override
  late final GeneratedColumn<String> versionVectorJson =
      GeneratedColumn<String>(
        'version_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _baseHashMeta = const VerificationMeta(
    'baseHash',
  );
  @override
  late final GeneratedColumn<String> baseHash = GeneratedColumn<String>(
    'base_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedFieldsJsonMeta = const VerificationMeta(
    'changedFieldsJson',
  );
  @override
  late final GeneratedColumn<String> changedFieldsJson =
      GeneratedColumn<String>(
        'changed_fields_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedFromDeviceMeta = const VerificationMeta(
    'appliedFromDevice',
  );
  @override
  late final GeneratedColumn<String> appliedFromDevice =
      GeneratedColumn<String>(
        'applied_from_device',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localSequence,
    lamport,
    recordType,
    recordId,
    operation,
    recordSchemaVersion,
    versionVectorJson,
    baseHash,
    contentHash,
    changedFieldsJson,
    payloadJson,
    appliedFromDevice,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncJournalEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('local_sequence')) {
      context.handle(
        _localSequenceMeta,
        localSequence.isAcceptableOrUnknown(
          data['local_sequence']!,
          _localSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localSequenceMeta);
    }
    if (data.containsKey('lamport')) {
      context.handle(
        _lamportMeta,
        lamport.isAcceptableOrUnknown(data['lamport']!, _lamportMeta),
      );
    } else if (isInserting) {
      context.missing(_lamportMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
        _recordTypeMeta,
        recordType.isAcceptableOrUnknown(data['record_type']!, _recordTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('record_schema_version')) {
      context.handle(
        _recordSchemaVersionMeta,
        recordSchemaVersion.isAcceptableOrUnknown(
          data['record_schema_version']!,
          _recordSchemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordSchemaVersionMeta);
    }
    if (data.containsKey('version_vector_json')) {
      context.handle(
        _versionVectorJsonMeta,
        versionVectorJson.isAcceptableOrUnknown(
          data['version_vector_json']!,
          _versionVectorJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionVectorJsonMeta);
    }
    if (data.containsKey('base_hash')) {
      context.handle(
        _baseHashMeta,
        baseHash.isAcceptableOrUnknown(data['base_hash']!, _baseHashMeta),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('changed_fields_json')) {
      context.handle(
        _changedFieldsJsonMeta,
        changedFieldsJson.isAcceptableOrUnknown(
          data['changed_fields_json']!,
          _changedFieldsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedFieldsJsonMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('applied_from_device')) {
      context.handle(
        _appliedFromDeviceMeta,
        appliedFromDevice.isAcceptableOrUnknown(
          data['applied_from_device']!,
          _appliedFromDeviceMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncJournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncJournalEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      localSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_sequence'],
      )!,
      lamport: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lamport'],
      )!,
      recordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_type'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      recordSchemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_schema_version'],
      )!,
      versionVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_vector_json'],
      )!,
      baseHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_hash'],
      ),
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      changedFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_fields_json'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      appliedFromDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applied_from_device'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncJournalEntriesTable createAlias(String alias) {
    return $SyncJournalEntriesTable(attachedDatabase, alias);
  }
}

class SyncJournalEntry extends DataClass
    implements Insertable<SyncJournalEntry> {
  final int id;
  final int localSequence;
  final int lamport;
  final String recordType;
  final String recordId;
  final String operation;
  final int recordSchemaVersion;
  final String versionVectorJson;
  final String? baseHash;
  final String contentHash;
  final String changedFieldsJson;
  final String payloadJson;
  final String? appliedFromDevice;
  final DateTime createdAt;
  const SyncJournalEntry({
    required this.id,
    required this.localSequence,
    required this.lamport,
    required this.recordType,
    required this.recordId,
    required this.operation,
    required this.recordSchemaVersion,
    required this.versionVectorJson,
    this.baseHash,
    required this.contentHash,
    required this.changedFieldsJson,
    required this.payloadJson,
    this.appliedFromDevice,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['local_sequence'] = Variable<int>(localSequence);
    map['lamport'] = Variable<int>(lamport);
    map['record_type'] = Variable<String>(recordType);
    map['record_id'] = Variable<String>(recordId);
    map['operation'] = Variable<String>(operation);
    map['record_schema_version'] = Variable<int>(recordSchemaVersion);
    map['version_vector_json'] = Variable<String>(versionVectorJson);
    if (!nullToAbsent || baseHash != null) {
      map['base_hash'] = Variable<String>(baseHash);
    }
    map['content_hash'] = Variable<String>(contentHash);
    map['changed_fields_json'] = Variable<String>(changedFieldsJson);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || appliedFromDevice != null) {
      map['applied_from_device'] = Variable<String>(appliedFromDevice);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncJournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncJournalEntriesCompanion(
      id: Value(id),
      localSequence: Value(localSequence),
      lamport: Value(lamport),
      recordType: Value(recordType),
      recordId: Value(recordId),
      operation: Value(operation),
      recordSchemaVersion: Value(recordSchemaVersion),
      versionVectorJson: Value(versionVectorJson),
      baseHash: baseHash == null && nullToAbsent
          ? const Value.absent()
          : Value(baseHash),
      contentHash: Value(contentHash),
      changedFieldsJson: Value(changedFieldsJson),
      payloadJson: Value(payloadJson),
      appliedFromDevice: appliedFromDevice == null && nullToAbsent
          ? const Value.absent()
          : Value(appliedFromDevice),
      createdAt: Value(createdAt),
    );
  }

  factory SyncJournalEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncJournalEntry(
      id: serializer.fromJson<int>(json['id']),
      localSequence: serializer.fromJson<int>(json['localSequence']),
      lamport: serializer.fromJson<int>(json['lamport']),
      recordType: serializer.fromJson<String>(json['recordType']),
      recordId: serializer.fromJson<String>(json['recordId']),
      operation: serializer.fromJson<String>(json['operation']),
      recordSchemaVersion: serializer.fromJson<int>(
        json['recordSchemaVersion'],
      ),
      versionVectorJson: serializer.fromJson<String>(json['versionVectorJson']),
      baseHash: serializer.fromJson<String?>(json['baseHash']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      changedFieldsJson: serializer.fromJson<String>(json['changedFieldsJson']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      appliedFromDevice: serializer.fromJson<String?>(
        json['appliedFromDevice'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'localSequence': serializer.toJson<int>(localSequence),
      'lamport': serializer.toJson<int>(lamport),
      'recordType': serializer.toJson<String>(recordType),
      'recordId': serializer.toJson<String>(recordId),
      'operation': serializer.toJson<String>(operation),
      'recordSchemaVersion': serializer.toJson<int>(recordSchemaVersion),
      'versionVectorJson': serializer.toJson<String>(versionVectorJson),
      'baseHash': serializer.toJson<String?>(baseHash),
      'contentHash': serializer.toJson<String>(contentHash),
      'changedFieldsJson': serializer.toJson<String>(changedFieldsJson),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'appliedFromDevice': serializer.toJson<String?>(appliedFromDevice),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncJournalEntry copyWith({
    int? id,
    int? localSequence,
    int? lamport,
    String? recordType,
    String? recordId,
    String? operation,
    int? recordSchemaVersion,
    String? versionVectorJson,
    Value<String?> baseHash = const Value.absent(),
    String? contentHash,
    String? changedFieldsJson,
    String? payloadJson,
    Value<String?> appliedFromDevice = const Value.absent(),
    DateTime? createdAt,
  }) => SyncJournalEntry(
    id: id ?? this.id,
    localSequence: localSequence ?? this.localSequence,
    lamport: lamport ?? this.lamport,
    recordType: recordType ?? this.recordType,
    recordId: recordId ?? this.recordId,
    operation: operation ?? this.operation,
    recordSchemaVersion: recordSchemaVersion ?? this.recordSchemaVersion,
    versionVectorJson: versionVectorJson ?? this.versionVectorJson,
    baseHash: baseHash.present ? baseHash.value : this.baseHash,
    contentHash: contentHash ?? this.contentHash,
    changedFieldsJson: changedFieldsJson ?? this.changedFieldsJson,
    payloadJson: payloadJson ?? this.payloadJson,
    appliedFromDevice: appliedFromDevice.present
        ? appliedFromDevice.value
        : this.appliedFromDevice,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncJournalEntry copyWithCompanion(SyncJournalEntriesCompanion data) {
    return SyncJournalEntry(
      id: data.id.present ? data.id.value : this.id,
      localSequence: data.localSequence.present
          ? data.localSequence.value
          : this.localSequence,
      lamport: data.lamport.present ? data.lamport.value : this.lamport,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      operation: data.operation.present ? data.operation.value : this.operation,
      recordSchemaVersion: data.recordSchemaVersion.present
          ? data.recordSchemaVersion.value
          : this.recordSchemaVersion,
      versionVectorJson: data.versionVectorJson.present
          ? data.versionVectorJson.value
          : this.versionVectorJson,
      baseHash: data.baseHash.present ? data.baseHash.value : this.baseHash,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      changedFieldsJson: data.changedFieldsJson.present
          ? data.changedFieldsJson.value
          : this.changedFieldsJson,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      appliedFromDevice: data.appliedFromDevice.present
          ? data.appliedFromDevice.value
          : this.appliedFromDevice,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncJournalEntry(')
          ..write('id: $id, ')
          ..write('localSequence: $localSequence, ')
          ..write('lamport: $lamport, ')
          ..write('recordType: $recordType, ')
          ..write('recordId: $recordId, ')
          ..write('operation: $operation, ')
          ..write('recordSchemaVersion: $recordSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('baseHash: $baseHash, ')
          ..write('contentHash: $contentHash, ')
          ..write('changedFieldsJson: $changedFieldsJson, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('appliedFromDevice: $appliedFromDevice, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    localSequence,
    lamport,
    recordType,
    recordId,
    operation,
    recordSchemaVersion,
    versionVectorJson,
    baseHash,
    contentHash,
    changedFieldsJson,
    payloadJson,
    appliedFromDevice,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncJournalEntry &&
          other.id == this.id &&
          other.localSequence == this.localSequence &&
          other.lamport == this.lamport &&
          other.recordType == this.recordType &&
          other.recordId == this.recordId &&
          other.operation == this.operation &&
          other.recordSchemaVersion == this.recordSchemaVersion &&
          other.versionVectorJson == this.versionVectorJson &&
          other.baseHash == this.baseHash &&
          other.contentHash == this.contentHash &&
          other.changedFieldsJson == this.changedFieldsJson &&
          other.payloadJson == this.payloadJson &&
          other.appliedFromDevice == this.appliedFromDevice &&
          other.createdAt == this.createdAt);
}

class SyncJournalEntriesCompanion extends UpdateCompanion<SyncJournalEntry> {
  final Value<int> id;
  final Value<int> localSequence;
  final Value<int> lamport;
  final Value<String> recordType;
  final Value<String> recordId;
  final Value<String> operation;
  final Value<int> recordSchemaVersion;
  final Value<String> versionVectorJson;
  final Value<String?> baseHash;
  final Value<String> contentHash;
  final Value<String> changedFieldsJson;
  final Value<String> payloadJson;
  final Value<String?> appliedFromDevice;
  final Value<DateTime> createdAt;
  const SyncJournalEntriesCompanion({
    this.id = const Value.absent(),
    this.localSequence = const Value.absent(),
    this.lamport = const Value.absent(),
    this.recordType = const Value.absent(),
    this.recordId = const Value.absent(),
    this.operation = const Value.absent(),
    this.recordSchemaVersion = const Value.absent(),
    this.versionVectorJson = const Value.absent(),
    this.baseHash = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.changedFieldsJson = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.appliedFromDevice = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncJournalEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int localSequence,
    required int lamport,
    required String recordType,
    required String recordId,
    required String operation,
    required int recordSchemaVersion,
    required String versionVectorJson,
    this.baseHash = const Value.absent(),
    required String contentHash,
    required String changedFieldsJson,
    required String payloadJson,
    this.appliedFromDevice = const Value.absent(),
    required DateTime createdAt,
  }) : localSequence = Value(localSequence),
       lamport = Value(lamport),
       recordType = Value(recordType),
       recordId = Value(recordId),
       operation = Value(operation),
       recordSchemaVersion = Value(recordSchemaVersion),
       versionVectorJson = Value(versionVectorJson),
       contentHash = Value(contentHash),
       changedFieldsJson = Value(changedFieldsJson),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncJournalEntry> custom({
    Expression<int>? id,
    Expression<int>? localSequence,
    Expression<int>? lamport,
    Expression<String>? recordType,
    Expression<String>? recordId,
    Expression<String>? operation,
    Expression<int>? recordSchemaVersion,
    Expression<String>? versionVectorJson,
    Expression<String>? baseHash,
    Expression<String>? contentHash,
    Expression<String>? changedFieldsJson,
    Expression<String>? payloadJson,
    Expression<String>? appliedFromDevice,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localSequence != null) 'local_sequence': localSequence,
      if (lamport != null) 'lamport': lamport,
      if (recordType != null) 'record_type': recordType,
      if (recordId != null) 'record_id': recordId,
      if (operation != null) 'operation': operation,
      if (recordSchemaVersion != null)
        'record_schema_version': recordSchemaVersion,
      if (versionVectorJson != null) 'version_vector_json': versionVectorJson,
      if (baseHash != null) 'base_hash': baseHash,
      if (contentHash != null) 'content_hash': contentHash,
      if (changedFieldsJson != null) 'changed_fields_json': changedFieldsJson,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (appliedFromDevice != null) 'applied_from_device': appliedFromDevice,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncJournalEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? localSequence,
    Value<int>? lamport,
    Value<String>? recordType,
    Value<String>? recordId,
    Value<String>? operation,
    Value<int>? recordSchemaVersion,
    Value<String>? versionVectorJson,
    Value<String?>? baseHash,
    Value<String>? contentHash,
    Value<String>? changedFieldsJson,
    Value<String>? payloadJson,
    Value<String?>? appliedFromDevice,
    Value<DateTime>? createdAt,
  }) {
    return SyncJournalEntriesCompanion(
      id: id ?? this.id,
      localSequence: localSequence ?? this.localSequence,
      lamport: lamport ?? this.lamport,
      recordType: recordType ?? this.recordType,
      recordId: recordId ?? this.recordId,
      operation: operation ?? this.operation,
      recordSchemaVersion: recordSchemaVersion ?? this.recordSchemaVersion,
      versionVectorJson: versionVectorJson ?? this.versionVectorJson,
      baseHash: baseHash ?? this.baseHash,
      contentHash: contentHash ?? this.contentHash,
      changedFieldsJson: changedFieldsJson ?? this.changedFieldsJson,
      payloadJson: payloadJson ?? this.payloadJson,
      appliedFromDevice: appliedFromDevice ?? this.appliedFromDevice,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (localSequence.present) {
      map['local_sequence'] = Variable<int>(localSequence.value);
    }
    if (lamport.present) {
      map['lamport'] = Variable<int>(lamport.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (recordSchemaVersion.present) {
      map['record_schema_version'] = Variable<int>(recordSchemaVersion.value);
    }
    if (versionVectorJson.present) {
      map['version_vector_json'] = Variable<String>(versionVectorJson.value);
    }
    if (baseHash.present) {
      map['base_hash'] = Variable<String>(baseHash.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (changedFieldsJson.present) {
      map['changed_fields_json'] = Variable<String>(changedFieldsJson.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (appliedFromDevice.present) {
      map['applied_from_device'] = Variable<String>(appliedFromDevice.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncJournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('localSequence: $localSequence, ')
          ..write('lamport: $lamport, ')
          ..write('recordType: $recordType, ')
          ..write('recordId: $recordId, ')
          ..write('operation: $operation, ')
          ..write('recordSchemaVersion: $recordSchemaVersion, ')
          ..write('versionVectorJson: $versionVectorJson, ')
          ..write('baseHash: $baseHash, ')
          ..write('contentHash: $contentHash, ')
          ..write('changedFieldsJson: $changedFieldsJson, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('appliedFromDevice: $appliedFromDevice, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncCheckpointsTable extends SyncCheckpoints
    with TableInfo<$SyncCheckpointsTable, SyncCheckpoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCheckpointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _peerDeviceIdMeta = const VerificationMeta(
    'peerDeviceId',
  );
  @override
  late final GeneratedColumn<String> peerDeviceId = GeneratedColumn<String>(
    'peer_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localSequenceMeta = const VerificationMeta(
    'localSequence',
  );
  @override
  late final GeneratedColumn<int> localSequence = GeneratedColumn<int>(
    'local_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remoteSequenceMeta = const VerificationMeta(
    'remoteSequence',
  );
  @override
  late final GeneratedColumn<int> remoteSequence = GeneratedColumn<int>(
    'remote_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remoteLamportMeta = const VerificationMeta(
    'remoteLamport',
  );
  @override
  late final GeneratedColumn<int> remoteLamport = GeneratedColumn<int>(
    'remote_lamport',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    peerDeviceId,
    localSequence,
    remoteSequence,
    remoteLamport,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCheckpoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('peer_device_id')) {
      context.handle(
        _peerDeviceIdMeta,
        peerDeviceId.isAcceptableOrUnknown(
          data['peer_device_id']!,
          _peerDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_peerDeviceIdMeta);
    }
    if (data.containsKey('local_sequence')) {
      context.handle(
        _localSequenceMeta,
        localSequence.isAcceptableOrUnknown(
          data['local_sequence']!,
          _localSequenceMeta,
        ),
      );
    }
    if (data.containsKey('remote_sequence')) {
      context.handle(
        _remoteSequenceMeta,
        remoteSequence.isAcceptableOrUnknown(
          data['remote_sequence']!,
          _remoteSequenceMeta,
        ),
      );
    }
    if (data.containsKey('remote_lamport')) {
      context.handle(
        _remoteLamportMeta,
        remoteLamport.isAcceptableOrUnknown(
          data['remote_lamport']!,
          _remoteLamportMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {peerDeviceId};
  @override
  SyncCheckpoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCheckpoint(
      peerDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_device_id'],
      )!,
      localSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_sequence'],
      )!,
      remoteSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_sequence'],
      )!,
      remoteLamport: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_lamport'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SyncCheckpointsTable createAlias(String alias) {
    return $SyncCheckpointsTable(attachedDatabase, alias);
  }
}

class SyncCheckpoint extends DataClass implements Insertable<SyncCheckpoint> {
  final String peerDeviceId;
  final int localSequence;
  final int remoteSequence;
  final int remoteLamport;
  final DateTime updatedAt;
  const SyncCheckpoint({
    required this.peerDeviceId,
    required this.localSequence,
    required this.remoteSequence,
    required this.remoteLamport,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['peer_device_id'] = Variable<String>(peerDeviceId);
    map['local_sequence'] = Variable<int>(localSequence);
    map['remote_sequence'] = Variable<int>(remoteSequence);
    map['remote_lamport'] = Variable<int>(remoteLamport);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncCheckpointsCompanion toCompanion(bool nullToAbsent) {
    return SyncCheckpointsCompanion(
      peerDeviceId: Value(peerDeviceId),
      localSequence: Value(localSequence),
      remoteSequence: Value(remoteSequence),
      remoteLamport: Value(remoteLamport),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncCheckpoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCheckpoint(
      peerDeviceId: serializer.fromJson<String>(json['peerDeviceId']),
      localSequence: serializer.fromJson<int>(json['localSequence']),
      remoteSequence: serializer.fromJson<int>(json['remoteSequence']),
      remoteLamport: serializer.fromJson<int>(json['remoteLamport']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'peerDeviceId': serializer.toJson<String>(peerDeviceId),
      'localSequence': serializer.toJson<int>(localSequence),
      'remoteSequence': serializer.toJson<int>(remoteSequence),
      'remoteLamport': serializer.toJson<int>(remoteLamport),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncCheckpoint copyWith({
    String? peerDeviceId,
    int? localSequence,
    int? remoteSequence,
    int? remoteLamport,
    DateTime? updatedAt,
  }) => SyncCheckpoint(
    peerDeviceId: peerDeviceId ?? this.peerDeviceId,
    localSequence: localSequence ?? this.localSequence,
    remoteSequence: remoteSequence ?? this.remoteSequence,
    remoteLamport: remoteLamport ?? this.remoteLamport,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SyncCheckpoint copyWithCompanion(SyncCheckpointsCompanion data) {
    return SyncCheckpoint(
      peerDeviceId: data.peerDeviceId.present
          ? data.peerDeviceId.value
          : this.peerDeviceId,
      localSequence: data.localSequence.present
          ? data.localSequence.value
          : this.localSequence,
      remoteSequence: data.remoteSequence.present
          ? data.remoteSequence.value
          : this.remoteSequence,
      remoteLamport: data.remoteLamport.present
          ? data.remoteLamport.value
          : this.remoteLamport,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCheckpoint(')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('localSequence: $localSequence, ')
          ..write('remoteSequence: $remoteSequence, ')
          ..write('remoteLamport: $remoteLamport, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    peerDeviceId,
    localSequence,
    remoteSequence,
    remoteLamport,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCheckpoint &&
          other.peerDeviceId == this.peerDeviceId &&
          other.localSequence == this.localSequence &&
          other.remoteSequence == this.remoteSequence &&
          other.remoteLamport == this.remoteLamport &&
          other.updatedAt == this.updatedAt);
}

class SyncCheckpointsCompanion extends UpdateCompanion<SyncCheckpoint> {
  final Value<String> peerDeviceId;
  final Value<int> localSequence;
  final Value<int> remoteSequence;
  final Value<int> remoteLamport;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SyncCheckpointsCompanion({
    this.peerDeviceId = const Value.absent(),
    this.localSequence = const Value.absent(),
    this.remoteSequence = const Value.absent(),
    this.remoteLamport = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCheckpointsCompanion.insert({
    required String peerDeviceId,
    this.localSequence = const Value.absent(),
    this.remoteSequence = const Value.absent(),
    this.remoteLamport = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : peerDeviceId = Value(peerDeviceId),
       updatedAt = Value(updatedAt);
  static Insertable<SyncCheckpoint> custom({
    Expression<String>? peerDeviceId,
    Expression<int>? localSequence,
    Expression<int>? remoteSequence,
    Expression<int>? remoteLamport,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (peerDeviceId != null) 'peer_device_id': peerDeviceId,
      if (localSequence != null) 'local_sequence': localSequence,
      if (remoteSequence != null) 'remote_sequence': remoteSequence,
      if (remoteLamport != null) 'remote_lamport': remoteLamport,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCheckpointsCompanion copyWith({
    Value<String>? peerDeviceId,
    Value<int>? localSequence,
    Value<int>? remoteSequence,
    Value<int>? remoteLamport,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SyncCheckpointsCompanion(
      peerDeviceId: peerDeviceId ?? this.peerDeviceId,
      localSequence: localSequence ?? this.localSequence,
      remoteSequence: remoteSequence ?? this.remoteSequence,
      remoteLamport: remoteLamport ?? this.remoteLamport,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (peerDeviceId.present) {
      map['peer_device_id'] = Variable<String>(peerDeviceId.value);
    }
    if (localSequence.present) {
      map['local_sequence'] = Variable<int>(localSequence.value);
    }
    if (remoteSequence.present) {
      map['remote_sequence'] = Variable<int>(remoteSequence.value);
    }
    if (remoteLamport.present) {
      map['remote_lamport'] = Variable<int>(remoteLamport.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCheckpointsCompanion(')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('localSequence: $localSequence, ')
          ..write('remoteSequence: $remoteSequence, ')
          ..write('remoteLamport: $remoteLamport, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncConflictsTable extends SyncConflicts
    with TableInfo<$SyncConflictsTable, SyncConflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peerDeviceIdMeta = const VerificationMeta(
    'peerDeviceId',
  );
  @override
  late final GeneratedColumn<String> peerDeviceId = GeneratedColumn<String>(
    'peer_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordTypeMeta = const VerificationMeta(
    'recordType',
  );
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
    'record_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _basePayloadJsonMeta = const VerificationMeta(
    'basePayloadJson',
  );
  @override
  late final GeneratedColumn<String> basePayloadJson = GeneratedColumn<String>(
    'base_payload_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPayloadJsonMeta = const VerificationMeta(
    'localPayloadJson',
  );
  @override
  late final GeneratedColumn<String> localPayloadJson = GeneratedColumn<String>(
    'local_payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remotePayloadJsonMeta = const VerificationMeta(
    'remotePayloadJson',
  );
  @override
  late final GeneratedColumn<String> remotePayloadJson =
      GeneratedColumn<String>(
        'remote_payload_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _differingFieldsJsonMeta =
      const VerificationMeta('differingFieldsJson');
  @override
  late final GeneratedColumn<String> differingFieldsJson =
      GeneratedColumn<String>(
        'differing_fields_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unresolved'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    peerDeviceId,
    recordType,
    recordId,
    basePayloadJson,
    localPayloadJson,
    remotePayloadJson,
    differingFieldsJson,
    status,
    createdAt,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncConflict> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('peer_device_id')) {
      context.handle(
        _peerDeviceIdMeta,
        peerDeviceId.isAcceptableOrUnknown(
          data['peer_device_id']!,
          _peerDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_peerDeviceIdMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
        _recordTypeMeta,
        recordType.isAcceptableOrUnknown(data['record_type']!, _recordTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('base_payload_json')) {
      context.handle(
        _basePayloadJsonMeta,
        basePayloadJson.isAcceptableOrUnknown(
          data['base_payload_json']!,
          _basePayloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('local_payload_json')) {
      context.handle(
        _localPayloadJsonMeta,
        localPayloadJson.isAcceptableOrUnknown(
          data['local_payload_json']!,
          _localPayloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localPayloadJsonMeta);
    }
    if (data.containsKey('remote_payload_json')) {
      context.handle(
        _remotePayloadJsonMeta,
        remotePayloadJson.isAcceptableOrUnknown(
          data['remote_payload_json']!,
          _remotePayloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remotePayloadJsonMeta);
    }
    if (data.containsKey('differing_fields_json')) {
      context.handle(
        _differingFieldsJsonMeta,
        differingFieldsJson.isAcceptableOrUnknown(
          data['differing_fields_json']!,
          _differingFieldsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_differingFieldsJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncConflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflict(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      peerDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_device_id'],
      )!,
      recordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_type'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      basePayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_payload_json'],
      ),
      localPayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_payload_json'],
      )!,
      remotePayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_payload_json'],
      )!,
      differingFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}differing_fields_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
    );
  }

  @override
  $SyncConflictsTable createAlias(String alias) {
    return $SyncConflictsTable(attachedDatabase, alias);
  }
}

class SyncConflict extends DataClass implements Insertable<SyncConflict> {
  final String id;
  final String peerDeviceId;
  final String recordType;
  final String recordId;
  final String? basePayloadJson;
  final String localPayloadJson;
  final String remotePayloadJson;
  final String differingFieldsJson;
  final String status;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  const SyncConflict({
    required this.id,
    required this.peerDeviceId,
    required this.recordType,
    required this.recordId,
    this.basePayloadJson,
    required this.localPayloadJson,
    required this.remotePayloadJson,
    required this.differingFieldsJson,
    required this.status,
    required this.createdAt,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['peer_device_id'] = Variable<String>(peerDeviceId);
    map['record_type'] = Variable<String>(recordType);
    map['record_id'] = Variable<String>(recordId);
    if (!nullToAbsent || basePayloadJson != null) {
      map['base_payload_json'] = Variable<String>(basePayloadJson);
    }
    map['local_payload_json'] = Variable<String>(localPayloadJson);
    map['remote_payload_json'] = Variable<String>(remotePayloadJson);
    map['differing_fields_json'] = Variable<String>(differingFieldsJson);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  SyncConflictsCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsCompanion(
      id: Value(id),
      peerDeviceId: Value(peerDeviceId),
      recordType: Value(recordType),
      recordId: Value(recordId),
      basePayloadJson: basePayloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(basePayloadJson),
      localPayloadJson: Value(localPayloadJson),
      remotePayloadJson: Value(remotePayloadJson),
      differingFieldsJson: Value(differingFieldsJson),
      status: Value(status),
      createdAt: Value(createdAt),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory SyncConflict.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflict(
      id: serializer.fromJson<String>(json['id']),
      peerDeviceId: serializer.fromJson<String>(json['peerDeviceId']),
      recordType: serializer.fromJson<String>(json['recordType']),
      recordId: serializer.fromJson<String>(json['recordId']),
      basePayloadJson: serializer.fromJson<String?>(json['basePayloadJson']),
      localPayloadJson: serializer.fromJson<String>(json['localPayloadJson']),
      remotePayloadJson: serializer.fromJson<String>(json['remotePayloadJson']),
      differingFieldsJson: serializer.fromJson<String>(
        json['differingFieldsJson'],
      ),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'peerDeviceId': serializer.toJson<String>(peerDeviceId),
      'recordType': serializer.toJson<String>(recordType),
      'recordId': serializer.toJson<String>(recordId),
      'basePayloadJson': serializer.toJson<String?>(basePayloadJson),
      'localPayloadJson': serializer.toJson<String>(localPayloadJson),
      'remotePayloadJson': serializer.toJson<String>(remotePayloadJson),
      'differingFieldsJson': serializer.toJson<String>(differingFieldsJson),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  SyncConflict copyWith({
    String? id,
    String? peerDeviceId,
    String? recordType,
    String? recordId,
    Value<String?> basePayloadJson = const Value.absent(),
    String? localPayloadJson,
    String? remotePayloadJson,
    String? differingFieldsJson,
    String? status,
    DateTime? createdAt,
    Value<DateTime?> resolvedAt = const Value.absent(),
  }) => SyncConflict(
    id: id ?? this.id,
    peerDeviceId: peerDeviceId ?? this.peerDeviceId,
    recordType: recordType ?? this.recordType,
    recordId: recordId ?? this.recordId,
    basePayloadJson: basePayloadJson.present
        ? basePayloadJson.value
        : this.basePayloadJson,
    localPayloadJson: localPayloadJson ?? this.localPayloadJson,
    remotePayloadJson: remotePayloadJson ?? this.remotePayloadJson,
    differingFieldsJson: differingFieldsJson ?? this.differingFieldsJson,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  SyncConflict copyWithCompanion(SyncConflictsCompanion data) {
    return SyncConflict(
      id: data.id.present ? data.id.value : this.id,
      peerDeviceId: data.peerDeviceId.present
          ? data.peerDeviceId.value
          : this.peerDeviceId,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      basePayloadJson: data.basePayloadJson.present
          ? data.basePayloadJson.value
          : this.basePayloadJson,
      localPayloadJson: data.localPayloadJson.present
          ? data.localPayloadJson.value
          : this.localPayloadJson,
      remotePayloadJson: data.remotePayloadJson.present
          ? data.remotePayloadJson.value
          : this.remotePayloadJson,
      differingFieldsJson: data.differingFieldsJson.present
          ? data.differingFieldsJson.value
          : this.differingFieldsJson,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflict(')
          ..write('id: $id, ')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('recordType: $recordType, ')
          ..write('recordId: $recordId, ')
          ..write('basePayloadJson: $basePayloadJson, ')
          ..write('localPayloadJson: $localPayloadJson, ')
          ..write('remotePayloadJson: $remotePayloadJson, ')
          ..write('differingFieldsJson: $differingFieldsJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    peerDeviceId,
    recordType,
    recordId,
    basePayloadJson,
    localPayloadJson,
    remotePayloadJson,
    differingFieldsJson,
    status,
    createdAt,
    resolvedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflict &&
          other.id == this.id &&
          other.peerDeviceId == this.peerDeviceId &&
          other.recordType == this.recordType &&
          other.recordId == this.recordId &&
          other.basePayloadJson == this.basePayloadJson &&
          other.localPayloadJson == this.localPayloadJson &&
          other.remotePayloadJson == this.remotePayloadJson &&
          other.differingFieldsJson == this.differingFieldsJson &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.resolvedAt == this.resolvedAt);
}

class SyncConflictsCompanion extends UpdateCompanion<SyncConflict> {
  final Value<String> id;
  final Value<String> peerDeviceId;
  final Value<String> recordType;
  final Value<String> recordId;
  final Value<String?> basePayloadJson;
  final Value<String> localPayloadJson;
  final Value<String> remotePayloadJson;
  final Value<String> differingFieldsJson;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> resolvedAt;
  final Value<int> rowid;
  const SyncConflictsCompanion({
    this.id = const Value.absent(),
    this.peerDeviceId = const Value.absent(),
    this.recordType = const Value.absent(),
    this.recordId = const Value.absent(),
    this.basePayloadJson = const Value.absent(),
    this.localPayloadJson = const Value.absent(),
    this.remotePayloadJson = const Value.absent(),
    this.differingFieldsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncConflictsCompanion.insert({
    required String id,
    required String peerDeviceId,
    required String recordType,
    required String recordId,
    this.basePayloadJson = const Value.absent(),
    required String localPayloadJson,
    required String remotePayloadJson,
    required String differingFieldsJson,
    this.status = const Value.absent(),
    required DateTime createdAt,
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       peerDeviceId = Value(peerDeviceId),
       recordType = Value(recordType),
       recordId = Value(recordId),
       localPayloadJson = Value(localPayloadJson),
       remotePayloadJson = Value(remotePayloadJson),
       differingFieldsJson = Value(differingFieldsJson),
       createdAt = Value(createdAt);
  static Insertable<SyncConflict> custom({
    Expression<String>? id,
    Expression<String>? peerDeviceId,
    Expression<String>? recordType,
    Expression<String>? recordId,
    Expression<String>? basePayloadJson,
    Expression<String>? localPayloadJson,
    Expression<String>? remotePayloadJson,
    Expression<String>? differingFieldsJson,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? resolvedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (peerDeviceId != null) 'peer_device_id': peerDeviceId,
      if (recordType != null) 'record_type': recordType,
      if (recordId != null) 'record_id': recordId,
      if (basePayloadJson != null) 'base_payload_json': basePayloadJson,
      if (localPayloadJson != null) 'local_payload_json': localPayloadJson,
      if (remotePayloadJson != null) 'remote_payload_json': remotePayloadJson,
      if (differingFieldsJson != null)
        'differing_fields_json': differingFieldsJson,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncConflictsCompanion copyWith({
    Value<String>? id,
    Value<String>? peerDeviceId,
    Value<String>? recordType,
    Value<String>? recordId,
    Value<String?>? basePayloadJson,
    Value<String>? localPayloadJson,
    Value<String>? remotePayloadJson,
    Value<String>? differingFieldsJson,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? resolvedAt,
    Value<int>? rowid,
  }) {
    return SyncConflictsCompanion(
      id: id ?? this.id,
      peerDeviceId: peerDeviceId ?? this.peerDeviceId,
      recordType: recordType ?? this.recordType,
      recordId: recordId ?? this.recordId,
      basePayloadJson: basePayloadJson ?? this.basePayloadJson,
      localPayloadJson: localPayloadJson ?? this.localPayloadJson,
      remotePayloadJson: remotePayloadJson ?? this.remotePayloadJson,
      differingFieldsJson: differingFieldsJson ?? this.differingFieldsJson,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (peerDeviceId.present) {
      map['peer_device_id'] = Variable<String>(peerDeviceId.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (basePayloadJson.present) {
      map['base_payload_json'] = Variable<String>(basePayloadJson.value);
    }
    if (localPayloadJson.present) {
      map['local_payload_json'] = Variable<String>(localPayloadJson.value);
    }
    if (remotePayloadJson.present) {
      map['remote_payload_json'] = Variable<String>(remotePayloadJson.value);
    }
    if (differingFieldsJson.present) {
      map['differing_fields_json'] = Variable<String>(
        differingFieldsJson.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictsCompanion(')
          ..write('id: $id, ')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('recordType: $recordType, ')
          ..write('recordId: $recordId, ')
          ..write('basePayloadJson: $basePayloadJson, ')
          ..write('localPayloadJson: $localPayloadJson, ')
          ..write('remotePayloadJson: $remotePayloadJson, ')
          ..write('differingFieldsJson: $differingFieldsJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProcessedSyncSessionsTable extends ProcessedSyncSessions
    with TableInfo<$ProcessedSyncSessionsTable, ProcessedSyncSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProcessedSyncSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceDeviceIdMeta = const VerificationMeta(
    'sourceDeviceId',
  );
  @override
  late final GeneratedColumn<String> sourceDeviceId = GeneratedColumn<String>(
    'source_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _processedAtMeta = const VerificationMeta(
    'processedAt',
  );
  @override
  late final GeneratedColumn<DateTime> processedAt = GeneratedColumn<DateTime>(
    'processed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    sourceDeviceId,
    processedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'processed_sync_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProcessedSyncSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('source_device_id')) {
      context.handle(
        _sourceDeviceIdMeta,
        sourceDeviceId.isAcceptableOrUnknown(
          data['source_device_id']!,
          _sourceDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceDeviceIdMeta);
    }
    if (data.containsKey('processed_at')) {
      context.handle(
        _processedAtMeta,
        processedAt.isAcceptableOrUnknown(
          data['processed_at']!,
          _processedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_processedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  ProcessedSyncSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProcessedSyncSession(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      sourceDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_device_id'],
      )!,
      processedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}processed_at'],
      )!,
    );
  }

  @override
  $ProcessedSyncSessionsTable createAlias(String alias) {
    return $ProcessedSyncSessionsTable(attachedDatabase, alias);
  }
}

class ProcessedSyncSession extends DataClass
    implements Insertable<ProcessedSyncSession> {
  final String sessionId;
  final String sourceDeviceId;
  final DateTime processedAt;
  const ProcessedSyncSession({
    required this.sessionId,
    required this.sourceDeviceId,
    required this.processedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['source_device_id'] = Variable<String>(sourceDeviceId);
    map['processed_at'] = Variable<DateTime>(processedAt);
    return map;
  }

  ProcessedSyncSessionsCompanion toCompanion(bool nullToAbsent) {
    return ProcessedSyncSessionsCompanion(
      sessionId: Value(sessionId),
      sourceDeviceId: Value(sourceDeviceId),
      processedAt: Value(processedAt),
    );
  }

  factory ProcessedSyncSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProcessedSyncSession(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      sourceDeviceId: serializer.fromJson<String>(json['sourceDeviceId']),
      processedAt: serializer.fromJson<DateTime>(json['processedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'sourceDeviceId': serializer.toJson<String>(sourceDeviceId),
      'processedAt': serializer.toJson<DateTime>(processedAt),
    };
  }

  ProcessedSyncSession copyWith({
    String? sessionId,
    String? sourceDeviceId,
    DateTime? processedAt,
  }) => ProcessedSyncSession(
    sessionId: sessionId ?? this.sessionId,
    sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
    processedAt: processedAt ?? this.processedAt,
  );
  ProcessedSyncSession copyWithCompanion(ProcessedSyncSessionsCompanion data) {
    return ProcessedSyncSession(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      sourceDeviceId: data.sourceDeviceId.present
          ? data.sourceDeviceId.value
          : this.sourceDeviceId,
      processedAt: data.processedAt.present
          ? data.processedAt.value
          : this.processedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedSyncSession(')
          ..write('sessionId: $sessionId, ')
          ..write('sourceDeviceId: $sourceDeviceId, ')
          ..write('processedAt: $processedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, sourceDeviceId, processedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProcessedSyncSession &&
          other.sessionId == this.sessionId &&
          other.sourceDeviceId == this.sourceDeviceId &&
          other.processedAt == this.processedAt);
}

class ProcessedSyncSessionsCompanion
    extends UpdateCompanion<ProcessedSyncSession> {
  final Value<String> sessionId;
  final Value<String> sourceDeviceId;
  final Value<DateTime> processedAt;
  final Value<int> rowid;
  const ProcessedSyncSessionsCompanion({
    this.sessionId = const Value.absent(),
    this.sourceDeviceId = const Value.absent(),
    this.processedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProcessedSyncSessionsCompanion.insert({
    required String sessionId,
    required String sourceDeviceId,
    required DateTime processedAt,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       sourceDeviceId = Value(sourceDeviceId),
       processedAt = Value(processedAt);
  static Insertable<ProcessedSyncSession> custom({
    Expression<String>? sessionId,
    Expression<String>? sourceDeviceId,
    Expression<DateTime>? processedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (sourceDeviceId != null) 'source_device_id': sourceDeviceId,
      if (processedAt != null) 'processed_at': processedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProcessedSyncSessionsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? sourceDeviceId,
    Value<DateTime>? processedAt,
    Value<int>? rowid,
  }) {
    return ProcessedSyncSessionsCompanion(
      sessionId: sessionId ?? this.sessionId,
      sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
      processedAt: processedAt ?? this.processedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (sourceDeviceId.present) {
      map['source_device_id'] = Variable<String>(sourceDeviceId.value);
    }
    if (processedAt.present) {
      map['processed_at'] = Variable<DateTime>(processedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedSyncSessionsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('sourceDeviceId: $sourceDeviceId, ')
          ..write('processedAt: $processedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncHistoryEntriesTable extends SyncHistoryEntries
    with TableInfo<$SyncHistoryEntriesTable, SyncHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncHistoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peerDeviceIdMeta = const VerificationMeta(
    'peerDeviceId',
  );
  @override
  late final GeneratedColumn<String> peerDeviceId = GeneratedColumn<String>(
    'peer_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeCountMeta = const VerificationMeta(
    'changeCount',
  );
  @override
  late final GeneratedColumn<int> changeCount = GeneratedColumn<int>(
    'change_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _conflictCountMeta = const VerificationMeta(
    'conflictCount',
  );
  @override
  late final GeneratedColumn<int> conflictCount = GeneratedColumn<int>(
    'conflict_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    peerDeviceId,
    method,
    direction,
    status,
    changeCount,
    conflictCount,
    errorCode,
    startedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('peer_device_id')) {
      context.handle(
        _peerDeviceIdMeta,
        peerDeviceId.isAcceptableOrUnknown(
          data['peer_device_id']!,
          _peerDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_peerDeviceIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('change_count')) {
      context.handle(
        _changeCountMeta,
        changeCount.isAcceptableOrUnknown(
          data['change_count']!,
          _changeCountMeta,
        ),
      );
    }
    if (data.containsKey('conflict_count')) {
      context.handle(
        _conflictCountMeta,
        conflictCount.isAcceptableOrUnknown(
          data['conflict_count']!,
          _conflictCountMeta,
        ),
      );
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncHistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      peerDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_device_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      changeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_count'],
      )!,
      conflictCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conflict_count'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $SyncHistoryEntriesTable createAlias(String alias) {
    return $SyncHistoryEntriesTable(attachedDatabase, alias);
  }
}

class SyncHistoryEntry extends DataClass
    implements Insertable<SyncHistoryEntry> {
  final String id;
  final String peerDeviceId;
  final String method;
  final String direction;
  final String status;
  final int changeCount;
  final int conflictCount;
  final String? errorCode;
  final DateTime startedAt;
  final DateTime? completedAt;
  const SyncHistoryEntry({
    required this.id,
    required this.peerDeviceId,
    required this.method,
    required this.direction,
    required this.status,
    required this.changeCount,
    required this.conflictCount,
    this.errorCode,
    required this.startedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['peer_device_id'] = Variable<String>(peerDeviceId);
    map['method'] = Variable<String>(method);
    map['direction'] = Variable<String>(direction);
    map['status'] = Variable<String>(status);
    map['change_count'] = Variable<int>(changeCount);
    map['conflict_count'] = Variable<int>(conflictCount);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  SyncHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncHistoryEntriesCompanion(
      id: Value(id),
      peerDeviceId: Value(peerDeviceId),
      method: Value(method),
      direction: Value(direction),
      status: Value(status),
      changeCount: Value(changeCount),
      conflictCount: Value(conflictCount),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory SyncHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      peerDeviceId: serializer.fromJson<String>(json['peerDeviceId']),
      method: serializer.fromJson<String>(json['method']),
      direction: serializer.fromJson<String>(json['direction']),
      status: serializer.fromJson<String>(json['status']),
      changeCount: serializer.fromJson<int>(json['changeCount']),
      conflictCount: serializer.fromJson<int>(json['conflictCount']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'peerDeviceId': serializer.toJson<String>(peerDeviceId),
      'method': serializer.toJson<String>(method),
      'direction': serializer.toJson<String>(direction),
      'status': serializer.toJson<String>(status),
      'changeCount': serializer.toJson<int>(changeCount),
      'conflictCount': serializer.toJson<int>(conflictCount),
      'errorCode': serializer.toJson<String?>(errorCode),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  SyncHistoryEntry copyWith({
    String? id,
    String? peerDeviceId,
    String? method,
    String? direction,
    String? status,
    int? changeCount,
    int? conflictCount,
    Value<String?> errorCode = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => SyncHistoryEntry(
    id: id ?? this.id,
    peerDeviceId: peerDeviceId ?? this.peerDeviceId,
    method: method ?? this.method,
    direction: direction ?? this.direction,
    status: status ?? this.status,
    changeCount: changeCount ?? this.changeCount,
    conflictCount: conflictCount ?? this.conflictCount,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  SyncHistoryEntry copyWithCompanion(SyncHistoryEntriesCompanion data) {
    return SyncHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      peerDeviceId: data.peerDeviceId.present
          ? data.peerDeviceId.value
          : this.peerDeviceId,
      method: data.method.present ? data.method.value : this.method,
      direction: data.direction.present ? data.direction.value : this.direction,
      status: data.status.present ? data.status.value : this.status,
      changeCount: data.changeCount.present
          ? data.changeCount.value
          : this.changeCount,
      conflictCount: data.conflictCount.present
          ? data.conflictCount.value
          : this.conflictCount,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncHistoryEntry(')
          ..write('id: $id, ')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('method: $method, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('changeCount: $changeCount, ')
          ..write('conflictCount: $conflictCount, ')
          ..write('errorCode: $errorCode, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    peerDeviceId,
    method,
    direction,
    status,
    changeCount,
    conflictCount,
    errorCode,
    startedAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncHistoryEntry &&
          other.id == this.id &&
          other.peerDeviceId == this.peerDeviceId &&
          other.method == this.method &&
          other.direction == this.direction &&
          other.status == this.status &&
          other.changeCount == this.changeCount &&
          other.conflictCount == this.conflictCount &&
          other.errorCode == this.errorCode &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt);
}

class SyncHistoryEntriesCompanion extends UpdateCompanion<SyncHistoryEntry> {
  final Value<String> id;
  final Value<String> peerDeviceId;
  final Value<String> method;
  final Value<String> direction;
  final Value<String> status;
  final Value<int> changeCount;
  final Value<int> conflictCount;
  final Value<String?> errorCode;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const SyncHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.peerDeviceId = const Value.absent(),
    this.method = const Value.absent(),
    this.direction = const Value.absent(),
    this.status = const Value.absent(),
    this.changeCount = const Value.absent(),
    this.conflictCount = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncHistoryEntriesCompanion.insert({
    required String id,
    required String peerDeviceId,
    required String method,
    required String direction,
    required String status,
    this.changeCount = const Value.absent(),
    this.conflictCount = const Value.absent(),
    this.errorCode = const Value.absent(),
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       peerDeviceId = Value(peerDeviceId),
       method = Value(method),
       direction = Value(direction),
       status = Value(status),
       startedAt = Value(startedAt);
  static Insertable<SyncHistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? peerDeviceId,
    Expression<String>? method,
    Expression<String>? direction,
    Expression<String>? status,
    Expression<int>? changeCount,
    Expression<int>? conflictCount,
    Expression<String>? errorCode,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (peerDeviceId != null) 'peer_device_id': peerDeviceId,
      if (method != null) 'method': method,
      if (direction != null) 'direction': direction,
      if (status != null) 'status': status,
      if (changeCount != null) 'change_count': changeCount,
      if (conflictCount != null) 'conflict_count': conflictCount,
      if (errorCode != null) 'error_code': errorCode,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncHistoryEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? peerDeviceId,
    Value<String>? method,
    Value<String>? direction,
    Value<String>? status,
    Value<int>? changeCount,
    Value<int>? conflictCount,
    Value<String?>? errorCode,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return SyncHistoryEntriesCompanion(
      id: id ?? this.id,
      peerDeviceId: peerDeviceId ?? this.peerDeviceId,
      method: method ?? this.method,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      changeCount: changeCount ?? this.changeCount,
      conflictCount: conflictCount ?? this.conflictCount,
      errorCode: errorCode ?? this.errorCode,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (peerDeviceId.present) {
      map['peer_device_id'] = Variable<String>(peerDeviceId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (changeCount.present) {
      map['change_count'] = Variable<int>(changeCount.value);
    }
    if (conflictCount.present) {
      map['conflict_count'] = Variable<int>(conflictCount.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('method: $method, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('changeCount: $changeCount, ')
          ..write('conflictCount: $conflictCount, ')
          ..write('errorCode: $errorCode, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $LedgerEntriesTable ledgerEntries = $LedgerEntriesTable(this);
  late final $TransactionSplitsTable transactionSplits =
      $TransactionSplitsTable(this);
  late final $RecurringTemplatesTable recurringTemplates =
      $RecurringTemplatesTable(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $PlanningItemsTable planningItems = $PlanningItemsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $TrustedDevicesTable trustedDevices = $TrustedDevicesTable(this);
  late final $SyncJournalEntriesTable syncJournalEntries =
      $SyncJournalEntriesTable(this);
  late final $SyncCheckpointsTable syncCheckpoints = $SyncCheckpointsTable(
    this,
  );
  late final $SyncConflictsTable syncConflicts = $SyncConflictsTable(this);
  late final $ProcessedSyncSessionsTable processedSyncSessions =
      $ProcessedSyncSessionsTable(this);
  late final $SyncHistoryEntriesTable syncHistoryEntries =
      $SyncHistoryEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    categories,
    ledgerEntries,
    transactionSplits,
    recurringTemplates,
    loans,
    planningItems,
    appSettings,
    trustedDevices,
    syncJournalEntries,
    syncCheckpoints,
    syncConflicts,
    processedSyncSessions,
    syncHistoryEntries,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String name,
      required String type,
      Value<int> openingBalanceMinor,
      Value<String> currency,
      Value<String?> description,
      Value<bool> included,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<int> openingBalanceMinor,
      Value<String> currency,
      Value<String?> description,
      Value<bool> included,
      Value<String> status,
      Value<int> rowid,
    });

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingBalanceMinor => $composableBuilder(
    column: $table.openingBalanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get included => $composableBuilder(
    column: $table.included,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalanceMinor => $composableBuilder(
    column: $table.openingBalanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get included => $composableBuilder(
    column: $table.included,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get openingBalanceMinor => $composableBuilder(
    column: $table.openingBalanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get included =>
      $composableBuilder(column: $table.included, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> openingBalanceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> included = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                name: name,
                type: type,
                openingBalanceMinor: openingBalanceMinor,
                currency: currency,
                description: description,
                included: included,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String name,
                required String type,
                Value<int> openingBalanceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> included = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                name: name,
                type: type,
                openingBalanceMinor: openingBalanceMinor,
                currency: currency,
                description: description,
                included: included,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String kind,
      Value<String?> parentId,
      required String name,
      Value<int> sortOrder,
      Value<bool> hidden,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> kind,
      Value<String?> parentId,
      Value<String> name,
      Value<int> sortOrder,
      Value<bool> hidden,
      Value<String> status,
      Value<int> rowid,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                parentId: parentId,
                name: name,
                sortOrder: sortOrder,
                hidden: hidden,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String kind,
                Value<String?> parentId = const Value.absent(),
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                parentId: parentId,
                name: name,
                sortOrder: sortOrder,
                hidden: hidden,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$LedgerEntriesTableCreateCompanionBuilder =
    LedgerEntriesCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String kind,
      required DateTime occurredAt,
      required int amountMinor,
      required String accountId,
      Value<String?> destinationAccountId,
      Value<String?> categoryId,
      Value<String> description,
      Value<String?> notes,
      Value<String> tagsJson,
      Value<String> status,
      Value<String?> recurringSeriesId,
      Value<String?> loanPaymentId,
      Value<int?> loanPrincipalMinor,
      Value<int?> loanInterestMinor,
      Value<int> rowid,
    });
typedef $$LedgerEntriesTableUpdateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> kind,
      Value<DateTime> occurredAt,
      Value<int> amountMinor,
      Value<String> accountId,
      Value<String?> destinationAccountId,
      Value<String?> categoryId,
      Value<String> description,
      Value<String?> notes,
      Value<String> tagsJson,
      Value<String> status,
      Value<String?> recurringSeriesId,
      Value<String?> loanPaymentId,
      Value<int?> loanPrincipalMinor,
      Value<int?> loanInterestMinor,
      Value<int> rowid,
    });

class $$LedgerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationAccountId => $composableBuilder(
    column: $table.destinationAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurringSeriesId => $composableBuilder(
    column: $table.recurringSeriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loanPaymentId => $composableBuilder(
    column: $table.loanPaymentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loanPrincipalMinor => $composableBuilder(
    column: $table.loanPrincipalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loanInterestMinor => $composableBuilder(
    column: $table.loanInterestMinor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationAccountId => $composableBuilder(
    column: $table.destinationAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurringSeriesId => $composableBuilder(
    column: $table.recurringSeriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loanPaymentId => $composableBuilder(
    column: $table.loanPaymentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loanPrincipalMinor => $composableBuilder(
    column: $table.loanPrincipalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loanInterestMinor => $composableBuilder(
    column: $table.loanInterestMinor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get destinationAccountId => $composableBuilder(
    column: $table.destinationAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get recurringSeriesId => $composableBuilder(
    column: $table.recurringSeriesId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loanPaymentId => $composableBuilder(
    column: $table.loanPaymentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get loanPrincipalMinor => $composableBuilder(
    column: $table.loanPrincipalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get loanInterestMinor => $composableBuilder(
    column: $table.loanInterestMinor,
    builder: (column) => column,
  );
}

class $$LedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerEntriesTable,
          LedgerEntry,
          $$LedgerEntriesTableFilterComposer,
          $$LedgerEntriesTableOrderingComposer,
          $$LedgerEntriesTableAnnotationComposer,
          $$LedgerEntriesTableCreateCompanionBuilder,
          $$LedgerEntriesTableUpdateCompanionBuilder,
          (
            LedgerEntry,
            BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry>,
          ),
          LedgerEntry,
          PrefetchHooks Function()
        > {
  $$LedgerEntriesTableTableManager(_$AppDatabase db, $LedgerEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> destinationAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> recurringSeriesId = const Value.absent(),
                Value<String?> loanPaymentId = const Value.absent(),
                Value<int?> loanPrincipalMinor = const Value.absent(),
                Value<int?> loanInterestMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                occurredAt: occurredAt,
                amountMinor: amountMinor,
                accountId: accountId,
                destinationAccountId: destinationAccountId,
                categoryId: categoryId,
                description: description,
                notes: notes,
                tagsJson: tagsJson,
                status: status,
                recurringSeriesId: recurringSeriesId,
                loanPaymentId: loanPaymentId,
                loanPrincipalMinor: loanPrincipalMinor,
                loanInterestMinor: loanInterestMinor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String kind,
                required DateTime occurredAt,
                required int amountMinor,
                required String accountId,
                Value<String?> destinationAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> recurringSeriesId = const Value.absent(),
                Value<String?> loanPaymentId = const Value.absent(),
                Value<int?> loanPrincipalMinor = const Value.absent(),
                Value<int?> loanInterestMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                occurredAt: occurredAt,
                amountMinor: amountMinor,
                accountId: accountId,
                destinationAccountId: destinationAccountId,
                categoryId: categoryId,
                description: description,
                notes: notes,
                tagsJson: tagsJson,
                status: status,
                recurringSeriesId: recurringSeriesId,
                loanPaymentId: loanPaymentId,
                loanPrincipalMinor: loanPrincipalMinor,
                loanInterestMinor: loanInterestMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerEntriesTable,
      LedgerEntry,
      $$LedgerEntriesTableFilterComposer,
      $$LedgerEntriesTableOrderingComposer,
      $$LedgerEntriesTableAnnotationComposer,
      $$LedgerEntriesTableCreateCompanionBuilder,
      $$LedgerEntriesTableUpdateCompanionBuilder,
      (
        LedgerEntry,
        BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry>,
      ),
      LedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$TransactionSplitsTableCreateCompanionBuilder =
    TransactionSplitsCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String transactionId,
      required String categoryId,
      required int amountMinor,
      Value<String?> description,
      Value<int> rowid,
    });
typedef $$TransactionSplitsTableUpdateCompanionBuilder =
    TransactionSplitsCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> transactionId,
      Value<String> categoryId,
      Value<int> amountMinor,
      Value<String?> description,
      Value<int> rowid,
    });

class $$TransactionSplitsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTable> {
  $$TransactionSplitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionSplitsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTable> {
  $$TransactionSplitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionSplitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTable> {
  $$TransactionSplitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$TransactionSplitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionSplitsTable,
          TransactionSplit,
          $$TransactionSplitsTableFilterComposer,
          $$TransactionSplitsTableOrderingComposer,
          $$TransactionSplitsTableAnnotationComposer,
          $$TransactionSplitsTableCreateCompanionBuilder,
          $$TransactionSplitsTableUpdateCompanionBuilder,
          (
            TransactionSplit,
            BaseReferences<
              _$AppDatabase,
              $TransactionSplitsTable,
              TransactionSplit
            >,
          ),
          TransactionSplit,
          PrefetchHooks Function()
        > {
  $$TransactionSplitsTableTableManager(
    _$AppDatabase db,
    $TransactionSplitsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionSplitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionSplitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionSplitsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionSplitsCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                transactionId: transactionId,
                categoryId: categoryId,
                amountMinor: amountMinor,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String transactionId,
                required String categoryId,
                required int amountMinor,
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionSplitsCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                transactionId: transactionId,
                categoryId: categoryId,
                amountMinor: amountMinor,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionSplitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionSplitsTable,
      TransactionSplit,
      $$TransactionSplitsTableFilterComposer,
      $$TransactionSplitsTableOrderingComposer,
      $$TransactionSplitsTableAnnotationComposer,
      $$TransactionSplitsTableCreateCompanionBuilder,
      $$TransactionSplitsTableUpdateCompanionBuilder,
      (
        TransactionSplit,
        BaseReferences<
          _$AppDatabase,
          $TransactionSplitsTable,
          TransactionSplit
        >,
      ),
      TransactionSplit,
      PrefetchHooks Function()
    >;
typedef $$RecurringTemplatesTableCreateCompanionBuilder =
    RecurringTemplatesCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String kind,
      required String name,
      required int amountMinor,
      required String accountId,
      Value<String?> categoryId,
      required DateTime startDate,
      Value<DateTime?> endDate,
      required DateTime nextDueDate,
      required String ruleJson,
      Value<String> reminderJson,
      Value<bool> autoCreatePending,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$RecurringTemplatesTableUpdateCompanionBuilder =
    RecurringTemplatesCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<int> amountMinor,
      Value<String> accountId,
      Value<String?> categoryId,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<DateTime> nextDueDate,
      Value<String> ruleJson,
      Value<String> reminderJson,
      Value<bool> autoCreatePending,
      Value<String> status,
      Value<int> rowid,
    });

class $$RecurringTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringTemplatesTable> {
  $$RecurringTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleJson => $composableBuilder(
    column: $table.ruleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderJson => $composableBuilder(
    column: $table.reminderJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoCreatePending => $composableBuilder(
    column: $table.autoCreatePending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecurringTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringTemplatesTable> {
  $$RecurringTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleJson => $composableBuilder(
    column: $table.ruleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderJson => $composableBuilder(
    column: $table.reminderJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoCreatePending => $composableBuilder(
    column: $table.autoCreatePending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecurringTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringTemplatesTable> {
  $$RecurringTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleJson =>
      $composableBuilder(column: $table.ruleJson, builder: (column) => column);

  GeneratedColumn<String> get reminderJson => $composableBuilder(
    column: $table.reminderJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoCreatePending => $composableBuilder(
    column: $table.autoCreatePending,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$RecurringTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringTemplatesTable,
          RecurringTemplate,
          $$RecurringTemplatesTableFilterComposer,
          $$RecurringTemplatesTableOrderingComposer,
          $$RecurringTemplatesTableAnnotationComposer,
          $$RecurringTemplatesTableCreateCompanionBuilder,
          $$RecurringTemplatesTableUpdateCompanionBuilder,
          (
            RecurringTemplate,
            BaseReferences<
              _$AppDatabase,
              $RecurringTemplatesTable,
              RecurringTemplate
            >,
          ),
          RecurringTemplate,
          PrefetchHooks Function()
        > {
  $$RecurringTemplatesTableTableManager(
    _$AppDatabase db,
    $RecurringTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<DateTime> nextDueDate = const Value.absent(),
                Value<String> ruleJson = const Value.absent(),
                Value<String> reminderJson = const Value.absent(),
                Value<bool> autoCreatePending = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecurringTemplatesCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                name: name,
                amountMinor: amountMinor,
                accountId: accountId,
                categoryId: categoryId,
                startDate: startDate,
                endDate: endDate,
                nextDueDate: nextDueDate,
                ruleJson: ruleJson,
                reminderJson: reminderJson,
                autoCreatePending: autoCreatePending,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String kind,
                required String name,
                required int amountMinor,
                required String accountId,
                Value<String?> categoryId = const Value.absent(),
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                required DateTime nextDueDate,
                required String ruleJson,
                Value<String> reminderJson = const Value.absent(),
                Value<bool> autoCreatePending = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecurringTemplatesCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                name: name,
                amountMinor: amountMinor,
                accountId: accountId,
                categoryId: categoryId,
                startDate: startDate,
                endDate: endDate,
                nextDueDate: nextDueDate,
                ruleJson: ruleJson,
                reminderJson: reminderJson,
                autoCreatePending: autoCreatePending,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecurringTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringTemplatesTable,
      RecurringTemplate,
      $$RecurringTemplatesTableFilterComposer,
      $$RecurringTemplatesTableOrderingComposer,
      $$RecurringTemplatesTableAnnotationComposer,
      $$RecurringTemplatesTableCreateCompanionBuilder,
      $$RecurringTemplatesTableUpdateCompanionBuilder,
      (
        RecurringTemplate,
        BaseReferences<
          _$AppDatabase,
          $RecurringTemplatesTable,
          RecurringTemplate
        >,
      ),
      RecurringTemplate,
      PrefetchHooks Function()
    >;
typedef $$LoansTableCreateCompanionBuilder =
    LoansCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String name,
      Value<String> lender,
      required int principalMinor,
      required DateTime startDate,
      required double annualRatePercent,
      required int months,
      required int emiMinor,
      required int dueDay,
      required String interestMethod,
      Value<int> feesMinor,
      required int outstandingMinor,
      Value<String?> notes,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$LoansTableUpdateCompanionBuilder =
    LoansCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> name,
      Value<String> lender,
      Value<int> principalMinor,
      Value<DateTime> startDate,
      Value<double> annualRatePercent,
      Value<int> months,
      Value<int> emiMinor,
      Value<int> dueDay,
      Value<String> interestMethod,
      Value<int> feesMinor,
      Value<int> outstandingMinor,
      Value<String?> notes,
      Value<String> status,
      Value<int> rowid,
    });

class $$LoansTableFilterComposer extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lender => $composableBuilder(
    column: $table.lender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalMinor => $composableBuilder(
    column: $table.principalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get annualRatePercent => $composableBuilder(
    column: $table.annualRatePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get months => $composableBuilder(
    column: $table.months,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emiMinor => $composableBuilder(
    column: $table.emiMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get interestMethod => $composableBuilder(
    column: $table.interestMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feesMinor => $composableBuilder(
    column: $table.feesMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LoansTableOrderingComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lender => $composableBuilder(
    column: $table.lender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalMinor => $composableBuilder(
    column: $table.principalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get annualRatePercent => $composableBuilder(
    column: $table.annualRatePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get months => $composableBuilder(
    column: $table.months,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emiMinor => $composableBuilder(
    column: $table.emiMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interestMethod => $composableBuilder(
    column: $table.interestMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feesMinor => $composableBuilder(
    column: $table.feesMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get lender =>
      $composableBuilder(column: $table.lender, builder: (column) => column);

  GeneratedColumn<int> get principalMinor => $composableBuilder(
    column: $table.principalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<double> get annualRatePercent => $composableBuilder(
    column: $table.annualRatePercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get months =>
      $composableBuilder(column: $table.months, builder: (column) => column);

  GeneratedColumn<int> get emiMinor =>
      $composableBuilder(column: $table.emiMinor, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<String> get interestMethod => $composableBuilder(
    column: $table.interestMethod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feesMinor =>
      $composableBuilder(column: $table.feesMinor, builder: (column) => column);

  GeneratedColumn<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$LoansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoansTable,
          Loan,
          $$LoansTableFilterComposer,
          $$LoansTableOrderingComposer,
          $$LoansTableAnnotationComposer,
          $$LoansTableCreateCompanionBuilder,
          $$LoansTableUpdateCompanionBuilder,
          (Loan, BaseReferences<_$AppDatabase, $LoansTable, Loan>),
          Loan,
          PrefetchHooks Function()
        > {
  $$LoansTableTableManager(_$AppDatabase db, $LoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> lender = const Value.absent(),
                Value<int> principalMinor = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<double> annualRatePercent = const Value.absent(),
                Value<int> months = const Value.absent(),
                Value<int> emiMinor = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<String> interestMethod = const Value.absent(),
                Value<int> feesMinor = const Value.absent(),
                Value<int> outstandingMinor = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoansCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                name: name,
                lender: lender,
                principalMinor: principalMinor,
                startDate: startDate,
                annualRatePercent: annualRatePercent,
                months: months,
                emiMinor: emiMinor,
                dueDay: dueDay,
                interestMethod: interestMethod,
                feesMinor: feesMinor,
                outstandingMinor: outstandingMinor,
                notes: notes,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String name,
                Value<String> lender = const Value.absent(),
                required int principalMinor,
                required DateTime startDate,
                required double annualRatePercent,
                required int months,
                required int emiMinor,
                required int dueDay,
                required String interestMethod,
                Value<int> feesMinor = const Value.absent(),
                required int outstandingMinor,
                Value<String?> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoansCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                name: name,
                lender: lender,
                principalMinor: principalMinor,
                startDate: startDate,
                annualRatePercent: annualRatePercent,
                months: months,
                emiMinor: emiMinor,
                dueDay: dueDay,
                interestMethod: interestMethod,
                feesMinor: feesMinor,
                outstandingMinor: outstandingMinor,
                notes: notes,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LoansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoansTable,
      Loan,
      $$LoansTableFilterComposer,
      $$LoansTableOrderingComposer,
      $$LoansTableAnnotationComposer,
      $$LoansTableCreateCompanionBuilder,
      $$LoansTableUpdateCompanionBuilder,
      (Loan, BaseReferences<_$AppDatabase, $LoansTable, Loan>),
      Loan,
      PrefetchHooks Function()
    >;
typedef $$PlanningItemsTableCreateCompanionBuilder =
    PlanningItemsCompanion Function({
      required String createdByDevice,
      required String modifiedByDevice,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      required String id,
      required String kind,
      required String name,
      required int amountMinor,
      Value<int> savedMinor,
      Value<int> monthlyContributionMinor,
      Value<DateTime?> targetDate,
      Value<String?> categoryId,
      Value<int> rowid,
    });
typedef $$PlanningItemsTableUpdateCompanionBuilder =
    PlanningItemsCompanion Function({
      Value<String> createdByDevice,
      Value<String> modifiedByDevice,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> modifiedAt,
      Value<DateTime?> deletedAt,
      Value<int> syncSchemaVersion,
      Value<String> versionVectorJson,
      Value<String> contentHash,
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<int> amountMinor,
      Value<int> savedMinor,
      Value<int> monthlyContributionMinor,
      Value<DateTime?> targetDate,
      Value<String?> categoryId,
      Value<int> rowid,
    });

class $$PlanningItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanningItemsTable> {
  $$PlanningItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedMinor => $composableBuilder(
    column: $table.savedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyContributionMinor => $composableBuilder(
    column: $table.monthlyContributionMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanningItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanningItemsTable> {
  $$PlanningItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedMinor => $composableBuilder(
    column: $table.savedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyContributionMinor => $composableBuilder(
    column: $table.monthlyContributionMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanningItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanningItemsTable> {
  $$PlanningItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get createdByDevice => $composableBuilder(
    column: $table.createdByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modifiedByDevice => $composableBuilder(
    column: $table.modifiedByDevice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get syncSchemaVersion => $composableBuilder(
    column: $table.syncSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedMinor => $composableBuilder(
    column: $table.savedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyContributionMinor => $composableBuilder(
    column: $table.monthlyContributionMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );
}

class $$PlanningItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanningItemsTable,
          PlanningItem,
          $$PlanningItemsTableFilterComposer,
          $$PlanningItemsTableOrderingComposer,
          $$PlanningItemsTableAnnotationComposer,
          $$PlanningItemsTableCreateCompanionBuilder,
          $$PlanningItemsTableUpdateCompanionBuilder,
          (
            PlanningItem,
            BaseReferences<_$AppDatabase, $PlanningItemsTable, PlanningItem>,
          ),
          PlanningItem,
          PrefetchHooks Function()
        > {
  $$PlanningItemsTableTableManager(_$AppDatabase db, $PlanningItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanningItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanningItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanningItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> createdByDevice = const Value.absent(),
                Value<String> modifiedByDevice = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int> savedMinor = const Value.absent(),
                Value<int> monthlyContributionMinor = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanningItemsCompanion(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                name: name,
                amountMinor: amountMinor,
                savedMinor: savedMinor,
                monthlyContributionMinor: monthlyContributionMinor,
                targetDate: targetDate,
                categoryId: categoryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String createdByDevice,
                required String modifiedByDevice,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> syncSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                required String id,
                required String kind,
                required String name,
                required int amountMinor,
                Value<int> savedMinor = const Value.absent(),
                Value<int> monthlyContributionMinor = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanningItemsCompanion.insert(
                createdByDevice: createdByDevice,
                modifiedByDevice: modifiedByDevice,
                revision: revision,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                deletedAt: deletedAt,
                syncSchemaVersion: syncSchemaVersion,
                versionVectorJson: versionVectorJson,
                contentHash: contentHash,
                id: id,
                kind: kind,
                name: name,
                amountMinor: amountMinor,
                savedMinor: savedMinor,
                monthlyContributionMinor: monthlyContributionMinor,
                targetDate: targetDate,
                categoryId: categoryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanningItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanningItemsTable,
      PlanningItem,
      $$PlanningItemsTableFilterComposer,
      $$PlanningItemsTableOrderingComposer,
      $$PlanningItemsTableAnnotationComposer,
      $$PlanningItemsTableCreateCompanionBuilder,
      $$PlanningItemsTableUpdateCompanionBuilder,
      (
        PlanningItem,
        BaseReferences<_$AppDatabase, $PlanningItemsTable, PlanningItem>,
      ),
      PlanningItem,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$TrustedDevicesTableCreateCompanionBuilder =
    TrustedDevicesCompanion Function({
      required String deviceId,
      required String ledgerId,
      required String displayName,
      required String deviceType,
      required String signingPublicKey,
      required String exchangePublicKey,
      required DateTime pairedAt,
      Value<DateTime?> lastSyncAt,
      Value<String> permissionsJson,
      Value<String> methodsJson,
      Value<String> trustStatus,
      Value<DateTime?> revokedAt,
      Value<int> rowid,
    });
typedef $$TrustedDevicesTableUpdateCompanionBuilder =
    TrustedDevicesCompanion Function({
      Value<String> deviceId,
      Value<String> ledgerId,
      Value<String> displayName,
      Value<String> deviceType,
      Value<String> signingPublicKey,
      Value<String> exchangePublicKey,
      Value<DateTime> pairedAt,
      Value<DateTime?> lastSyncAt,
      Value<String> permissionsJson,
      Value<String> methodsJson,
      Value<String> trustStatus,
      Value<DateTime?> revokedAt,
      Value<int> rowid,
    });

class $$TrustedDevicesTableFilterComposer
    extends Composer<_$AppDatabase, $TrustedDevicesTable> {
  $$TrustedDevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signingPublicKey => $composableBuilder(
    column: $table.signingPublicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exchangePublicKey => $composableBuilder(
    column: $table.exchangePublicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodsJson => $composableBuilder(
    column: $table.methodsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trustStatus => $composableBuilder(
    column: $table.trustStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrustedDevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $TrustedDevicesTable> {
  $$TrustedDevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signingPublicKey => $composableBuilder(
    column: $table.signingPublicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exchangePublicKey => $composableBuilder(
    column: $table.exchangePublicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodsJson => $composableBuilder(
    column: $table.methodsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trustStatus => $composableBuilder(
    column: $table.trustStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrustedDevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrustedDevicesTable> {
  $$TrustedDevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signingPublicKey => $composableBuilder(
    column: $table.signingPublicKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exchangePublicKey => $composableBuilder(
    column: $table.exchangePublicKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pairedAt =>
      $composableBuilder(column: $table.pairedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get methodsJson => $composableBuilder(
    column: $table.methodsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trustStatus => $composableBuilder(
    column: $table.trustStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get revokedAt =>
      $composableBuilder(column: $table.revokedAt, builder: (column) => column);
}

class $$TrustedDevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrustedDevicesTable,
          TrustedDevice,
          $$TrustedDevicesTableFilterComposer,
          $$TrustedDevicesTableOrderingComposer,
          $$TrustedDevicesTableAnnotationComposer,
          $$TrustedDevicesTableCreateCompanionBuilder,
          $$TrustedDevicesTableUpdateCompanionBuilder,
          (
            TrustedDevice,
            BaseReferences<_$AppDatabase, $TrustedDevicesTable, TrustedDevice>,
          ),
          TrustedDevice,
          PrefetchHooks Function()
        > {
  $$TrustedDevicesTableTableManager(
    _$AppDatabase db,
    $TrustedDevicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrustedDevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrustedDevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrustedDevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<String> ledgerId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> deviceType = const Value.absent(),
                Value<String> signingPublicKey = const Value.absent(),
                Value<String> exchangePublicKey = const Value.absent(),
                Value<DateTime> pairedAt = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<String> permissionsJson = const Value.absent(),
                Value<String> methodsJson = const Value.absent(),
                Value<String> trustStatus = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedDevicesCompanion(
                deviceId: deviceId,
                ledgerId: ledgerId,
                displayName: displayName,
                deviceType: deviceType,
                signingPublicKey: signingPublicKey,
                exchangePublicKey: exchangePublicKey,
                pairedAt: pairedAt,
                lastSyncAt: lastSyncAt,
                permissionsJson: permissionsJson,
                methodsJson: methodsJson,
                trustStatus: trustStatus,
                revokedAt: revokedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required String ledgerId,
                required String displayName,
                required String deviceType,
                required String signingPublicKey,
                required String exchangePublicKey,
                required DateTime pairedAt,
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<String> permissionsJson = const Value.absent(),
                Value<String> methodsJson = const Value.absent(),
                Value<String> trustStatus = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedDevicesCompanion.insert(
                deviceId: deviceId,
                ledgerId: ledgerId,
                displayName: displayName,
                deviceType: deviceType,
                signingPublicKey: signingPublicKey,
                exchangePublicKey: exchangePublicKey,
                pairedAt: pairedAt,
                lastSyncAt: lastSyncAt,
                permissionsJson: permissionsJson,
                methodsJson: methodsJson,
                trustStatus: trustStatus,
                revokedAt: revokedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrustedDevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrustedDevicesTable,
      TrustedDevice,
      $$TrustedDevicesTableFilterComposer,
      $$TrustedDevicesTableOrderingComposer,
      $$TrustedDevicesTableAnnotationComposer,
      $$TrustedDevicesTableCreateCompanionBuilder,
      $$TrustedDevicesTableUpdateCompanionBuilder,
      (
        TrustedDevice,
        BaseReferences<_$AppDatabase, $TrustedDevicesTable, TrustedDevice>,
      ),
      TrustedDevice,
      PrefetchHooks Function()
    >;
typedef $$SyncJournalEntriesTableCreateCompanionBuilder =
    SyncJournalEntriesCompanion Function({
      Value<int> id,
      required int localSequence,
      required int lamport,
      required String recordType,
      required String recordId,
      required String operation,
      required int recordSchemaVersion,
      required String versionVectorJson,
      Value<String?> baseHash,
      required String contentHash,
      required String changedFieldsJson,
      required String payloadJson,
      Value<String?> appliedFromDevice,
      required DateTime createdAt,
    });
typedef $$SyncJournalEntriesTableUpdateCompanionBuilder =
    SyncJournalEntriesCompanion Function({
      Value<int> id,
      Value<int> localSequence,
      Value<int> lamport,
      Value<String> recordType,
      Value<String> recordId,
      Value<String> operation,
      Value<int> recordSchemaVersion,
      Value<String> versionVectorJson,
      Value<String?> baseHash,
      Value<String> contentHash,
      Value<String> changedFieldsJson,
      Value<String> payloadJson,
      Value<String?> appliedFromDevice,
      Value<DateTime> createdAt,
    });

class $$SyncJournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncJournalEntriesTable> {
  $$SyncJournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localSequence => $composableBuilder(
    column: $table.localSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lamport => $composableBuilder(
    column: $table.lamport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordSchemaVersion => $composableBuilder(
    column: $table.recordSchemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseHash => $composableBuilder(
    column: $table.baseHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedFieldsJson => $composableBuilder(
    column: $table.changedFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appliedFromDevice => $composableBuilder(
    column: $table.appliedFromDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncJournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncJournalEntriesTable> {
  $$SyncJournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localSequence => $composableBuilder(
    column: $table.localSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lamport => $composableBuilder(
    column: $table.lamport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordSchemaVersion => $composableBuilder(
    column: $table.recordSchemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseHash => $composableBuilder(
    column: $table.baseHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedFieldsJson => $composableBuilder(
    column: $table.changedFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliedFromDevice => $composableBuilder(
    column: $table.appliedFromDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncJournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncJournalEntriesTable> {
  $$SyncJournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get localSequence => $composableBuilder(
    column: $table.localSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lamport =>
      $composableBuilder(column: $table.lamport, builder: (column) => column);

  GeneratedColumn<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<int> get recordSchemaVersion => $composableBuilder(
    column: $table.recordSchemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionVectorJson => $composableBuilder(
    column: $table.versionVectorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baseHash =>
      $composableBuilder(column: $table.baseHash, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get changedFieldsJson => $composableBuilder(
    column: $table.changedFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appliedFromDevice => $composableBuilder(
    column: $table.appliedFromDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncJournalEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncJournalEntriesTable,
          SyncJournalEntry,
          $$SyncJournalEntriesTableFilterComposer,
          $$SyncJournalEntriesTableOrderingComposer,
          $$SyncJournalEntriesTableAnnotationComposer,
          $$SyncJournalEntriesTableCreateCompanionBuilder,
          $$SyncJournalEntriesTableUpdateCompanionBuilder,
          (
            SyncJournalEntry,
            BaseReferences<
              _$AppDatabase,
              $SyncJournalEntriesTable,
              SyncJournalEntry
            >,
          ),
          SyncJournalEntry,
          PrefetchHooks Function()
        > {
  $$SyncJournalEntriesTableTableManager(
    _$AppDatabase db,
    $SyncJournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncJournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncJournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncJournalEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> localSequence = const Value.absent(),
                Value<int> lamport = const Value.absent(),
                Value<String> recordType = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<int> recordSchemaVersion = const Value.absent(),
                Value<String> versionVectorJson = const Value.absent(),
                Value<String?> baseHash = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> changedFieldsJson = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String?> appliedFromDevice = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncJournalEntriesCompanion(
                id: id,
                localSequence: localSequence,
                lamport: lamport,
                recordType: recordType,
                recordId: recordId,
                operation: operation,
                recordSchemaVersion: recordSchemaVersion,
                versionVectorJson: versionVectorJson,
                baseHash: baseHash,
                contentHash: contentHash,
                changedFieldsJson: changedFieldsJson,
                payloadJson: payloadJson,
                appliedFromDevice: appliedFromDevice,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int localSequence,
                required int lamport,
                required String recordType,
                required String recordId,
                required String operation,
                required int recordSchemaVersion,
                required String versionVectorJson,
                Value<String?> baseHash = const Value.absent(),
                required String contentHash,
                required String changedFieldsJson,
                required String payloadJson,
                Value<String?> appliedFromDevice = const Value.absent(),
                required DateTime createdAt,
              }) => SyncJournalEntriesCompanion.insert(
                id: id,
                localSequence: localSequence,
                lamport: lamport,
                recordType: recordType,
                recordId: recordId,
                operation: operation,
                recordSchemaVersion: recordSchemaVersion,
                versionVectorJson: versionVectorJson,
                baseHash: baseHash,
                contentHash: contentHash,
                changedFieldsJson: changedFieldsJson,
                payloadJson: payloadJson,
                appliedFromDevice: appliedFromDevice,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncJournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncJournalEntriesTable,
      SyncJournalEntry,
      $$SyncJournalEntriesTableFilterComposer,
      $$SyncJournalEntriesTableOrderingComposer,
      $$SyncJournalEntriesTableAnnotationComposer,
      $$SyncJournalEntriesTableCreateCompanionBuilder,
      $$SyncJournalEntriesTableUpdateCompanionBuilder,
      (
        SyncJournalEntry,
        BaseReferences<
          _$AppDatabase,
          $SyncJournalEntriesTable,
          SyncJournalEntry
        >,
      ),
      SyncJournalEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncCheckpointsTableCreateCompanionBuilder =
    SyncCheckpointsCompanion Function({
      required String peerDeviceId,
      Value<int> localSequence,
      Value<int> remoteSequence,
      Value<int> remoteLamport,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SyncCheckpointsTableUpdateCompanionBuilder =
    SyncCheckpointsCompanion Function({
      Value<String> peerDeviceId,
      Value<int> localSequence,
      Value<int> remoteSequence,
      Value<int> remoteLamport,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SyncCheckpointsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localSequence => $composableBuilder(
    column: $table.localSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteSequence => $composableBuilder(
    column: $table.remoteSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteLamport => $composableBuilder(
    column: $table.remoteLamport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCheckpointsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localSequence => $composableBuilder(
    column: $table.localSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteSequence => $composableBuilder(
    column: $table.remoteSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteLamport => $composableBuilder(
    column: $table.remoteLamport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCheckpointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localSequence => $composableBuilder(
    column: $table.localSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteSequence => $composableBuilder(
    column: $table.remoteSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteLamport => $composableBuilder(
    column: $table.remoteLamport,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncCheckpointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCheckpointsTable,
          SyncCheckpoint,
          $$SyncCheckpointsTableFilterComposer,
          $$SyncCheckpointsTableOrderingComposer,
          $$SyncCheckpointsTableAnnotationComposer,
          $$SyncCheckpointsTableCreateCompanionBuilder,
          $$SyncCheckpointsTableUpdateCompanionBuilder,
          (
            SyncCheckpoint,
            BaseReferences<
              _$AppDatabase,
              $SyncCheckpointsTable,
              SyncCheckpoint
            >,
          ),
          SyncCheckpoint,
          PrefetchHooks Function()
        > {
  $$SyncCheckpointsTableTableManager(
    _$AppDatabase db,
    $SyncCheckpointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCheckpointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCheckpointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCheckpointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> peerDeviceId = const Value.absent(),
                Value<int> localSequence = const Value.absent(),
                Value<int> remoteSequence = const Value.absent(),
                Value<int> remoteLamport = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCheckpointsCompanion(
                peerDeviceId: peerDeviceId,
                localSequence: localSequence,
                remoteSequence: remoteSequence,
                remoteLamport: remoteLamport,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String peerDeviceId,
                Value<int> localSequence = const Value.absent(),
                Value<int> remoteSequence = const Value.absent(),
                Value<int> remoteLamport = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncCheckpointsCompanion.insert(
                peerDeviceId: peerDeviceId,
                localSequence: localSequence,
                remoteSequence: remoteSequence,
                remoteLamport: remoteLamport,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCheckpointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCheckpointsTable,
      SyncCheckpoint,
      $$SyncCheckpointsTableFilterComposer,
      $$SyncCheckpointsTableOrderingComposer,
      $$SyncCheckpointsTableAnnotationComposer,
      $$SyncCheckpointsTableCreateCompanionBuilder,
      $$SyncCheckpointsTableUpdateCompanionBuilder,
      (
        SyncCheckpoint,
        BaseReferences<_$AppDatabase, $SyncCheckpointsTable, SyncCheckpoint>,
      ),
      SyncCheckpoint,
      PrefetchHooks Function()
    >;
typedef $$SyncConflictsTableCreateCompanionBuilder =
    SyncConflictsCompanion Function({
      required String id,
      required String peerDeviceId,
      required String recordType,
      required String recordId,
      Value<String?> basePayloadJson,
      required String localPayloadJson,
      required String remotePayloadJson,
      required String differingFieldsJson,
      Value<String> status,
      required DateTime createdAt,
      Value<DateTime?> resolvedAt,
      Value<int> rowid,
    });
typedef $$SyncConflictsTableUpdateCompanionBuilder =
    SyncConflictsCompanion Function({
      Value<String> id,
      Value<String> peerDeviceId,
      Value<String> recordType,
      Value<String> recordId,
      Value<String?> basePayloadJson,
      Value<String> localPayloadJson,
      Value<String> remotePayloadJson,
      Value<String> differingFieldsJson,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime?> resolvedAt,
      Value<int> rowid,
    });

class $$SyncConflictsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basePayloadJson => $composableBuilder(
    column: $table.basePayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPayloadJson => $composableBuilder(
    column: $table.localPayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remotePayloadJson => $composableBuilder(
    column: $table.remotePayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get differingFieldsJson => $composableBuilder(
    column: $table.differingFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncConflictsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basePayloadJson => $composableBuilder(
    column: $table.basePayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPayloadJson => $composableBuilder(
    column: $table.localPayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remotePayloadJson => $composableBuilder(
    column: $table.remotePayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get differingFieldsJson => $composableBuilder(
    column: $table.differingFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncConflictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get basePayloadJson => $composableBuilder(
    column: $table.basePayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPayloadJson => $composableBuilder(
    column: $table.localPayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remotePayloadJson => $composableBuilder(
    column: $table.remotePayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get differingFieldsJson => $composableBuilder(
    column: $table.differingFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );
}

class $$SyncConflictsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncConflictsTable,
          SyncConflict,
          $$SyncConflictsTableFilterComposer,
          $$SyncConflictsTableOrderingComposer,
          $$SyncConflictsTableAnnotationComposer,
          $$SyncConflictsTableCreateCompanionBuilder,
          $$SyncConflictsTableUpdateCompanionBuilder,
          (
            SyncConflict,
            BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflict>,
          ),
          SyncConflict,
          PrefetchHooks Function()
        > {
  $$SyncConflictsTableTableManager(_$AppDatabase db, $SyncConflictsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> peerDeviceId = const Value.absent(),
                Value<String> recordType = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String?> basePayloadJson = const Value.absent(),
                Value<String> localPayloadJson = const Value.absent(),
                Value<String> remotePayloadJson = const Value.absent(),
                Value<String> differingFieldsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncConflictsCompanion(
                id: id,
                peerDeviceId: peerDeviceId,
                recordType: recordType,
                recordId: recordId,
                basePayloadJson: basePayloadJson,
                localPayloadJson: localPayloadJson,
                remotePayloadJson: remotePayloadJson,
                differingFieldsJson: differingFieldsJson,
                status: status,
                createdAt: createdAt,
                resolvedAt: resolvedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String peerDeviceId,
                required String recordType,
                required String recordId,
                Value<String?> basePayloadJson = const Value.absent(),
                required String localPayloadJson,
                required String remotePayloadJson,
                required String differingFieldsJson,
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncConflictsCompanion.insert(
                id: id,
                peerDeviceId: peerDeviceId,
                recordType: recordType,
                recordId: recordId,
                basePayloadJson: basePayloadJson,
                localPayloadJson: localPayloadJson,
                remotePayloadJson: remotePayloadJson,
                differingFieldsJson: differingFieldsJson,
                status: status,
                createdAt: createdAt,
                resolvedAt: resolvedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncConflictsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncConflictsTable,
      SyncConflict,
      $$SyncConflictsTableFilterComposer,
      $$SyncConflictsTableOrderingComposer,
      $$SyncConflictsTableAnnotationComposer,
      $$SyncConflictsTableCreateCompanionBuilder,
      $$SyncConflictsTableUpdateCompanionBuilder,
      (
        SyncConflict,
        BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflict>,
      ),
      SyncConflict,
      PrefetchHooks Function()
    >;
typedef $$ProcessedSyncSessionsTableCreateCompanionBuilder =
    ProcessedSyncSessionsCompanion Function({
      required String sessionId,
      required String sourceDeviceId,
      required DateTime processedAt,
      Value<int> rowid,
    });
typedef $$ProcessedSyncSessionsTableUpdateCompanionBuilder =
    ProcessedSyncSessionsCompanion Function({
      Value<String> sessionId,
      Value<String> sourceDeviceId,
      Value<DateTime> processedAt,
      Value<int> rowid,
    });

class $$ProcessedSyncSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ProcessedSyncSessionsTable> {
  $$ProcessedSyncSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDeviceId => $composableBuilder(
    column: $table.sourceDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProcessedSyncSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProcessedSyncSessionsTable> {
  $$ProcessedSyncSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDeviceId => $composableBuilder(
    column: $table.sourceDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProcessedSyncSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProcessedSyncSessionsTable> {
  $$ProcessedSyncSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get sourceDeviceId => $composableBuilder(
    column: $table.sourceDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => column,
  );
}

class $$ProcessedSyncSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProcessedSyncSessionsTable,
          ProcessedSyncSession,
          $$ProcessedSyncSessionsTableFilterComposer,
          $$ProcessedSyncSessionsTableOrderingComposer,
          $$ProcessedSyncSessionsTableAnnotationComposer,
          $$ProcessedSyncSessionsTableCreateCompanionBuilder,
          $$ProcessedSyncSessionsTableUpdateCompanionBuilder,
          (
            ProcessedSyncSession,
            BaseReferences<
              _$AppDatabase,
              $ProcessedSyncSessionsTable,
              ProcessedSyncSession
            >,
          ),
          ProcessedSyncSession,
          PrefetchHooks Function()
        > {
  $$ProcessedSyncSessionsTableTableManager(
    _$AppDatabase db,
    $ProcessedSyncSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProcessedSyncSessionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProcessedSyncSessionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProcessedSyncSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> sourceDeviceId = const Value.absent(),
                Value<DateTime> processedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProcessedSyncSessionsCompanion(
                sessionId: sessionId,
                sourceDeviceId: sourceDeviceId,
                processedAt: processedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String sourceDeviceId,
                required DateTime processedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProcessedSyncSessionsCompanion.insert(
                sessionId: sessionId,
                sourceDeviceId: sourceDeviceId,
                processedAt: processedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProcessedSyncSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProcessedSyncSessionsTable,
      ProcessedSyncSession,
      $$ProcessedSyncSessionsTableFilterComposer,
      $$ProcessedSyncSessionsTableOrderingComposer,
      $$ProcessedSyncSessionsTableAnnotationComposer,
      $$ProcessedSyncSessionsTableCreateCompanionBuilder,
      $$ProcessedSyncSessionsTableUpdateCompanionBuilder,
      (
        ProcessedSyncSession,
        BaseReferences<
          _$AppDatabase,
          $ProcessedSyncSessionsTable,
          ProcessedSyncSession
        >,
      ),
      ProcessedSyncSession,
      PrefetchHooks Function()
    >;
typedef $$SyncHistoryEntriesTableCreateCompanionBuilder =
    SyncHistoryEntriesCompanion Function({
      required String id,
      required String peerDeviceId,
      required String method,
      required String direction,
      required String status,
      Value<int> changeCount,
      Value<int> conflictCount,
      Value<String?> errorCode,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$SyncHistoryEntriesTableUpdateCompanionBuilder =
    SyncHistoryEntriesCompanion Function({
      Value<String> id,
      Value<String> peerDeviceId,
      Value<String> method,
      Value<String> direction,
      Value<String> status,
      Value<int> changeCount,
      Value<int> conflictCount,
      Value<String?> errorCode,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$SyncHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncHistoryEntriesTable> {
  $$SyncHistoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeCount => $composableBuilder(
    column: $table.changeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get conflictCount => $composableBuilder(
    column: $table.conflictCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncHistoryEntriesTable> {
  $$SyncHistoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeCount => $composableBuilder(
    column: $table.changeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get conflictCount => $composableBuilder(
    column: $table.conflictCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncHistoryEntriesTable> {
  $$SyncHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get changeCount => $composableBuilder(
    column: $table.changeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get conflictCount => $composableBuilder(
    column: $table.conflictCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$SyncHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncHistoryEntriesTable,
          SyncHistoryEntry,
          $$SyncHistoryEntriesTableFilterComposer,
          $$SyncHistoryEntriesTableOrderingComposer,
          $$SyncHistoryEntriesTableAnnotationComposer,
          $$SyncHistoryEntriesTableCreateCompanionBuilder,
          $$SyncHistoryEntriesTableUpdateCompanionBuilder,
          (
            SyncHistoryEntry,
            BaseReferences<
              _$AppDatabase,
              $SyncHistoryEntriesTable,
              SyncHistoryEntry
            >,
          ),
          SyncHistoryEntry,
          PrefetchHooks Function()
        > {
  $$SyncHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $SyncHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncHistoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> peerDeviceId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> changeCount = const Value.absent(),
                Value<int> conflictCount = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncHistoryEntriesCompanion(
                id: id,
                peerDeviceId: peerDeviceId,
                method: method,
                direction: direction,
                status: status,
                changeCount: changeCount,
                conflictCount: conflictCount,
                errorCode: errorCode,
                startedAt: startedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String peerDeviceId,
                required String method,
                required String direction,
                required String status,
                Value<int> changeCount = const Value.absent(),
                Value<int> conflictCount = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncHistoryEntriesCompanion.insert(
                id: id,
                peerDeviceId: peerDeviceId,
                method: method,
                direction: direction,
                status: status,
                changeCount: changeCount,
                conflictCount: conflictCount,
                errorCode: errorCode,
                startedAt: startedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncHistoryEntriesTable,
      SyncHistoryEntry,
      $$SyncHistoryEntriesTableFilterComposer,
      $$SyncHistoryEntriesTableOrderingComposer,
      $$SyncHistoryEntriesTableAnnotationComposer,
      $$SyncHistoryEntriesTableCreateCompanionBuilder,
      $$SyncHistoryEntriesTableUpdateCompanionBuilder,
      (
        SyncHistoryEntry,
        BaseReferences<
          _$AppDatabase,
          $SyncHistoryEntriesTable,
          SyncHistoryEntry
        >,
      ),
      SyncHistoryEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$LedgerEntriesTableTableManager get ledgerEntries =>
      $$LedgerEntriesTableTableManager(_db, _db.ledgerEntries);
  $$TransactionSplitsTableTableManager get transactionSplits =>
      $$TransactionSplitsTableTableManager(_db, _db.transactionSplits);
  $$RecurringTemplatesTableTableManager get recurringTemplates =>
      $$RecurringTemplatesTableTableManager(_db, _db.recurringTemplates);
  $$LoansTableTableManager get loans =>
      $$LoansTableTableManager(_db, _db.loans);
  $$PlanningItemsTableTableManager get planningItems =>
      $$PlanningItemsTableTableManager(_db, _db.planningItems);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$TrustedDevicesTableTableManager get trustedDevices =>
      $$TrustedDevicesTableTableManager(_db, _db.trustedDevices);
  $$SyncJournalEntriesTableTableManager get syncJournalEntries =>
      $$SyncJournalEntriesTableTableManager(_db, _db.syncJournalEntries);
  $$SyncCheckpointsTableTableManager get syncCheckpoints =>
      $$SyncCheckpointsTableTableManager(_db, _db.syncCheckpoints);
  $$SyncConflictsTableTableManager get syncConflicts =>
      $$SyncConflictsTableTableManager(_db, _db.syncConflicts);
  $$ProcessedSyncSessionsTableTableManager get processedSyncSessions =>
      $$ProcessedSyncSessionsTableTableManager(_db, _db.processedSyncSessions);
  $$SyncHistoryEntriesTableTableManager get syncHistoryEntries =>
      $$SyncHistoryEntriesTableTableManager(_db, _db.syncHistoryEntries);
}
