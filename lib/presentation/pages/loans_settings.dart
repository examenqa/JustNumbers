import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../application/app_controller.dart';
import '../../application/encrypted_backup_service.dart';
import '../../application/reminder_coordinator.dart';
import '../../core/loan_calculator.dart';
import '../../core/money.dart';
import '../../security/security_controller.dart';
import '../app.dart';
import '../security_settings.dart';
import '../security_scope.dart';
import 'category_settings.dart';
import 'reminder_settings.dart';

class LoansPage extends StatefulWidget {
  const LoansPage({super.key, required this.controller});
  final AppController controller;

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  final principal = TextEditingController(text: '500000');
  final rate = TextEditingController(text: '9.5');
  final months = TextEditingController(text: '60');
  int? emi;
  List<AmortizationRow> schedule = const [];
  String? error;

  void calculate() {
    try {
      final principalMinor = Money.parse(principal.text).minor;
      final annualRate = double.parse(rate.text);
      final duration = int.parse(months.text);
      final value = LoanCalculator.reducingBalanceEmi(
        principalMinor: principalMinor,
        annualRatePercent: annualRate,
        months: duration,
      );
      setState(() {
        emi = value;
        schedule = LoanCalculator.schedule(
          principalMinor: principalMinor,
          annualRatePercent: annualRate,
          months: duration,
          emiMinor: value,
        );
        error = null;
      });
    } catch (exception) {
      setState(
        () =>
            error = exception.toString().replaceFirst('FormatException: ', ''),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    calculate();
  }

  @override
  void dispose() {
    principal.dispose();
    rate.dispose();
    months.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = schedule.fold<int>(0, (sum, row) => sum + row.emiMinor);
    final initialPrincipal = schedule.isEmpty ? 0 : schedule.first.openingMinor;
    final calculator = SectionCard(
      title: 'Reducing-balance EMI calculator',
      child: Column(
        children: [
          TextField(
            controller: principal,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Principal',
              prefixText: '₹ ',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Annual interest rate',
              suffixText: '%',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: months,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Duration',
              suffixText: 'months',
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: calculate,
              child: const Text('Calculate EMI'),
            ),
          ),
          if (emi != null) ...[
            const SizedBox(height: 22),
            const Divider(),
            const SizedBox(height: 12),
            ResultRow('Monthly EMI', Money(emi!).format()),
            ResultRow('Total repayment', Money(total).format()),
            ResultRow(
              'Total interest',
              Money(total - initialPrincipal).format(),
            ),
            const SizedBox(height: 6),
            const Text(
              'Amounts are estimates. Lender rounding, fees, insurance and irregular dates may change actual values.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
    final preview = SectionCard(
      title: 'Amortization preview',
      trailing: Text(
        '${schedule.length} instalments',
        style: const TextStyle(color: muted),
      ),
      child: schedule.isEmpty
          ? const EmptyState(
              icon: Icons.table_rows_outlined,
              title: 'Enter loan details',
              message: 'The repayment schedule will appear here.',
            )
          : Column(
              children: [
                const Row(
                  children: [
                    SizedBox(width: 40, child: Text('#')),
                    Expanded(child: Text('Principal')),
                    Expanded(child: Text('Interest')),
                    Expanded(child: Text('Balance', textAlign: TextAlign.end)),
                  ],
                ),
                for (final row in schedule.take(10)) ScheduleRow(row: row),
                if (schedule.length > 10)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      '${schedule.length - 10} additional instalments calculated',
                      style: const TextStyle(color: muted),
                    ),
                  ),
              ],
            ),
    );
    return PageBody(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 820) {
            return Column(
              children: [calculator, const SizedBox(height: 18), preview],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 360, child: calculator),
              const SizedBox(width: 18),
              Expanded(child: preview),
            ],
          );
        },
      ),
    );
  }
}

class ResultRow extends StatelessWidget {
  const ResultRow(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: muted)),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
        ),
      ],
    ),
  );
}

