import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../application/app_controller.dart';
import '../application/encrypted_backup_service.dart';
import '../security/security_controller.dart';
import 'crypto_service.dart';
import 'local_sync_service.dart';
import 'pairing_service.dart';
import 'sync_engine.dart';
import 'sync_file_service.dart';

/// Decides when an automatic exchange with a nearby device is due.
final class AutoSyncPolicy {
  /// Batches quick edits instead of connecting after each one.
  static const pendingInterval = Duration(seconds: 15);

  /// The other device starts its own exchange when it has changes, so an idle
  /// device only needs to check in occasionally.
  static const idleInterval = Duration(minutes: 10);
  static const failureInterval = Duration(minutes: 1);

  static bool isDue({
    required DateTime now,
    required DateTime? lastAttempt,
    required bool lastFailed,
    required bool hasPending,
  }) {
    if (lastAttempt == null) return true;
    final interval = lastFailed
        ? failureInterval
        : hasPending
        ? pendingInterval
        : idleInterval;
    return now.difference(lastAttempt) >= interval;
  }
}

/// Sync services for one unlocked session. The app shell owns it, so automatic
/// sync continues on every screen and stops when the ledger locks.
final class SyncSession extends ChangeNotifier {
  SyncSession({
    required this.controller,
    required this.security,
    DeviceIdentityStore? identityStore,
    this.bindAddress,
    Directory? backupDirectory,
    this.discovery = true,
  }) : identityStore =
           identityStore ?? const DeviceIdentityStore(OsSecretStore()) {
    pairing = PairingService(
      controller.database,
      this.identityStore,
      isSessionActive: isActive,
    );
    backup = EncryptedBackupService(
      database: controller.database,
      encryptionKey: security.sessionBackupKey!,
      ledgerId: security.config!.ledgerId,
      recoveryConfig: security.config,
      useDatabaseLedgerId: true,
      backupDirectory: backupDirectory,
      isSessionActive: isActive,
    );
    files = SyncFileService(
      database: controller.database,
      identityStore: this.identityStore,
      engine: SyncEngine(controller.database),
      backupService: backup,
      isSessionActive: isActive,
    );
    controller.addSessionCloser(close);
  }

  static const automaticKey = AppController.automaticSyncKey;

  final AppController controller;
  final SecurityController security;
  final DeviceIdentityStore identityStore;
  final InternetAddress? bindAddress;
  final bool discovery;
  late final PairingService pairing;
  late final SyncFileService files;
  late final EncryptedBackupService backup;

  LocalSyncService? _local;
  Future<void>? _starting;
  StreamSubscription<List<NearbySyncDevice>>? _nearbySubscription;
  Future<void>? _closing;
  bool _disposed = false;
  final Map<String, ({DateTime at, bool failed})> _attempts = {};

  List<NearbySyncDevice> nearby = const [];
  bool automatic = false;
  bool busy = false;
  String? notice;

  LocalSyncService? get local => _local;

  /// Android reports "localhost", which would not identify a phone.
  static String get deviceName {
    final name = Platform.localHostname;
    if (name.isNotEmpty && name != 'localhost') return name;
    return Platform.isAndroid ? 'Android phone' : 'This device';
  }

  bool isActive() =>
      _closing == null &&
      security.state == SecurityState.unlocked &&
      identical(security.appController, controller);

  /// Starts in the background only for people who already use device sync.
  Future<void> resume() async {
    if (!isActive()) return;
    automatic = controller.automaticSync;
    if (automatic && controller.hasTrustedDevice) await start();
  }

  /// Announces this device and listens for trusted ones. Safe to repeat.
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    if (!isActive()) return;
    final local = LocalSyncService(
      database: controller.database,
      identityStore: identityStore,
      backupService: backup,
      isSessionActive: isActive,
      onApplied: () async {
        if (isActive()) await controller.reload();
        _notify();
      },
    );
    _local = local;
    _nearbySubscription = local.nearby.stream.listen((value) {
      nearby = value;
      _notify();
      unawaited(syncAutomatically());
    });
    try {
      await local.start(
        deviceName: deviceName,
        bindAddress: bindAddress,
        discovery: discovery,
      );
    } catch (error) {
      if (!identical(_local, local)) return;
      await stop();
      if (isActive()) _report('Local discovery unavailable: $error');
    }
  }

  /// Stops announcing this device. [start] can be called again later.
  Future<void> stop() async {
    final local = _local;
    final subscription = _nearbySubscription;
    _local = null;
    _starting = null;
    _nearbySubscription = null;
    nearby = const [];
    await subscription?.cancel();
    await local?.close();
  }

  Future<void> setAutomatic(bool enabled) async {
    await controller.database.setSetting(automaticKey, enabled.toString());
    automatic = enabled;
    _notify();
    if (enabled) {
      await start();
      await syncAutomatically();
    }
  }

  /// A new pairing implies wanting the devices to match, unless the person
  /// already made a choice about automatic sync.
  Future<void> paired() async {
    final choice = await controller.database.getSetting(automaticKey);
    if (choice == null) {
      await setAutomatic(true);
    } else {
      await start();
    }
  }

  Future<SyncApplyResult> syncWith(NearbySyncDevice peer) async {
    final local = _local;
    if (local == null) throw StateError('Local sync is not running.');
    var failed = true;
    try {
      final result = await local.syncWith(peer);
      failed = false;
      return result;
    } finally {
      _attempts[peer.deviceId] = (at: DateTime.now(), failed: failed);
    }
  }

  /// Runs one user or automatic action at a time.
  Future<void> run(Future<String?> Function() action) async {
    if (busy) return;
    busy = true;
    notice = null;
    _notify();
    try {
      final message = await action();
      if (isActive()) notice = message;
    } catch (error) {
      if (isActive()) notice = 'Sync failed: $error';
    } finally {
      busy = false;
      _notify();
      if (_disposed) await close();
    }
  }

  Future<void> syncAutomatically() async {
    if (!automatic || busy || !isActive()) return;
    for (final peer in nearby) {
      final attempt = _attempts[peer.deviceId];
      final bool pending;
      try {
        pending = await controller.readLedger(
          (_) => controller.database.hasPendingSyncChangesFor(peer.deviceId),
        );
      } catch (_) {
        return; // The session ended.
      }
      if (busy || !isActive()) return;
      if (!AutoSyncPolicy.isDue(
        now: DateTime.now(),
        lastAttempt: attempt?.at,
        lastFailed: attempt?.failed ?? false,
        hasPending: pending,
      )) {
        continue;
      }
      await run(() async {
        final result = await syncWith(peer);
        return 'Automatic sync with ${peer.displayName}: '
            '${result.applied} applied, ${result.conflicts} conflicts.';
      });
    }
  }

  void _report(String message) {
    notice = message;
    _notify();
  }

  void _notify() {
    if (_closing == null && !_disposed) notifyListeners();
  }

  /// Stops the network immediately and waits for work in progress.
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    try {
      await Future.wait([stop(), pairing.close(), files.close()]);
    } finally {
      await backup.close();
      controller.removeSessionCloser(close);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    // Opening an Android file picker puts the app in the background, which
    // removes the shell. Let that import or export finish; locking still ends
    // it through the registered closer.
    unawaited(busy ? Future.wait([stop(), pairing.close()]) : close());
    super.dispose();
  }
}
