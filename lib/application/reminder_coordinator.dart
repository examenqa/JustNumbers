import 'dart:async';

import '../core/reminders.dart';
import '../data/ledger_read_models.dart';
import 'app_controller.dart';
import 'reminder_gateway.dart';

/// Keeps the operating system's reminders in step with the open ledger.
final class ReminderCoordinator {
  ReminderCoordinator(this.controller, {ReminderGateway? gateway})
    : gateway = gateway ?? ReminderGateway.platform {
    controller.addListener(_ledgerChanged);
    _ledgerChanged();
  }

  final AppController controller;
  final ReminderGateway gateway;
  ReloadSnapshot? _planned;
  bool _closed = false;

  /// Most ledger edits leave the plan unchanged, so skip rescheduling it.
  String? _applied;
  Future<void> _work = Future<void>.value();

  void _ledgerChanged() {
    final snapshot = controller.snapshot;
    if (snapshot == null || identical(snapshot, _planned)) return;
    _planned = snapshot;
    unawaited(_enqueue().catchError((Object _) {}));
  }

  /// Applies changed settings, including clearing reminders that were turned
  /// off. Errors reach the caller so the settings screen can show them.
  Future<void> refresh() => _enqueue(clearWhenOff: true);

  Future<void> _enqueue({bool clearWhenOff = false}) {
    final next = _work.then((_) => _replan(clearWhenOff: clearWhenOff));
    _work = next.catchError((Object _) {});
    return next;
  }

  Future<void> _replan({required bool clearWhenOff}) async {
    final snapshot = controller.snapshot;
    if (_closed || snapshot == null || !gateway.supported) return;
    final settings = controller.reminderSettings;
    if (!settings.enabled) {
      _applied = null;
      if (clearWhenOff) await gateway.replaceAll(const []);
      return;
    }
    final plan = ReminderPlanner.plan(
      now: controller.currentTime,
      settings: settings,
      recurring: snapshot.recurring,
      loans: snapshot.loans,
      loanPayments: snapshot.loanPayments,
      pendingEntries: snapshot.home.pendingEntries,
      recordedToday: controller.entryRecordedToday,
      limit: gateway.limit,
    );
    final key = [
      for (final item in plan) '${item.at}|${item.title}|${item.body}',
    ].join('\n');
    if (key == _applied) return;
    _applied = null;
    await gateway.replaceAll(plan);
    _applied = key;
  }

  /// Scheduled reminders stay in place: they are meant to outlive the session.
  void dispose() {
    _closed = true;
    controller.removeListener(_ledgerChanged);
  }
}