class ScheduleRow extends StatelessWidget {
  const ScheduleRow({super.key, required this.row});
  final AmortizationRow row;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        SizedBox(width: 40, child: Text(row.number.toString())),
        Expanded(child: Text(Money(row.principalMinor).format())),
        Expanded(child: Text(Money(row.interestMinor).format())),
        Expanded(
          child: Text(
            Money(row.closingMinor).format(),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    ),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    required this.reminders,
  });
  final AppController controller;
  final ReminderCoordinator reminders;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String dataLocation = 'Loading…';

  @override
  void initState() {
    super.initState();
    getApplicationSupportDirectory().then((value) {
      if (mounted) setState(() => dataLocation = value.path);
    });
  }

  Future<void> backup() async {
    EncryptedBackupService? service;
    try {
      final security = SecurityScope.of(context);
      service = EncryptedBackupService(
        database: widget.controller.database,
        encryptionKey: security.sessionBackupKey!,
        ledgerId: security.config!.ledgerId,
        recoveryConfig: security.config,
        useDatabaseLedgerId: true,
        isSessionActive: () =>
            security.state == SecurityState.unlocked &&
            identical(security.appController, widget.controller),
      );
      widget.controller.addSessionCloser(service.close);
      final path = await service.createManualBackup();
      if (path != null && mounted) {
        await service.operations.run(
          () => widget.controller.database.setSetting(
            'last_backup_at',
            widget.controller.currentTime.toUtc().toIso8601String(),
          ),
        );
        if (!mounted) return;
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Encrypted backup saved to $path')),
        );
      }
    } catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Backup failed: $exception')));
      }
    } finally {
      await service?.close();
      if (service != null) widget.controller.removeSessionCloser(service.close);
    }
  }

  Future<void> inspectRestore() async {
    EncryptedBackupService? service;
    try {
      final security = SecurityScope.of(context);
      service = EncryptedBackupService(
        database: widget.controller.database,
        encryptionKey: security.sessionBackupKey!,
        ledgerId: security.config!.ledgerId,
        recoveryConfig: security.config,
        useDatabaseLedgerId: true,
        isSessionActive: () =>
            security.state == SecurityState.unlocked &&
            identical(security.appController, widget.controller),
      );
      widget.controller.addSessionCloser(service.close);
      final preview = await service.chooseAndValidate();
      if (preview == null || !mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Restore this backup?'),
          content: Text(
            'Created: ${DateFormat('d MMM yyyy, HH:mm').format(preview.createdAt.toLocal())}\nAccounts: ${preview.accountCount}\nTransactions: ${preview.transactionCount}\n\nFinancial records will return to this backup. A safety backup will be created first. Restored records become new changes for your paired devices; device trust and revocations are kept as they are now.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Create safety backup and restore'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      final safetyPath = await service.restore(preview);
      await widget.controller.reload();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Restore complete. Safety backup: $safetyPath'),
          ),
        );
      }
    } catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Restore failed: $exception')));
      }
    } finally {
      await service?.close();
      if (service != null) widget.controller.removeSessionCloser(service.close);
    }
  }

  @override
  Widget build(BuildContext context) => PageBody(
    child: Column(
      children: [
        const InfoBanner(
          icon: Icons.shield_outlined,
          title: 'Private by default',
          message: 'JustNumbers has no account, ads, analytics, bank connection, cloud service, or remote crash reporting. Financial data remains on this device.',
        ),
        const SizedBox(height: 18),
        ReminderSettingsSection(
          controller: widget.controller,
          reminders: widget.reminders,
        ),
        const SizedBox(height: 18),
        CategorySettingsSection(controller: widget.controller),
        const SizedBox(height: 18),
        SecuritySettingsSection(appController: widget.controller),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Data and backup',
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_outlined, color: forest),
                title: const Text('Local data location'),
                subtitle: SelectableText(dataLocation),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.backup_outlined, color: forest),
                title: const Text('Create manual backup'),
                subtitle: const Text(
                  'Keep this file and the recovery key current when it was created. Together they can restore a fresh installation. If you have not saved your recovery key, regenerate and save it in App lock settings first.',
                ),
                trailing: OutlinedButton(
                  onPressed: backup,
                  child: const Text('Back up'),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restore_outlined, color: forest),
                title: const Text('Validate a backup'),
                subtitle: const Text(
                  'Inspect its date and record counts without changing your ledger.',
                ),
                trailing: OutlinedButton(
                  onPressed: inspectRestore,
                  child: const Text('Choose file'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionCard(
          title: 'Direct device sync',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.devices_outlined, color: forest),
            title: Text('Local encrypted pairing is ready'),
            subtitle: Text(
              'Open Sync to pair a phone or computer by QR code, synchronize over the same Wi-Fi or hotspot, or exchange an encrypted sync file.',
            ),
          ),
        ),
        const SizedBox(height: 18),
        const DestructiveResetSection(),
      ],
    ),
  );
}
