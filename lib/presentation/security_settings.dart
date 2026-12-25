import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../application/app_controller.dart';
import '../application/file_export_service.dart';
import '../security/security_controller.dart';
import '../security/security_store.dart';
import '../security/screen_capture_protection.dart';
import '../security/native_session_events.dart';
import 'app.dart';
import 'security_gate.dart';
import 'security_scope.dart';

class SecuritySettingsSection extends StatelessWidget {
  const SecuritySettingsSection({super.key, required this.appController});
  final AppController appController;

  @override
  Widget build(BuildContext context) {
    final security = SecurityScope.of(context);
    final config = security.config!;
    final captureProtectionDescription = switch (defaultTargetPlatform) {
      TargetPlatform.windows =>
        'Blocks compliant screenshot and screen-recording tools. This is '
            'best-effort and cannot stop a camera.',
      TargetPlatform.android =>
        'Uses Android secure-window protection for screenshots, recording, '
            'casting, and app previews.',
      TargetPlatform.iOS =>
        'Hides details during recording, mirroring, and screen sharing. iOS '
            'cannot block still screenshots.',
      _ => 'Capture protection is not available on this platform.',
    };
    return Column(
      children: [
        SectionCard(
          title: 'Protection status',
          child: Column(
            children: [
              _StatusRow(
                label: 'App lock',
                value: config.appLockEnabled ? 'Enabled' : 'Disabled',
                icon: config.appLockEnabled ? Icons.lock : Icons.lock_open,
              ),
              ValueListenableBuilder<CaptureProtectionState>(
                valueListenable: ScreenCaptureProtection.status,
                builder: (context, state, _) => _StatusRow(
                  label: 'Screen capture',
                  value: switch (state) {
                    CaptureProtectionState.checking => 'Checking OS response…',
                    CaptureProtectionState.enabled =>
                      'OS enabled · best effort',
                    CaptureProtectionState.disabled => 'Allowed by app',
                    CaptureProtectionState.unsupported =>
                      'Unavailable on this platform',
                    CaptureProtectionState.failed =>
                      'Not confirmed · OS request failed',
                  },
                  icon: state == CaptureProtectionState.enabled
                      ? Icons.screenshot_monitor_outlined
                      : Icons.warning_amber_rounded,
                ),
              ),
              _StatusRow(
                label: 'Database encryption',
                value: security.databaseEncryptionVerified
                    ? 'Enabled — SQLCipher verified'
                    : 'Not verified',
                icon: Icons.enhanced_encryption_outlined,
              ),
              if (defaultTargetPlatform == TargetPlatform.windows)
                ValueListenableBuilder<bool?>(
                  valueListenable: NativeSessionEvents.available,
                  builder: (context, available, _) => _StatusRow(
                    label: 'Windows session monitoring',
                    value: available == null
                        ? 'Checking…'
                        : available
                        ? 'Registered with Windows'
                        : 'Unavailable · use Lock now before sleep',
                    icon: available == true
                        ? Icons.desktop_windows
                        : Icons.warning_amber_rounded,
                  ),
                ),
              _StatusRow(
                label: 'Quick unlock',
                value: config.quickUnlockEnabled
                    ? 'Operating-system authentication'
                    : 'None',
                icon: Icons.fingerprint,
              ),
              _StatusRow(
                label: 'Recovery key',
                value: config.recoveryConfirmed ? 'Confirmed' : 'Unconfirmed',
                icon: Icons.key_outlined,
              ),
              FutureBuilder(
                future: appController.database.getTrustedDevices(),
                builder: (context, snapshot) => _StatusRow(
                  label: 'Trusted devices',
                  value: snapshot.hasData
                      ? snapshot.data!
                            .where((device) => device.revokedAt == null)
                            .length
                            .toString()
                      : 'Checking…',
                  icon: Icons.devices_outlined,
                ),
              ),
              FutureBuilder<String?>(
                future: appController.database.getSetting('last_backup_at'),
                builder: (context, snapshot) {
                  final savedAt = DateTime.tryParse(snapshot.data ?? '');
                  return _StatusRow(
                    label: 'Last manual backup',
                    value: savedAt == null
                        ? 'Not yet'
                        : DateFormat(
                            'd MMM yyyy, HH:mm',
                          ).format(savedAt.toLocal()),
                    icon: Icons.backup_outlined,
                    showDivider: false,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'App lock',
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: config.appLockEnabled,
                title: const Text('Automatic UI locking'),
                subtitle: const Text(
                  'Disabling this does not decrypt the database or remove '
                  'recovery. The database remains encrypted.',
                ),
                onChanged: (enabled) =>
                    _toggleAppLock(context, security, enabled),
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: config.screenCaptureProtectionEnabled,
                title: const Text('Prevent screen capture'),
                subtitle: Text(captureProtectionDescription),
                secondary: const Icon(
                  Icons.screenshot_monitor_outlined,
                  color: forest,
                ),
                onChanged: security.updateScreenCaptureProtection,
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.password_outlined, color: forest),
                title: Text(
                  config.credentialType == CredentialType.pin
                      ? 'Change PIN or switch to passphrase'
                      : 'Change passphrase or switch to PIN',
                ),
                subtitle: const Text(
                  'Only the ledger-key wrapper changes; the database is not re-encrypted.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _changeCredential(context, security),
              ),
              if (security.deviceAuthenticationAvailable) ...[
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: config.quickUnlockEnabled,
                  title: const Text('Use device authentication'),
                  subtitle: const Text(
                    'Uses the operating system result only; biometric data is never received.',
                  ),
                  onChanged: (enabled) =>
                      _toggleQuickUnlock(context, security, enabled),
                ),
              ],
              const Divider(),
              DropdownButtonFormField<int>(
                initialValue: config.autoLockSeconds,
                decoration: const InputDecoration(
                  labelText: 'Automatic-lock delay',
                ),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Immediately')),
                  DropdownMenuItem(value: 60, child: Text('After 1 minute')),
                  DropdownMenuItem(value: 300, child: Text('After 5 minutes')),
                  DropdownMenuItem(value: 900, child: Text('After 15 minutes')),
                  DropdownMenuItem(
                    value: 1800,
                    child: Text('After 30 minutes'),
                  ),
                  DropdownMenuItem(
                    value: -1,
                    child: Text('Never automatically'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) security.updateAutoLock(value);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: config.lockOnBackground,
                title: const Text('Auto-lock when app loses focus'),
                subtitle: const Text(
                  'Starts the selected delay. Financial content is covered '
                  'immediately while you use another app.',
                ),
                onChanged: (value) =>
                    security.updateLifecycleSettings(lockOnBackground: value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: config.lockWhenMinimized,
                title: const Text('Auto-lock when minimized'),
                subtitle: const Text('Uses the selected automatic-lock delay.'),
                onChanged: (value) =>
                    security.updateLifecycleSettings(lockWhenMinimized: value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: config.lockOnSleep,
                title: const Text('Lock after sleep or session interruption'),
                onChanged: (value) =>
                    security.updateLifecycleSettings(lockOnSleep: value),
              ),
              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: () => security.lock(reason: 'manual'),
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Lock Now'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Recovery',
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fact_check_outlined, color: forest),
                title: const Text('Test recovery key'),
                subtitle: Text(
                  config.recoveryConfirmed
                      ? 'Confirmed. You can test it again at any time.'
                      : 'Not yet confirmed. Test the saved key now.',
                ),
                trailing: OutlinedButton(
                  onPressed: () => _testRecovery(context, security),
                  child: const Text('Test'),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.autorenew, color: forest),
                title: const Text('Generate a new recovery key'),
                subtitle: const Text(
                  'Replaces the local recovery key. Older backups still need the key they were created with; keep those keys until the old backups are no longer needed.',
                ),
                trailing: OutlinedButton(
                  onPressed: () => _regenerateRecovery(context, security),
                  child: const Text('Regenerate'),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined, color: forest),
                title: const Text('Export recovery instructions'),
                subtitle: const Text(
                  'Verifies your saved recovery key before creating a local text document.',
                ),
                trailing: OutlinedButton(
                  onPressed: () => _exportRecovery(context, security),
                  child: const Text('Export'),
                ),
              ),
              const Divider(),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.phonelink_lock_outlined, color: muted),
                title: Text('Trusted-device recovery'),
                subtitle: Text(
                  'Requires the paired-device recovery protocol. Existing sync pairing alone is not treated as recovery authorization.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Local security log',
          child: Column(
            children: [
              if (config.log.isEmpty)
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('No security events recorded'),
                )
              else
                for (final event in config.log.reversed.take(12))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.shield_outlined, size: 20),
                    title: Text(event.type.replaceAll('_', ' ')),
                    subtitle: Text(
                      DateFormat(
                        'd MMM yyyy, HH:mm',
                      ).format(event.at.toLocal()),
                    ),
                    trailing: event.detail == null ? null : Text(event.detail!),
                  ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: config.log.isEmpty
                      ? null
                      : security.clearSecurityLog,
                  child: const Text('Clear local security log'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<String?> _askSecret(
    BuildContext context,
    String title,
    String label,
  ) async {
    final input = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: input,
          autofocus: true,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [],
          decoration: InputDecoration(labelText: label),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    input.clear();
    input.dispose();
    return result;
  }

  Future<void> _toggleAppLock(
    BuildContext context,
    SecurityController security,
    bool enabled,
  ) async {
    final credential = await _askSecret(
      context,
      enabled ? 'Enable automatic app lock' : 'Disable automatic app lock?',
      'Current PIN or passphrase',
    );
    if (credential == null || !context.mounted) return;
    if (!enabled) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Keep database encryption'),
          content: const Text(
            'Only automatic UI locking will be disabled. SQLCipher database encryption and recovery wrappers remain enabled. Quick unlock remains configured.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Disable UI locking'),
            ),
          ],
        ),
      );
      if (accepted != true) return;
    }
    try {
      await security.setAppLockEnabled(enabled, credential);
    } catch (error) {
      if (context.mounted) _show(context, error.toString());
    }
  }

  Future<void> _toggleQuickUnlock(
    BuildContext context,
    SecurityController security,
    bool enabled,
  ) async {
    final credential = await _askSecret(
      context,
      enabled
          ? 'Enable device authentication'
          : 'Disable device authentication',
      'Current PIN or passphrase',
    );
    if (credential == null) return;
    try {
      await security.setQuickUnlock(enabled, credential);
    } catch (error) {
      if (context.mounted) _show(context, error.toString());
    }
  }

  Future<void> _changeCredential(
    BuildContext context,
    SecurityController security,
  ) async {
    final current = await _askSecret(
      context,
      'Authenticate before changing the lock',
      'Current PIN or passphrase',
    );
    if (current == null || !context.mounted) return;
    var type = security.config!.credentialType;
    final first = TextEditingController();
    final second = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Set a new local credential'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<CredentialType>(
                segments: const [
                  ButtonSegment(value: CredentialType.pin, label: Text('PIN')),
                  ButtonSegment(
                    value: CredentialType.passphrase,
                    label: Text('Passphrase'),
                  ),
                ],
                selected: {type},
                onSelectionChanged: (value) =>
                    setDialogState(() => type = value.single),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: first,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New credential'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: second,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm new credential',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Change credential'),
            ),
          ],
        ),
      ),
    );
    final newCredential = first.text;
    final matches = newCredential == second.text;
    first.clear();
    second.clear();
    first.dispose();
    second.dispose();
    if (accepted != true) return;
    if (!matches) {
      if (context.mounted) _show(context, 'The new credentials did not match.');
      return;
    }
    try {
      await security.changeCredential(
        currentCredential: current,
        newType: type,
        newCredential: newCredential,
      );
      if (context.mounted) {
        _show(context, 'Credential changed. The database remained encrypted.');
      }
    } catch (error) {
      if (context.mounted) _show(context, error.toString());
    }
  }

  Future<void> _testRecovery(
    BuildContext context,
    SecurityController security,
  ) async {
    final key = await _askSecret(context, 'Test recovery key', 'Recovery key');
    if (key == null) return;
    final success = await security.testRecoveryKey(key);
    if (context.mounted) {
      _show(
        context,
        success
            ? 'Recovery key verified.'
            : 'The recovery key was not accepted.',
      );
    }
  }

  Future<void> _regenerateRecovery(
    BuildContext context,
    SecurityController security,
  ) async {
    final credential = await _askSecret(
      context,
      'Authenticate to replace the recovery key',
      'Current PIN or passphrase',
    );
    if (credential == null) return;
    try {
      final key = await security.regenerateRecoveryKey(credential);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('New recovery key'),
          content: SelectableText(
            key,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('I saved it'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (context.mounted) _show(context, error.toString());
    }
  }

  Future<void> _exportRecovery(
    BuildContext context,
    SecurityController security,
  ) async {
    final session = security.appController;
    final key = await _askSecret(
      context,
      'Verify the recovery key before export',
      'Recovery key',
    );
    if (key == null) return;
    bool active() =>
        context.mounted &&
        security.state == SecurityState.unlocked &&
        identical(security.appController, session);
    try {
      if (!context.mounted || !active()) return;
      final document = await security.prepareRecoveryDocument(key);
      if (!context.mounted || !active()) return;
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Save an unencrypted recovery key?'),
          content: const Text(
            'Anyone with this key and your encrypted backup may access your finances. Store it separately in a private location. Locking cannot recall bytes already given to the system save dialog.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save recovery document'),
            ),
          ],
        ),
      );
      if (accepted != true || !active()) return;
      final path = await const FileExportService().saveText(
        title: 'Save JustNumbers recovery document',
        fileName: 'JustNumbers-Recovery.txt',
        extension: 'txt',
        content: document,
        isSessionActive: active,
      );
      if (context.mounted && path != null && active()) {
        _show(context, 'Recovery document exported. Store it securely.');
      }
    } catch (error) {
      if (context.mounted && active()) {
        _show(context, 'Recovery export failed: $error');
      }
    }
  }

  void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.icon,
    this.showDivider = true,
  });
  final String label;
  final String value;
  final IconData icon;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: forest),
        title: Text(label),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      if (showDivider) const Divider(height: 1),
    ],
  );
}

class DestructiveResetSection extends StatelessWidget {
  const DestructiveResetSection({super.key});

  @override
  Widget build(BuildContext context) {
    final security = SecurityScope.of(context);
    return SectionCard(
      title: 'Destructive reset',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          Icons.delete_forever_outlined,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Delete local data and start again'),
        subtitle: const Text(
          'Deletes the database and local recovery material. External backups are preserved.',
        ),
        trailing: OutlinedButton(
          onPressed: () => showResetDialog(context, security),
          child: const Text('Reset'),
        ),
      ),
    );
  }
}
