import 'package:flutter/material.dart';

import '../../core/loan_calculator.dart';
import '../../core/money.dart';
import '../app.dart';

import 'loan_method_label.dart';

class LoanEmiCalculator extends StatefulWidget {
  const LoanEmiCalculator({super.key});

  @override
  State<LoanEmiCalculator> createState() => _LoanEmiCalculatorState();
}

class _LoanEmiCalculatorState extends State<LoanEmiCalculator> {
  final principal = TextEditingController(text: '500000');
  final rate = TextEditingController(text: '9.5');
  final months = TextEditingController(text: '60');
  var method = 'reducing';
  int? emi;
  List<AmortizationRow> schedule = const [];
  String? error;

  @override
  void initState() {
    super.initState();
    calculate();
  }

  void calculate() {
    try {
      final amount = Money.parse(principal.text).minor;
      final annualRate = double.parse(rate.text);
      final duration = int.parse(months.text);
      final value = method == 'flat'
          ? LoanCalculator.flatRateEmi(
              principalMinor: amount,
              annualRatePercent: annualRate,
              months: duration,
            )
          : LoanCalculator.reducingBalanceEmi(
              principalMinor: amount,
              annualRatePercent: annualRate,
              months: duration,
            );
      setState(() {
        emi = value;
        schedule = LoanCalculator.schedule(
          principalMinor: amount,
          annualRatePercent: annualRate,
          months: duration,
          emiMinor: value,
          interestMethod: method,
        );
        error = null;
      });
    } catch (exception) {
      setState(() {
        error = exception.toString().replaceFirst('FormatException: ', '');
      });
    }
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
    final original = schedule.isEmpty ? 0 : schedule.first.openingMinor;
    return LayoutBuilder(
      builder: (context, constraints) {
        final inputs = SectionCard(
          eyebrow: 'PLANNING TOOL',
          title: 'EMI calculator',
          child: Column(
            children: [
              SegmentedButton<String>(
                direction:
                    constraints.maxWidth < 600 ||
                        MediaQuery.textScalerOf(context).scale(14) > 21
                    ? Axis.vertical
                    : Axis.horizontal,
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
                    setState(() => method = value.first),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: principal,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Principal',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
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
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: calculate,
                  child: const Text('Calculate EMI'),
                ),
              ),
            ],
          ),
        );
        final results = SectionCard(
          eyebrow: 'ESTIMATE',
          title: 'Repayment summary',
          child: emi == null
              ? const EmptyState(
                  compact: true,
                  icon: Icons.calculate_outlined,
                  title: 'Enter loan details',
                  message: 'Your repayment estimate will appear here.',
                )
              : Column(
                  children: [
                    _ResultRow('Monthly EMI', Money(emi!).format()),
                    _ResultRow('Total repayment', Money(total).format()),
                    _ResultRow(
                      'Estimated interest',
                      Money(total - original).format(),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'This is a planning estimate. Lender rounding, fees, insurance and irregular dates may change actual repayments.',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
        );
        if (constraints.maxWidth < 760) {
          return Column(
            children: [inputs, const SizedBox(height: 18), results],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 380, child: inputs),
            const SizedBox(width: 18),
            Expanded(child: results),
          ],
        );
      },
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: muted)),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
