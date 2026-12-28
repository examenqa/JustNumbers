import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../application/app_controller.dart';
import '../core/money.dart';
import '../data/database.dart';

Future<void> showAccountDialog(
  BuildContext context,
  AppController controller, {
  Account? account,
}) async {
  final name = TextEditingController(text: account?.name ?? '');
  final opening = TextEditingController(
    text: ((account?.openingBalanceMinor ?? 0) / 100).toStringAsFixed(2),
  );
  var type = account?.type ?? 'cash';
  var included = account?.included ?? true;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setLocalState) => AlertDialog(
        title: Text(account == null ? 'Add account' : 'Edit account'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6EBDD),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFC7D0BD)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Add only places that can have a balance—such as a bank account, cash, wallet or credit card. Salary, freelance work and purchases are recorded later as transactions.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Account name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(
                    labelText: 'Where is the money held or owed?',
                    helperText: 'Choose the closest account type.',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('Cash')),
                    DropdownMenuItem(
                      value: 'bank',
                      child: Text('Bank account'),
                    ),
                    DropdownMenuItem(
                      value: 'savings',
                      child: Text('Savings account'),
                    ),
                    DropdownMenuItem(
                      value: 'credit_card',
                      child: Text('Credit card'),
                    ),
                    DropdownMenuItem(
                      value: 'wallet',
                      child: Text('Digital wallet'),
                    ),
                    DropdownMenuItem(
                      value: 'business',
                      child: Text('Business account'),
                    ),
                    DropdownMenuItem(
                      value: 'investment',
                      child: Text('Investment account'),
                    ),
                    DropdownMenuItem(value: 'custom', child: Text('Custom')),
                  ],
                  onChanged: (value) =>
                      setLocalState(() => type = value ?? type),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: opening,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Opening balance',
                    prefixText: '₹ ',
                    helperText: 'Enter the account balance as of today.',
                  ),
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: included,
                  title: const Text('Include in combined balance'),
                  subtitle: const Text(
                    'The account remains visible either way.',
                  ),
                  onChanged: (value) => setLocalState(() => included = value),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              try {
                final balance = Money.parse(opening.text);
                if (account == null) {
                  await controller.addAccount(
                    name: name.text,
                    type: type,
                    openingBalance: balance,
                  );
                } else {
                  await controller.updateAccount(
                    account: account,
                    name: name.text,
                    type: type,
                    openingBalance: balance,
                    included: included,
                  );
                }
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              } catch (exception) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(
                    dialogContext,
                  ).showSnackBar(SnackBar(content: Text(exception.toString())));
                }
              }
            },
            child: Text(account == null ? 'Add account' : 'Save changes'),
          ),
        ],
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 350));
  name.dispose();
  opening.dispose();
}

