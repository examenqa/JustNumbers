/// Static SQL fragments. All user input is passed as bound variables.
abstract final class LedgerReadSql {
  static const posted =
      "e.deleted_at IS NULL AND e.status='cleared' AND e.occurred_at < ?";
  static const movement =
      '''
WITH moves(account_id, delta) AS (
  SELECT e.account_id,CASE WHEN e.kind='income' THEN e.amount_minor ELSE -e.amount_minor END
  FROM ledger_entries e WHERE $posted
  UNION ALL
  SELECT e.destination_account_id,e.amount_minor FROM ledger_entries e
  WHERE $posted AND e.kind='transfer' AND e.destination_account_id IS NOT NULL
)
SELECT account_id,SUM(delta) AS movement FROM moves GROUP BY account_id
''';
  static const reportCategories = '''
LEFT JOIN categories c ON c.id=e.category_id AND c.deleted_at IS NULL
  AND c.hidden=0 AND c.status='active' AND c.kind IN ('income','expense')
''';
  static const pageSource = '''
FROM ledger_entries e
LEFT JOIN accounts a ON a.id=e.account_id
  AND a.deleted_at IS NULL AND a.status='active'
LEFT JOIN categories c ON c.id=e.category_id AND c.deleted_at IS NULL
  AND c.hidden=0 AND c.status='active' AND c.kind IN ('income','expense')
WHERE e.deleted_at IS NULL
  AND (?='all' OR e.kind=?)
  AND (?='' OR instr(jn_lower(e.description),?)>0
    OR instr(jn_lower(coalesce(a.name,'Archived account')),?)>0
    OR instr(jn_lower(coalesce(c.name,'Uncategorised')),?)>0)
''';
}
