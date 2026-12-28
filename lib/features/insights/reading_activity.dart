import 'dart:async';

import 'package:flutter/widgets.dart';

import 'activity_recorder.dart';
import 'insights_repository.dart';

typedef ReadingSample = ({
  ActivityItem item,
  Iterable<int> visible,
  int total,
  bool manga,
  bool atEnd,
});

class ReadingActivity {
  ReadingActivity({
    required this.repository,
    required this.sample,
    required this.visible,
  }) : _recorder = repository.createRecorder() {
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) {
          _recorder.pause();
        } else {
          _lastInput = null;
        }
      },
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => observe());
  }

  final InsightsRepository repository;
  final ReadingSample? Function() sample;
  final bool Function() visible;
  final ActivityRecorder _recorder;
  final _clock = Stopwatch()..start();
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;
  Duration? _lastInput;
  Object? _lastItem;
  Set<int> _lastPages = {};

  void touch() {
    _lastInput = _clock.elapsed;
  }

  void observe() {
    if (!repository.enabled ||
        !visible() ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _recorder.pause();
      return;
    }
    final current = sample();
    if (current == null || current.visible.isEmpty) {
      _recorder.pause();
      return;
    }
    final pages = current.visible.toSet();
    if (_lastItem != current.item.identity ||
        pages.length != _lastPages.length ||
        !pages.containsAll(_lastPages)) {
      touch();
      _lastItem = current.item.identity;
      _lastPages = pages;
    }
    _lastInput ??= _clock.elapsed;
    if (_clock.elapsed - _lastInput! >= const Duration(minutes: 2)) {
      _recorder.pause();
      return;
    }
    _recorder.select(current.item);
    _recorder.reading(
      visible: pages,
      total: current.total,
      manga: current.manga,
      atEnd: current.atEnd,
    );
  }

  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    repository.release(_recorder);
  }
}
