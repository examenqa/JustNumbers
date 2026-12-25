import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_controller.dart';
import '../../application/latest_ledger_request.dart';
import '../../core/money.dart';
import '../../core/planning.dart';
import '../../data/database.dart';
import '../app.dart';

class PlanningPage extends StatefulWidget {
  const PlanningPage({super.key, required this.controller});
  final AppController controller;
  @override
  State<PlanningPage> createState() => _PlanningPageState();
}

class _PlanningPageState extends State<PlanningPage> {
  int tab = 0;
  late DateTime month = DateTime(
    widget.controller.currentTime.year,
    widget.controller.currentTime.month,
  );
  AppController get controller => widget.controller;
  String money(int value) => Money(value).format();
  final spending = LatestLedgerRequest<Map<String, int>>();
  int _generation = -1;
  int _startedGeneration = -1;

  @override
  void initState() {
    super.initState();
    spending.addListener(_changed);
    controller.addListener(_controllerChanged);
    _generation = controller.generation;
    unawaited(loadSpending());
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _controllerChanged() {
    if (!mounted) return;
    if (_generation != controller.generation) {
      _generation = controller.generation;
      spending.invalidate(clearValue: true);
    }
    if (!controller.loading && _startedGeneration != _generation) {
      unawaited(loadSpending());
    }
  }

  Future<void> loadSpending() async {
    if (!mounted || controller.loading) return;
    final selected = month, asOf = controller.currentTime;
    final owner = controller;
    _startedGeneration = owner.generation;
    await spending.load(
      () => owner.readLedger((r) => r.budgetSpending(selected, asOf)),
    );
  }

  void changeMonth(int delta) {
    month = DateTime(month.year, month.month + delta);
    spending.invalidate(clearValue: true);
    unawaited(loadSpending());
  }

  @override
  void didUpdateWidget(covariant PlanningPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, controller)) {
      oldWidget.controller.removeListener(_controllerChanged);
      controller.addListener(_controllerChanged);
      spending.invalidate(clearValue: true);
      _generation = controller.generation;
      unawaited(loadSpending());
    }
  }

  @override
  void dispose() {
    controller.removeListener(_controllerChanged);
    spending.removeListener(_changed);
    spending.dispose();
    super.dispose();
  }

  Future<void> remove(PlanningItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${item.kind}?'),
        content: Text(
          'Remove “${item.name}”? Your accounts and transactions will stay unchanged.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await controller.database.deletePlanningItem(item);
      await controller.reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete this plan. Please try again.'),
          ),
        );
      }
    }
  }

  Widget actions(PlanningItem item) => Wrap(
    children: [
      IconButton(
        tooltip: 'Edit ${item.kind}',
        onPressed: () => edit(item.kind, item),
        icon: const Icon(Icons.edit_outlined),
      ),
      IconButton(
        tooltip: 'Delete ${item.kind}',
        onPressed: () => remove(item),
        icon: const Icon(Icons.delete_outline),
      ),
    ],
  );

  Future<void> edit(String kind, [PlanningItem? item]) => showDialog<void>(
    context: context,
    builder: (_) => _PlanDialog(controller: controller, kind: kind, item: item),
  );

  @override
  Widget build(BuildContext context) => PageBody(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, label) in [
              'Budgets',
              'Goals',
              'Estimations',
            ].indexed)
              ChoiceChip(
                label: Text(label),
                selected: tab == index,
                onSelected: (_) => setState(() => tab = index),
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (tab == 0) budgets(),
        if (tab == 1) goals(),
        if (tab == 2) _Estimates(controller: controller),
      ],
    ),
  );

  Widget budgets() {
    final items = controller.planning.where((p) => p.kind == 'budget').toList();
    final total = items.fold(0, (sum, p) => sum + p.amountMinor);
    final spent = spending.value ?? const <String, int>{};
    final ready =
        !spending.loading &&
        !controller.loading &&
        spending.error == null &&
        spending.value != null;
    final used = items.fold(0, (sum, p) => sum + (spent[p.categoryId] ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Monthly spending plan',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        const Text(
          'Set a monthly limit for each expense category. Limits repeat each month; changing one also changes the comparison for earlier months. Unused amounts do not roll over.',
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => changeMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(DateFormat('MMMM yyyy').format(month)),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () => changeMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () => edit('budget'),
              icon: const Icon(Icons.add),
              label: const Text('Add budget'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (spending.error != null)
          Column(
            children: [
              const Text('Budget spending could not be loaded'),
              TextButton(
                onPressed: loadSpending,
                child: const Text('Try again'),
              ),
            ],
          )
        else if (!ready)
          const Center(child: CircularProgressIndicator()),
        if (ready && items.isNotEmpty)
          Text(
            '${money(used)} spent of ${money(total)} planned across budgeted categories',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        const SizedBox(height: 14),
        if (ready && items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No budgets yet. Add a limit for groceries, dining, travel, or another expense category.',
              ),
            ),
          ),
        if (ready)
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: budgetCard(item, spent[item.categoryId] ?? 0),
            ),
        const Text(
          'Only cleared expenses through today count. Pending, skipped, future-dated entries and transfers are excluded. Categories without a budget are not included above.',
          style: TextStyle(color: muted),
        ),
      ],
    );
  }

  Widget budgetCard(PlanningItem item, int spent) {
    final remaining = item.amountMinor - spent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    controller.categoryName(item.categoryId),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                actions(item),
              ],
            ),
            Text('${money(spent)} / ${money(item.amountMinor)}'),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (spent / item.amountMinor).clamp(0, 1),
              color: remaining < 0 ? clay : forest,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 10),
            Text(
              remaining < 0
                  ? '${money(-remaining)} above plan'
                  : '${money(remaining)} remaining',
            ),
          ],
        ),
      ),
    );
  }

  Widget goals() {
    final items = controller.planning.where((p) => p.kind == 'goal').toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 12,
          children: [
            const Text(
              'Savings goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            FilledButton.icon(
              onPressed: () => edit('goal'),
              icon: const Icon(Icons.add),
              label: const Text('Add goal'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Track what you have earmarked for a purchase, an emergency fund, or another goal. Update “Already saved” as you set money aside. These amounts do not move money or change account balances.',
        ),
        const SizedBox(height: 18),
        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No savings goals yet. Start with a target amount and an optional target date.',
              ),
            ),
          ),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: goalCard(item),
          ),
        if (items.isNotEmpty)
          Text(
            'Planned contributions: ${money(items.where((p) => p.savedMinor < p.amountMinor).fold(0, (sum, p) => sum + p.monthlyContributionMinor))} per month. Goal amounts are manually earmarked; avoid counting the same savings toward more than one goal.',
            style: const TextStyle(color: muted),
          ),
      ],
    );
  }

  Widget goalCard(PlanningItem item) {
    final months = PlanningMath.monthsToGoal(
      item.amountMinor,
      item.savedMinor,
      item.monthlyContributionMinor,
    );
    final required = PlanningMath.requiredMonthly(item, controller.currentTime);
    final reached = item.savedMinor >= item.amountMinor;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                actions(item),
              ],
            ),
            Text(
              '${money(item.savedMinor)} saved of ${money(item.amountMinor)}',
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (item.savedMinor / item.amountMinor).clamp(0, 1),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 12),
            Text(
              reached
                  ? 'Target reached'
                  : '${money(item.amountMinor - item.savedMinor)} still to save',
            ),
            if (!reached)
              Text(
                months == null
                    ? 'Add a monthly contribution to estimate a completion date.'
                    : months > 1200
                    ? 'At this contribution, the estimate is more than 100 years. Try a larger monthly amount.'
                    : 'At ${money(item.monthlyContributionMinor)}/month: ${DateFormat('d MMM yyyy').format(PlanningMath.goalDate(controller.currentTime, months))} ($months contributions).',
              ),
            if (item.targetDate != null)
              Text(
                'Target date: ${DateFormat('d MMM yyyy').format(item.targetDate!)}',
              ),
            if (!reached && item.targetDate != null)
              Text(
                required == null
                    ? 'No month-end contributions remain before this date. Adjust the date or savings amount.'
                    : '${money(required)} per month needed by your target date.',
              ),
            const SizedBox(height: 6),
            const Text(
              'Assumes contributions at month end, starting this month. No interest or investment growth is assumed.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanDialog extends StatefulWidget {
  const _PlanDialog({required this.controller, required this.kind, this.item});
  final AppController controller;
  final String kind;
  final PlanningItem? item;
  @override
  State<_PlanDialog> createState() => _PlanDialogState();
}