Future<void> showTransactionDialog(
  BuildContext context,
  AppController controller, {
  LedgerEntry? entry,
}) async {
  if (controller.accounts.isEmpty) {
    final createAccount = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add an account first'),
        content: const Text(
          'Every transaction needs an account so JustNumbers knows where the money came from or went. Create an account, then the transaction form will continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add account'),
          ),
        ],
      ),
    );
    if (createAccount != true || !context.mounted) return;
    await showAccountDialog(context, controller);
    if (controller.accounts.isEmpty || !context.mounted) return;
  }
  final amount = TextEditingController(
    text: entry == null ? '' : (entry.amountMinor / 100).toStringAsFixed(2),
  );
  final description = TextEditingController(text: entry?.description ?? '');
  var kind = entry?.kind ?? 'expense';
  var accountId = entry?.accountId ?? controller.accounts.first.id;
  String? destinationId =
      entry?.destinationAccountId ??
      (controller.accounts.length > 1
          ? controller.accounts.firstWhere((item) => item.id != accountId).id
          : null);
  String? categoryId =
      entry?.categoryId ??
      controller.categories.where((item) => item.kind == kind).firstOrNull?.id;
  var occurredAt = entry?.occurredAt ?? controller.currentTime;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setLocalState) {
        final matching = controller.categoryChoices(
          kind,
          selectedId: entry?.categoryId,
        );
        return AlertDialog(
          title: Text(entry == null ? 'Add transaction' : 'Edit transaction'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'expense', label: Text('Expense')),
                      ButtonSegment(value: 'income', label: Text('Income')),
                      ButtonSegment(value: 'transfer', label: Text('Transfer')),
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
                    controller: amount,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: accountId,
                    decoration: InputDecoration(
                      labelText: switch (kind) {
                        'income' => 'Received into',
                        'expense' => 'Paid from',
                        _ => 'From account',
                      },
                    ),
                    items: [
                      for (final account in controller.accounts)
                        DropdownMenuItem(
                          value: account.id,
                          child: Text(account.name),
                        ),
                    ],
                    onChanged: (value) => setLocalState(() {
                      accountId = value ?? accountId;
                      if (destinationId == accountId) {
                        destinationId = controller.accounts
                            .where((item) => item.id != accountId)
                            .firstOrNull
                            ?.id;
                      }
                    }),
                  ),
                  if (kind == 'transfer') ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: destinationId,
                      decoration: const InputDecoration(
                        labelText: 'To account',
                      ),
                      items: [
                        for (final account in controller.accounts.where(
                          (item) => item.id != accountId,
                        ))
                          DropdownMenuItem(
                            value: account.id,
                            child: Text(account.name),
                          ),
                      ],
                      onChanged: (value) =>
                          setLocalState(() => destinationId = value),
                    ),
                    if (controller.accounts.length < 2)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Create a second account to record a transfer.',
                          style: TextStyle(color: Color(0xFF9A6B32)),
                        ),
                      ),
                  ] else ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: categoryId,
                      decoration: InputDecoration(
                        labelText: kind == 'income'
                            ? 'Income category'
                            : 'Expense category',
                        helperText: kind == 'income'
                            ? 'For example: Salary, Freelance income or Refund'
                            : 'For example: Groceries, Dining, Travel or Subscriptions',
                      ),
                      items: [
                        for (final category in matching)
                          DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          ),
                      ],
                      onChanged: (value) =>
                          setLocalState(() => categoryId = value),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: description,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      hintText: kind == 'income'
                          ? 'For example: August freelance project'
                          : 'Optional note',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: dialogContext,
                          initialDate: occurredAt,
                          firstDate: DateTime(1950),
                          lastDate: controller.currentTime.add(
                            const Duration(days: 366),
                          ),
                        );
                        if (selected != null) {
                          setLocalState(() => occurredAt = selected);
                        }
                      },
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(
                        'Date ${DateFormat('d MMMM yyyy').format(occurredAt)}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: kind == 'transfer' && destinationId == null
                  ? null
                  : () async {
                      try {
                        final parsedAmount = Money.parse(amount.text);
                        final destination = kind == 'transfer'
                            ? destinationId
                            : null;
                        final category = kind == 'transfer' ? null : categoryId;
                        if (entry == null) {
                          await controller.addEntry(
                            kind: kind,
                            amount: parsedAmount,
                            accountId: accountId,
                            destinationAccountId: destination,
                            categoryId: category,
                            description: description.text,
                            occurredAt: occurredAt,
                          );
                        } else {
                          await controller.updateEntry(
                            entry: entry,
                            kind: kind,
                            amount: parsedAmount,
                            accountId: accountId,
                            destinationAccountId: destination,
                            categoryId: category,
                            description: description.text,
                            occurredAt: occurredAt,
                          );
                        }
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (exception) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text(exception.toString())),
                          );
                        }
                      }
                    },
              child: Text(entry == null ? 'Save transaction' : 'Save changes'),
            ),
          ],
        );
      },
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 350));
  amount.dispose();
  description.dispose();
}
