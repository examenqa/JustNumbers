import 'dart:convert';

enum VectorRelation { equal, dominates, dominated, concurrent }

final class VersionVector {
  const VersionVector(this.values);

  final Map<String, int> values;

  factory VersionVector.empty() => const VersionVector({});

  factory VersionVector.fromJson(Object? value) {
    if (value == null) return VersionVector.empty();
    final map = value is String ? jsonDecode(value) as Map : value as Map;
    return VersionVector(
      map.map((key, item) => MapEntry(key.toString(), (item as num).toInt())),
    );
  }

  VersionVector increment(String deviceId) =>
      VersionVector({...values, deviceId: (values[deviceId] ?? 0) + 1});

  VersionVector merge(VersionVector other) {
    final merged = <String, int>{...values};
    for (final entry in other.values.entries) {
      if (entry.value > (merged[entry.key] ?? 0)) {
        merged[entry.key] = entry.value;
      }
    }
    return VersionVector(merged);
  }

  VectorRelation compare(VersionVector other) {
    var greater = false;
    var less = false;
    for (final key in {...values.keys, ...other.values.keys}) {
      final mine = values[key] ?? 0;
      final theirs = other.values[key] ?? 0;
      greater |= mine > theirs;
      less |= mine < theirs;
    }
    if (greater && less) return VectorRelation.concurrent;
    if (greater) return VectorRelation.dominates;
    if (less) return VectorRelation.dominated;
    return VectorRelation.equal;
  }

  Map<String, int> toJson() => Map.fromEntries(
    values.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );

  String encode() => jsonEncode(toJson());
}

final class SyncChange {
  const SyncChange({
    required this.sequence,
    required this.lamport,
    required this.recordType,
    required this.recordId,
    required this.operation,
    required this.schemaVersion,
    required this.vector,
    required this.baseHash,
    required this.contentHash,
    required this.changedFields,
    required this.payload,
  });

  final int sequence;
  final int lamport;
  final String recordType;
  final String recordId;
  final String operation;
  final int schemaVersion;
  final VersionVector vector;
  final String? baseHash;
  final String contentHash;
  final Set<String> changedFields;
  final Map<String, Object?> payload;

  factory SyncChange.fromJson(Map<String, dynamic> json) => SyncChange(
    sequence: (json['sequence'] as num).toInt(),
    lamport: (json['lamport'] as num).toInt(),
    recordType: json['recordType'] as String,
    recordId: json['recordId'] as String,
    operation: json['operation'] as String,
    schemaVersion: (json['schemaVersion'] as num).toInt(),
    vector: VersionVector.fromJson(json['vector']),
    baseHash: json['baseHash'] as String?,
    contentHash: json['contentHash'] as String,
    changedFields: (json['changedFields'] as List<dynamic>)
        .map((value) => value as String)
        .toSet(),
    payload: Map<String, Object?>.from(json['payload'] as Map),
  );

  Map<String, Object?> toJson() => {
    'sequence': sequence,
    'lamport': lamport,
    'recordType': recordType,
    'recordId': recordId,
    'operation': operation,
    'schemaVersion': schemaVersion,
    'vector': vector.toJson(),
    'baseHash': baseHash,
    'contentHash': contentHash,
    'changedFields': changedFields.toList()..sort(),
    'payload': payload,
  };
}

final class SyncBatch {
  const SyncBatch({
    required this.protocolVersion,
    required this.schemaVersion,
    required this.ledgerId,
    required this.sourceDeviceId,
    required this.destinationDeviceId,
    required this.checkpoint,
    required this.acknowledgedRemoteSequence,
    required this.maxSequence,
    required this.changes,
  });

  final int protocolVersion;
  final int schemaVersion;
  final String ledgerId;
  final String sourceDeviceId;
  final String destinationDeviceId;
  final int checkpoint;
  final int acknowledgedRemoteSequence;
  final int maxSequence;
  final List<SyncChange> changes;

  factory SyncBatch.fromJson(Map<String, dynamic> json) => SyncBatch(
    protocolVersion: (json['protocolVersion'] as num).toInt(),
    schemaVersion: (json['schemaVersion'] as num).toInt(),
    ledgerId: json['ledgerId'] as String,
    sourceDeviceId: json['sourceDeviceId'] as String,
    destinationDeviceId: json['destinationDeviceId'] as String,
    checkpoint: (json['checkpoint'] as num).toInt(),
    acknowledgedRemoteSequence:
        (json['acknowledgedRemoteSequence'] as num?)?.toInt() ?? 0,
    maxSequence: (json['maxSequence'] as num).toInt(),
    changes: (json['changes'] as List<dynamic>)
        .map(
          (value) =>
              SyncChange.fromJson(Map<String, dynamic>.from(value as Map)),
        )
        .toList(),
  );

  Map<String, Object?> toJson() => {
    'protocolVersion': protocolVersion,
    'schemaVersion': schemaVersion,
    'ledgerId': ledgerId,
    'sourceDeviceId': sourceDeviceId,
    'destinationDeviceId': destinationDeviceId,
    'checkpoint': checkpoint,
    'acknowledgedRemoteSequence': acknowledgedRemoteSequence,
    'maxSequence': maxSequence,
    'changes': changes.map((value) => value.toJson()).toList(),
  };
}

final class TrustedPeerKeys {
  const TrustedPeerKeys({
    required this.deviceId,
    required this.ledgerId,
    required this.signingPublicKey,
    required this.exchangePublicKey,
    this.revoked = false,
  });

  final String deviceId;
  final String ledgerId;
  final List<int> signingPublicKey;
  final List<int> exchangePublicKey;
  final bool revoked;
}

Object? canonicalize(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return {for (final key in keys) key: canonicalize(value[key])};
  }
  if (value is List) return value.map(canonicalize).toList();
  return value;
}

String canonicalJson(Object? value) => jsonEncode(canonicalize(value));