class _PlanDialogState extends State<_PlanDialog> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.item?.name ?? '');
  late final amount = TextEditingController(
    text: decimal(widget.item?.amountMinor),
  );
  late final saved = TextEditingController(
    text: decimal(widget.item?.savedMinor ?? 0),
  );
  late final monthly = TextEditingController(
    text: decimal(widget.item?.monthlyContributionMinor ?? 0),
  );
  late String? category = widget.item?.categoryId;
  late DateTime? target = widget.item?.targetDate;
  bool busy = false;
  String? error;
  bool get goal => widget.kind == 'goal';
  String decimal(int? minor) =>
      minor == null ? '' : (minor / 100).toStringAsFixed(2);
  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    saved.dispose();
    monthly.dispose();
    super.dispose();
  }

  Widget amountField(
    TextEditingController controller,
    String label, {
    bool positive = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (text) {
        try {
          final value = Money.parse(text ?? '').minor;
          if (positive ? value <= 0 : value < 0) {
            return positive
                ? 'Enter an amount greater than zero.'
                : 'Enter zero or a positive amount.';
          }
          if (value > 100000000000000) return 'Enter a smaller amount.';
          return null;
        } catch (_) {
          return 'Enter an amount with up to two decimals.';
        }
      },
    ),
  );

  Future<void> save() async {
    if (!form.currentState!.validate() || busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.controller.database.savePlanningItem(
        id: widget.item?.id,
        kind: widget.kind,
        name: goal ? name.text : widget.controller.categoryName(category),
        amountMinor: Money.parse(amount.text).minor,
        savedMinor: goal ? Money.parse(saved.text).minor : 0,
        monthlyContributionMinor: goal ? Money.parse(monthly.text).minor : 0,
        categoryId: goal ? null : category,
        targetDate: goal ? target : null,
      );
      await widget.controller.reload();
      if (mounted) Navigator.pop(context);
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Could not save this plan. Please try again.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${widget.item == null ? 'Add' : 'Edit'} ${widget.kind}'),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (goal)
                TextFormField(
                  controller: name,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Goal name'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a name.'
                      : null,
                ),
              if (!goal)
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Expense category',
                  ),
                  items: widget.controller.categories
                      .where((c) => c.kind == 'expense')
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: widget.item == null
                      ? (value) => category = value
                      : null,
                  validator: (value) =>
                      value == null ? 'Choose a category.' : null,
                ),
              amountField(
                amount,
                goal ? 'Target amount' : 'Monthly limit',
                positive: true,
              ),
              if (goal) ...[
                amountField(saved, 'Already saved'),
                amountField(monthly, 'Planned monthly contribution'),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    target == null
                        ? 'Set target date (optional)'
                        : DateFormat('d MMM yyyy').format(target!),
                  ),
                  onPressed: busy
                      ? null
                      : () async {
                          final result = await showDatePicker(
                            context: context,
                            initialDate:
                                target ?? widget.controller.currentTime,
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2200),
                          );
                          if (result != null && mounted) {
                            setState(() => target = result);
                          }
                        },
                ),
                if (target != null)
                  TextButton(
                    onPressed: () => setState(() => target = null),
                    child: const Text('Remove target date'),
                  ),
              ],
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(error!, style: const TextStyle(color: clay)),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy ? null : save,
        child: Text(busy ? 'Saving…' : 'Save'),
      ),
    ],
  );
}

