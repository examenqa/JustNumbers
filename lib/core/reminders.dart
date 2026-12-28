import 'dart:convert';

import '../data/database.dart';
import '../data/ledger_read_models.dart';
import 'loan_schedule.dart';
import 'posting_policy.dart';

/// Reminder choices for this device only. They are not synchronized, so a
/// phone and a computer can remind differently.
final class ReminderSettings {
  const ReminderSettings({
    this.dueItems = false,
    this.leadDays = 1,
    this.daily = false,
    this.weekdays = const {1, 2, 3, 4, 5, 6, 7},
    this.dueMinutes = 9 * 60,
    this.dailyMinutes = 20 * 60,
    this.showNames = false,
  });

  static const settingKey = 'reminder_settings_v1';
  static const leadDayChoices = [0, 1, 3, 7];

  final bool dueItems;

  /// Extra notice before the due day. The due day itself is always included.
  final int leadDays;
  final bool daily;

  /// [DateTime.monday] through [DateTime.sunday].
  final Set<int> weekdays;

  /// Minutes after local midnight.
  final int dueMinutes;
  final int dailyMinutes;

  /// Names appear on the lock screen and are kept by the operating system
  /// outside the encrypted ledger, so they are off unless chosen.
  final bool showNames;

  bool get enabled => dueItems || daily;

  ReminderSettings copyWith({
    bool? dueItems,
    int? leadDays,
    bool? daily,
    Set<int>? weekdays,
    int? dueMinutes,
    int? dailyMinutes,
    bool? showNames,
  }) => ReminderSettings(
    dueItems: dueItems ?? this.dueItems,
    leadDays: leadDays ?? this.leadDays,
    daily: daily ?? this.daily,
    weekdays: weekdays ?? this.weekdays,
    dueMinutes: dueMinutes ?? this.dueMinutes,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    showNames: showNames ?? this.showNames,
  );

  String encode() => jsonEncode({
    'dueItems': dueItems,
    'leadDays': leadDays,
    'daily': daily,
    'weekdays': weekdays.toList()..sort(),
    'dueMinutes': dueMinutes,
    'dailyMinutes': dailyMinutes,
    'showNames': showNames,
  });

  /// Unreadable settings fall back to no reminders instead of blocking the app.
  factory ReminderSettings.decode(String? value) {
    const defaults = ReminderSettings();
    if (value == null) return defaults;
    try {
      final json = jsonDecode(value) as Map<String, dynamic>;
      int minutes(String key) => (json[key] as int).clamp(0, 24 * 60 - 1);
      return ReminderSettings(
        dueItems: json['dueItems'] as bool,
        leadDays: leadDayChoices.contains(json['leadDays'])
            ? json['leadDays'] as int
            : defaults.leadDays,
        daily: json['daily'] as bool,
        weekdays: {
          for (final day in json['weekdays'] as List)
            if (day is int && day >= 1 && day <= 7) day,
        },
        dueMinutes: minutes('dueMinutes'),
        dailyMinutes: minutes('dailyMinutes'),
        showNames: json['showNames'] as bool,
      );
    } catch (_) {
      return defaults;
    }
  }
}

final class PlannedReminder {
  const PlannedReminder(this.at, this.title, this.body);

  /// Local wall-clock time.
  final DateTime at;
  final String title;
  final String body;
}

/// Works out one-off reminders from the ledger. The app replaces the whole plan
/// whenever the ledger changes, so an item that is paid stops reminding.
abstract final class ReminderPlanner {
  static const horizonDays = 60;
  static const dailyHorizonDays = 30;

  static List<PlannedReminder> plan({
    required DateTime now,
    required ReminderSettings settings,
    List<RecurringTemplate> recurring = const [],
    List<Loan> loans = const [],
    Map<String, LoanPaymentTotals> loanPayments = const {},
    int pendingEntries = 0,
    bool recordedToday = false,
    int limit = 200,
  }) {
    final result = <PlannedReminder>[];
    final today = PostingPolicy.day(now);
    DateTime at(DateTime day, int minutes) =>
        DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
    void add(DateTime when, String title, String body) {
      if (when.isAfter(now)) result.add(PlannedReminder(when, title, body));
    }

    void addDue(DateTime day, String title, String subject) {
      for (final lead in {settings.leadDays, 0}) {
        final when = switch (lead) {
          0 => 'today',
          1 => 'tomorrow',
          _ => 'in $lead days',
        };
        add(
          at(
            DateTime(day.year, day.month, day.day - lead),
            settings.dueMinutes,
          ),
          title,
          '$subject is due $when.',
        );
      }
    }

    if (settings.dueItems) {
      final horizon = DateTime(
        today.year,
        today.month,
        today.day + horizonDays,
      );
      for (final template in recurring.where((t) => t.status == 'active')) {
        var due = template.nextDueDate;
        for (var i = 0; i < horizonDays; i++) {
          final day = PostingPolicy.day(due.toLocal());
          if (day.isAfter(horizon) ||
              (template.endDate != null && due.isAfter(template.endDate!))) {
            break;
          }
          addDue(
            day,
            template.kind == 'income' ? 'Expected income' : 'Upcoming expense',
            settings.showNames
                ? template.name
                : template.kind == 'income'
                ? 'A recurring income entry'
                : 'A recurring expense',
          );
          due = AppDatabase.nextRecurringDate(due, template);
        }
      }

      var overdue = false;
      for (final loan in loans.where(
        (loan) => loan.status == 'active' && loan.outstandingMinor > 0,
      )) {
        final paid = loanPayments[loan.id];
        final schedule = LoanSchedule.fromTotals(
          loan,
          principalPaidMinor: paid?.principalMinor ?? 0,
          cashPaidMinor: paid?.cashMinor ?? 0,
          asOf: now,
        );
        overdue = overdue || schedule.overdueCount > 0;
        for (final item in schedule.installments) {
          if (!item.isUnpaid || item.dueDate.isBefore(today)) continue;
          if (item.dueDate.isAfter(horizon)) break;
          addDue(
            item.dueDate,
            'Loan payment',
            settings.showNames ? 'The payment for ${loan.name}' : 'A payment',
          );
        }
      }

      // One reminder at the next slot, not a daily repeat.
      final slotToday = at(today, settings.dueMinutes);
      final next = slotToday.isAfter(now)
          ? slotToday
          : at(
              DateTime(today.year, today.month, today.day + 1),
              settings.dueMinutes,
            );
      if (pendingEntries > 0) {
        add(
          next,
          'Waiting for confirmation',
          pendingEntries == 1
              ? '1 recurring entry is waiting for you to confirm or skip it.'
              : '$pendingEntries recurring entries are waiting for you to '
                    'confirm or skip them.',
        );
      }
      if (overdue) {
        add(
          next,
          'Loan payment',
          'A due date has passed with no full payment recorded.',
        );
      }
    }

    if (settings.daily) {
      for (var i = recordedToday ? 1 : 0; i < dailyHorizonDays; i++) {
        final day = DateTime(today.year, today.month, today.day + i);
        if (!settings.weekdays.contains(day.weekday)) continue;
        add(
          at(day, settings.dailyMinutes),
          'Daily entry',
          'Open JustNumbers to add today’s transactions, or dismiss this '
              'reminder.',
        );
      }
    }

    result.sort((a, b) => a.at.compareTo(b.at));
    return result.length <= limit ? result : result.sublist(0, limit);
  }
}
