import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_controller.dart';
import '../../core/money.dart';
import '../../core/loan_schedule.dart';
import '../../data/database.dart';
import '../app.dart';
import 'loan_dialogs.dart';
import 'loan_emi_calculator.dart';

LoanSchedule _loanSchedule(AppController controller, Loan loan) {
  final totals = controller.snapshot?.loanPayments[loan.id];
  return LoanSchedule.fromTotals(
    loan,
    principalPaidMinor: totals?.principalMinor ?? 0,
    cashPaidMinor: totals?.cashMinor ?? 0,
    asOf: controller.currentTime,
  );
}

class LoansPage extends StatefulWidget {
  const LoansPage({super.key, required this.controller});

  final AppController controller;

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  var view = 'loans';

  @override
  Widget build(BuildContext context) => PageBody(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow =
                constraints.maxWidth < 600 ||
                MediaQuery.textScalerOf(context).scale(14) > 21;
            final selector = SegmentedButton<String>(
              direction: narrow ? Axis.vertical : Axis.horizontal,
              segments: const [
                ButtonSegment(
                  value: 'loans',
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  label: Text('My loans'),
                ),
                ButtonSegment(
                  value: 'calculator',
                  icon: Icon(Icons.calculate_outlined),
                  label: Text('EMI calculator'),
                ),
              ],
              selected: {view},
              onSelectionChanged: (value) => setState(() => view = value.first),
            );
            final add = FilledButton.icon(
              onPressed: () => showAddLoanDialog(context, widget.controller),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add loan'),
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  selector,
                  if (view == 'loans') ...[const SizedBox(height: 12), add],
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: selector),
                if (view == 'loans') ...[const SizedBox(width: 12), add],
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        if (view == 'loans')
          _LoanTracker(controller: widget.controller)
        else
          const LoanEmiCalculator(),
      ],
    ),
  );
}

