import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

import '../data/database.dart';
import 'crypto_service.dart';
import 'framed_connection.dart';
import 'local_addresses.dart';
import 'models.dart';

final class PairingCandidate {
  PairingCandidate({
    required this.deviceId,
    required this.ledgerId,
    required this.displayName,
    required this.deviceType,
    required List<int> signingPublicKey,
    required List<int> exchangePublicKey,
    required this.verificationCode,
  }) : signingPublicKey = List.unmodifiable(signingPublicKey),
       exchangePublicKey = List.unmodifiable(exchangePublicKey);
  final String deviceId, ledgerId, displayName, deviceType, verificationCode;
  final List<int> signingPublicKey, exchangePublicKey;
}

Future<Map<String, Object?>> _signedDecision(
  DeviceIdentity identity,
  String kind,
  String transcriptHash,
  bool accepted,
) async {
  final message = <String, Object?>{
    'kind': kind,
    'transcriptHash': transcriptHash,
    'accepted': accepted,
    'deviceId': identity.deviceId,
  };
  final signature = await Ed25519().sign(
    utf8.encode(canonicalJson(message)),
    keyPair: identity.signingKeyPair,
  );
  return {...message, 'signature': base64Encode(signature.bytes)};
}

Future<bool> _verifyDecision(
  Map<String, dynamic> message,
  String kind,
  String hash,
  PairingCandidate peer,
) async {
  if (message['kind'] != kind ||
      message['transcriptHash'] != hash ||
      message['deviceId'] != peer.deviceId ||
      message['accepted'] is! bool) {
    throw const FormatException(
      'Pairing approval does not match this exchange.',
    );
  }
  final unsigned = Map<String, dynamic>.from(message)..remove('signature');
  final valid = await Ed25519().verify(
    utf8.encode(canonicalJson(unsigned)),
    signature: Signature(
      base64Decode(message['signature'] as String),
      publicKey: SimplePublicKey(
        peer.signingPublicKey,
        type: KeyPairType.ed25519,
      ),
    ),
  );
  if (!valid) {
    throw const FormatException('Pairing approval authentication failed.');
  }
  return message['accepted'] as bool;
}

Future<String> _transcriptHash(Map<String, Object?> transcript) async =>
    base64Encode(
      (await Sha256().hash(utf8.encode(canonicalJson(transcript)))).bytes,
    );

final class PairingHostSession {
  PairingHostSession._(this._exchange);
  final _HostExchange _exchange;
  PairingOffer get offer => _exchange.pending.offer;
  Future<PairingCandidate> get candidate => _exchange.candidate.future;
  Future<void> get completed => _exchange.done.future;
  Future<void> confirm(bool accept) => _exchange.confirm(accept);
  Future<void> close() => _exchange.abort(StateError('Pairing cancelled.'));
}

final class PairingJoinSession {
  PairingJoinSession._({
    required this.candidate,
    required this.connection,
    required this.service,
    required this.identity,
    required this.hash,
    required this.expiresAt,
    required this.originalLedger,
  });
  final PairingCandidate candidate;
  final FramedConnection connection;
  final PairingService service;
  final DeviceIdentity identity;
  final String hash, originalLedger;
  final DateTime expiresAt;
  bool _used = false;
  bool _closed = false;
  Timer? _expiry;

  Future<void> confirm(bool accept) => service.track(() => _confirm(accept));
  Future<void> _confirm(bool accept) async {
    if (_used || _closed) throw StateError('This pairing session has ended.');
    _used = true;
    try {
      service.checkActive(expiresAt);
      await connection.send(
        await _signedDecision(identity, 'pair-confirm-v2', hash, accept),
      );
      if (!accept) return;
      final response = await connection.read();
      if (!await _verifyDecision(response, 'paired-v2', hash, candidate)) {
        throw StateError('The other device declined pairing.');
      }
      await service.database.transaction(() async {
        service.checkActive(expiresAt);
        if (_closed) throw StateError('Pairing cancelled.');
        if (await service.database.ensureLedgerId() != originalLedger) {
          throw StateError('The local ledger changed during pairing.');
        }
        await service.checkCanJoin(candidate.ledgerId);
        await service.checkPeer(
          candidate.deviceId,
          candidate.signingPublicKey,
          candidate.exchangePublicKey,
        );
        service.checkActive(expiresAt);
        if (_closed) throw StateError('Pairing cancelled.');
        await service.database.setSetting('ledger_id', candidate.ledgerId);
        await service.trust(candidate);
        service.checkActive(expiresAt);
        if (_closed) throw StateError('Pairing cancelled.');
      });
    } finally {
      await close();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _expiry?.cancel();
    await connection.close();
    service._joins.remove(this);
  }
}

/// One candidate, one signed remote approval, and one local decision.
/// Neither repeated responses nor delayed approvals can replace the candidate.
final class _HostExchange {
  _HostExchange(this.service, this.server, this.pending, this.identity) {
    unawaited(
      candidate.future.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    );
    unawaited(
      done.future.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    );
  }
  final PairingService service;
  final ServerSocket server;
  final PendingPairingOffer pending;
  final DeviceIdentity identity;
  final candidate = Completer<PairingCandidate>();
  final done = Completer<void>();
  FramedConnection? connection;
  PairingCandidate? peer;
  String? hash;
  bool localApproved = false,
      remoteApproved = false,
      finishing = false,
      closed = false;
  Timer? expiry;

