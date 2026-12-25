import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/app_controller.dart';
import '../../application/reminder_coordinator.dart';
import '../../core/reminders.dart';
import '../app.dart';

class ReminderSettingsSection extends StatefulWidget {
  const ReminderSettingsSection({
    super.key,
    required this.controller,
    required this.reminders,
  });

  final AppController controller;
  final ReminderCoordinator reminders;

  @override
  State<ReminderSettingsSection> createState() =>
      _ReminderSettingsSectionState();
}

class _ReminderSettingsSectionState extends State<ReminderSettingsSection> {
  /// The choice being saved, shown until the ledger has reloaded.
  ReminderSettings? draft;
  bool saving = false;
  String? notice;

  Future<void> save(ReminderSettings next) async {
    if (saving) return;
    final previous = widget.controller.reminderSettings;
    setState(() {
      draft = next;
      saving = true;
      notice = null;
    });
    try {
      final turningOn =
          (next.dueItems && !previous.dueItems) ||
          (next.daily && !previous.daily);
      if (turningOn && !await widget.reminders.gateway.requestPermission()) {
        if (mounted) {
          setState(() {
            notice =
                'Notifications are turned off for JustNumbers. Allow them in '
                'your device settings, then try again.';
          });
        }
        return;
      }
      await widget.controller.saveReminderSettings(next);
      await widget.reminders.refresh();
    } catch (error) {
      if (mounted) {
        setState(() => notice = 'Reminders could not be updated: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
          draft = null;
        });
      }
    }
  }

  Future<void> pickTime(int minutes, ValueChanged<int> onPicked) async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (value != null && mounted) onPicked(value.hour * 60 + value.minute);
  }

  Widget timeButton(
    String label,
    int minutes,
    ValueChanged<int> onPicked,
  ) => OutlinedButton.icon(
    onPressed: saving ? null : () => pickTime(minutes, onPicked),
    icon: const Icon(Icons.schedule),
    label: Text(
      '$label ${TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context)}',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final gateway = widget.reminders.gateway;
    final current = draft ?? widget.controller.reminderSettings;
    return SectionCard(
      title: 'Reminders',
      child: !gateway.supported
          ? const Text(
              'Reminders are not available on this device.',
              style: TextStyle(color: muted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  gateway.worksWhenClosed
                      ? 'Shown by this device, even when JustNumbers is closed. They may arrive a few minutes late. Amounts are never included.'
                      : 'Shown while JustNumbers is running on this computer. Amounts are never included.',
                  style: const TextStyle(color: muted),
                ),
                if (notice != null) ...[
                  const SizedBox(height: 10),
                  Text(notice!),
                ],
                ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: current.dueItems,
                    onChanged: saving
                        ? null
                        : (value) => save(current.copyWith(dueItems: value)),
                    title: const Text('Recurring entries and loan payments'),
                    subtitle: const Text(
                      'On the due day, and before it if you choose.',
                    ),
                  ),
                  if (current.dueItems) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final days in ReminderSettings.leadDayChoices)
                          ChoiceChip(
                            label: Text(switch (days) {
                              0 => 'Due day only',
                              1 => '1 day before',
                              _ => '$days days before',
                            }),
                            selected: current.leadDays == days,
                            onSelected: saving
                                ? null
                                : (_) => save(current.copyWith(leadDays: days)),
                          ),
                        timeButton(
                          'At',
                          current.dueMinutes,
                          (value) => save(current.copyWith(dueMinutes: value)),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: current.showNames,
                      onChanged: saving
                          ? null
                          : (value) => save(current.copyWith(showNames: value)),
                      title: const Text('Show names in reminders'),
                      subtitle: const Text(
                        'Names such as “Rent” can appear on your lock screen and are stored by the device outside the encrypted ledger.',
                      ),
                    ),
                  ],
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: current.daily,
                    onChanged: saving
                        ? null
                        : (value) => save(current.copyWith(daily: value)),
                    title: const Text('Daily entry'),
                    subtitle: const Text(
                      'Skipped on days when you have already added something.',
                    ),
                  ),
                  if (current.daily)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final (index, day) in const [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ].indexed)
                          FilterChip(
                            label: Text(day),
                            selected: current.weekdays.contains(index + 1),
                            onSelected: saving
                                ? null
                                : (selected) => save(
                                    current.copyWith(
                                      weekdays: selected
                                          ? {...current.weekdays, index + 1}
                                          : ({...current.weekdays}
                                              ..remove(index + 1)),
                                    ),
                                  ),
                          ),
                        timeButton(
                          'At',
                          current.dailyMinutes,
                          (value) =>
                              save(current.copyWith(dailyMinutes: value)),
                        ),
                      ],
                    ),
                ],
              ],
            ),
    );
  }
}
