import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';

/// Container-level zoom and pan state shared across reading modes.
///
/// Zoom belongs to the reading surface, never to individual page widgets.
class ReaderZoomController extends ChangeNotifier {
  final double minScale;
  final double maxScale;
  final double doubleTapScale;

  double _scale = 1.0;
  Offset _pan = Offset.zero;
  DateTime? _lastTapUpTime;
  Offset? _lastTapUpPos;

  ReaderZoomController({
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.doubleTapScale = 2.25,
  });

  double get scale => _scale;
  Offset get pan => _pan;
  bool get isZoomed => _scale > 1.01;

  void setZoom({required double scale, required Offset pan}) {
    final nextScale = scale.clamp(minScale, maxScale);
    if ((nextScale - _scale).abs() < 0.0001 && pan == _pan) return;
    _scale = nextScale;
    _pan = nextScale <= 1.001 ? Offset.zero : pan;
    notifyListeners();
  }

  void setPan(Offset pan) {
    if (pan == _pan) return;
    _pan = pan;
    notifyListeners();
  }

  void reset() {
    if (_scale == 1.0 && _pan == Offset.zero) return;
    _scale = 1.0;
    _pan = Offset.zero;
    notifyListeners();
  }

  /// Records a pointer-up tap at [localPosition] and returns `true` if it
  /// completes a double-tap within [kDoubleTapTimeout] and [kDoubleTapSlop].
  ///
  /// Used instead of `GestureDetector.onDoubleTap` so `TapGestureRecognizer`
  /// in parent widgets does not wait [kDoubleTapTimeout] before firing.
  bool recordTapUp(Offset localPosition) {
    final now = DateTime.now();
    final prevTime = _lastTapUpTime;
    final prevPos = _lastTapUpPos;
    if (prevTime != null &&
        prevPos != null &&
        now.difference(prevTime) <= kDoubleTapTimeout &&
        (localPosition - prevPos).distance <= kDoubleTapSlop) {
      _lastTapUpTime = null;
      _lastTapUpPos = null;
      return true;
    }
    _lastTapUpTime = now;
    _lastTapUpPos = localPosition;
    return false;
  }

  /// Computes horizontal pan bounds for a document of [docWidth] inside [viewportWidth].
  static ({double minX, double maxX}) horizontalBounds({
    required double docWidth,
    required double viewportWidth,
  }) {
    if (docWidth <= viewportWidth) {
      final centered = (viewportWidth - docWidth) / 2.0;
      return (minX: centered, maxX: centered);
    }
    return (minX: viewportWidth - docWidth, maxX: 0.0);
  }

  /// Clamps [panX] for a document of [docWidth] inside [viewportWidth].
  static double clampPanX({
    required double panX,
    required double docWidth,
    required double viewportWidth,
  }) {
    final bounds = horizontalBounds(
      docWidth: docWidth,
      viewportWidth: viewportWidth,
    );
    return panX.clamp(bounds.minX, bounds.maxX);
  }

  /// Clamps a 2D pan offset for a viewport-sized paged surface.
  static Offset clampPagedPan({
    required Offset pan,
    required double scale,
    required Size viewportSize,
  }) {
    if (viewportSize == Size.zero || scale <= 1.0) return Offset.zero;
    final minX = -(viewportSize.width * (scale - 1.0));
    final minY = -(viewportSize.height * (scale - 1.0));
    return Offset(pan.dx.clamp(minX, 0.0), pan.dy.clamp(minY, 0.0));
  }

  /// Computes the next `(scale, panX, scrollY)` for a focal-point zoom in
  /// continuous vertical (Webtoon) mode so the document point under
  /// [prevFocalPoint] (or [focalPoint]) moves to [focalPoint].
  ({double scale, double panX, double scrollY}) computeWebtoonZoom({
    required double targetScale,
    required Offset focalPoint,
    Offset? prevFocalPoint,
    required double currentScrollY,
    required double baseWidth,
    required double unscaledTotalHeight,
    required Size viewportSize,
  }) {
    final prevFocal = prevFocalPoint ?? focalPoint;
    final sOld = _scale;
    final sNew = targetScale.clamp(minScale, maxScale);
    final oldDocWidth = baseWidth * sOld;
    final newDocWidth = baseWidth * sNew;

    final oldPanX = clampPanX(
      panX: _pan.dx,
      docWidth: oldDocWidth,
      viewportWidth: viewportSize.width,
    );

    final contentX = (prevFocal.dx - oldPanX) / sOld;
    final rawPanX = focalPoint.dx - contentX * sNew;
    final newPanX = clampPanX(
      panX: rawPanX,
      docWidth: newDocWidth,
      viewportWidth: viewportSize.width,
    );

    final docY = (currentScrollY + prevFocal.dy) / sOld;
    final newTotalHeight = unscaledTotalHeight * sNew;
    final maxScroll = math.max(0.0, newTotalHeight - viewportSize.height);
    final newScrollY = (docY * sNew - focalPoint.dy).clamp(0.0, maxScroll);

    return (scale: sNew, panX: newPanX, scrollY: newScrollY);
  }

