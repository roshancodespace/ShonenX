import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../insights_summary.dart';

class WrapTimeline extends ChangeNotifier {
  WrapTimeline(this.scenes) : assert(scenes.isNotEmpty);

  static const transitionSeconds = 1.65;
  final List<WrapScene> scenes;

  int index = 0;
  int previousIndex = 0;
  double elapsed = 0;
  double previousAge = 0;
  double age = 0;
  double phase = 0;
  double transition = 0;
  bool playing = true;
  bool reducedMotion = false;
  bool _manualTransition = false;
  int? _queuedIndex;

  WrapScene get scene => scenes[index];
  WrapScene get previous => scenes[previousIndex];
  bool get finale => index == scenes.length - 1;
  bool get transitioning => transition < 1;
  bool get moving =>
      !reducedMotion && (playing || (transitioning && _manualTransition));
  double get progress => reducedMotion ? 1 : elapsed / scene.seconds;
  double get reveal =>
      reducedMotion ? 1 : (age / transitionSeconds).clamp(0.0, 1.0);

  void advance(double seconds) {
    if (!moving || seconds <= 0) return;
    phase += seconds;
    age += seconds;
    if (transitioning) {
      transition = math.min(1.0, transition + seconds / transitionSeconds);
      if (!transitioning) {
        _manualTransition = false;
        final queued = _queuedIndex;
        _queuedIndex = null;
        if (queued != null && queued != index) {
          _start(queued, manual: true);
          notifyListeners();
          return;
        }
      }
    }
    if (playing) {
      elapsed = math.min(scene.seconds.toDouble(), elapsed + seconds);
      if (elapsed >= scene.seconds && !transitioning) {
        if (finale) {
          playing = false;
        } else {
          _start(index + 1);
        }
      }
    }
    notifyListeners();
  }

  void goTo(int target) {
    if (target < 0 || target >= scenes.length) return;
    if (target == index) {
      _queuedIndex = null;
      return;
    }
    if (transitioning && !reducedMotion) {
      _queuedIndex = target;
      _manualTransition = true;
    } else {
      _start(target, manual: true);
    }
    notifyListeners();
  }

  void _start(int target, {bool manual = false}) {
    previousIndex = index;
    previousAge = age;
    index = target;
    elapsed = 0;
    age = reducedMotion ? transitionSeconds : 0;
    transition = reducedMotion ? 1 : 0;
    _manualTransition = manual;
  }

  void pause() {
    playing = false;
    _manualTransition = false;
    _queuedIndex = null;
    notifyListeners();
  }

  void toggle() {
    if (reducedMotion) return;
    if (playing) {
      pause();
      return;
    }
    if (finale && elapsed >= scene.seconds) {
      replay();
      return;
    }
    playing = true;
    notifyListeners();
  }

  void replay() {
    if (reducedMotion) {
      goTo(0);
      return;
    }
    playing = true;
    if (index != 0) {
      goTo(0);
    } else {
      elapsed = 0;
      notifyListeners();
    }
  }

  void setReducedMotion(bool value) {
    if (reducedMotion == value) return;
    reducedMotion = value;
    if (value) {
      playing = false;
      transition = 1;
      age = transitionSeconds;
      _manualTransition = false;
      _queuedIndex = null;
    }
    notifyListeners();
  }
}
