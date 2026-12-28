import 'package:justnumbers/application/file_picker_gateway.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';

import '../security/screen_capture_protection.dart';
import '../security/security_controller.dart';
import '../security/security_store.dart';
import '../security/native_session_events.dart';
import '../application/reminder_gateway.dart';
import 'app.dart';
import 'security_scope.dart';

class SecurityApp extends StatefulWidget {
  const SecurityApp({super.key, required this.controller});
  final SecurityController controller;

  @override
  State<SecurityApp> createState() => _SecurityAppState();
}

class _SecurityAppState extends State<SecurityApp> with WidgetsBindingObserver {
  Timer? timer;
  bool privacyShield = false;
  bool? appliedCaptureProtection;
  final navigatorKey = GlobalKey<NavigatorState>();
  late SecurityState previousSecurityState;
  static const sessionEvents = NativeSessionEvents.channel;
  Future<void>? nativeLock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_syncCaptureProtection);
    widget.controller.addListener(_dismissRoutesWhenLocked);
    previousSecurityState = widget.controller.state;
    _syncCaptureProtection();
    sessionEvents.setMethodCallHandler((call) async {
      if (call.method == 'sessionLocked' || call.method == 'suspend') {
        if (mounted) setState(() => privacyShield = true);
        await (nativeLock ??= _handleNativeLock().whenComplete(
          () => nativeLock = null,
        ));
      } else if (call.method == 'resumed') {
        await _resumeFromBackground();
      }
    });
    unawaited(NativeSessionEvents.checkAvailability());
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => widget.controller.evaluateAutomaticLock(),
    );
  }

  Future<void> _handleNativeLock() async {
    if (widget.controller.state == SecurityState.confirmRecovery) {
      await widget.controller.lock(reason: 'native_session_during_recovery');
    } else {
      await widget.controller.handleBackground(sleepOrSession: true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      unawaited(widget.controller.handleBackground());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (mounted) setState(() => privacyShield = true);
      if (widget.controller.state == SecurityState.confirmRecovery) {
        unawaited(widget.controller.lock(reason: 'background_during_recovery'));
        return;
      }
      unawaited(
        widget.controller.handleBackground(
          minimized: state == AppLifecycleState.hidden,
          sleepOrSession: state == AppLifecycleState.detached,
        ),
      );
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_resumeFromBackground());
    }
  }

  void _dismissRoutesWhenLocked() {
    final current = widget.controller.state;
    if ((previousSecurityState == SecurityState.unlocked ||
            previousSecurityState == SecurityState.confirmRecovery) &&
        current != previousSecurityState) {
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    previousSecurityState = current;
  }

  void _syncCaptureProtection() {
    final enabled =
        widget.controller.config?.screenCaptureProtectionEnabled ?? true;
    if (appliedCaptureProtection == enabled) return;
    appliedCaptureProtection = enabled;
    unawaited(ScreenCaptureProtection.setEnabled(enabled));
  }

  Future<void> _resumeFromBackground() async {
    await nativeLock;
    if (!mounted) return;
    await widget.controller.evaluateAutomaticLock();
    if (!mounted) return;
    appliedCaptureProtection = null;
    _syncCaptureProtection();
    unawaited(NativeSessionEvents.checkAvailability());
    if (widget.controller.state == SecurityState.unlocked) {
      widget.controller.registerUserInteraction();
    }
    setState(() => privacyShield = false);
  }

  @override
  void didUpdateWidget(covariant SecurityApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_syncCaptureProtection);
      oldWidget.controller.removeListener(_dismissRoutesWhenLocked);
      widget.controller.addListener(_syncCaptureProtection);
      widget.controller.addListener(_dismissRoutesWhenLocked);
      previousSecurityState = widget.controller.state;
      appliedCaptureProtection = null;
      _syncCaptureProtection();
    }
  }

  @override
  void dispose() {
    sessionEvents.setMethodCallHandler(null);
    timer?.cancel();
    widget.controller.removeListener(_syncCaptureProtection);
    widget.controller.removeListener(_dismissRoutesWhenLocked);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigatorKey,
    title: 'JustNumbers',
    debugShowCheckedModeBanner: false,
    theme: buildJustNumbersTheme(),
    home: SecurityScope(
      controller: widget.controller,
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          if (privacyShield) return const PrivacyShield();
          final security = widget.controller;
          return switch (security.state) {
            SecurityState.loading => const _LoadingScreen(),
            SecurityState.needsSetup => SetupLockScreen(controller: security),
            SecurityState.confirmRecovery => RecoveryConfirmationScreen(
              controller: security,
            ),
            SecurityState.locked => UnlockScreen(controller: security),
            SecurityState.unlocked => _UnlockedLedger(controller: security),
            SecurityState.error => _SecurityErrorScreen(controller: security),
          };
        },
      ),
    ),
  );
}