  /// Computes the next `(scale, pan)` for a focal-point zoom in paged mode.
  ({double scale, Offset pan}) computePagedZoom({
    required double targetScale,
    required Offset focalPoint,
    Offset? prevFocalPoint,
    required Size viewportSize,
  }) {
    final prevFocal = prevFocalPoint ?? focalPoint;
    final sNew = targetScale.clamp(minScale, maxScale);
    final contentPoint = (prevFocal - _pan) / _scale;
    final nextPan = clampPagedPan(
      pan: focalPoint - contentPoint * sNew,
      scale: sNew,
      viewportSize: viewportSize,
    );
    return (scale: sNew, pan: nextPan);
  }
}

/// Tracks multi-touch pointers and trackpad pan-zoom events for pinch-to-zoom
/// without competing in the GestureArena against child scrollables.
class ReaderPinchTracker {
  final Map<int, Offset> _pointers = {};
  double _baseScale = 1.0;
  double _initialDistance = 0.0;
  Offset _lastFocal = Offset.zero;
  bool _trackpadActive = false;

  int get pointerCount => _pointers.length;
  bool get isPinching => _pointers.length >= 2 || _trackpadActive;

  /// Records a pointer down. Returns `true` if pinch-to-zoom just started.
  bool onPointerDown(int pointer, Offset position, double currentScale) {
    final wasPinching = isPinching;
    _pointers[pointer] = position;
    if (_pointers.length >= 2) {
      _anchorPinch(currentScale);
    }
    return !wasPinching && isPinching;
  }

  /// Updates a pointer position. Returns zoom parameters while pinching.
  ({double targetScale, Offset focalPoint, Offset prevFocalPoint})? onPointerMove(
    int pointer,
    Offset position,
    double currentScale,
  ) {
    if (!_pointers.containsKey(pointer)) return null;
    _pointers[pointer] = position;
    if (_pointers.length < 2) return null;

    final values = _pointers.values;
    final p1 = values.elementAt(0);
    final p2 = values.elementAt(1);
    final dist = (p1 - p2).distance;
    final focal = (p1 + p2) * 0.5;

    if (_initialDistance <= 1.0) {
      _baseScale = currentScale;
      _initialDistance = dist;
      _lastFocal = focal;
      return null;
    }

    final prevFocal = _lastFocal;
    _lastFocal = focal;
    return (
      targetScale: _baseScale * (dist / _initialDistance),
      focalPoint: focal,
      prevFocalPoint: prevFocal,
    );
  }

  /// Records a pointer up or cancel. Returns `true` if pinch-to-zoom just ended.
  bool onPointerUpOrCancel(int pointer, double currentScale) {
    final wasPinching = isPinching;
    _pointers.remove(pointer);
    if (_pointers.length >= 2) {
      _anchorPinch(currentScale);
      return false;
    }
    _initialDistance = 0.0;
    return wasPinching && !isPinching;
  }

  bool onPanZoomStart(Offset position, double currentScale) {
    final wasPinching = isPinching;
    _trackpadActive = true;
    _baseScale = currentScale;
    _lastFocal = position;
    return !wasPinching && isPinching;
  }

  ({double targetScale, Offset focalPoint, Offset prevFocalPoint})
      onPanZoomUpdate(double scale, Offset position, Offset panDelta) {
    final prevFocal = position - panDelta;
    _lastFocal = position;
    return (
      targetScale: _baseScale * scale,
      focalPoint: position,
      prevFocalPoint: prevFocal,
    );
  }

  bool onPanZoomEnd() {
    final wasPinching = isPinching;
    _trackpadActive = false;
    return wasPinching && !isPinching;
  }

  void _anchorPinch(double currentScale) {
    final values = _pointers.values;
    final p1 = values.elementAt(0);
    final p2 = values.elementAt(1);
    _baseScale = currentScale;
    _initialDistance = (p1 - p2).distance;
    _lastFocal = (p1 + p2) * 0.5;
  }
}
