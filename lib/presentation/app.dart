import 'dart:async';

import 'package:flutter/material.dart';

import '../application/app_controller.dart';
import '../application/reminder_coordinator.dart';
import '../security/security_controller.dart';
import '../sync/sync_session.dart';
import 'pages.dart';
import 'security_scope.dart';

const ink = Color(0xFF17251F);
const forest = Color(0xFF174B38);
const forestDeep = Color(0xFF0D3327);
const mint = Color(0xFFDDE7D7);
const paper = Color(0xFFF2EEE5);
const parchment = Color(0xFFFFFCF5);
const surfaceLow = Color(0xFFE9E4D9);
const line = Color(0xFFD8CFBE);
const muted = Color(0xFF687168);
const clay = Color(0xFF9B5038);
const bronze = Color(0xFFB58A42);
const logoForest = Color(0xFF183B32);
const logoCream = Color(0xFFF3F0E6);
const logoOchre = Color(0xFFB98538);
const logoMonochrome = Color(0xFF1C2925);
const expenseColor = clay;
const transferColor = Color(0xFF496A78);

ThemeData buildJustNumbersTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: forest,
        brightness: Brightness.light,
        surface: parchment,
        error: clay,
      ).copyWith(
        primary: forest,
        onPrimary: Colors.white,
        secondary: bronze,
        onSecondary: ink,
        surface: parchment,
        onSurface: ink,
        outline: line,
        outlineVariant: const Color(0xFFE7E0D3),
      );
  const radius = BorderRadius.all(Radius.circular(12));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    fontFamily: 'Segoe UI',
    fontFamilyFallback: const ['Segoe UI Variable', 'Roboto', 'Noto Sans'],
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    focusColor: bronze.withValues(alpha: .24),
    hoverColor: forest.withValues(alpha: .06),
    splashColor: forest.withValues(alpha: .08),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: ink,
        fontSize: 38,
        height: 1.08,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
      ),
      headlineMedium: TextStyle(
        color: ink,
        fontSize: 28,
        height: 1.16,
        fontWeight: FontWeight.w700,
        letterSpacing: -.45,
      ),
      headlineSmall: TextStyle(
        color: ink,
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: TextStyle(
        color: ink,
        fontSize: 19,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: ink,
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(color: ink, fontSize: 15, height: 1.45),
      bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.42),
      bodySmall: TextStyle(color: muted, fontSize: 12, height: 1.4),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
    cardTheme: const CardThemeData(
      elevation: 2,
      shadowColor: Color(0x292A2118),
      color: parchment,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: line),
      ),
    ),
    dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: parchment,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      labelStyle: TextStyle(color: muted),
      hintStyle: TextStyle(color: Color(0xFF8B918B)),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: forest, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: forest,
        foregroundColor: Colors.white,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
        elevation: 2,
        shadowColor: const Color(0x4D0D3327),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: forest,
        minimumSize: const Size(44, 42),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: const BorderSide(color: line),
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: forest),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: parchment,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: Color(0x4D2A2118),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: line),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: forestDeep,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: forest,
      textColor: ink,
      contentPadding: EdgeInsets.symmetric(horizontal: 4),
      minVerticalPadding: 10,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: forest,
      linearTrackColor: mint,
    ),
  );
}

class JustNumbersApp extends StatelessWidget {
  const JustNumbersApp({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'JustNumbers',
    debugShowCheckedModeBanner: false,
    theme: buildJustNumbersTheme(),
    home: AnimatedBuilder(
      animation: controller,
      builder: (context, child) => AppShell(controller: controller),
    ),
  );
}

class Destination {
  const Destination(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const destinations = [
  Destination('Home', Icons.home_outlined, Icons.home_rounded),
  Destination('Transactions', Icons.receipt_long_outlined, Icons.receipt_long),
  Destination('Recurring', Icons.repeat_outlined, Icons.repeat_rounded),
  Destination('Loans', Icons.account_balance_outlined, Icons.account_balance),
  Destination('Reports', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
  Destination('Accounts', Icons.wallet_outlined, Icons.wallet_rounded),
  Destination('Planning', Icons.flag_outlined, Icons.flag_rounded),
  Destination('Sync', Icons.sync_outlined, Icons.sync_rounded),
  Destination('Settings', Icons.settings_outlined, Icons.settings),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});
  final AppController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  int selected = 0;
  late final ReminderCoordinator reminders;
  SyncSession? sync;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reminders = ReminderCoordinator(widget.controller);
    final security = SecurityScope.maybeRead(context);
    if (security?.state == SecurityState.unlocked &&
        security?.sessionBackupKey != null) {
      sync = SyncSession(controller: widget.controller, security: security!);
      unawaited(sync!.resume());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.refreshForCalendarChange());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    reminders.dispose();
    sync?.dispose();
    super.dispose();
  }

