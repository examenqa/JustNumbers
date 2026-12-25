import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/latest_ledger_request.dart';

void main() {
  test('older success or failure cannot overwrite the newest result', () async {
    for (final failOld in [false, true]) {
      final state = LatestLedgerRequest<int>();
      final old = Completer<int>(), recent = Completer<int>();
      final a = state.load(() => old.future);
      final b = state.load(() => recent.future);
      recent.complete(2);
      await b;
      if (failOld) {
        old.completeError(StateError('old failure'));
      } else {
        old.complete(1);
      }
      await a;
      expect(state.value, 2);
      expect(state.error, isNull);
      expect(state.loading, isFalse);
      state.dispose();
    }
  });
  test(
    'invalidation rejects a completion during the debounce window',
    () async {
      final state = LatestLedgerRequest<int>();
      await state.load(() async => 1);
      final pending = Completer<int>();
      final load = state.load(() => pending.future);
      state.invalidate(clearValue: true);
      pending.complete(2);
      await load;
      expect(state.value, isNull);
      expect(state.loading, isFalse);
      await state.load(() async => 3);
      expect(state.value, 3);
      state.dispose();
    },
  );
  test(
    'dispose clears data and ignores pending results and new loads',
    () async {
      final state = LatestLedgerRequest<int>();
      await state.load(() async => 1);
      final pending = Completer<int>();
      final load = state.load(() => pending.future);
      state.dispose();
      pending.complete(2);
      await load;
      await state.load(() => throw StateError('must not run'));
      expect(state.value, isNull);
    },
  );
  test('current failure preserves data and retry replaces it', () async {
    final state = LatestLedgerRequest<int>();
    await state.load(() async => 1);
    await state.load(() => throw StateError('query failed'));
    expect(state.value, 1);
    expect(state.error, isA<StateError>());
    expect(state.loading, isFalse);
    await state.load(() async => 2);
    expect(state.value, 2);
    expect(state.error, isNull);
    state.dispose();
  });
}
