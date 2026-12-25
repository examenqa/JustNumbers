import '../data/database.dart';

/// Cash-basis reporting: only cleared, non-deleted entries dated through today.
abstract final class PostingPolicy {
  static DateTime day(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static bool isPosted(LedgerEntry entry, DateTime asOf) =>
      postedThrough(asOf)(entry);

  /// Prepare calendar cutoffs once for a scan, not once for every row. UTC
  /// dates retain their original calendar semantics rather than being silently
  /// converted to local dates. Local midnight construction handles DST.
  static bool Function(LedgerEntry) postedThrough(DateTime asOf) {
    final year = asOf.year, month = asOf.month, date = asOf.day;
    final localEnd = DateTime(year, month, date + 1).millisecondsSinceEpoch;
    final utcEnd = DateTime.utc(year, month, date + 1).millisecondsSinceEpoch;
    return (entry) =>
        entry.deletedAt == null &&
        entry.status == 'cleared' &&
        entry.occurredAt.millisecondsSinceEpoch <
            (entry.occurredAt.isUtc ? utcEnd : localEnd);
  }

  static bool Function(DateTime) inMonth(DateTime month) {
    final localStart = DateTime(month.year, month.month).millisecondsSinceEpoch;
    final localEnd = DateTime(
      month.year,
      month.month + 1,
    ).millisecondsSinceEpoch;
    final utcStart = DateTime.utc(
      month.year,
      month.month,
    ).millisecondsSinceEpoch;
    final utcEnd = DateTime.utc(
      month.year,
      month.month + 1,
    ).millisecondsSinceEpoch;
    return (date) {
      final stamp = date.millisecondsSinceEpoch;
      return date.isUtc
          ? stamp >= utcStart && stamp < utcEnd
          : stamp >= localStart && stamp < localEnd;
    };
  }
}