  void select(int value) {
    setState(() => selected = value);
    scaffoldKey.currentState?.closeDrawer();
  }

  Widget page() => switch (selected) {
    0 => HomePage(
      controller: widget.controller,
      onViewTransactions: () => select(1),
      onViewAccounts: () => select(5),
    ),
    1 => TransactionsPage(controller: widget.controller),
    2 => RecurringPage(controller: widget.controller),
    3 => LoansPage(controller: widget.controller),
    4 => ReportsPage(controller: widget.controller),
    5 => AccountsPage(controller: widget.controller),
    6 => PlanningPage(controller: widget.controller),
    7 when sync != null => SyncPage(
      controller: widget.controller,
      session: sync!,
    ),
    7 => const EmptyState(
      icon: Icons.sync_disabled,
      title: 'Sync is unavailable',
      message: 'Lock and unlock the ledger, then try again.',
    ),
    _ => SettingsPage(controller: widget.controller, reminders: reminders),
  };

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller.preparing) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Preparing your local ledger'),
              const SizedBox(height: 8),
              Text('${controller.preparationCompleted} records checked'),
            ],
          ),
        ),
      );
    }
    if (controller.loading && !controller.hasLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (controller.error != null && controller.snapshot == null) {
      return Scaffold(
        body: EmptyState(
          icon: Icons.error_outline,
          title: 'The local ledger could not be opened',
          message: controller.error!,
          action: FilledButton(
            onPressed: controller.initialize,
            child: const Text('Try again'),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final content = ColoredBox(
          color: paper,
          child: Column(
            children: [
              TopBar(
                title: destinations[selected].label,
                controller: controller,
                onMenu: wide
                    ? null
                    : () => scaffoldKey.currentState?.openDrawer(),
              ),
              if (controller.loading) const LinearProgressIndicator(),
              if (controller.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      const Text('Could not refresh your ledger'),
                      const Text('Showing the last loaded totals.'),
                      TextButton(
                        onPressed: controller.reload,
                        child: const Text('Retry refresh'),
                      ),
                    ],
                  ),
                ),
              Expanded(child: page()),
            ],
          ),
        );
        if (!wide) {
          return Scaffold(
            key: scaffoldKey,
            drawer: Drawer(
              width: 286,
              backgroundColor: forestDeep,
              child: LedgerNavigation(selected: selected, onSelected: select),
            ),
            body: SafeArea(child: content),
          );
        }
        return Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 252,
                child: LedgerNavigation(selected: selected, onSelected: select),
              ),
              Expanded(child: SafeArea(child: content)),
            ],
          ),
        );
      },
    );
  }
}

class LedgerNavigation extends StatelessWidget {
  const LedgerNavigation({
    super.key,
    required this.selected,
    required this.onSelected,
  });
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: forestDeep,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 26, 18, 20),
            child: Row(
              children: [
                BrandMark(),
                SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Just',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: 'Numbers',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: parchment,
                      fontSize: 19,
                      letterSpacing: -.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF315245), height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              itemCount: destinations.length,
              separatorBuilder: (context, index) => SizedBox(
                height: MediaQuery.sizeOf(context).height < 720 ? 1 : 5,
              ),
              itemBuilder: (context, index) {
                final item = destinations[index];
                final active = selected == index;
                return Semantics(
                  selected: active,
                  button: true,
                  child: Material(
                    color: active
                        ? const Color(0xFF285B47)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                      side: BorderSide(
                        color: active
                            ? const Color(0xFF3F705C)
                            : Colors.transparent,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => onSelected(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 3,
                              height: 24,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: active ? bronze : Colors.transparent,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            Icon(
                              active ? item.selectedIcon : item.icon,
                              color: active
                                  ? parchment
                                  : const Color(0xFFC8D3CD),
                              size: 21,
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: active
                                      ? Colors.white
                                      : const Color(0xFFD8E0DC),
                                  fontSize: 14,
                                  fontWeight: active
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF527466)),
                  ),
                  onPressed: () =>
                      SecurityScope.of(context).lock(reason: 'manual'),
                  icon: const Icon(Icons.lock_outline, size: 17),
                  label: const Text('Lock now'),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF123B2E),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: const Color(0xFF315245)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lock_outline, size: 17, color: bronze),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Offline • Stored locally',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Your ledger stays private on this device.',
                        style: TextStyle(
                          color: Color(0xFFB8C8C1),
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'JustNumbers Ledger Mark',
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LedgerMarkPainter(simplified: size <= 32)),
    ),
  );
}

