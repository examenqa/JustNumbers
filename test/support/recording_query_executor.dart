import 'package:drift/drift.dart';

typedef SelectObservation = ({
  String sql,
  List<Object?> args,
  Set<String> columns,
  int rowCount,
  String scope,
});

/// Real executor forwarding, including nested transactions via interceptWith.
/// Records metadata only; payload rows are never retained by this observer.
final class RecordingQueries extends QueryInterceptor {
  bool enabled = false;
  String scope = 'unspecified';
  final List<SelectObservation> selects = [];
  int maxReturnedRows = 0;
  int selectCount = 0;
  void Function(SelectObservation)? onSelect;
  void Function(String, List<Object?>)? beforeWrite;
  void Function()? beforeCommit;

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    beforeWrite?.call(statement, args);
    return executor.runInsert(statement, args);
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    beforeWrite?.call(statement, args);
    return executor.runUpdate(statement, args);
  }

  @override
  Future<void> commitTransaction(TransactionExecutor inner) {
    beforeCommit?.call();
    return inner.send();
  }

  void reset() {
    selects.clear();
    maxReturnedRows = 0;
    selectCount = 0;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final result = await executor.runSelect(statement, args);
    if (enabled) {
      final observation = (
        sql: statement,
        args: List<Object?>.of(args),
        columns: result.isEmpty ? <String>{} : result.first.keys.toSet(),
        rowCount: result.length,
        scope: scope,
      );
      selectCount++;
      if (result.length > maxReturnedRows) maxReturnedRows = result.length;
      if (selects.length < 200) selects.add(observation);
      onSelect?.call(observation);
    }
    return result;
  }
}
