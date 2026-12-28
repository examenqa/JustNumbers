import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../application/app_controller.dart';
import '../core/money.dart';
import '../data/database.dart';
import 'dialogs.dart';

Future<void> showRecurringDialog(
  BuildContext context,
  AppController controller, {
  RecurringTemplate? template,
}) async {
  if (controller.accounts.isEmpty) {
    final create = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add an account first'),
        content: const Text(
          'A recurring entry needs an account so JustNumbers knows where income will arrive or an expense will be paid from.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Add account'),
          ),
        ],
      ),
    );
    if (create != true || !context.mounted) return;
    await showAccountDialog(context, controller);
    if (controller.accounts.isEmpty || !context.mounted) return;
  }

  final name = TextEditingController(text: template?.name ?? '');
  final amount = TextEditingController(
    text: template == null
        ? ''
        : (template.amountMinor / 100).toStringAsFixed(2),
  );
  var kind = template?.kind ?? 'expense';
  var frequency = template == null
      ? 'monthly'
      : (jsonDecode(template.ruleJson) as Map<String, dynamic>)['frequency']
            as String;
  var startDate = template?.nextDueDate ?? controller.currentTime;
  var accountId = template?.accountId ?? controller.accounts.first.id;
  String? categoryId =
      template?.categoryId ??
      controller.categories.where((item) => item.kind == kind).firstOrNull?.id;
  var saving = false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setLocalState) {
        final categories = controller.categoryChoices(
          kind,
          selectedId: template?.categoryId,
        );
        return AlertDialog(
          title: Text(
            template == null ? 'Add recurring entry' : 'Edit recurring entry',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'expense', label: Text('Expense')),
                      ButtonSegment(value: 'income', label: Text('Income')),
                    ],
                    selected: {kind},
                    onSelectionChanged: (value) => setLocalState(() {
                      kind = value.first;
                      categoryId = controller.categories
                          .where((item) => item.kind == kind)
                          .firstOrNull
                          ?.id;
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Name',
                      hintText: kind == 'income'
                          ? 'Salary, freelance retainer…'
                          : 'Rent, subscription, electricity…',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Expected amount',
                      prefixText: '₹ ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: accountId,
                    decoration: InputDecoration(
                      labelText: kind == 'income'
                          ? 'Expected into'
                          : 'Expected from',
                    ),
                    items: [
                      for (final account in controller.accounts)
                        DropdownMenuItem(
                          value: account.id,
                          child: Text(account.name),
                        ),
                    ],
                    onChanged: (value) =>
                        setLocalState(() => accountId = value ?? accountId),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey(kind),
                    initialValue: categoryId,
                    decoration: InputDecoration(
                      labelText: kind == 'income'
                          ? 'Income category'
                          : 'Expense category',
                    ),
                    items: [
                      for (final category in categories)
                        DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: (value) =>
                        setLocalState(() => categoryId = value),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: frequency,
                    decoration: const InputDecoration(labelText: 'Repeats'),
                    items: const [
                      DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text('Monthly'),
                      ),
                      DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                    ],
                    onChanged: (value) =>
                        setLocalState(() => frequency = value ?? frequency),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: dialogContext,
                          initialDate: startDate,
                          firstDate: DateTime(2000),
                          lastDate: controller.currentTime.add(
                            const Duration(days: 3650),
                          ),
                        );
                        if (selected != null) {
                          setLocalState(() => startDate = selected);
                        }
                      },
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(
                        '${template == null ? 'First' : 'Next'} due ${DateFormat('d MMMM yyyy').format(startDate)}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'When an occurrence becomes due, it is added as pending. You confirm it only after the money actually moves.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      try {
                        setLocalState(() => saving = true);
                        final parsedAmount = Money.parse(amount.text);
                        if (template == null) {
                          await controller.addRecurring(
                            kind: kind,
                            name: name.text,
                            amount: parsedAmount,
                            accountId: accountId,
                            categoryId: categoryId,
                            startDate: startDate,
                            frequency: frequency,
                          );
                        } else {
                          await controller.updateRecurring(
                            template: template,
                            kind: kind,
                            name: name.text,
                            amount: parsedAmount,
                            accountId: accountId,
                            categoryId: categoryId,
                            nextDueDate: startDate,
                            frequency: frequency,
                          );
                        }
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (exception) {
                        setLocalState(() => saving = false);
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text(exception.toString())),
                          );
                        }
                      }
                    },
              child: Text(
                saving
                    ? 'Saving…'
                    : template == null
                    ? 'Add recurring entry'
                    : 'Save changes',
              ),
            ),
          ],
        );
      },
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 350));
  name.dispose();
  amount.dispose();
}