class _LedgerMarkPainter extends CustomPainter {
  const _LedgerMarkPainter({required this.simplified});
  final bool simplified;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 1024;
    canvas.scale(scale, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(32, 32, 960, 960),
        const Radius.circular(224),
      ),
      Paint()..color = logoForest,
    );

    final markPaint = Paint()
      ..color = logoCream
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(240, 392, 126, 352),
        const Radius.circular(58),
      ),
      markPaint,
    );
    final hook = Path()
      ..moveTo(302, 684)
      ..lineTo(302, 724)
      ..cubicTo(284, 748, 250, 756, 210, 756);
    canvas.drawPath(
      hook,
      markPaint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 92,
    );
    markPaint.style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(448, 300, 126, 444),
        const Radius.circular(58),
      ),
      markPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(656, 208, 126, 536),
        const Radius.circular(58),
      ),
      markPaint,
    );
    if (!simplified) {
      canvas.drawLine(
        const Offset(511, 342),
        const Offset(719, 674),
        markPaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 32,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(448, 300, 126, 42),
          const Radius.circular(20),
        ),
        Paint()..color = logoOchre,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LedgerMarkPainter oldDelegate) =>
      oldDelegate.simplified != simplified;
}

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.title,
    required this.controller,
    this.onMenu,
  });
  final String title;
  final AppController controller;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) => Container(
    height: 58,
    padding: EdgeInsets.symmetric(horizontal: onMenu == null ? 24 : 14),
    decoration: const BoxDecoration(
      color: parchment,
      border: Border(bottom: BorderSide(color: line)),
      boxShadow: [
        BoxShadow(
          color: Color(0x102A2118),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        if (onMenu != null) ...[
          IconButton(
            tooltip: 'Open navigation',
            onPressed: onMenu,
            icon: const Icon(Icons.menu),
          ),
          const SizedBox(width: 10),
        ],
        Icon(
          destinations.firstWhere((item) => item.label == title).icon,
          size: 20,
          color: forest,
        ),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const Spacer(),
        if (controller.loading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.maxWidth = 1240});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.eyebrow,
    this.padding = const EdgeInsets.all(20),
  });
  final String title;
  final Widget child;
  final Widget? trailing;
  final String? eyebrow;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (eyebrow != null) ...[
            LedgerEyebrow(eyebrow!),
            const SizedBox(height: 6),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final heading = Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              );
              if (trailing != null &&
                  (constraints.maxWidth < 300 ||
                      MediaQuery.textScalerOf(context).scale(14) > 21)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [heading, const SizedBox(height: 12), trailing!],
                );
              }
              return Row(
                children: [
                  Expanded(child: heading),
                  ?trailing,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}

class LedgerEyebrow extends StatelessWidget {
  const LedgerEyebrow(this.text, {super.key, this.color = muted});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: color,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    ),
  );
}

class LedgerIcon extends StatelessWidget {
  const LedgerIcon(
    this.icon, {
    super.key,
    this.foreground = forest,
    this.background = mint,
    this.size = 42,
  });
  final IconData icon;
  final Color foreground;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: foreground.withValues(alpha: .18)),
    ),
    alignment: Alignment.center,
    child: Icon(icon, color: foreground, size: size * .5),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
  });
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: compact ? 14 : 34, horizontal: 18),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LedgerIcon(
              icon,
              foreground: muted,
              background: surfaceLow,
              size: compact ? 42 : 48,
            ),
            SizedBox(height: compact ? 10 : 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: compact ? 4 : 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: muted),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    ),
  );
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFE6EBDD),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFC7D0BD)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x102A2118),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LedgerIcon(icon, size: 38),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
