import 'dart:convert';
import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'models.dart';
import '../security/device_secret_storage.dart';

abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

final class OsSecretStore implements SecretStore {
  const OsSecretStore([this.storage = deviceSecretStorage]);

  final FlutterSecureStorage storage;

  @override
  Future<String?> read(String key) => storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);
}

final class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class DeviceIdentity {
  const DeviceIdentity({
    required this.deviceId,
    required this.signingKeyPair,
    required this.exchangeKeyPair,
  });

  final String deviceId;
  final SimpleKeyPairData signingKeyPair;
  final SimpleKeyPairData exchangeKeyPair;

  Future<List<int>> get signingPublicKey async =>
      (await signingKeyPair.extractPublicKey()).bytes;

  Future<List<int>> get exchangePublicKey async =>
      (await exchangeKeyPair.extractPublicKey()).bytes;
}

final class DeviceIdentityStore {
  const DeviceIdentityStore(this.store);

  final SecretStore store;

  static const _signPrivate = 'sync.ed25519.private';
  static const _signPublic = 'sync.ed25519.public';
  static const _exchangePrivate = 'sync.x25519.private';
  static const _exchangePublic = 'sync.x25519.public';
  static final Map<SecretStore, Future<void>> _pending = {};

  Future<DeviceIdentity> loadOrCreate(String deviceId) async {
    final previous = _pending[store] ?? Future<void>.value();
    final done = Completer<void>();
    _pending[store] = done.future;
    await previous;
    try {
      return await _loadOrCreate(deviceId);
    } finally {
      done.complete();
      if (identical(_pending[store], done.future)) _pending.remove(store);
    }
  }

  Future<DeviceIdentity> _loadOrCreate(String deviceId) async {
    final signPrivate = await store.read(_signPrivate);
    final signPublic = await store.read(_signPublic);
    final exchangePrivate = await store.read(_exchangePrivate);
    final exchangePublic = await store.read(_exchangePublic);
    if (signPrivate != null &&
        signPublic != null &&
        exchangePrivate != null &&
        exchangePublic != null) {
      return DeviceIdentity(
        deviceId: deviceId,
        signingKeyPair: SimpleKeyPairData(
          base64Decode(signPrivate),
          publicKey: SimplePublicKey(
            base64Decode(signPublic),
            type: KeyPairType.ed25519,
          ),
          type: KeyPairType.ed25519,
        ),
        exchangeKeyPair: SimpleKeyPairData(
          base64Decode(exchangePrivate),
          publicKey: SimplePublicKey(
            base64Decode(exchangePublic),
            type: KeyPairType.x25519,
          ),
          type: KeyPairType.x25519,
        ),
      );
    }

    final signing = await Ed25519().newKeyPair();
    final exchange = await X25519().newKeyPair();
    final signingData = await signing.extract();
    final exchangeData = await exchange.extract();
    final signingPublic = await signing.extractPublicKey();
    final exchangePublicKey = await exchange.extractPublicKey();
    await store.write(_signPrivate, base64Encode(signingData.bytes));
    await store.write(_signPublic, base64Encode(signingPublic.bytes));
    await store.write(_exchangePrivate, base64Encode(exchangeData.bytes));
    await store.write(_exchangePublic, base64Encode(exchangePublicKey.bytes));
    return DeviceIdentity(
      deviceId: deviceId,
      signingKeyPair: signingData,
      exchangeKeyPair: exchangeData,
    );
  }
}

final class PairingOffer {
  const PairingOffer({
    required this.protocolVersion,
    required this.ledgerId,
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    required this.host,
    required this.port,
    required this.expiresAt,
    required this.nonce,
    required this.signingPublicKey,
    required this.exchangePublicKey,
    required this.ephemeralPublicKey,
    this.alternateHosts = const [],
  });

  /// Other addresses of the same device, tried in order when [host] fails.
  final List<String> alternateHosts;
  final int protocolVersion;
  final String ledgerId;
  final String deviceId;
  final String deviceName;
  final String deviceType;
  final String host;
  final int port;
  final DateTime expiresAt;
  final List<int> nonce;
  final List<int> signingPublicKey;
  final List<int> exchangePublicKey;
  final List<int> ephemeralPublicKey;

  static const maxAlternateHosts = 3;

  Map<String, Object?> toJson() => {
    'kind': 'justnumbers-pair-v1',
    'protocolVersion': protocolVersion,
    'confirmationVersion': 2,
    'ledgerId': ledgerId,
    'deviceId': deviceId,
    'deviceName': deviceName,
    'deviceType': deviceType,
    'host': host,
    if (alternateHosts.isNotEmpty) 'alternateHosts': alternateHosts,
    'port': port,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'nonce': base64Encode(nonce),
    'signingPublicKey': base64Encode(signingPublicKey),
    'exchangePublicKey': base64Encode(exchangePublicKey),
    'ephemeralPublicKey': base64Encode(ephemeralPublicKey),
  };

  String encode() => canonicalJson(toJson());

