import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_controller.dart';
import '../../application/file_export_service.dart';
import '../../core/report_csv.dart';
import '../../security/security_controller.dart';
import '../../core/money.dart';
import '../../application/latest_ledger_request.dart';
import '../../data/ledger_read_models.dart';
import '../../data/database.dart';
import '../app.dart';
import '../dialogs.dart';
import '../recurring_dialog.dart';
import '../security_scope.dart';
import 'home_transactions.dart';

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) => PageBody(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          title: 'Accounts are where your money lives',
          message: 'Use an account for a bank account, cash, wallet or credit card. Salary, freelance income, groceries and travel are categories you choose when recording a transaction.',
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Your accounts',
          trailing: FilledButton.icon(
            onPressed: () => showAccountDialog(context, controller),
            icon: const Icon(Icons.add, size: 19),
            label: const Text('Add account'),
          ),
          child: controller.accounts.isEmpty
              ? const EmptyState(
                  icon: Icons.wallet_outlined,
                  title: 'Create your first account',
                  message: 'Accounts stay on this device. No bank connection is used.',
                )
              : Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final account in controller.accounts)
                      SizedBox(
                        width: 326,
                        child: Card(
                          color: parchment,
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    LedgerIcon(
                                      accountIcon(account.type),
                                      size: 44,
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: 'Edit account',
                                      onPressed: () => showAccountDialog(
                                        context,
                                        controller,
                                        account: account,
                                      ),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  account.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  titleCase(account.type),
                                  style: const TextStyle(color: muted),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  Money(
                                    controller.facts.accountBalances[account
                                            .id] ??
                                        0,
                                  ).format(currency: account.currency),
                                  style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 22,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  account.included
                                      ? 'Included in combined balance'
                                      : 'Excluded from combined balance',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, required this.controller});
  final AppController controller;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String range = 'this_month';
  bool exporting = false;
  final request = LatestLedgerRequest<ReportSummary>();
  int _generation = -1;
  int _startedGeneration = -1;

  ReportRange get selectedRange => switch (range) {
    'last_month' => ReportRange.lastMonth,
    'this_year' => ReportRange.thisYear,
    'all' => ReportRange.all,
    _ => ReportRange.thisMonth,
  };

  @override
  void initState() {
    super.initState();
    request.addListener(_changed);
    widget.controller.addListener(_controllerChanged);
    _generation = widget.controller.generation;
    unawaited(load());
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _controllerChanged() {
    if (!mounted) return;
    if (_generation != widget.controller.generation) {
      _generation = widget.controller.generation;
      request.invalidate(clearValue: true);
    }
    if (!widget.controller.loading && _startedGeneration != _generation) {
      unawaited(load());
    }
  }

  Future<void> load() async {
    if (!mounted || widget.controller.loading) return;
    final controller = widget.controller;
    final selected = selectedRange, asOf = controller.currentTime;
    _startedGeneration = controller.generation;
    await request.load(
      () => controller.readLedger((r) => r.reportSummary(selected, asOf)),
    );
  }

  @override
  void didUpdateWidget(covariant ReportsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_controllerChanged);
      widget.controller.addListener(_controllerChanged);
      request.invalidate(clearValue: true);
      _generation = widget.controller.generation;
      unawaited(load());
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_controllerChanged);
    request.removeListener(_changed);
    request.dispose();
    super.dispose();
  }

  String get rangeLabel => switch (range) {
    'last_month' => 'Last month',
    'this_year' => 'This year',
    'all' => 'All time',
    _ => 'This month',
  };

  Future<void> exportCsv() async {
    if (exporting) return;
    final controller = widget.controller;
    final exportRange = selectedRange;
    final asOf = controller.currentTime;
    final accountNames = {for (final a in controller.accounts) a.id: a.name};
    final categoryNames = {
      for (final c in controller.allCategories) c.id: c.name,
    };
    final security = SecurityScope.read(context);
    bool active() =>
        mounted &&
        security.state == SecurityState.unlocked &&
        identical(security.appController, controller);
    setState(() => exporting = true);
    try {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Export an unencrypted report?'),
          content: const Text(
            'This CSV contains financial details. Anyone with the file can read it. Choose a private location. Once the system save dialog receives it, locking the app cannot recall that copy.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Export CSV'),
            ),
          ],
        ),
      );
      if (accepted != true || !active()) return;
      final rows = await controller.readLedger(
        (r) => r.legacyReportRows(exportRange, asOf),
      );
      if (!active()) return;
      final content = ReportCsv.encode(
        rows,
        accountName: (id) => accountNames[id] ?? 'Archived account',
        categoryName: (id) => categoryNames[id] ?? 'Uncategorised',
      );
      final outputPath = await const FileExportService().saveText(
        title: 'Export report as CSV',
        fileName:
            'justnumbers-report-${DateFormat('yyyy-MM-dd').format(asOf)}.csv',
        extension: 'csv',
        content: content,
        isSessionActive: active,
      );
      if (mounted && outputPath != null && active()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Report exported to $outputPath')),
        );
      }
    } catch (error) {
      if (mounted && active()) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Report export failed: $error')));
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = request.value;
    final totals = summary?.expensesByDisplayName ?? const <String, int>{};
    final income = summary?.incomeMinor ?? 0;
    final expenses = summary?.expenseMinor ?? 0;
    final busy = request.loading || widget.controller.loading;
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxValue = sorted.isEmpty ? 1 : sorted.first.value;
    return PageBody(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<String>(
                  value: range,
                  items: const [
                    DropdownMenuItem(
                      value: 'this_month',
                      child: Text('This month'),
                    ),
                    DropdownMenuItem(
                      value: 'last_month',
                      child: Text('Last month'),
                    ),
                    DropdownMenuItem(
                      value: 'this_year',
                      child: Text('This year'),
                    ),
                    DropdownMenuItem(value: 'all', child: Text('All time')),
                  ],
                  onChanged: (value) {
                    range = value ?? range;
                    request.invalidate(clearValue: true);
                    unawaited(load());
                  },
                ),
                OutlinedButton.icon(
                  onPressed:
                      busy ||
                          request.error != null ||
                          (summary?.entryCount ?? 0) == 0 ||
                          exporting
                      ? null
                      : exportCsv,
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Export CSV'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (request.error != null)
            EmptyState(
              icon: Icons.error_outline,
              title: 'Report could not be loaded',
              message: 'Try again to load the selected period.',
              action: FilledButton(
                onPressed: load,
                child: const Text('Try again'),
              ),
            )
          else if (busy || summary == null)
            const Center(child: CircularProgressIndicator())
          else ...[
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                FactCard(
                  label: 'Income',
                  value: Money(income).format(),
                  note: rangeLabel,
                  icon: Icons.south_west_rounded,
                ),
                FactCard(
                  label: 'Expenses',
                  value: Money(expenses).format(),
                  note: rangeLabel,
                  icon: Icons.north_east_rounded,
                ),
                FactCard(
                  label: 'Cash-flow difference',
                  value: Money(income - expenses).format(),
                  note: '$rangeLabel · transfers excluded',
                  icon: Icons.compare_arrows_rounded,
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionCard(
              title: 'Expenses by category · $rangeLabel',
              child: sorted.isEmpty
                  ? const EmptyState(
                      icon: Icons.bar_chart_outlined,
                      title: 'No expense data',
                      message: 'Expense categories will appear here.',
                    )
                  : Column(
                      children: [
                        for (final item in sorted.take(10))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                SizedBox(width: 150, child: Text(item.key)),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: item.value / maxValue,
                                      minHeight: 10,
                                      color: forest,
                                      backgroundColor: mint,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                SizedBox(
                                  width: 120,
                                  child: Text(
                                    Money(item.value).format(),
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) => PageBody(
    child: Column(
      children: [
        const InfoBanner(
          icon: Icons.info_outline,
          title: 'Recurring entries require confirmation',
          message: 'Due occurrences will be created as pending. JustNumbers never silently marks income as received or an expense as paid.',
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Recurring entries',
          trailing: FilledButton.icon(
            onPressed: () => showRecurringDialog(context, controller),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add recurring'),
          ),
          child: controller.recurring.isEmpty
              ? EmptyState(
                  icon: Icons.repeat_rounded,
                  title: 'No recurring entries',
                  message: 'Add regular income or expenses and JustNumbers will prepare each due occurrence for your confirmation.',
                  action: FilledButton(
                    onPressed: () => showRecurringDialog(context, controller),
                    child: const Text('Add your first recurring entry'),
                  ),
                )
              : Column(
                  children: [
                    for (final item in controller.recurring)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const LedgerIcon(Icons.repeat, size: 40),
                        title: Text(
                          item.name,
                          style: TextStyle(
                            color: item.status == 'paused' ? muted : ink,
                          ),
                        ),
                        subtitle: Text(
                          '${_frequencyLabel(item.ruleJson)} · ${controller.accountName(item.accountId)}\n'
                          '${item.status == 'paused' ? 'Paused · next due' : 'Next due'} ${DateFormat('d MMM yyyy').format(item.nextDueDate)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(Money(item.amountMinor).format()),
                            const SizedBox(width: 8),
                            PopupMenuButton<String>(
                              tooltip: 'Recurring entry actions',
                              onSelected: (action) async {
                                switch (action) {
                                  case 'edit':
                                    await showRecurringDialog(
                                      context,
                                      controller,
                                      template: item,
                                    );
                                  case 'toggle':
                                    await controller.setRecurringPaused(
                                      item,
                                      item.status != 'paused',
                                    );
                                  case 'delete':
                                    await _confirmDeleteRecurring(
                                      context,
                                      controller,
                                      item,
                                    );
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'toggle',
                                  child: Text(
                                    item.status == 'paused'
                                        ? 'Resume'
                                        : 'Pause',
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );
}

Future<void> _confirmDeleteRecurring(
  BuildContext context,
  AppController controller,
  RecurringTemplate item,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Delete ${item.name}?'),
      content: const Text(
        'No new occurrences will be created. Existing transactions and pending confirmations remain in the ledger.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Keep'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await controller.deleteRecurring(item);
  }
}

String _frequencyLabel(String ruleJson) {
  if (ruleJson.contains('"weekly"')) return 'Weekly';
  if (ruleJson.contains('"yearly"')) return 'Yearly';
  return 'Monthly';
}
