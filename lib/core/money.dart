import 'package:intl/intl.dart';

/// Exact monetary value stored in minor units (paise for INR).
final class Money {
  const Money(this.minor);

  final int minor;

  static Money parse(String input) {
    final normalized = input.trim().replaceAll(',', '');
    if (!RegExp(r'^-?\d+(\.\d{0,2})?$').hasMatch(normalized)) {
      throw const FormatException(
        'Enter an amount with up to 2 decimal places.',
      );
    }
    final negative = normalized.startsWith('-');
    final unsigned = negative ? normalized.substring(1) : normalized;
    final parts = unsigned.split('.');
    final major = int.parse(parts.first);
    final fraction = parts.length == 1 ? '00' : parts[1].padRight(2, '0');
    final minor = major * 100 + int.parse(fraction);
    return Money(negative ? -minor : minor);
  }

  Money operator +(Money other) => Money(minor + other.minor);
  Money operator -(Money other) => Money(minor - other.minor);

  String format({String currency = 'INR', String locale = 'en_IN'}) =>
      NumberFormat.simpleCurrency(
        name: currency,
        locale: locale,
      ).format(minor / 100);

  @override
  bool operator ==(Object other) => other is Money && other.minor == minor;

  @override
  int get hashCode => minor.hashCode;
}
