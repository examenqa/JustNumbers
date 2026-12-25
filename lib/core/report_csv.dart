import '../data/database.dart';

abstract final class ReportCsv {
  /// Quoting protects CSV structure; the apostrophe protects spreadsheet cells.
  static String text(String value) {
    final clean = value.replaceAll(
      RegExp(r'[\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f]'),
      ' ',
    );
    final dangerous =
        RegExp(r'^[\s\uFEFF]*[=+@-]').hasMatch(clean) ||
        RegExp(r'^[\t\r\n]').hasMatch(clean);
    final safe = dangerous ? "'$clean" : clean;
    return '"${safe.replaceAll('"', '""')}"';
  }

  static String amount(int minor) {
    final absolute = minor.abs();
    return '${minor < 0 ? '-' : ''}${absolute ~/ 100}.${(absolute % 100).toString().padLeft(2, '0')}';
  }

  static String encode(
    List<LedgerEntry> entries, {
    required String Function(String) accountName,
    required String Function(String?) categoryName,
  }) =>
      '\ufeff${[
        'Date,Type,Description,Account,Category,Amount,Status',
        for (final entry in entries) [text('${entry.occurredAt.year.toString().padLeft(4, '0')}-${entry.occurredAt.month.toString().padLeft(2, '0')}-${entry.occurredAt.day.toString().padLeft(2, '0')}'), text(entry.kind), text(entry.description), text(accountName(entry.accountId)), text(categoryName(entry.categoryId)), amount(entry.kind == 'expense' ? -entry.amountMinor : entry.amountMinor), text(entry.status)].join(','),
      ].join('\r\n')}';
}