  void start() {
    expiry = Timer(
      pending.offer.expiresAt.difference(service.clock().toUtc()),
      () => unawaited(abort(StateError('Pairing expired.'))),
    );
    server.listen((socket) {
      if (connection != null || closed) {
        socket.destroy();
        return;
      }
      connection = FramedConnection(
        socket,
        maxFrameBytes: 16384,
        timeout: pending.offer.expiresAt.difference(service.clock().toUtc()),
      );
      unawaited(service.track(receive));
    });
  }

  Future<void> receive() async {
    try {
      final response = await connection!.read();
      service.checkActive(pending.offer.expiresAt);
      final unsigned = Map<String, Object?>.from(response)..remove('signature');
      final transcript = <String, Object?>{
        'offer': pending.offer.toJson(),
        'response': unsigned,
      };
      final verified = await service.verifyResponse(
        pending,
        response,
        transcript,
      );
      if (closed) return;
      hash = await _transcriptHash(transcript);
      if (closed) return;
      peer = verified;
      candidate.complete(verified);
      final approval = await connection!.read();
      service.checkActive(pending.offer.expiresAt);
      if (!await _verifyDecision(
        approval,
        'pair-confirm-v2',
        hash!,
        verified,
      )) {
        throw StateError('Pairing was declined on the other device.');
      }
      remoteApproved = true;
      unawaited(finish());
      await connection!.read();
      throw const FormatException('Repeated pairing message.');
    } catch (error) {
      if (!closed) await abort(error);
    }
  }

  Future<void> confirm(bool accept) async {
    if (!accept) {
      await abort(StateError('Pairing declined.'));
      return;
    }
    if (closed || localApproved || peer == null) {
      throw StateError('No active candidate to approve.');
    }
    service.checkActive(pending.offer.expiresAt);
    localApproved = true;
    await finish();
    await done.future;
  }

  Future<void> finish() => service.track(_finish);
  Future<void> _finish() async {
    if (closed || finishing || !localApproved || !remoteApproved) return;
    finishing = true;
    try {
      final approved = peer!;
      final response = await _signedDecision(
        identity,
        'paired-v2',
        hash!,
        true,
      );
      await service.database.transaction(() async {
        service.checkActive(pending.offer.expiresAt);
        if (closed) throw StateError('Pairing cancelled.');
        if (await service.database.ensureLedgerId() != approved.ledgerId) {
          throw StateError('The local ledger changed.');
        }
        await service.checkPeer(
          approved.deviceId,
          approved.signingPublicKey,
          approved.exchangePublicKey,
        );
        service.checkActive(pending.offer.expiresAt);
        if (closed) throw StateError('Pairing cancelled.');
        await service.trust(approved);
        service.checkActive(pending.offer.expiresAt);
        if (closed) throw StateError('Pairing cancelled.');
      });
      if (closed) return;
      await connection!.send(response);
      if (!done.isCompleted) done.complete();
      await cleanup();
    } catch (error) {
      await abort(error);
    }
  }

  Future<void> abort(Object error) async {
    if (closed) return;
    if (!candidate.isCompleted) candidate.completeError(error);
    if (!done.isCompleted) done.completeError(error);
    await cleanup();
  }

  Future<void> cleanup() async {
    if (closed) return;
    closed = true;
    expiry?.cancel();
    await server.close();
    await connection?.close();
    service._hosts.remove(this);
  }
}

final class PairingService {
  PairingService(
    this.database,
    this.identityStore, {
    DateTime Function()? clock,
    this.isSessionActive,
  }) : clock = clock ?? DateTime.now;
  final AppDatabase database;
  final DeviceIdentityStore identityStore;
  final DateTime Function() clock;
  final bool Function()? isSessionActive;
  final Set<_HostExchange> _hosts = {};
  final Set<PairingJoinSession> _joins = {};
  bool _closed = false;
  Future<void>? _closing;
  final Set<Future<void>> _tasks = {};
  Future<T> track<T>(Future<T> Function() operation) {
    final task = Future<T>.sync(operation);
    final observed = task.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _tasks.add(observed);
    unawaited(observed.then((_) => _tasks.remove(observed)));
    return task;
  }

