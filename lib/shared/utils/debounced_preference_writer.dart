import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class DebouncedPreferenceWriter {
  DebouncedPreferenceWriter(
    this._storage,
    this._key, {
    this.delay = const Duration(milliseconds: 300),
  });

  final SharedPreferences _storage;
  final String _key;
  final Duration delay;
  Timer? _timer;
  String? _pending;

  void schedule(String value) {
    _pending = value;
    _timer?.cancel();
    _timer = Timer(delay, flush);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
  }

  void flush() {
    final pending = _pending;
    cancel();
    if (pending != null && _storage.getString(_key) != pending) {
      unawaited(_storage.setString(_key, pending));
    }
  }
}
