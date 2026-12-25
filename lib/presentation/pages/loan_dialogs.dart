import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_controller.dart';
import '../../core/loan_calculator.dart';
import '../../core/money.dart';
import '../../data/database.dart';
import '../app.dart';

import 'loan_method_label.dart';

Future<void> showAddLoanDialog(
  BuildContext context,
  AppController controller,
) async {
  final fields = {
    'name': TextEditingController(),
    'lender': TextEditingController(),
    'principal': TextEditingController(),
    'outstanding': TextEditingController(),
    'rate': TextEditingController(),
    'months': TextEditingController(),
    'emi': TextEditingController(),
    'due': TextEditingController(text: DateTime.now().day.toString()),
    'fees': TextEditingController(text: '0'),
    'notes': TextEditingController(),
  };
  var startDate = DateTime.now();
  var method = 'reducing';
  var saving = false;
  Widget moneyField(String key, String label, {String? hint}) => TextField(
    controller: fields[key],
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: '₹ ',
    ),
  );

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setLocalState) => AlertDialog(
        title: const Text('Add loan'),
        content: SizedBox(
          width: 580,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: fields['name'],
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Loan name',
                    hintText: 'Home loan, Car loan…',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fields['lender'],
                  decoration: const InputDecoration(
                    labelText: 'Lender',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: moneyField('principal', 'Original principal'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: moneyField(
                        'outstanding',
                        'Current outstanding',
                        hint: 'Same as principal',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'reducing',
                      label: LoanMethodLabel(
                        text: 'Reducing balance',
                        explanation: reducingBalanceExplanation,
                      ),
                    ),
                    ButtonSegment(
                      value: 'flat',
                      label: LoanMethodLabel(
                        text: 'Flat rate',
                        explanation: flatRateExplanation,
                      ),
                    ),
                  ],
                  selected: {method},
                  onSelectionChanged: (value) =>
                      setLocalState(() => method = value.first),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: fields['rate'],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Interest rate',
                          suffixText: '% p.a.',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: fields['months'],
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Original duration',
                          suffixText: 'months',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: moneyField('emi', 'Monthly EMI')),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        try {
                          final amount = Money.parse(
                            fields['principal']!.text,
                          ).minor;
                          final rate = double.parse(fields['rate']!.text);
                          final months = int.parse(fields['months']!.text);
                          final result = method == 'flat'
                              ? LoanCalculator.flatRateEmi(
                                  principalMinor: amount,
                                  annualRatePercent: rate,
                                  months: months,
                                )
                              : LoanCalculator.reducingBalanceEmi(
                                  principalMinor: amount,
                                  annualRatePercent: rate,
                                  months: months,
                                );
                          setLocalState(
                            () => fields['emi']!.text = (result / 100)
                                .toStringAsFixed(2),
                          );
                        } catch (_) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Enter principal, rate and duration first.',
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text('Calculate'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: fields['due'],
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'EMI due day',
                          hintText: '1–31',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final selected = await showDatePicker(
                            context: dialogContext,
                            initialDate: startDate,
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now().add(
                              const Duration(days: 3650),
                            ),
                          );
                          if (selected != null) {
                            setLocalState(() => startDate = selected);
                          }
                        },
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                        ),
                        label: Text(
                          'Started ${DateFormat('d MMM yyyy').format(startDate)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: moneyField('fees', 'Fees')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: fields['notes'],
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          hintText: 'Optional',
                        ),
                      ),
                    ),
                  ],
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
                      final principal = Money.parse(fields['principal']!.text);
                      await controller.addLoan(
                        name: fields['name']!.text,
                        lender: fields['lender']!.text,
                        principal: principal,
                        outstanding: fields['outstanding']!.text.trim().isEmpty
                            ? principal
                            : Money.parse(fields['outstanding']!.text),
                        startDate: startDate,
                        annualRatePercent: double.parse(fields['rate']!.text),
                        months: int.parse(fields['months']!.text),
                        emi: Money.parse(fields['emi']!.text),
                        dueDay: int.parse(fields['due']!.text),
                        interestMethod: method,
                        fees: Money.parse(fields['fees']!.text),
                        notes: fields['notes']!.text,
                      );
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    } catch (exception) {
                      if (dialogContext.mounted) {
                        setLocalState(() => saving = false);
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: Text(
                              exception.toString().replaceFirst(
                                'Invalid argument(s): ',
                                '',
                              ),
                            ),
                          ),
                        );
                      }
                    }
                  },
            child: Text(saving ? 'Saving…' : 'Add loan'),
          ),
        ],
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 350));
  for (final field in fields.values) {
    field.dispose();
  }
}

Future<void> showRecordEmiDialog(
  BuildContext context,
  AppController controller,
  Loan loan,
) async {
  if (controller.accounts.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add an account first'),
        content: const Text(
          'An EMI is recorded as an expense, so it needs an account to show where the payment came from.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
    return;
  }
  final amount = TextEditingController(
    text: (loan.emiMinor / 100).toStringAsFixed(2),
  );
  final interest = TextEditingController();
  var accountId = controller.accounts.first.id;
  var paidAt = controller.currentTime;
  var saving = false;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setLocalState) => AlertDialog(
        title: Text('Record EMI · ${loan.name}'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amount,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount paid',
                    prefixText: '₹ ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: interest,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Interest paid (optional)',
                    prefixText: '₹ ',
                    helperText:
                        'Use the lender’s figure, or leave blank for an estimate.',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: accountId,
                  decoration: const InputDecoration(labelText: 'Paid from'),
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
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final selected = await showDatePicker(
                        context: dialogContext,
                        initialDate: paidAt,
                        firstDate: loan.startDate,
                        lastDate: controller.currentTime,
                      );
                      if (selected != null) {
                        setLocalState(() => paidAt = selected);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(DateFormat('d MMMM yyyy').format(paidAt)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'The full payment is a cash expense. The interest and principal portions are saved separately. Deleting this transaction restores the principal; to correct its amount or date, delete and re-record it.',
                  style: TextStyle(color: muted, fontSize: 12),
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
                      await controller.recordLoanPayment(
                        loan: loan,
                        payment: Money.parse(amount.text),
                        accountId: accountId,
                        paidAt: paidAt,
                        interest: interest.text.trim().isEmpty
                            ? null
                            : Money.parse(interest.text),
                      );
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    } catch (exception) {
                      if (dialogContext.mounted) {
                        setLocalState(() => saving = false);
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(content: Text(exception.toString())),
                        );
                      }
                    }
                  },
            child: Text(saving ? 'Saving…' : 'Record payment'),
          ),
        ],
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 350));
  amount.dispose();
  interest.dispose();
}

DateTime nextLoanDueDate(Loan loan, {DateTime? asOf}) {
  final current = asOf ?? DateTime.now();
  final now = current.isBefore(loan.startDate) ? loan.startDate : current;
  final today = DateTime(now.year, now.month, now.day);
  var candidate = _dateInMonth(now.year, now.month, loan.dueDay);
  if (candidate.isBefore(today)) {
    final nextMonth = DateTime(now.year, now.month + 1);
    candidate = _dateInMonth(nextMonth.year, nextMonth.month, loan.dueDay);
  }
  return candidate;
}

DateTime _dateInMonth(int year, int month, int preferredDay) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, preferredDay.clamp(1, lastDay));
}

int daysUntil(DateTime date, {DateTime? asOf}) {
  final now = asOf ?? DateTime.now();
  return date.difference(DateTime(now.year, now.month, now.day)).inDays;
}