  void checkActive(DateTime expiresAt) {
    if (_closed || (isSessionActive != null && !isSessionActive!())) {
      throw StateError('Pairing stopped. Unlock and try again.');
    }
    if (!expiresAt.isAfter(clock().toUtc())) {
      throw StateError('Pairing expired.');
    }
  }

  Future<PairingHostSession> host({
    required String deviceName,
    required String deviceType,
    InternetAddress? bindAddress,
    String? advertisedAddress,
    List<String> alternateAddresses = const [],
  }) => track(
    () => _host(
      deviceName: deviceName,
      deviceType: deviceType,
      bindAddress: bindAddress,
      advertisedAddress: advertisedAddress,
      alternateAddresses: alternateAddresses,
    ),
  );

  Future<PairingHostSession> _host({
    required String deviceName,
    required String deviceType,
    InternetAddress? bindAddress,
    String? advertisedAddress,
    List<String> alternateAddresses = const [],
  }) async {
    checkActive(clock().add(const Duration(minutes: 3)));
    final addresses = advertisedAddress == null
        ? await localIpv4Addresses()
        : [advertisedAddress, ...alternateAddresses];
    if (addresses.isEmpty) {
      throw StateError('No local Wi-Fi or Ethernet address is available.');
    }
    final deviceId = await database.ensureDevice();
    final ledgerId = await database.ensureLedgerId();
    final identity = await identityStore.loadOrCreate(deviceId);
    final server = await ServerSocket.bind(
      bindAddress ?? InternetAddress.anyIPv4,
      0,
    );
    try {
      final pending = await SyncCryptography.createPairingOffer(
        identity: identity,
        ledgerId: ledgerId,
        deviceName: deviceName,
        deviceType: deviceType,
        host: addresses.first,
        alternateHosts: addresses
            .skip(1)
            .take(PairingOffer.maxAlternateHosts)
            .toList(),
        port: server.port,
        now: clock(),
      );
      checkActive(pending.offer.expiresAt);
      final exchange = _HostExchange(this, server, pending, identity);
      _hosts.add(exchange);
      exchange.start();
      return PairingHostSession._(exchange);
    } catch (_) {
      await server.close();
      rethrow;
    }
  }

  Future<PairingJoinSession> join(
    String encodedOffer, {
    required String deviceName,
    required String deviceType,
  }) => track(
    () => _join(encodedOffer, deviceName: deviceName, deviceType: deviceType),
  );

  Future<PairingJoinSession> _join(
    String encodedOffer, {
    required String deviceName,
    required String deviceType,
  }) async {
    final offer = PairingOffer.decode(encodedOffer, now: clock());
    checkActive(offer.expiresAt);
    await checkPeer(
      offer.deviceId,
      offer.signingPublicKey,
      offer.exchangePublicKey,
    );
    await checkCanJoin(offer.ledgerId);
    final originalLedger = await database.ensureLedgerId();
    final identity = await identityStore.loadOrCreate(
      await database.ensureDevice(),
    );
    final ephemeral = await X25519().newKeyPair();
    final unsigned = <String, Object?>{
      'kind': 'pair-response',
      'protocolVersion': 2,
      'deviceId': identity.deviceId,
      'ledgerId': offer.ledgerId,
      'deviceName': deviceName,
      'deviceType': deviceType,
      'signingPublicKey': base64Encode(await identity.signingPublicKey),
      'exchangePublicKey': base64Encode(await identity.exchangePublicKey),
      'ephemeralPublicKey': base64Encode(
        (await ephemeral.extractPublicKey()).bytes,
      ),
      'nonce': base64Encode(SecretKeyData.random(length: 16).bytes),
    };
    final transcript = <String, Object?>{
      'offer': offer.toJson(),
      'response': unsigned,
    };
    final signature = await Ed25519().sign(
      utf8.encode(canonicalJson(transcript)),
      keyPair: identity.signingKeyPair,
    );
    final connection = FramedConnection(
      await _connect(offer),
      maxFrameBytes: 16384,
      timeout: offer.expiresAt.difference(clock().toUtc()),
    );
    try {
      checkActive(offer.expiresAt);
      await connection.send({
        ...unsigned,
        'signature': base64Encode(signature.bytes),
      });
      final code = await SyncCryptography.verificationCode(
        localEphemeralKeyPair: ephemeral,
        remoteEphemeralPublicKey: offer.ephemeralPublicKey,
        transcript: transcript,
      );
      checkActive(offer.expiresAt);
      final session = PairingJoinSession._(
        candidate: PairingCandidate(
          deviceId: offer.deviceId,
          ledgerId: offer.ledgerId,
          displayName: offer.deviceName,
          deviceType: offer.deviceType,
          signingPublicKey: offer.signingPublicKey,
          exchangePublicKey: offer.exchangePublicKey,
          verificationCode: code,
        ),
        connection: connection,
        service: this,
        identity: identity,
        hash: await _transcriptHash(transcript),
        expiresAt: offer.expiresAt,
        originalLedger: originalLedger,
      );
      checkActive(offer.expiresAt);
      _joins.add(session);
      session._expiry = Timer(
        offer.expiresAt.difference(clock().toUtc()),
        () => unawaited(session.close()),
      );
      return session;
    } catch (_) {
      await connection.close();
      rethrow;
    }
  }

