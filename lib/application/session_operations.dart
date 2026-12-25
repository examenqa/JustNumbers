import 'dart:async';

/// Cancels new work immediately and drains existing work before database close.
/// Native pickers belong outside run(): their dismissal is owned by the OS.
final class SessionOperations {
  SessionOperations(this.isActive);
  final bool Function()? isActive;
  bool _closed = false;
  final Set<Future<void>> _pending = {};
  bool get active => !_closed && (isActive?.call() ?? true);

  void check() {
    if (!active) {
      throw StateError(
        'The operation was cancelled because the session ended.',
      );
    }
  }

  Future<T> run<T>(Future<T> Function() action) async {
    check();
    final done = Completer<void>();
    _pending.add(done.future);
    try {
      final result = await action();
      check();
      return result;
    } finally {
      _pending.remove(done.future);
      done.complete();
    }
  }

  Future<void> close() async {
    _closed = true;
    await Future.wait(_pending.toList());
  }
}
