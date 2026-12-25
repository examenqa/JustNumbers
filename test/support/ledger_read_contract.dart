import 'recording_query_executor.dart';

/// Closed allow-list of reviewed complete SQL shapes, not a LIMIT/COUNT heuristic.
/// Unknown history projections fail even when their result is empty. Keep this
/// independent of production SQL constants so a changed projection needs review.
final class LedgerReadContract {
  LedgerReadContract({
    required this.accounts,
    required this.categories,
    required this.loans,
  });
  final int accounts, categories, loans;
  int maxRawRows = 0;
  int maxJournalRows = 0;
  final Map<String, int> maxByScope = {};
  static String normalize(String sql) => sql
      .toLowerCase()
      .replaceAll('"', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r';$'), '');

  void check(SelectObservation r) {
    final sql = normalize(r.sql);
    if (!RegExp(r'\b(ledger_entries|sync_journal_entries|transaction_splits)\b')
        .hasMatch(sql)) {
      return;
    }
    final allowed = <String, int>{};
    void allow(String query, int bound) {
      allowed[normalize(query)] = bound;
    }

    allow(
      'SELECT COUNT(*) AS n FROM ledger_entries WHERE deleted_at IS NULL',
      1,
    );
    allow(
      "SELECT COUNT(*) AS n, SUM(amount_minor) AS total FROM ledger_entries WHERE deleted_at IS NULL AND status = 'cleared'",
      1,
    );
    allow(
      "SELECT COUNT(*) AS total, COALESCE(SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END),0) AS pending FROM ledger_entries WHERE deleted_at IS NULL",
      1,
    );
    const posted =
        "e.deleted_at IS NULL AND e.status='cleared' AND e.occurred_at < ?";
    const categoryJoin =
        "LEFT JOIN categories c ON c.id=e.category_id AND c.deleted_at IS NULL AND c.status='active' AND c.kind IN ('income','expense')";
    for (final range in ['', ' AND e.occurred_at >= ? AND e.occurred_at < ?']) {
      final filter = "$posted AND e.kind<>'transfer'$range";
      allow(
        "SELECT COUNT(*) AS n, COALESCE(SUM(CASE WHEN e.kind='income' THEN e.amount_minor ELSE 0 END),0) AS income, COALESCE(SUM(CASE WHEN e.kind='expense' THEN e.amount_minor ELSE 0 END),0) AS expense FROM ledger_entries e WHERE $filter",
        1,
      );
      allow(
        "SELECT coalesce(c.name,'Uncategorised') AS label, SUM(e.amount_minor) AS amount FROM ledger_entries e $categoryJoin WHERE $filter AND e.kind='expense' GROUP BY coalesce(c.name,'Uncategorised')",
        categories + 1,
      );
    }
    allow(
      "SELECT e.category_id, SUM(e.amount_minor) AS amount FROM ledger_entries e WHERE $posted AND e.kind='expense' AND e.category_id IS NOT NULL AND e.occurred_at >= ? AND e.occurred_at < ? GROUP BY e.category_id",
      categories,
    );
    allow(
      "SELECT e.loan_payment_id, SUM(coalesce(e.loan_principal_minor,0)) AS principal, SUM(e.amount_minor) AS cash FROM ledger_entries e WHERE $posted AND e.loan_payment_id IS NOT NULL GROUP BY e.loan_payment_id",
      loans,
    );
    allow(
      "SELECT COUNT(*) AS samples, COALESCE(SUM(CASE WHEN e.kind='income' THEN e.amount_minor ELSE 0 END),0) AS income, COALESCE(SUM(CASE WHEN e.kind='expense' THEN e.amount_minor ELSE 0 END),0) AS expense FROM ledger_entries e INNER JOIN accounts a ON a.id=e.account_id AND a.deleted_at IS NULL AND a.status='active' AND a.included=1 WHERE $posted AND e.kind<>'transfer' AND e.occurred_at >= ? AND e.occurred_at < ?",
      1,
    );
    allow(
      "WITH moves(account_id, delta) AS ( SELECT e.account_id,CASE WHEN e.kind='income' THEN e.amount_minor ELSE -e.amount_minor END FROM ledger_entries e WHERE $posted UNION ALL SELECT e.destination_account_id,e.amount_minor FROM ledger_entries e WHERE $posted AND e.kind='transfer' AND e.destination_account_id IS NOT NULL ) SELECT account_id,SUM(delta) AS movement FROM moves GROUP BY account_id",
      accounts,
    );
    const pageSource =
        "FROM ledger_entries e LEFT JOIN accounts a ON a.id=e.account_id AND a.deleted_at IS NULL AND a.status='active' LEFT JOIN categories c ON c.id=e.category_id AND c.deleted_at IS NULL AND c.status='active' AND c.kind IN ('income','expense') WHERE e.deleted_at IS NULL AND (?='all' OR e.kind=?) AND (?='' OR instr(jn_lower(e.description),?)>0 OR instr(jn_lower(coalesce(a.name,'Archived account')),?)>0 OR instr(jn_lower(coalesce(c.name,'Uncategorised')),?)>0)";
    allow('SELECT COUNT(*) AS n $pageSource', 1);
    allow(
      'SELECT e.* $pageSource ORDER BY e.occurred_at DESC,e.id DESC LIMIT 50 OFFSET ?',
      50,
    );
    allow(
      'SELECT * FROM ledger_entries WHERE deleted_at IS NULL ORDER BY occurred_at DESC,id DESC LIMIT 7',
      7,
    );
    allow(
      "SELECT EXISTS(SELECT 1 FROM ledger_entries WHERE deleted_at IS NULL AND status='cleared' AND ((occurred_at>=? AND occurred_at<?) OR (created_at>=? AND created_at<?))) AS present",
      1,
    );
    // Drift generates these predicates and literal limits; PK lookups are bounded
    // by schema uniqueness, not by getSingle() or the number of fixture records.
    for (final table in ['ledger_entries', 'transaction_splits']) {
      allow('SELECT * FROM $table WHERE id = ?', 1);
      allow('SELECT id FROM $table ORDER BY id ASC LIMIT 100', 100);
      allow(
        'SELECT id FROM $table WHERE id > ? ORDER BY id ASC LIMIT 100',
        100,
      );
    }
    allow(
      'SELECT * FROM ledger_entries WHERE loan_payment_id IS NOT NULL ORDER BY id ASC LIMIT 100',
      100,
    );
    allow(
      'SELECT * FROM ledger_entries WHERE loan_payment_id IS NOT NULL AND id > ? ORDER BY id ASC LIMIT 100',
      100,
    );
    allow(
      'SELECT * FROM sync_journal_entries WHERE record_type = ? AND record_id = ? AND content_hash = ? ORDER BY local_sequence DESC LIMIT 1',
      1,
    );
    allow(
      'SELECT * FROM sync_journal_entries WHERE (record_type = ? AND record_id = ?) AND content_hash = ? ORDER BY local_sequence DESC LIMIT 1',
      1,
    );
    allow(
      'SELECT EXISTS(SELECT 1 FROM sync_journal_entries WHERE record_type = ? AND record_id = ?) AS has_history',
      1,
    );
    allow(
      'SELECT EXISTS(SELECT 1 FROM sync_journal_entries WHERE record_type=? AND record_id=?) AS present',
      1,
    );
    final bound = allowed[sql];
    if (bound == null) {
      throw StateError('Unreviewed history read (${r.scope}): $sql');
    }
    if (r.rowCount > bound) {
      throw StateError('History read exceeded $bound rows (${r.scope}): $sql');
    }
    maxByScope.update(
      r.scope,
      (old) => old > r.rowCount ? old : r.rowCount,
      ifAbsent: () => r.rowCount,
    );
    if (r.columns.contains('occurred_at') && r.rowCount > maxRawRows) {
      maxRawRows = r.rowCount;
    }
    if (r.columns.contains('payload_json') && r.rowCount > maxJournalRows) {
      maxJournalRows = r.rowCount;
    }
  }
}