  factory PairingOffer.decode(String input, {DateTime? now}) {
    if (utf8.encode(input).length > 16384) {
      throw const FormatException('Pairing code is too large.');
    }
    final json = jsonDecode(input);
    if (json is! Map<String, dynamic> ||
        json['kind'] != 'justnumbers-pair-v1' ||
        json['protocolVersion'] != 1 ||
        json['confirmationVersion'] != 2) {
      throw const FormatException('Invalid pairing QR data.');
    }
    final expires = DateTime.parse(json['expiresAt'] as String);
    if (!expires.isAfter((now ?? DateTime.now()).toUtc()) ||
        expires.difference((now ?? DateTime.now()).toUtc()) >
            const Duration(minutes: 3)) {
      throw const FormatException('This pairing QR code has expired.');
    }
    final offer = PairingOffer(
      protocolVersion: 1,
      ledgerId: json['ledgerId'] as String,
      deviceId: json['deviceId'] as String,
      deviceName: json['deviceName'] as String,
      deviceType: json['deviceType'] as String,
      host: json['host'] as String,
      port: (json['port'] as num).toInt(),
      expiresAt: expires,
      nonce: base64Decode(json['nonce'] as String),
      signingPublicKey: base64Decode(json['signingPublicKey'] as String),
      exchangePublicKey: base64Decode(json['exchangePublicKey'] as String),
      ephemeralPublicKey: base64Decode(json['ephemeralPublicKey'] as String),
      alternateHosts: List<String>.unmodifiable(
        json['alternateHosts'] as List? ?? const [],
      ),
    );
    if (offer.ledgerId.isEmpty ||
        offer.alternateHosts.length > maxAlternateHosts ||
        offer.deviceId.isEmpty ||
        offer.port < 1 ||
        offer.port > 65535 ||
        offer.nonce.length < 12 ||
        offer.signingPublicKey.length != 32 ||
        offer.exchangePublicKey.length != 32 ||
        offer.ephemeralPublicKey.length != 32) {
      throw const FormatException('Invalid pairing QR fields.');
    }
    return offer;
  }
}

final class PendingPairingOffer {
  const PendingPairingOffer(this.offer, this.ephemeralKeyPair);

  final PairingOffer offer;
  final SimpleKeyPair ephemeralKeyPair;
}

abstract final class SyncCryptography {
  static final _signing = Ed25519();
  static final _exchange = X25519();
  static final _kdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  static final _cipher = AesGcm.with256bits();

  static Future<PendingPairingOffer> createPairingOffer({
    required DeviceIdentity identity,
    required String ledgerId,
    required String deviceName,
    required String deviceType,
    required String host,
    List<String> alternateHosts = const [],
    required int port,
    DateTime? now,
  }) async {
    final ephemeral = await _exchange.newKeyPair();
    final ephemeralPublic = await ephemeral.extractPublicKey();
    return PendingPairingOffer(
      PairingOffer(
        protocolVersion: 1,
        ledgerId: ledgerId,
        deviceId: identity.deviceId,
        deviceName: deviceName,
        deviceType: deviceType,
        host: host,
        alternateHosts: alternateHosts,
        port: port,
        expiresAt: (now ?? DateTime.now()).toUtc().add(
          const Duration(minutes: 3),
        ),
        nonce: SecretKeyData.random(length: 16).bytes,
        signingPublicKey: await identity.signingPublicKey,
        exchangePublicKey: await identity.exchangePublicKey,
        ephemeralPublicKey: ephemeralPublic.bytes,
      ),
      ephemeral,
    );
  }

  static Future<String> verificationCode({
    required SimpleKeyPair localEphemeralKeyPair,
    required List<int> remoteEphemeralPublicKey,
    required Map<String, Object?> transcript,
  }) async {
    final shared = await _exchange.sharedSecretKey(
      keyPair: localEphemeralKeyPair,
      remotePublicKey: SimplePublicKey(
        remoteEphemeralPublicKey,
        type: KeyPairType.x25519,
      ),
    );
    final transcriptBytes = utf8.encode(canonicalJson(transcript));
    final key = await _kdf.deriveKey(
      secretKey: shared,
      nonce: (await Sha256().hash(transcriptBytes)).bytes,
      info: utf8.encode('justnumbers-pairing-code-v1'),
    );
    final mac = await Hmac.sha256().calculateMac(
      transcriptBytes,
      secretKey: key,
    );
    final value =
        ((mac.bytes[0] << 16) | (mac.bytes[1] << 8) | mac.bytes[2]) % 1000000;
    return value.toString().padLeft(6, '0');
  }

