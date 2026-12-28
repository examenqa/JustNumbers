import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

import '../application/encrypted_backup_service.dart';
import '../data/database.dart';
import 'crypto_service.dart';
import 'framed_connection.dart';
import 'local_addresses.dart';
import 'multicast_lock.dart';
import 'models.dart';
import 'sync_engine.dart';

final class NearbySyncDevice {
  const NearbySyncDevice({
    required this.deviceId,
    required this.displayName,
    required this.address,
    required this.port,
    required this.lastSeen,
  });

  final String deviceId;
  final String displayName;
  final InternetAddress address;
  final int port;
  final DateTime lastSeen;
}

final class LocalSyncService {
  LocalSyncService({
    required this.database,
    required this.identityStore,
    required this.backupService,
    this.isSessionActive,
    this.ioTimeout = const Duration(seconds: 30),
    this.onApplied,
  }) : engine = SyncEngine(database);

  static const discoveryPort = 38427;
  static const maxMessageBytes = 16 * 1024 * 1024;

  final AppDatabase database;
  final DeviceIdentityStore identityStore;
  final EncryptedBackupService backupService;
  final SyncEngine engine;
  final bool Function()? isSessionActive;
  final Duration ioTimeout;
  final Future<void> Function()? onApplied;
  final Set<FramedConnection> _connections = {};
  final Set<Future<void>> _handlers = {};
  bool _closed = false;
  Future<void>? _closing;
  Future<T> _track<T>(Future<T> Function() operation) {
    final task = Future<T>.sync(operation);
    final observed = task.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _handlers.add(observed);
    unawaited(observed.then((_) => _handlers.remove(observed)));
    return task;
  }

  int get port => _server!.port;

  void _checkActive() {
    if (_closed || (isSessionActive != null && !isSessionActive!())) {
      throw StateError('Sync stopped. Unlock the ledger and try again.');
    }
  }

  final nearby = StreamController<List<NearbySyncDevice>>.broadcast();

  final Map<String, NearbySyncDevice> _devices = {};
  ServerSocket? _server;
  RawDatagramSocket? _udp;
  Timer? _advertiseTimer;
  Timer? _pruneTimer;
  bool _holdsMulticastLock = false;
  String? _localDeviceId;
  String? _deviceName;

  Future<void> start({
    required String deviceName,
    InternetAddress? bindAddress,
    bool discovery = true,
  }) => _track(
    () => _start(
      deviceName: deviceName,
      bindAddress: bindAddress,
      discovery: discovery,
    ),
  );

