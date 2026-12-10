import 'dart:async';

/// Runs [action] for every item, keeping at most [concurrency] in flight.
Future<List<T>> mapWithConcurrency<S, T>(
  Iterable<S> items,
  int concurrency,
  Future<T> Function(S item) action,
) async {
  final slots = _Semaphore(concurrency);
  return Future.wait(
    items.map((item) async {
      await slots.acquire();
      try {
        return await action(item);
      } finally {
        slots.release();
      }
    }),
  );
}

class _Semaphore {
  _Semaphore(this._available);

  int _available;
  final List<Completer<void>> _waiters = [];

  Future<void> acquire() {
    if (_available > 0) {
      _available--;
      return Future.value();
    }
    final waiter = Completer<void>();
    _waiters.add(waiter);
    return waiter.future;
  }

  void release() {
    if (_waiters.isNotEmpty) {
      _waiters.removeAt(0).complete();
    } else {
      _available++;
    }
  }
}
