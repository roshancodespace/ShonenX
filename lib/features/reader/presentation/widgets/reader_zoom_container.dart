import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class ReaderZoomContainer extends StatefulWidget {
  final Widget Function(BuildContext context, bool isZoomed) builder;
  final ScrollController? verticalScrollController;
  final VoidCallback? onSwipeLeftEdge;
  final VoidCallback? onSwipeRightEdge;
  final double minScale;
  final double maxScale;
  final double doubleTapScale;

  const ReaderZoomContainer({
    super.key,
    required this.builder,
    this.verticalScrollController,
    this.onSwipeLeftEdge,
    this.onSwipeRightEdge,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.doubleTapScale = 2.25,
  });

  @override
  State<ReaderZoomContainer> createState() => ReaderZoomContainerState();
}

class ReaderZoomContainerState extends State<ReaderZoomContainer>
    with TickerProviderStateMixin {
  late final AnimationController _zoomAnimController;
  late final AnimationController _flingController;

  double _scale = 1.0;
  Offset _offset = Offset.zero;
  Size _viewportSize = Size.zero;

  double _baseScale = 1.0;
  Offset _lastFocalPoint = Offset.zero;
  double _edgeOverswipe = 0.0;
  bool _edgeTriggered = false;

  int _pointerCount = 0;
  bool _isCtrlPressed = false;
  TapDownDetails? _doubleTapDetails;

  Animation<double>? _scaleAnim;
  Animation<Offset>? _offsetAnim;

  bool get _isZoomed => _scale > 1.01;

  @override
  void initState() {
    super.initState();
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_onZoomAnimTick);

    _flingController = AnimationController.unbounded(vsync: this);
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _zoomAnimController.dispose();
    _flingController.dispose();
    super.dispose();
  }

  void resetZoom({bool animate = true}) {
    _flingController.stop();
    if (!animate) {
      if (_scale != 1.0 || _offset != Offset.zero) {
        setState(() {
          _scale = 1.0;
          _offset = Offset.zero;
        });
      }
      return;
    }
    _animateTo(1.0, Offset.zero);
  }

  void _onZoomAnimTick() {
    if (_scaleAnim != null && _offsetAnim != null) {
      setState(() {
        _scale = _scaleAnim!.value;
        _offset = _offsetAnim!.value;
      });
    }
  }

  bool _onKeyEvent(KeyEvent event) {
    final isCtrl =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (_isCtrlPressed != isCtrl && mounted) {
      setState(() => _isCtrlPressed = isCtrl);
    }
    return false;
  }

  Offset _clampOffset(Offset offset, double scale) {
    if (_viewportSize == Size.zero || scale <= 1.0) return Offset.zero;
    final minX = -(_viewportSize.width * (scale - 1.0));
    final minY = -(_viewportSize.height * (scale - 1.0));
    return Offset(offset.dx.clamp(minX, 0.0), offset.dy.clamp(minY, 0.0));
  }

  void _animateTo(double targetScale, Offset targetOffset) {
    _scaleAnim = Tween<double>(begin: _scale, end: targetScale).animate(
      CurvedAnimation(parent: _zoomAnimController, curve: Curves.easeOutCubic),
    );
    _offsetAnim =
        Tween<Offset>(
          begin: _offset,
          end: _clampOffset(targetOffset, targetScale),
        ).animate(
          CurvedAnimation(
            parent: _zoomAnimController,
            curve: Curves.easeOutCubic,
          ),
        );
    _zoomAnimController.forward(from: 0);
  }

  void _handleDoubleTap() {
    _flingController.stop();
    if (_isZoomed) {
      _animateTo(1.0, Offset.zero);
    } else {
      final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
      final targetScale = widget.doubleTapScale;
      final targetOffset = Offset(
        -pos.dx * (targetScale - 1.0),
        -pos.dy * (targetScale - 1.0),
      );
      _animateTo(targetScale, targetOffset);
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;

    if (_isCtrlPressed) {
      final factor = event.scrollDelta.dy < 0 ? 1.15 : 0.87;
      final nextScale = (_scale * factor).clamp(
        widget.minScale,
        widget.maxScale,
      );
      if (nextScale == _scale) return;

      final focal = event.localPosition;
      final contentPoint = (focal - _offset) / _scale;
      final nextOffset = focal - contentPoint * nextScale;

      setState(() {
        _scale = nextScale;
        _offset = _clampOffset(nextOffset, nextScale);
      });
      return;
    }

    // Normal mouse wheel while zoomed in: pan vertically and forward excess to ScrollController
    final sc = widget.verticalScrollController;
    if (_isZoomed && sc != null && sc.hasClients) {
      final dy = -event.scrollDelta.dy;
      final minY = -(_viewportSize.height * (_scale - 1.0));
      final rawY = _offset.dy + dy;
      final clampedY = rawY.clamp(minY, 0.0);
      final excessY = rawY - clampedY;

      if (clampedY != _offset.dy) {
        setState(() => _offset = Offset(_offset.dx, clampedY));
      }
      if (excessY.abs() > 0.0) {
        final pos = sc.position;
        final target = (pos.pixels - excessY / _scale).clamp(
          pos.minScrollExtent,
          pos.maxScrollExtent,
        );
        if (target != pos.pixels) {
          sc.jumpTo(target);
        }
      }
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    _flingController.stop();
    _zoomAnimController.stop();
    _baseScale = _scale;
    _lastFocalPoint = details.localFocalPoint;
    _edgeOverswipe = 0.0;
    _edgeTriggered = false;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final nextScale = (_baseScale * details.scale).clamp(
      widget.minScale,
      widget.maxScale,
    );
    final focal = details.localFocalPoint;
    final delta = focal - _lastFocalPoint;
    _lastFocalPoint = focal;

    if (details.scale != 1.0 && nextScale != _scale) {
      final contentPoint = (focal - _offset) / _scale;
      final nextOffset = focal - contentPoint * nextScale;
      setState(() {
        _scale = nextScale;
        _offset = _clampOffset(nextOffset, nextScale);
      });
      return;
    }

    if (!_isZoomed) return;

    final minX = -(_viewportSize.width * (_scale - 1.0));
    final minY = -(_viewportSize.height * (_scale - 1.0));

    // Horizontal pan + edge-swipe detection for PageView
    final rawX = _offset.dx + delta.dx;
    final clampedX = rawX.clamp(minX, 0.0);
    final excessX = rawX - clampedX;

    if (excessX.abs() > 0 && !_edgeTriggered && _pointerCount == 1) {
      _edgeOverswipe += excessX;
      if (_edgeOverswipe > 56.0 && widget.onSwipeLeftEdge != null) {
        _edgeTriggered = true;
        widget.onSwipeLeftEdge!();
        resetZoom(animate: false);
        return;
      } else if (_edgeOverswipe < -56.0 && widget.onSwipeRightEdge != null) {
        _edgeTriggered = true;
        widget.onSwipeRightEdge!();
        resetZoom(animate: false);
        return;
      }
    } else if (excessX == 0) {
      _edgeOverswipe = 0.0;
    }

    // Vertical pan + seamless forwarding to verticalScrollController
    final rawY = _offset.dy + delta.dy;
    final clampedY = rawY.clamp(minY, 0.0);
    final excessY = rawY - clampedY;

    final sc = widget.verticalScrollController;
    if (excessY.abs() > 0.0 && sc != null && sc.hasClients) {
      final pos = sc.position;
      final target = (pos.pixels - excessY / _scale).clamp(
        pos.minScrollExtent,
        pos.maxScrollExtent,
      );
      if (target != pos.pixels) {
        sc.jumpTo(target);
      }
    }

    setState(() {
      _offset = Offset(clampedX, clampedY);
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (!_isZoomed) {
      if (_scale != 1.0 || _offset != Offset.zero) {
        resetZoom(animate: true);
      }
      return;
    }

    final vy = details.velocity.pixelsPerSecond.dy;
    final sc = widget.verticalScrollController;
    if (vy.abs() > 80 && sc != null && sc.hasClients) {
      final sim = FrictionSimulation(0.135, 0.0, vy);
      double lastVal = 0.0;
      _flingController.animateWith(sim);
      void listener() {
        if (!mounted || !sc.hasClients) {
          _flingController.removeListener(listener);
          return;
        }
        final current = _flingController.value;
        final dy = current - lastVal;
        lastVal = current;

        final minY = -(_viewportSize.height * (_scale - 1.0));
        final rawY = _offset.dy + dy;
        final clampedY = rawY.clamp(minY, 0.0);
        final excessY = rawY - clampedY;

        if (clampedY != _offset.dy) {
          setState(() => _offset = Offset(_offset.dx, clampedY));
        }

        if (excessY.abs() > 0.0) {
          final pos = sc.position;
          final target = (pos.pixels - excessY / _scale).clamp(
            pos.minScrollExtent,
            pos.maxScrollExtent,
          );
          if (target != pos.pixels) {
            sc.jumpTo(target);
          } else {
            _flingController.stop();
          }
        }
      }

      _flingController.addListener(listener);
      _flingController.addStatusListener((status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          _flingController.removeListener(listener);
        }
      });
    }
  }

  void _updatePointerCount(int delta) {
    final next = (_pointerCount + delta).clamp(0, 10);
    if (next != _pointerCount) {
      final wasMulti = _pointerCount >= 2;
      final isMulti = next >= 2;
      _pointerCount = next;
      if (wasMulti != isMulti && mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGestureActive = _pointerCount >= 2 || _isCtrlPressed || _isZoomed;

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportSize = constraints.biggest;
        return Listener(
          onPointerDown: (_) => _updatePointerCount(1),
          onPointerUp: (_) => _updatePointerCount(-1),
          onPointerCancel: (_) => _updatePointerCount(-1),
          onPointerSignal: _onPointerSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onDoubleTapDown: (details) => _doubleTapDetails = details,
            onDoubleTap: _handleDoubleTap,
            onScaleStart: isGestureActive ? _onScaleStart : null,
            onScaleUpdate: isGestureActive ? _onScaleUpdate : null,
            onScaleEnd: isGestureActive ? _onScaleEnd : null,
            child: ClipRect(
              child: Transform(
                alignment: Alignment.topLeft,
                transform: Matrix4.identity()
                  ..translateByDouble(_offset.dx, _offset.dy, 0, 1)
                  ..scaleByDouble(_scale, _scale, 1, 1),
                child: widget.builder(context, _isZoomed),
              ),
            ),
          ),
        );
      },
    );
  }
}