  static Future<Map<String, Object?>> encryptSyncFile({
    required DeviceIdentity sender,
    required TrustedPeerKeys recipient,
    required String ledgerId,
    required Map<String, Object?> payload,
    DateTime? now,
    String? sessionId,
  }) async {
    if (recipient.revoked) {
      throw StateError('The destination device is revoked.');
    }
    if (recipient.ledgerId != ledgerId) {
      throw StateError('The destination belongs to another ledger.');
    }
    final ephemeral = await _exchange.newKeyPair();
    final ephemeralPublic = await ephemeral.extractPublicKey();
    final session =
        sessionId ??
        base64UrlEncode(SecretKeyData.random(length: 18).bytes)
            .replaceAll('=', '');
    final header = <String, Object?>{
      'format': 'justnumbers-finance-sync-v1',
      'protocolVersion': 1,
      'schemaVersion': 2,
      'ledgerId': ledgerId,
      'sourceDeviceId': sender.deviceId,
      'destinationDeviceId': recipient.deviceId,
      'sessionId': session,
      'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'ephemeralPublicKey': base64Encode(ephemeralPublic.bytes),
    };
    final shared = await _exchange.sharedSecretKey(
      keyPair: ephemeral,
      remotePublicKey: SimplePublicKey(
        recipient.exchangePublicKey,
        type: KeyPairType.x25519,
      ),
    );
    final aad = utf8.encode(canonicalJson(header));
    final key = await _kdf.deriveKey(
      secretKey: shared,
      nonce: (await Sha256().hash(aad)).bytes,
      info: utf8.encode('justnumbers-finance-sync-file-v1'),
    );
    final nonce = _cipher.newNonce();
    final box = await _cipher.encrypt(
      utf8.encode(canonicalJson(payload)),
      secretKey: key,
      nonce: nonce,
      aad: aad,
    );
    final signedBytes = <int>[
      ...aad,
      ...nonce,
      ...box.cipherText,
      ...box.mac.bytes,
    ];
    final signature = await _signing.sign(
      signedBytes,
      keyPair: sender.signingKeyPair,
    );
    return {
      ...header,
      'nonce': base64Encode(nonce),
      'ciphertext': base64Encode(box.cipherText),
      'tag': base64Encode(box.mac.bytes),
      'signature': base64Encode(signature.bytes),
    };
  }

  static Future<Map<String, Object?>> decryptSyncFile({
    required DeviceIdentity recipient,
    required TrustedPeerKeys sender,
    required String expectedLedgerId,
    required Map<String, dynamic> envelope,
  }) async {
    if (sender.revoked) throw StateError('The source device is revoked.');
    if (envelope['format'] != 'justnumbers-finance-sync-v1' ||
        envelope['protocolVersion'] != 1 ||
        envelope['schemaVersion'] != 2) {
      throw const FormatException('Unsupported sync file.');
    }
    if (envelope['ledgerId'] != expectedLedgerId ||
        sender.ledgerId != expectedLedgerId) {
      throw const FormatException('The sync file belongs to another ledger.');
    }
    if (envelope['sourceDeviceId'] != sender.deviceId) {
      throw const FormatException('The sync file source is not trusted.');
    }
    if (envelope['destinationDeviceId'] != recipient.deviceId) {
      throw const FormatException(
        'The sync file is intended for another device.',
      );
    }
    final header = <String, Object?>{
      'format': envelope['format'],
      'protocolVersion': envelope['protocolVersion'],
      'schemaVersion': envelope['schemaVersion'],
      'ledgerId': envelope['ledgerId'],
      'sourceDeviceId': envelope['sourceDeviceId'],
      'destinationDeviceId': envelope['destinationDeviceId'],
      'sessionId': envelope['sessionId'],
      'exportedAt': envelope['exportedAt'],
      'ephemeralPublicKey': envelope['ephemeralPublicKey'],
    };
    final aad = utf8.encode(canonicalJson(header));
    final nonce = base64Decode(envelope['nonce'] as String);
    final cipherText = base64Decode(envelope['ciphertext'] as String);
    final tag = base64Decode(envelope['tag'] as String);
    final signedBytes = <int>[...aad, ...nonce, ...cipherText, ...tag];
    final signatureValid = await _signing.verify(
      signedBytes,
      signature: Signature(
        base64Decode(envelope['signature'] as String),
        publicKey: SimplePublicKey(
          sender.signingPublicKey,
          type: KeyPairType.ed25519,
        ),
      ),
    );
    if (!signatureValid) {
      throw SecretBoxAuthenticationError();
    }
    final shared = await _exchange.sharedSecretKey(
      keyPair: recipient.exchangeKeyPair,
      remotePublicKey: SimplePublicKey(
        base64Decode(envelope['ephemeralPublicKey'] as String),
        type: KeyPairType.x25519,
      ),
    );
    final key = await _kdf.deriveKey(
      secretKey: shared,
      nonce: (await Sha256().hash(aad)).bytes,
      info: utf8.encode('justnumbers-finance-sync-file-v1'),
    );
    final clearText = await _cipher.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(tag)),
      secretKey: key,
      aad: aad,
    );
    final decoded = jsonDecode(utf8.decode(clearText));
    if (decoded is! Map) throw const FormatException('Invalid sync payload.');
    return Map<String, Object?>.from(decoded);
  }
}
