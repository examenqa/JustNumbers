import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../application/app_controller.dart';
import '../../data/database.dart';
import '../../sync/local_sync_service.dart';
import '../../sync/pairing_service.dart';
import '../../sync/sync_session.dart';
import '../app.dart';

class SyncPage extends StatefulWidget {
  const SyncPage({super.key, required this.controller, required this.session});

  final AppController controller;
  final SyncSession session;

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  SyncSession get session => widget.session;
  List<NearbySyncDevice> get nearby => session.nearby;
  bool get busy => session.busy;

  List<TrustedDevice> devices = const [];
  List<SyncHistoryEntry> history = const [];
  List<SyncConflict> conflicts = const [];
  String deviceId = '';
  int pending = 0;
  bool _wasBusy = false;

  @override
  void initState() {
    super.initState();
    session.addListener(_sessionChanged);
    widget.controller.addListener(_ledgerChanged);
    _wasBusy = session.busy;
    unawaited(session.start());
    unawaited(reload());
  }

  @override
  void dispose() {
    session.removeListener(_sessionChanged);
    widget.controller.removeListener(_ledgerChanged);
    if (!session.automatic) unawaited(session.stop());
    super.dispose();
  }

  void _sessionChanged() {
    if (!mounted) return;
    setState(() {});
    if (_wasBusy && !session.busy) unawaited(reload());
    _wasBusy = session.busy;
  }

  void _ledgerChanged() {
    if (mounted && !widget.controller.loading) unawaited(reload());
  }

  Future<void> reload() async {
    final database = widget.controller.database;
    try {
      final values = await widget.controller.readLedger(
        (_) async => (
          await database.getTrustedDevices(),
          await database.getSyncHistory(),
          await database.getUnresolvedConflicts(),
          await database.pendingSyncChangeCount(),
          await database.ensureDevice(),
        ),
      );
      if (!mounted) return;
      setState(() {
        devices = values.$1;
        history = values.$2;
        conflicts = values.$3;
        pending = values.$4;
        deviceId = values.$5;
      });
    } catch (error) {
      if (mounted && session.isActive()) {
        showNotice('Sync details could not be loaded: $error');
      }
    }
  }

  void showNotice(String message) {
    if (mounted) setState(() => session.notice = message);
  }

  Future<void> runAction(Future<String?> Function() action) =>
      session.run(() async {
        final message = await action();
        if (session.isActive()) await widget.controller.reload();
        return message;
      });