class _LoanTracker extends StatelessWidget {
  const _LoanTracker({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final active = controller.loans
        .where((loan) => loan.status == 'active' && loan.outstandingMinor > 0)
        .toList();
    final completed = controller.loans
        .where((loan) => loan.status != 'active' || loan.outstandingMinor == 0)
        .toList();
    final outstanding = active.fold<int>(
      0,
      (total, loan) => total + loan.outstandingMinor,
    );
    final monthlyEmis = active.fold<int>(
      0,
      (total, loan) => total + loan.emiMinor,
    );
    final schedules = [
      for (final loan in active) _loanSchedule(controller, loan),
    ];
    final dueSoon = schedules
        .where(
          (schedule) => schedule.installments.any((item) {
            final days = daysUntil(item.dueDate, asOf: controller.currentTime);
            return item.isUnpaid && days >= 0 && days <= 7;
          }),
        )
        .length;
    final overdue = schedules.fold(
      0,
      (sum, schedule) => sum + schedule.overdueMinor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _Summary(
              label: 'Outstanding',
              value: Money(outstanding).format(),
              detail:
                  '${active.length} active loan${active.length == 1 ? '' : 's'}',
              icon: Icons.account_balance_wallet_outlined,
            ),
            _Summary(
              label: 'Monthly EMIs',
              value: Money(monthlyEmis).format(),
              detail: 'Expected each month',
              icon: Icons.calendar_month_outlined,
            ),
            _Summary(
              label: 'Due soon',
              value: dueSoon.toString(),
              detail: dueSoon == 0 ? 'Nothing in 7 days' : 'Within 7 days',
              icon: Icons.notifications_none_rounded,
              accent: dueSoon > 0,
            ),
            if (overdue > 0)
              _Summary(
                label: 'Overdue EMIs',
                value: Money(overdue).format(),
                detail: 'Unpaid scheduled amounts',
                icon: Icons.warning_amber_rounded,
                accent: true,
              ),
          ],
        ),
        const SizedBox(height: 18),
        SectionCard(
          eyebrow: 'REPAYMENTS',
          title: 'Your loans',
          trailing: Text(
            active.isEmpty ? 'No active loans' : '${active.length} active',
            style: const TextStyle(color: muted),
          ),
          child: active.isEmpty
              ? EmptyState(
                  icon: Icons.account_balance_outlined,
                  title: 'No loans added yet',
                  message: 'Add a loan to track its balance, upcoming EMI, repayment progress and payments in your ledger.',
                  action: FilledButton.icon(
                    onPressed: () => showAddLoanDialog(context, controller),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add your first loan'),
                  ),
                )
              : Column(
                  children: [
                    for (var index = 0; index < active.length; index++) ...[
                      _LoanRow(loan: active[index], controller: controller),
                      if (index != active.length - 1) const Divider(height: 28),
                    ],
                  ],
                ),
        ),
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionCard(
            eyebrow: 'HISTORY',
            title: 'Paid off',
            child: Column(
              children: [
                for (final loan in completed)
                  ListTile(
                    onTap: () => _showInstallments(
                      context,
                      loan,
                      _loanSchedule(controller, loan),
                    ),
                    contentPadding: EdgeInsets.zero,
                    leading: const LedgerIcon(Icons.check_rounded),
                    title: Text(loan.name),
                    subtitle: Text(
                      loan.outstandingMinor < 0
                          ? 'Overpayment · review with your lender'
                          : loan.lender.isEmpty
                          ? 'Loan repaid'
                          : '${loan.lender} · Loan repaid',
                    ),
                    trailing: Text(
                      Money(
                        loan.outstandingMinor < 0
                            ? -loan.outstandingMinor
                            : loan.principalMinor,
                      ).format(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    this.accent = false,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final bool accent;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 250,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            LedgerIcon(
              icon,
              foreground: accent ? const Color(0xFF9A5B24) : forest,
              background: accent ? const Color(0xFFF4E6D8) : mint,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(value, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LoanRow extends StatelessWidget {
  const _LoanRow({required this.loan, required this.controller});

  final Loan loan;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final repaid = loan.principalMinor - loan.outstandingMinor;
    final progress = loan.principalMinor == 0
        ? 0.0
        : (repaid / loan.principalMinor).clamp(0.0, 1.0);
    final schedule = _loanSchedule(controller, loan);
    final due = schedule.nextUnpaid?.dueDate;
    final days = due == null
        ? null
        : daysUntil(due, asOf: controller.currentTime);
    final dueText = days == null
        ? 'Review remaining balance'
        : days < 0
        ? '${schedule.overdueCount} overdue'
        : days == 0
        ? 'Due today'
        : days == 1
        ? 'Due tomorrow'
        : 'Due in $days days';
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 680;
        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        [
                          if (loan.lender.isNotEmpty) loan.lender,
                          '${loan.annualRatePercent.toStringAsFixed(2)}% p.a.',
                          loan.interestMethod == 'flat'
                              ? 'Flat rate'
                              : 'Reducing balance',
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(label: Text(dueText)),
              ],
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 7),
            Text(
              '${(progress * 100).round()}% principal repaid · ${Money(repaid).format()} of ${Money(loan.principalMinor).format()}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (schedule.overdueMinor > 0)
              Text(
                '${Money(schedule.overdueMinor).format()} in overdue installments',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (schedule.historyIncomplete)
              const Text(
                'Earlier repayment history is not tracked.',
                style: TextStyle(color: muted),
              ),
          ],
        );
        final payment = Column(
          crossAxisAlignment: compact
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.end,
          children: [
            Text(
              Money(loan.outstandingMinor).format(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Text(
              'outstanding',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              due == null
                  ? 'Scheduled term covered or ended'
                  : '${Money(schedule.nextUnpaid!.remainingMinor).format()} · ${DateFormat('d MMM yyyy').format(due)}',
            ),
            const SizedBox(height: 9),
            OutlinedButton.icon(
              onPressed:
                  loan.outstandingMinor <= 0 ||
                      loan.startDate.isAfter(controller.currentTime)
                  ? null
                  : () => showRecordEmiDialog(context, controller, loan),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Record EMI'),
            ),
            TextButton(
              onPressed: () => _showInstallments(context, loan, schedule),
              child: const Text('View installments'),
            ),
          ],
        );
        if (compact) {
          return Column(
            children: [details, const SizedBox(height: 14), payment],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: details),
            const SizedBox(width: 28),
            SizedBox(width: 190, child: payment),
          ],
        );
      },
    );
  }
}

Future<void> _showInstallments(
  BuildContext context,
  Loan loan,
  LoanSchedule schedule,
) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('${loan.name} · installments'),
    content: SizedBox(
      width: 540,
      height: 440,
      child: ListView.builder(
        itemCount: schedule.installments.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Recorded payments cover the oldest tracked EMI first. Partial and advance payments carry forward. Interest and fees may differ from your lender’s statement.',
                  ),
                  if (schedule.historyIncomplete)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Your opening balance includes earlier repayments. Installments before this loan was added are not marked paid or overdue. Tracking starts on the day the loan was added (UTC).',
                      ),
                    ),
                ],
              ),
            );
          }
          final item = schedule.installments[index - 1];
          final label = switch (item.status) {
            InstallmentStatus.paid => 'Paid',
            InstallmentStatus.partial => 'Partially paid',
            InstallmentStatus.overdue => 'Overdue',
            InstallmentStatus.dueToday => 'Due today',
            InstallmentStatus.upcoming => 'Upcoming',
            InstallmentStatus.notTracked => 'History not tracked',
            InstallmentStatus.settled => 'Loan settled',
          };
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${item.number}. ${DateFormat('d MMM yyyy').format(item.dueDate)} · $label',
            ),
            subtitle: Text(
              item.status == InstallmentStatus.notTracked
                  ? 'Check your lender’s statement'
                  : '${Money(item.paidMinor).format()} recorded / ${Money(item.amountMinor).format()} scheduled',
            ),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);