  Future<void> _start({
    required String deviceName,
    InternetAddress? bindAddress,
    required bool discovery,
  }) async {
    _checkActive();
    if (_server != null) return;
    _deviceName = deviceName;
    _localDeviceId = await database.ensureDevice();
    final server = await ServerSocket.bind(
      bindAddress ?? InternetAddress.anyIPv4,
      0,
    );
    if (_closed) {
      await server.close();
      return;
    }
    _server = server;
    _server!.listen((socket) {
      if (_closed || _connections.length >= 4) {
        socket.destroy();
        return;
      }
      final task = _handleConnection(socket);
      _handlers.add(task);
      unawaited(task.whenComplete(() => _handlers.remove(task)));
    });
    if (!discovery) return;
    // Android drops broadcast packets unless an app holds this lock.
    await MulticastLock.acquire();
    if (_closed) {
      await MulticastLock.release();
      return;
    }
    _holdsMulticastLock = true;
    try {
      _udp = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryPort,
        reuseAddress: true,
      );
      if (_closed) {
        _udp!.close();
        return;
      }
      _udp!.broadcastEnabled = true;
      _udp!.listen((event) => unawaited(_track(() => _handleDatagram(event))));
      _advertiseTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => unawaited(_track(_advertise)),
      );
      _pruneTimer = Timer.periodic(const Duration(seconds: 5), (_) => _prune());
      await _advertise();
    } on SocketException {
      // File sync and explicit pairing remain available if UDP is restricted.
    }
  }

  Future<SyncApplyResult> syncWith(NearbySyncDevice peer) =>
      _track(() => _syncWith(peer));

  Future<SyncApplyResult> _syncWith(NearbySyncDevice peer) async {
    _checkActive();
    final envelope = await _createEnvelope(peer.deviceId);
    final socket = await Socket.connect(
      peer.address,
      peer.port,
      timeout: const Duration(seconds: 8),
    );
    final connection = FramedConnection(
      socket,
      timeout: ioTimeout,
      maxFrameBytes: 16384,
    );
    _connections.add(connection);
    try {
      _checkActive();
      final session = await _clientHandshake(connection, peer.deviceId);
      connection.maxFrameBytes = maxMessageBytes;
      _checkActive();
      await connection.send(await _seal(envelope, session.$1, session.$2));
      final sealed = await connection.read();
      final decoded = await _open(sealed, session.$1, session.$2);
      return await _applyEnvelope(
        decoded,
        method: 'local-network',
        expectedSource: peer.deviceId,
      );
    } finally {
      _connections.remove(connection);
      await connection.close();
    }
  }

  Future<void> _handleConnection(Socket socket) async {
    final connection = FramedConnection(
      socket,
      timeout: ioTimeout,
      maxFrameBytes: 16384,
    );
    _connections.add(connection);
    try {
      _checkActive();
      final session = await _serverHandshake(connection);
      connection.maxFrameBytes = maxMessageBytes;
      final sealed = await connection.read();
      final request = await _open(sealed, session.$1, session.$2);
      final source = request['sourceDeviceId'] as String?;
      if (source == null) throw const FormatException('Missing sync source.');
      await _applyEnvelope(
        request,
        method: 'local-network',
        expectedSource: session.$3,
      );
      final response = await _createEnvelope(source);
      _checkActive();
      await connection.send(await _seal(response, session.$1, session.$2));
    } catch (_) {
      // Rejection/disconnect is terminal. Do not write to a failed socket or
      // expose unauthenticated error text as if it came from the trusted peer.
    } finally {
      _connections.remove(connection);
      await connection.close();
    }
  }

  Future<(SecretKey, List<int>)> _clientHandshake(
    FramedConnection connection,
    String peerDeviceId,
  ) async {
    final challenge = await connection.read();
    if (challenge['kind'] != 'justnumbers-session-challenge-v1' ||
        challenge['protocolVersion'] != 1 ||
        !DateTime.parse(challenge['expiresAt'] as String)
            .isAfter(DateTime.now().toUtc()) ||
        base64Decode(challenge['ephemeralPublicKey'] as String).length != 32 ||
        base64Decode(challenge['nonce'] as String).length != 24 ||
        challenge['deviceId'] != peerDeviceId) {
      throw const FormatException('Invalid local session challenge.');
    }
    final peer = await _trusted(peerDeviceId);
    final unsignedChallenge = Map<String, Object?>.from(challenge)
      ..remove('signature');
    final challengeValid = await Ed25519().verify(
      utf8.encode(canonicalJson(unsignedChallenge)),
      signature: Signature(
        base64Decode(challenge['signature'] as String),
        publicKey: SimplePublicKey(
          base64Decode(peer.signingPublicKey),
          type: KeyPairType.ed25519,
        ),
      ),
    );
    if (!challengeValid) {
      throw SecretBoxAuthenticationError();
    }
    final identity = await identityStore.loadOrCreate(
      await database.ensureDevice(),
    );
    final ephemeral = await X25519().newKeyPair();
    final ephemeralPublic = await ephemeral.extractPublicKey();
    final hello = <String, Object?>{
      'kind': 'justnumbers-session-hello-v1',
      'deviceId': identity.deviceId,
      'ephemeralPublicKey': base64Encode(ephemeralPublic.bytes),
    };
    final transcript = {'challenge': unsignedChallenge, 'hello': hello};
    final signature = await Ed25519().sign(
      utf8.encode(canonicalJson(transcript)),
      keyPair: identity.signingKeyPair,
    );
    await connection.send({
      ...hello,
      'signature': base64Encode(signature.bytes),
    });
    final key = await _deriveSessionKey(
      localEphemeral: ephemeral,
      remoteEphemeral: base64Decode(challenge['ephemeralPublicKey'] as String),
      nonce: base64Decode(challenge['nonce'] as String),
    );
    return (key, utf8.encode(canonicalJson(transcript)));
  }

  Future<(SecretKey, List<int>, String)> _serverHandshake(
    FramedConnection connection,
  ) async {
    final identity = await identityStore.loadOrCreate(
      await database.ensureDevice(),
    );
    final ephemeral = await X25519().newKeyPair();
    final ephemeralPublic = await ephemeral.extractPublicKey();
    final unsignedChallenge = <String, Object?>{
      'kind': 'justnumbers-session-challenge-v1',
      'protocolVersion': 1,
      'deviceId': identity.deviceId,
      'sessionId': base64UrlEncode(SecretKeyData.random(length: 18).bytes)
          .replaceAll('=', ''),
      'nonce': base64Encode(SecretKeyData.random(length: 24).bytes),
      'ephemeralPublicKey': base64Encode(ephemeralPublic.bytes),
      'expiresAt': DateTime.now()
          .toUtc()
          .add(const Duration(seconds: 30))
          .toIso8601String(),
    };
    final challengeSignature = await Ed25519().sign(
      utf8.encode(canonicalJson(unsignedChallenge)),
      keyPair: identity.signingKeyPair,
    );
    await connection.send({
      ...unsignedChallenge,
      'signature': base64Encode(challengeSignature.bytes),
    });
    final received = await connection.read();
    if (received['kind'] != 'justnumbers-session-hello-v1' ||
        !DateTime.parse(unsignedChallenge['expiresAt'] as String)
            .isAfter(DateTime.now().toUtc()) ||
        base64Decode(received['ephemeralPublicKey'] as String).length != 32) {
      throw const FormatException('Invalid local session hello.');
    }
    final peer = await _trusted(received['deviceId'] as String);
    final hello = Map<String, Object?>.from(received)..remove('signature');
    final transcript = {'challenge': unsignedChallenge, 'hello': hello};
    final valid = await Ed25519().verify(
      utf8.encode(canonicalJson(transcript)),
      signature: Signature(
        base64Decode(received['signature'] as String),
        publicKey: SimplePublicKey(
          base64Decode(peer.signingPublicKey),
          type: KeyPairType.ed25519,
        ),
      ),
    );
    if (!valid) throw SecretBoxAuthenticationError();
    final key = await _deriveSessionKey(
      localEphemeral: ephemeral,
      remoteEphemeral: base64Decode(received['ephemeralPublicKey'] as String),
      nonce: base64Decode(unsignedChallenge['nonce'] as String),
    );
    return (key, utf8.encode(canonicalJson(transcript)), peer.deviceId);
  }

  Future<SecretKey> _deriveSessionKey({
    required SimpleKeyPair localEphemeral,
    required List<int> remoteEphemeral,
    required List<int> nonce,
  }) async {
    final shared = await X25519().sharedSecretKey(
      keyPair: localEphemeral,
      remotePublicKey: SimplePublicKey(
        remoteEphemeral,
        type: KeyPairType.x25519,
      ),
    );
    return Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: shared,
      nonce: nonce,
      info: utf8.encode('justnumbers-local-session-v1'),
    );
  }

  Future<Map<String, Object?>> _seal(
    Map<String, Object?> payload,
    SecretKey key,
    List<int> aad,
  ) async {
    final cipher = AesGcm.with256bits();
    final nonce = cipher.newNonce();
    final box = await cipher.encrypt(
      utf8.encode(canonicalJson(payload)),
      secretKey: key,
      nonce: nonce,
      aad: aad,
    );
    return {
      'kind': 'justnumbers-session-sealed-v1',
      'nonce': base64Encode(nonce),
      'ciphertext': base64Encode(box.cipherText),
      'tag': base64Encode(box.mac.bytes),
    };
  }

  Future<Map<String, dynamic>> _open(
    Map<String, dynamic> sealed,
    SecretKey key,
    List<int> aad,
  ) async {
    if (sealed['kind'] == 'sync-error') {
      throw StateError(sealed['message'] as String? ?? 'Remote sync failed.');
    }
    if (sealed['kind'] != 'justnumbers-session-sealed-v1') {
      throw const FormatException('Invalid encrypted local session message.');
    }
    final clear = await AesGcm.with256bits().decrypt(
      SecretBox(
        base64Decode(sealed['ciphertext'] as String),
        nonce: base64Decode(sealed['nonce'] as String),
        mac: Mac(base64Decode(sealed['tag'] as String)),
      ),
      secretKey: key,
      aad: aad,
    );
    final decoded = jsonDecode(utf8.decode(clear));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid local sync payload.');
    }
    return decoded;
  }

  Future<Map<String, Object?>> _createEnvelope(String peerDeviceId) async {
    _checkActive();
    final peerRow = await _trusted(peerDeviceId);
    final identity = await identityStore.loadOrCreate(
      await database.ensureDevice(),
    );
    final batch = await engine.createBatch(peerDeviceId);
    return SyncCryptography.encryptSyncFile(
      sender: identity,
      recipient: _keys(peerRow),
      ledgerId: await database.ensureLedgerId(),
      payload: batch.toJson(),
    );
  }

  Future<SyncApplyResult> _applyEnvelope(
    Map<String, dynamic> envelope, {
    required String method,
    required String expectedSource,
  }) async {
    final source = envelope['sourceDeviceId'] as String?;
    final session = envelope['sessionId'] as String?;
    _checkActive();
    if (source == null || source != expectedSource || session == null) {
      throw const FormatException('Invalid encrypted sync header.');
    }
    final peer = await _trusted(source);
    final identity = await identityStore.loadOrCreate(
      await database.ensureDevice(),
    );
    final clear = await SyncCryptography.decryptSyncFile(
      recipient: identity,
      sender: _keys(peer),
      expectedLedgerId: await database.ensureLedgerId(),
      envelope: envelope,
    );
    final batch = SyncBatch.fromJson(Map<String, dynamic>.from(clear));
    if (batch.sourceDeviceId != source) {
      throw const FormatException('Sync sender mismatch.');
    }
    final hasSuccessfulSync = (await database.getSyncHistory()).any(
      (entry) => entry.status == 'success',
    );
    if (!hasSuccessfulSync || batch.changes.length >= 250) {
      await backupService.createSafetyBackup();
    }
    _checkActive();
    final applied = await database.transaction(() async {
      _checkActive();
      await _trusted(source);
      final result = await engine.applyBatch(
        batch,
        sessionId: session,
        method: method,
      );
      _checkActive();
      return result;
    });
    _checkActive();
    if (applied.applied > 0 || applied.conflicts > 0) await onApplied?.call();
    return applied;
  }

  Future<TrustedDevice> _trusted(String deviceId) async {
    final row = await database.getTrustedDevice(deviceId);
    if (row == null || row.trustStatus != 'trusted' || row.revokedAt != null) {
      throw StateError('The nearby device is not trusted.');
    }
    if (row.ledgerId != await database.ensureLedgerId()) {
      throw StateError('The nearby device belongs to another ledger.');
    }
    return row;
  }

  TrustedPeerKeys _keys(TrustedDevice row) => TrustedPeerKeys(
    deviceId: row.deviceId,
    ledgerId: row.ledgerId,
    signingPublicKey: base64Decode(row.signingPublicKey),
    exchangePublicKey: base64Decode(row.exchangePublicKey),
  );

  Future<void> _advertise() async {
    final udp = _udp;
    final server = _server;
    if (udp == null || server == null) return;
    final message = utf8.encode(
      canonicalJson({
        'kind': 'justnumbers-discovery-v1',
        'protocolVersion': 1,
        'deviceId': _localDeviceId,
        'deviceName': _deviceName,
        'port': server.port,
      }),
    );
    var targets = discoveryTargets(const []);
    try {
      targets = discoveryTargets(await localIpv4Addresses());
    } on SocketException {
      // Fall back to the limited broadcast.
    }
    // Answer known devices directly: some routers pass broadcasts one way only.
    targets.addAll(_devices.values.map((device) => device.address.address));
    for (final target in targets) {
      if (_closed) return;
      try {
        udp.send(message, InternetAddress(target), discoveryPort);
      } on SocketException {
        // This network can disappear while advertising; others may still work.
      }
    }
  }

  Future<void> _handleDatagram(RawSocketEvent event) async {
    if (_closed || event != RawSocketEvent.read) return;
    final datagram = _udp?.receive();
    if (datagram == null || datagram.data.length > 4096) return;
    try {
      final decoded = jsonDecode(utf8.decode(datagram.data));
      if (decoded is! Map<String, dynamic> ||
          decoded['kind'] != 'justnumbers-discovery-v1' ||
          decoded['protocolVersion'] != 1 ||
          decoded['deviceId'] == _localDeviceId) {
        return;
      }
      final deviceId = decoded['deviceId'] as String;
      final trusted = await _trusted(deviceId);
      if (_closed ||
          decoded['port'] is! int ||
          (decoded['port'] as int) < 1 ||
          (decoded['port'] as int) > 65535) {
        return;
      }
      _devices[deviceId] = NearbySyncDevice(
        deviceId: deviceId,
        displayName: trusted.displayName,
        address: datagram.address,
        port: (decoded['port'] as num).toInt(),
        lastSeen: DateTime.now().toUtc(),
      );
      _emitNearby();
    } catch (_) {
      // Discovery packets are untrusted hints; invalid/unpaired senders vanish.
    }
  }

  void _prune() {
    final cutoff = DateTime.now().toUtc().subtract(const Duration(seconds: 8));
    _devices.removeWhere((_, device) => device.lastSeen.isBefore(cutoff));
    _emitNearby();
  }

  void _emitNearby() {
    if (!nearby.isClosed) {
      nearby.add(
        _devices.values.toList()
          ..sort((a, b) => a.displayName.compareTo(b.displayName)),
      );
    }
  }

  Future<void> close() => _closing ??= _close();
  Future<void> _close() async {
    _closed = true;
    _advertiseTimer?.cancel();
    _pruneTimer?.cancel();
    _udp?.close();
    if (_holdsMulticastLock) {
      _holdsMulticastLock = false;
      await MulticastLock.release();
    }
    await _server?.close();
    await Future.wait(_connections.toList().map((c) => c.close()));
    await Future.wait(_handlers.toList());
    await nearby.close();
  }
}