class _Estimates extends StatefulWidget {
  const _Estimates({required this.controller});
  final AppController controller;
  @override
  State<_Estimates> createState() => _EstimatesState();
}

class _EstimatesState extends State<_Estimates> {
  final income = TextEditingController();
  final expense = TextEditingController();
  int months = 6;
  CashEstimate? get history => widget.controller.snapshot?.estimate;
  @override
  void dispose() {
    income.dispose();
    expense.dispose();
    super.dispose();
  }

  int? value(TextEditingController controller, int fallback) {
    if (controller.text.trim().isEmpty) return fallback;
    try {
      final minor = Money.parse(controller.text).minor;
      return minor < 0 || minor > 100000000000000 ? null : minor;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = history;
    if (base == null) return const Text('Estimates are not available yet.');
    final monthlyIncome = value(income, base.incomeMinor);
    final monthlyExpense = value(expense, base.expenseMinor);
    final enough =
        base.samples > 0 || (income.text.isNotEmpty && expense.text.isNotEmpty);
    final valid = monthlyIncome != null && monthlyExpense != null && enough;
    final c = widget.controller;
    final start = DateTime(c.currentTime.year, c.currentTime.month - 3);
    final end = DateTime(c.currentTime.year, c.currentTime.month, 0);
    final contributions = c.planning
        .where((p) => p.kind == 'goal' && p.savedMinor < p.amountMinor)
        .fold(0, (sum, p) => sum + p.monthlyContributionMinor);
    String money(int minor) => Money(minor).format();
    Widget field(TextEditingController input, String label, int fallback) =>
        SizedBox(
          width: 260,
          child: TextField(
            controller: input,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              hintText: (fallback / 100).toStringAsFixed(2),
              helperText: 'Blank uses recorded average',
              errorText: value(input, fallback) == null
                  ? 'Enter a valid non-negative amount.'
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Explore your cash flow',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Starting balance: ${money(base.balanceMinor)} across included accounts. Monthly averages use cleared income and expenses from ${DateFormat('d MMM yyyy').format(start)} to ${DateFormat('d MMM yyyy').format(end)}, divided by three, including months with no entries.',
        ),
        const SizedBox(height: 12),
        Text(
          base.samples == 0
              ? 'No completed-month history yet. Enter both monthly amounts to explore a scenario.'
              : '${base.samples} recorded entries in the reference period. Incomplete records can understate the estimate.',
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            field(income, 'Monthly income', base.incomeMinor),
            field(expense, 'Monthly expenses', base.expenseMinor),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final n in [3, 6, 12, 24])
              ChoiceChip(
                label: Text('$n months'),
                selected: months == n,
                onSelected: (_) => setState(() => months = n),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (valid)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimated balance after $months months',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    money(
                      base.afterMonths(
                        months,
                        income: monthlyIncome,
                        expense: monthlyExpense,
                      ),
                    ),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Monthly income minus expenses: ${money(monthlyIncome - monthlyExpense)}',
                  ),
                  Text(
                    'Planned monthly goal contributions: ${money(contributions)}',
                  ),
                  Text(
                    'Monthly amount left after earmarking for goals: ${money(monthlyIncome - monthlyExpense - contributions)}',
                  ),
                  const SizedBox(height: 12),
                  for (var n = 1; n <= months; n++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'After $n ${n == 1 ? 'month' : 'months'}',
                            ),
                          ),
                          Text(
                            money(
                              base.afterMonths(
                                n,
                                income: monthlyIncome,
                                expense: monthlyExpense,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Scenario only; no ledger entries are created. Assumes constant monthly amounts and no interest, inflation, investment growth, or changes in debt. Pending entries and future recurring/EMI obligations are not added separately; include them in your monthly expense assumption. Earmarking for goals does not reduce the projected account balance. Overrides reset when you leave this tab.',
          style: TextStyle(color: muted),
        ),
      ],
    );
  }
}
