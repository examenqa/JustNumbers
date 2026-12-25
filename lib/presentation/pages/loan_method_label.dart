import 'package:flutter/material.dart';

class LoanMethodLabel extends StatelessWidget {
  const LoanMethodLabel({
    super.key,
    required this.text,
    required this.explanation,
  });

  final String text;
  final String explanation;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(text)),
      const SizedBox(width: 5),
      Tooltip(
        message: explanation,
        child: const Icon(Icons.info_outline_rounded, size: 16),
      ),
    ],
  );
}

const reducingBalanceExplanation =
    'Interest is calculated on the remaining loan balance. As you repay principal, the interest portion falls—usually resulting in less total interest.';

const flatRateExplanation =
    'Interest is calculated on the original principal for the entire term, even as you repay it. The effective cost is usually higher than the same reducing-balance rate.';
