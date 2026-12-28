import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/reminders.dart';

/// App-owned seam for operating-system notifications.
abstract class ReminderGateway {
  static ReminderGateway platform = _forPlatform();

  static ReminderGateway _forPlatform() {
    if (Platform.isAndroid || Platform.isIOS) return _ScheduledGateway();
    if (Platform.isWindows) return _WhileOpenGateway();
    return const _UnsupportedGateway();
  }

  bool get supported;

  /// Whether the operating system delivers reminders while the app is closed.
  bool get worksWhenClosed;

  /// How many reminders may be scheduled at once.
  int get limit;

  /// Asks for permission where the operating system requires it.
  Future<bool> requestPermission();

  /// Replaces every scheduled reminder.
  Future<void> replaceAll(List<PlannedReminder> reminders);
}

final class _UnsupportedGateway implements ReminderGateway {
  const _UnsupportedGateway();
  @override
  bool get supported => false;
  @override
  bool get worksWhenClosed => false;
  @override
  int get limit => 0;
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {}
}

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'reminders',
    'Reminders',
    channelDescription: 'Due dates and the daily entry reminder you chose.',
    icon: 'ic_stat_reminder',
    category: AndroidNotificationCategory.reminder,
  ),
  iOS: DarwinNotificationDetails(),
  windows: WindowsNotificationDetails(),
);

mixin _Plugin {
  final plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> ready() => _ready ??= _initialize();

  Future<void> _initialize() async {
    try {
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_reminder'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          windows: WindowsInitializationSettings(
            appName: 'JustNumbers',
            appUserModelId: 'JustNumbers.Ledger.Desktop',
            guid: '6f1c2a0e-5d43-4b7e-9f0a-2c8e7b1d9a54',
          ),
        ),
      );
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }
}

/// Android and iOS keep the schedule themselves, so it survives app closure.
final class _ScheduledGateway with _Plugin implements ReminderGateway {
  @override
  bool get supported => true;
  @override
  bool get worksWhenClosed => true;
  // iOS keeps 64 pending notifications; some Android builds allow 500 alarms.
  @override
  int get limit => Platform.isIOS ? 60 : 200;

  @override
  Future<bool> requestPermission() async {
    await ready();
    if (Platform.isIOS) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    await ready();
    await plugin.cancelAllPendingNotifications();
    for (final (index, reminder) in reminders.indexed) {
      await plugin.zonedSchedule(
        id: index,
        title: reminder.title,
        body: reminder.body,
        // An exact instant, so no time-zone database is needed.
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        notificationDetails: _details,
        // Inexact alarms need no special permission and may be a little late.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

/// Windows cannot reliably cancel scheduled notifications for an app that is
/// not installed as a package. Timers avoid reminding about something already
/// paid, but only while the app is running.
final class _WhileOpenGateway with _Plugin implements ReminderGateway {
  final List<Timer> _timers = [];
  int _nextId = 0;

  @override
  bool get supported => true;
  @override
  bool get worksWhenClosed => false;
  @override
  int get limit => 200;

  @override
  Future<bool> requestPermission() async {
    await ready();
    return true;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    final now = DateTime.now();
    for (final reminder in reminders) {
      _timers.add(
        Timer(reminder.at.difference(now), () => unawaited(_show(reminder))),
      );
    }
  }

  Future<void> _show(PlannedReminder reminder) async {
    try {
      await ready();
      await plugin.show(
        id: _nextId++,
        title: reminder.title,
        body: reminder.body,
        notificationDetails: _details,
      );
    } catch (error) {
      debugPrint('A reminder could not be shown: ${error.runtimeType}');
    }
  }
}