class _UnlockedLedger extends StatelessWidget {
  const _UnlockedLedger({required this.controller});
  final SecurityController controller;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => controller.registerUserInteraction(),
    child: Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent) controller.registerUserInteraction();
        return KeyEventResult.ignored;
      },
      child: AnimatedBuilder(
        animation: controller.appController!,
        builder: (context, _) => AppShell(
          key: ObjectKey(controller.appController),
          controller: controller.appController!,
        ),
      ),
    ),
  );
}

class PrivacyShield extends StatelessWidget {
  const PrivacyShield({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ink,
    body: Center(
      child: Semantics(
        label: 'JustNumbers privacy screen',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(),
            SizedBox(height: 18),
            Text(
              'Financial details hidden',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _SecurityErrorScreen extends StatelessWidget {
  const _SecurityErrorScreen({required this.controller});
  final SecurityController controller;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.gpp_bad_outlined, size: 54),
              const SizedBox(height: 16),
              Text(
                controller.error ?? 'Local security could not be initialized.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: controller.initialize,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SetupLockScreen extends StatefulWidget {
  const SetupLockScreen({super.key, required this.controller});
  final SecurityController controller;

  @override
  State<SetupLockScreen> createState() => _SetupLockScreenState();
}

class _SetupLockScreenState extends State<SetupLockScreen> {
  final formKey = GlobalKey<FormState>();
  final credential = TextEditingController();
  final confirmation = TextEditingController();
  final backupRecoveryKey = TextEditingController();
  String? backupPath;
  CredentialType type = CredentialType.pin;
  bool obscure = true;
  bool quickUnlock = false;
  int autoLock = 300;
  String? message;

  @override
  void dispose() {
    credential.dispose();
    confirmation.dispose();
    backupRecoveryKey.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final warning = type == CredentialType.pin
        ? widget.controller.pinWarning(credential.text)
        : null;
    if (warning != null) {
      final continueAnyway = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Easy-to-guess PIN'),
          content: Text(warning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Choose another'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue anyway'),
            ),
          ],
        ),
      );
      if (continueAnyway != true) return;
    }
    try {
      if (backupPath != null) {
        await widget.controller.restoreFreshInstallation(
          path: backupPath!,
          recoveryKey: backupRecoveryKey.text,
          credentialType: type,
          credential: credential.text,
          autoLockSeconds: autoLock,
        );
      } else {
        await widget.controller.setup(
          credentialType: type,
          credential: credential.text,
          recoveryConfirmed: false,
          autoLockSeconds: autoLock,
          enableQuickUnlock: quickUnlock,
        );
      }
      if (mounted) {
        credential.clear();
        confirmation.clear();
        backupRecoveryKey.clear();
      }
    } catch (exception) {
      await widget.controller.initialize();
      if (mounted) {
        setState(() {
          message =
              widget.controller.error ?? 'Setup did not finish: $exception';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const BrandMark(),
                      const SizedBox(height: 20),
                      Text(
                        'Protect your local ledger',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Protect your financial records with a local lock. '
                        'Your PIN, password, biometric access, encryption '
                        'keys, and recovery information are not sent to us.',
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No account is required. We cannot reset your PIN or '
                        'recover your encrypted records because we do not '
                        'store your credentials or encryption keys.',
                        style: TextStyle(color: muted),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: widget.controller.busy
                            ? null
                            : () async {
                                final selection = await FilePickerGateway
                                    .platform
                                    .pickFiles(
                                      dialogTitle: 'Restore an encrypted JustNumbers backup',
                                      type: FileType.custom,
                                      allowedExtensions: ['jnbak'],
                                    );
                                if (!mounted) return;
                                final path = selection?.files.single.path;
                                if (path != null) {
                                  setState(() {
                                    backupPath = path;
                                    message = null;
                                  });
                                }
                              },
                        icon: const Icon(Icons.restore),
                        label: Text(
                          backupPath == null
                              ? 'Restore a backup'
                              : 'Choose another backup',
                        ),
                      ),
                      if (backupPath != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Selected backup: ${backupPath!.split(RegExp(r"[/\\]")).last}',
                        ),
                        const Text(
                          'Enter the recovery key saved when this backup was created, then choose a new PIN or passphrase below. Device trust is not restored; pair your other devices again.',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: backupRecoveryKey,
                          obscureText: true,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: const InputDecoration(
                            labelText: 'Backup recovery key',
                          ),
                          validator: (value) =>
                              backupPath != null && (value ?? '').trim().isEmpty
                              ? 'Enter the recovery key for this backup.'
                              : null,
                        ),
                        TextButton(
                          onPressed: widget.controller.busy
                              ? null
                              : () => setState(() {
                                  backupPath = null;
                                  backupRecoveryKey.clear();
                                }),
                          child: const Text('Start a new ledger instead'),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SegmentedButton<CredentialType>(
                        segments: const [
                          ButtonSegment(
                            value: CredentialType.pin,
                            label: Text('PIN'),
                            icon: Icon(Icons.pin_outlined),
                          ),
                          ButtonSegment(
                            value: CredentialType.passphrase,
                            label: Text('Passphrase'),
                            icon: Icon(Icons.password_outlined),
                          ),
                        ],
                        selected: {type},
                        onSelectionChanged: (value) => setState(() {
                          type = value.single;
                          credential.clear();
                          confirmation.clear();
                        }),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: credential,
                        obscureText: obscure,
                        keyboardType: type == CredentialType.pin
                            ? TextInputType.number
                            : TextInputType.text,
                        inputFormatters: type == CredentialType.pin
                            ? [FilteringTextInputFormatter.digitsOnly]
                            : const [],
                        autofillHints: const [],
                        decoration: InputDecoration(
                          labelText: type == CredentialType.pin
                              ? 'PIN (at least 6 digits)'
                              : 'Password or passphrase',
                          suffixIcon: IconButton(
                            tooltip: obscure
                                ? 'Show credential'
                                : 'Hide credential',
                            onPressed: () => setState(() => obscure = !obscure),
                            icon: Icon(
                              obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) => widget.controller
                            .validateCredential(type, value ?? ''),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirmation,
                        obscureText: obscure,
                        keyboardType: type == CredentialType.pin
                            ? TextInputType.number
                            : TextInputType.text,
                        inputFormatters: type == CredentialType.pin
                            ? [FilteringTextInputFormatter.digitsOnly]
                            : const [],
                        autofillHints: const [],
                        decoration: InputDecoration(
                          labelText: type == CredentialType.pin
                              ? 'Confirm PIN'
                              : 'Confirm passphrase',
                        ),
                        validator: (value) => value != credential.text
                            ? 'The entries do not match.'
                            : null,
                        onFieldSubmitted: (_) => submit(),
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<int>(
                        initialValue: autoLock,
                        decoration: const InputDecoration(
                          labelText: 'Automatically lock',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 0,
                            child: Text('Immediately'),
                          ),
                          DropdownMenuItem(
                            value: 60,
                            child: Text('After 1 minute'),
                          ),
                          DropdownMenuItem(
                            value: 300,
                            child: Text('After 5 minutes'),
                          ),
                          DropdownMenuItem(
                            value: 900,
                            child: Text('After 15 minutes'),
                          ),
                          DropdownMenuItem(
                            value: 1800,
                            child: Text('After 30 minutes'),
                          ),
                          DropdownMenuItem(
                            value: -1,
                            child: Text('Never automatically'),
                          ),
                        ],
                        onChanged: (value) => autoLock = value ?? 300,
                      ),
                      if (widget.controller.deviceAuthenticationAvailable &&
                          backupPath == null)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: quickUnlock,
                          title: const Text('Enable device quick unlock'),
                          subtitle: const Text(
                            'Uses the operating system prompt. Your app '
                            'credential and biometric data remain local.',
                          ),
                          onChanged: (value) =>
                              setState(() => quickUnlock = value ?? false),
                        ),
                      if (message != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              message!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: widget.controller.busy ? null : submit,
                        icon: widget.controller.busy
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.enhanced_encryption_outlined),
                        label: Text(
                          backupPath == null
                              ? 'Encrypt and protect this ledger'
                              : 'Restore and set new lock',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class RecoveryConfirmationScreen extends StatefulWidget {
  const RecoveryConfirmationScreen({super.key, required this.controller});
  final SecurityController controller;

  @override
  State<RecoveryConfirmationScreen> createState() =>
      _RecoveryConfirmationScreenState();
}

class _RecoveryConfirmationScreenState
    extends State<RecoveryConfirmationScreen> {
  final confirmation = TextEditingController();
  bool copied = false;
  String? error;

  Future<void> finish(bool confirmed) async {
    if (!mounted || widget.controller.state != SecurityState.confirmRecovery) {
      return;
    }
    try {
      await widget.controller.finishRecoveryConfirmation(confirmed: confirmed);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not save confirmation. Please try again.',
        );
      }
    }
  }

  @override
  void dispose() {
    confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recovery = widget.controller.pendingRecoveryKey!;
    final lines = recovery.split('-');
    final display = '${lines.take(4).join('-')}\n${lines.skip(4).join('-')}';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.key_outlined, size: 46, color: forest),
                      const SizedBox(height: 16),
                      Text(
                        'Save your recovery key',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        SecurityController.recoveryWarning,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        label: 'Recovery key grouped into eight groups',
                        child: SelectableText(
                          display,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            height: 1.6,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () async {
                          final accepted = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Copy recovery key?'),
                              content: const Text(
                                'Clipboard contents may be visible to other '
                                'applications. Clear it after saving the key.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Copy'),
                                ),
                              ],
                            ),
                          );
                          if (accepted == true &&
                              mounted &&
                              widget.controller.state ==
                                  SecurityState.confirmRecovery) {
                            await Clipboard.setData(
                              ClipboardData(text: recovery),
                            );
                            if (mounted) setState(() => copied = true);
                          }
                        },
                        icon: const Icon(Icons.copy_outlined),
                        label: Text(
                          copied
                              ? 'Copied — clear clipboard after saving'
                              : 'Copy with warning',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: confirmation,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: const [],
                        decoration: const InputDecoration(
                          labelText: 'Re-enter the complete recovery key',
                        ),
                      ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: widget.controller.busy
                            ? null
                            : () async {
                                final matches =
                                    widget.controller.crypto
                                        .normalizeRecoveryKey(
                                          confirmation.text,
                                        ) ==
                                    widget.controller.crypto
                                        .normalizeRecoveryKey(recovery);
                                if (!matches) {
                                  setState(
                                    () => error =
                                        'The recovery key does not match.',
                                  );
                                  confirmation.clear();
                                  return;
                                }
                                await finish(true);
                              },
                        child: const Text('Confirm and continue'),
                      ),
                      TextButton(
                        onPressed: widget.controller.busy
                            ? null
                            : () async {
                                final accepted = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text(
                                      'Continue without confirmation?',
                                    ),
                                    content: const Text(
                                      SecurityController.recoveryWarning,
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Go back'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Accept risk'),
                                      ),
                                    ],
                                  ),
                                );
                                if (accepted == true) {
                                  await finish(false);
                                }
                              },
                        child: const Text(
                          'Continue without confirmed recovery',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key, required this.controller});
  final SecurityController controller;

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final credential = TextEditingController();
  bool obscure = true;
  String? message;
  Timer? countdown;

  @override
  void dispose() {
    countdown?.cancel();
    credential.dispose();
    super.dispose();
  }

  Future<void> unlock() async {
    final result = await widget.controller.unlock(credential.text);
    if (mounted) credential.clear();
    if (!result.success && mounted) {
      setState(() => message = result.message);
      if (result.retryAfter > Duration.zero) {
        countdown ??= Timer.periodic(
          const Duration(seconds: 1),
          (_) => mounted ? setState(() {}) : null,
        );
      }
    }
  }

  Future<void> recovery() async {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => const _RecoveryKeyDialog(),
    );
    if (value == null || !mounted) return;
    final result = await widget.controller.unlockWithRecovery(value);
    if (!result.success && mounted) setState(() => message = result.message);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.controller.config!;
    final retry = widget.controller.retryAfter;
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(child: BrandMark()),
                      const SizedBox(height: 18),
                      Text(
                        'JustNumbers is locked',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your encrypted ledger remains closed until local '
                        'authentication succeeds.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted),
                      ),
                      const SizedBox(height: 24),
                      if (!config.recoveryRequired)
                        TextField(
                          controller: credential,
                          autofocus: true,
                          obscureText: obscure,
                          keyboardType:
                              config.credentialType == CredentialType.pin
                              ? TextInputType.number
                              : TextInputType.text,
                          inputFormatters:
                              config.credentialType == CredentialType.pin
                              ? [FilteringTextInputFormatter.digitsOnly]
                              : const [],
                          autofillHints: const [],
                          decoration: InputDecoration(
                            labelText:
                                config.credentialType == CredentialType.pin
                                ? 'PIN'
                                : 'Passphrase',
                            suffixIcon: IconButton(
                              tooltip: obscure
                                  ? 'Show credential'
                                  : 'Hide credential',
                              onPressed: () =>
                                  setState(() => obscure = !obscure),
                              icon: Icon(
                                obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          onSubmitted: retry == Duration.zero
                              ? (_) => unlock()
                              : null,
                        ),
                      if (message != null) ...[
                        const SizedBox(height: 10),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            message!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                      if (retry > Duration.zero) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Try again in ${retry.inSeconds + 1} seconds.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 18),
                      if (!config.recoveryRequired)
                        FilledButton(
                          onPressed:
                              widget.controller.busy || retry > Duration.zero
                              ? null
                              : unlock,
                          child: const Text('Unlock'),
                        ),
                      if (config.quickUnlockEnabled)
                        OutlinedButton.icon(
                          onPressed: widget.controller.busy
                              ? null
                              : () async {
                                  final result = await widget.controller
                                      .unlockWithDeviceAuthentication();
                                  if (!result.success && mounted) {
                                    setState(() => message = result.message);
                                  }
                                },
                          icon: const Icon(Icons.fingerprint),
                          label: const Text('Use device authentication'),
                        ),
                      TextButton(
                        onPressed: widget.controller.busy ? null : recovery,
                        child: const Text('Recovery options'),
                      ),
                      TextButton(
                        onPressed: () =>
                            showResetDialog(context, widget.controller),
                        child: const Text('Delete local data and start again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecoveryKeyDialog extends StatefulWidget {
  const _RecoveryKeyDialog();
  @override
  State<_RecoveryKeyDialog> createState() => _RecoveryKeyDialogState();
}

class _RecoveryKeyDialogState extends State<_RecoveryKeyDialog> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Use recovery key'),
    content: TextField(
      controller: input,
      autofocus: true,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: const [],
      decoration: const InputDecoration(
        labelText: 'Recovery key',
        helperText: 'The key stays on this device.',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, input.text),
        child: const Text('Recover'),
      ),
    ],
  );
}

Future<void> showResetDialog(
  BuildContext context,
  SecurityController controller,
) async {
  final confirmation = TextEditingController();
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Permanently delete local data?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'This deletes the encrypted local database, local key wrappers, '
            'and temporary database files. External backups are preserved. '
            'The deleted records will be unrecoverable.',
          ),
          const SizedBox(height: 14),
          const Text('Type DELETE LOCAL DATA to continue.'),
          const SizedBox(height: 8),
          TextField(controller: confirmation, autofocus: true),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, confirmation.text == 'DELETE LOCAL DATA'),
          child: const Text('Delete local data'),
        ),
      ],
    ),
  );
  final phrase = confirmation.text;
  confirmation.dispose();
  if (accepted != true || !context.mounted) return;
  final finalAccepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Final confirmation'),
      content: const Text(
        'There is no account-based undo. Continue only if you understand '
        'that the local encrypted records cannot be recovered.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep my data'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete permanently'),
        ),
      ],
    ),
  );
  if (finalAccepted == true) {
    await controller.destructiveReset(phrase);
    try {
      await ReminderGateway.platform.replaceAll(const []);
    } catch (_) {
      // The ledger is already gone; a leftover reminder must not hide that.
    }
  }
}
