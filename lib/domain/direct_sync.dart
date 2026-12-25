import 'dart:convert';
import 'dart:typed_data';

final class SyncEnvelope {
  const SyncEnvelope({
    required this.protocolVersion,
    required this.sourceDeviceId,
    required this.createdAt,
    required this.payload,
    required this.signature,
  });

  final int protocolVersion;
  final String sourceDeviceId;
  final DateTime createdAt;
  final Uint8List payload;
  final Uint8List signature;

  Map<String, Object?> toJson() => {
    'protocolVersion': protocolVersion,
    'sourceDeviceId': sourceDeviceId,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'payload': base64Encode(payload),
    'signature': base64Encode(signature),
  };
}

final class NearbyPeer {
  const NearbyPeer({
    required this.id,
    required this.displayName,
    required this.address,
  });

  final String id;
  final String displayName;
  final String address;
}

/// Platform-neutral boundary for future same-Wi-Fi/hotspot transports.
///
/// Implementations must mutually authenticate paired devices and encrypt every
/// envelope. No discovery or transfer may contact an internet service.
abstract interface class DirectSyncTransport {
  Stream<List<NearbyPeer>> discover();
  Future<void> send(NearbyPeer peer, SyncEnvelope envelope);
  Stream<SyncEnvelope> receive();
  Future<void> close();
}