  @override
  Widget build(BuildContext context) => PageBody(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const InfoBanner(
          icon: Icons.wifi_tethering_rounded,
          title: 'Private device-to-device sync',
          message: 'Records move directly between devices you approve. JustNumbers operates no server that receives your financial records; local networks can still reveal ordinary connection metadata.',
        ),
        if (session.notice case final notice?) ...[
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(notice),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _Fact(label: 'This device', value: deviceId, icon: Icons.devices),
            _Fact(
              label: 'Trusted devices',
              value:
                  '${devices.where((d) => d.trustStatus == 'trusted').length}',
              icon: Icons.verified_user_outlined,
            ),
            _Fact(
              label: 'Pending changes',
              value: '$pending',
              icon: Icons.outbox_outlined,
            ),
            _Fact(
              label: 'Needs review',
              value: '${conflicts.length} conflicts',
              icon: Icons.rule_folder_outlined,
            ),
          ],
        ),
        if (conflicts.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionCard(
            title: 'Conflicts to review',
            child: Column(children: conflicts.map(conflictRow).toList()),
          ),
        ],
        const SizedBox(height: 18),
        SectionCard(
          title: 'Sync actions',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: busy ? null : showPairingChoices,
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Add trusted device'),
              ),
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () => runAction(() async {
                        final result = await session.files.chooseAndImport();
                        if (result == null) return null;
                        final backup = result.safetyBackupPath == null
                            ? ''
                            : ' A safety backup was created first.';
                        return 'Imported ${result.result.applied} changes from ${result.sourceDeviceName}; ${result.result.conflicts} conflicts.$backup';
                      }),
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('Import encrypted file'),
              ),
              if (busy)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Nearby on this network',
          child: nearby.isEmpty
              ? const Text(
                  'No trusted device found yet. Open JustNumbers on both devices and connect them to the same Wi-Fi, or use an encrypted file.',
                  style: TextStyle(color: muted),
                )
              : Column(
                  children: nearby
                      .map(
                        (peer) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.wifi, color: forest),
                          title: Text(peer.displayName),
                          subtitle: Text(peer.address.address),
                          trailing: FilledButton.icon(
                            onPressed: busy
                                ? null
                                : () => runAction(() async {
                                    final result = await session.syncWith(peer);
                                    return 'Local sync complete: ${result.applied} applied, ${result.conflicts} conflicts.';
                                  }),
                            icon: const Icon(Icons.sync),
                            label: const Text('Sync now'),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Trusted devices',
          child: devices.isEmpty
              ? const EmptyState(
                  icon: Icons.devices_other,
                  title: 'No paired devices',
                  message:
                      'Pair a phone or computer on the same local network.',
                )
              : Column(children: devices.map(deviceRow).toList()),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Automatic sync',
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: session.automatic,
            onChanged: busy ? null : session.setAutomatic,
            title: const Text(
              'Sync automatically when a trusted device is nearby',
            ),
            subtitle: const Text(
              'Runs while JustNumbers is open and unlocked on both devices. Uses only devices you approved.',
            ),
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Recent activity',
          child: history.isEmpty
              ? const Text(
                  'No sync activity yet.',
                  style: TextStyle(color: muted),
                )
              : Column(
                  children: history
                      .take(10)
                      .map(
                        (entry) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            entry.status == 'failed'
                                ? Icons.error_outline
                                : Icons.check_circle_outline,
                            color: entry.status == 'failed'
                                ? Colors.red
                                : forest,
                          ),
                          title: Text(
                            '${entry.direction} • ${entry.method} • ${entry.status}',
                          ),
                          subtitle: Text(
                            '${entry.changeCount} changes • ${entry.conflictCount} conflicts • ${entry.startedAt.toLocal()}',
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    ),
  );

  Widget conflictRow(SyncConflict conflict) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.call_split, color: expenseColor),
    title: Text('${conflict.recordType} • ${shortId(conflict.recordId)}'),
    subtitle: Text(
      'Different fields: ${(jsonDecode(conflict.differingFieldsJson) as List).join(', ')}',
    ),
    trailing: Wrap(
      spacing: 8,
      children: [
        OutlinedButton(
          onPressed: busy
              ? null
              : () => runAction(() async {
                  await widget.controller.database.resolveSyncConflict(
                    conflict.id,
                    'local',
                  );
                  return 'Conflict resolved with this device’s version.';
                }),
          child: const Text('Keep local'),
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => runAction(() async {
                  await widget.controller.database.resolveSyncConflict(
                    conflict.id,
                    'remote',
                  );
                  return 'Conflict resolved with the other device’s version.';
                }),
          child: const Text('Keep remote'),
        ),
      ],
    ),
  );

  Widget deviceRow(TrustedDevice device) => ListTile(
    contentPadding: EdgeInsets.zero,
    isThreeLine: true,
    leading: CircleAvatar(
      backgroundColor: device.trustStatus == 'trusted' ? mint : line,
      child: Icon(
        device.deviceType == 'android' ? Icons.phone_android : Icons.computer,
        color: forest,
      ),
    ),
    title: Text(device.displayName),
    subtitle: Text(
      '${device.deviceId}\n${device.trustStatus == 'trusted' ? 'Trusted' : 'Revoked'} • paired ${device.pairedAt.toLocal()} • Full ledger\nLocal network + encrypted files${lastSync(device.deviceId)}',
    ),
    trailing: Wrap(
      spacing: 6,
      children: [
        if (device.trustStatus == 'trusted')
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () => runAction(() async {
                    final path = await session.files.exportFor(device.deviceId);
                    return path == null
                        ? null
                        : 'Encrypted sync file saved to $path';
                  }),
            icon: const Icon(Icons.ios_share, size: 18),
            label: const Text('Export'),
          ),
        IconButton(
          tooltip: 'Rename device',
          onPressed: device.trustStatus == 'trusted' && !busy
              ? () => renameDevice(device)
              : null,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Revoke trust',
          onPressed: device.trustStatus == 'trusted' && !busy
              ? () => revokeDevice(device)
              : null,
          icon: const Icon(Icons.link_off),
        ),
      ],
    ),
  );

  String lastSync(String id) {
    final matches = history.where(
      (entry) => entry.peerDeviceId == id && entry.status == 'success',
    );
    return matches.isEmpty
        ? ' • Never synchronized'
        : ' • Last sync ${matches.first.startedAt.toLocal()}';
  }

  Future<void> renameDevice(TrustedDevice device) async {
    final field = TextEditingController(text: device.displayName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename trusted device'),
        content: TextField(
          controller: field,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Device name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, field.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    field.dispose();
    if (name == null || name.trim().isEmpty) return;
    await widget.controller.database.renameTrustedDevice(device.deviceId, name);
    await reload();
  }

  Future<void> revokeDevice(TrustedDevice device) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Revoke ${device.displayName}?'),
        content: const Text(
          'Future syncs and files from this identity will be rejected. Existing finance records remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );
    if (approved == true) {
      await widget.controller.database.revokeDevice(device.deviceId);
      await reload();
    }
  }

  Future<void> showPairingChoices() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pair a trusted device'),
        content: const Text(
          'Both devices must have JustNumbers open on the same Wi-Fi or hotspot. Camera access is used only when you choose Scan QR.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          OutlinedButton.icon(
            onPressed: Platform.isAndroid || Platform.isIOS
                ? () => Navigator.pop(context, 'scan')
                : null,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan QR'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, 'show'),
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Show QR'),
          ),
        ],
      ),
    );
    if (choice == 'show') await hostPairing();
    if (choice == 'scan') await scanPairing();
  }

  Future<void> hostPairing() async {
    PairingHostSession? session;
    try {
      session = await widget.session.pairing.host(
        deviceName: SyncSession.deviceName,
        deviceType: Platform.isAndroid ? 'android' : Platform.operatingSystem,
      );
      if (!mounted) {
        await session.close();
        return;
      }
      final approved = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Scan this QR on the other device'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
          ],
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(data: session!.offer.encode(), size: 250),
                const SizedBox(height: 12),
                const Text('Expires in three minutes.'),
                const SizedBox(height: 14),
                FutureBuilder<PairingCandidate>(
                  future: session.candidate,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return Text('${snapshot.error}');
                    if (!snapshot.hasData) {
                      return const Text('Waiting for the other device…');
                    }
                    return Column(
                      children: [
                        Text('Compare on ${snapshot.data!.displayName}:'),
                        _VerificationCode(snapshot.data!.verificationCode),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Codes differ'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Codes match'),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
      await session.confirm(approved == true);
      if (approved == true && mounted) await widget.session.paired();
      if (mounted) await reload();
    } catch (error) {
      showNotice('Pairing failed: $error');
    } finally {
      await session?.close();
    }
  }

  Future<void> scanPairing() async {
    final encoded = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const _ScannerPage()));
    if (encoded == null || !mounted) return;
    PairingJoinSession? session;
    try {
      session = await widget.session.pairing.join(
        encoded,
        deviceName: SyncSession.deviceName,
        deviceType: Platform.isAndroid ? 'android' : Platform.operatingSystem,
      );
      if (!mounted) {
        await session.close();
        return;
      }
      final candidate = session.candidate;
      final approved = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text('Verify ${candidate.displayName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Confirm the same code is visible on the other device:',
              ),
              _VerificationCode(candidate.verificationCode),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Codes differ'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Codes match'),
            ),
          ],
        ),
      );
      await session.confirm(approved == true);
      if (approved == true && mounted) await widget.session.paired();
      if (mounted) await reload();
    } catch (error) {
      showNotice('Pairing failed: $error');
    } finally {
      await session?.close();
    }
  }

  String shortId(String value) =>
      value.length <= 12 ? value : value.substring(0, 12);
}

class _ScannerPage extends StatefulWidget {
  const _ScannerPage();

  @override
  State<_ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<_ScannerPage> {
  bool found = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan pairing QR')),
    body: MobileScanner(
      onDetect: (capture) {
        if (found) return;
        final value = capture.barcodes.firstOrNull?.rawValue;
        if (value == null) return;
        found = true;
        Navigator.pop(context, value);
      },
    ),
  );
}

class _VerificationCode extends StatelessWidget {
  const _VerificationCode(this.value);

  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: SelectableText(
      value,
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: 6,
      ),
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: forest),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: muted)),
                  const SizedBox(height: 3),
                  Tooltip(
                    message: value,
                    child: Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
