import 'package:flutter/foundation.dart';

/// Screen-owned state. Invalidating before a debounce also rejects late results.
class LatestLedgerRequest<T> extends ChangeNotifier {
  T? value;
  Object? error;
  bool loading = false;
  int _request = 0;
  bool _closed = false;

  void invalidate({bool clearValue = false}) {
    if (_closed) return;
    ++_request;
    loading = false;
    error = null;
    if (clearValue) value = null;
    notifyListeners();
  }

  Future<void> load(Future<T> Function() action) async {
    if (_closed) return;
    final ticket = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final next = await action();
      if (!_closed && ticket == _request) value = next;
    } catch (e) {
      if (!_closed && ticket == _request) error = e;
    } finally {
      if (!_closed && ticket == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    ++_request;
    value = null;
    error = null;
    loading = false;
    super.dispose();
  }
}
