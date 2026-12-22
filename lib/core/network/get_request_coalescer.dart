class GetRequestCoalescer<T> {
  final _inFlight = <(String, bool), Future<T>>{};

  Future<T> run(
    String requestKey, {
    required bool forceRefresh,
    required Future<T> Function() request,
  }) {
    final key = (requestKey, forceRefresh);
    final existing = _inFlight[key];
    if (existing != null) return existing;

    late final Future<T> pending;
    pending = Future<T>.sync(request).whenComplete(() {
      if (identical(_inFlight[key], pending)) _inFlight.remove(key);
    });
    _inFlight[key] = pending;
    return pending;
  }
}