  Future<Socket> _connect(PairingOffer offer) async {
    final hosts = [offer.host, ...offer.alternateHosts];
    for (final host in hosts) {
      try {
        return await Socket.connect(
          host,
          offer.port,
          timeout: Duration(seconds: hosts.length == 1 ? 8 : 4),
        );
      } on SocketException {
        checkActive(offer.expiresAt);
      }
    }
    throw StateError(
      'The other device could not be reached. Check that both are on the same '
      'Wi-Fi and that its firewall allows JustNumbers on private networks.',
    );
  }

  Future<void> checkCanJoin(String ledgerId) async {
    if (await database.ensureLedgerId() == ledgerId) return;
    // Seed categories are harmless; all financial rows, including tombstones,
    // and existing trust prevent adoption of another ledger.
    for (final query in [
      database.select(database.accounts),
      database.select(database.ledgerEntries),
      database.select(database.loans),
      database.select(database.recurringTemplates),
      database.select(database.transactionSplits),
      database.select(database.planningItems),
      database.select(database.trustedDevices),
    ]) {
      if ((await (query..limit(1)).get()).isNotEmpty) {
        throw StateError('This device already belongs to another ledger.');
      }
    }
  }

  Future<void> checkPeer(
    String id,
    List<int> signing,
    List<int> exchange,
  ) async {
    if (id.isEmpty ||
        id == await database.ensureDevice() ||
        signing.length != 32 ||
        exchange.length != 32) {
      throw const FormatException('Invalid pairing identity.');
    }
    final known = await database.getTrustedDevice(id);
    if (known != null &&
        (known.trustStatus != 'trusted' ||
            known.revokedAt != null ||
            known.signingPublicKey != base64Encode(signing) ||
            known.exchangePublicKey != base64Encode(exchange))) {
      throw StateError('This identity was revoked or its keys changed.');
    }
  }

  Future<void> trust(PairingCandidate peer) => database.trustDevice(
    deviceId: peer.deviceId,
    ledgerId: peer.ledgerId,
    displayName: peer.displayName,
    deviceType: peer.deviceType,
    signingPublicKey: base64Encode(peer.signingPublicKey),
    exchangePublicKey: base64Encode(peer.exchangePublicKey),
  );

  Future<PairingCandidate> verifyResponse(
    PendingPairingOffer pending,
    Map<String, dynamic> message,
    Map<String, Object?> transcript,
  ) async {
    if (message['kind'] != 'pair-response' ||
        message['protocolVersion'] != 2 ||
        message['ledgerId'] != pending.offer.ledgerId ||
        (message['deviceName'] as String).length > 200 ||
        base64Decode(message['nonce'] as String).length != 16 ||
        base64Decode(message['ephemeralPublicKey'] as String).length != 32) {
      throw const FormatException('Invalid pairing response.');
    }
    final signing = base64Decode(message['signingPublicKey'] as String);
    final exchange = base64Decode(message['exchangePublicKey'] as String);
    await checkPeer(message['deviceId'] as String, signing, exchange);
    final valid = await Ed25519().verify(
      utf8.encode(canonicalJson(transcript)),
      signature: Signature(
        base64Decode(message['signature'] as String),
        publicKey: SimplePublicKey(signing, type: KeyPairType.ed25519),
      ),
    );
    if (!valid) {
      throw const FormatException('Pairing response authentication failed.');
    }
    final code = await SyncCryptography.verificationCode(
      localEphemeralKeyPair: pending.ephemeralKeyPair,
      remoteEphemeralPublicKey: base64Decode(
        message['ephemeralPublicKey'] as String,
      ),
      transcript: transcript,
    );
    checkActive(pending.offer.expiresAt);
    return PairingCandidate(
      deviceId: message['deviceId'] as String,
      ledgerId: pending.offer.ledgerId,
      displayName: message['deviceName'] as String,
      deviceType: message['deviceType'] as String,
      signingPublicKey: signing,
      exchangePublicKey: exchange,
      verificationCode: code,
    );
  }

  Future<void> close() => _closing ??= _close();
  Future<void> _close() async {
    _closed = true;
    await Future.wait([
      ..._hosts.toList().map((h) => h.abort(StateError('Pairing cancelled.'))),
      ..._joins.toList().map((j) => j.close()),
    ]);
    await Future.wait(_tasks.toList());
  }
}
