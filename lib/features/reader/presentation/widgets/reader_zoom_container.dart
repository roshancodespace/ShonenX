import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class ReaderZoomContainer extends StatefulWidget {
  final Widget Function(BuildContext context, bool isScrollLocked) builder;
  final double minScale;
  final double maxScale;
  final double doubleTapScale;

  const ReaderZoomContainer({
    super.key,
    required this.builder,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.doubleTapScale = 2.25,
  });

  @override
  State<ReaderZoomContainer> createState() => _ReaderZoomContainerState();
}

class _ReaderZoomContainerState extends State<ReaderZoomContainer>
    with SingleTickerProviderStateMixin {
  final TransformationController _zoomController = TransformationController();
  late final AnimationController _animController;
  Animation<Matrix4>? _matrixAnim;

  bool _isZoomed = false;
  int _pointerCount = 0;
  bool _isCtrlPressed = false;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
        )..addListener(() {
          if (_matrixAnim != null) {
            _zoomController.value = _matrixAnim!.value;
          }
        });
    _zoomController.addListener(_onZoomChanged);
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _zoomController.removeListener(_onZoomChanged);
    _zoomController.dispose();
    _animController.dispose();
    super.dispose();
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

  void _onZoomChanged() {
    final zoomed = _zoomController.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _isZoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  void _handleDoubleTap() {
    final targetMatrix = _isZoomed ? Matrix4.identity() : _zoomedMatrix();
    _matrixAnim = Matrix4Tween(
      begin: _zoomController.value,
      end: targetMatrix,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward(from: 0);
  }

  Matrix4 _zoomedMatrix() {
    final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
    final scale = widget.doubleTapScale;
    return Matrix4.identity()
      ..translateByDouble(-pos.dx * (scale - 1), -pos.dy * (scale - 1), 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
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
    final isMultiTouch = _pointerCount >= 2;
    final isScrollLocked = _isZoomed || isMultiTouch;

    return Listener(
      onPointerDown: (_) => _updatePointerCount(1),
      onPointerUp: (_) => _updatePointerCount(-1),
      onPointerCancel: (_) => _updatePointerCount(-1),
      child: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _handleDoubleTap,
        child: InteractiveViewer(
          transformationController: _zoomController,
          minScale: widget.minScale,
          maxScale: widget.maxScale,
          panEnabled: _isZoomed,
          scaleEnabled: isMultiTouch || _isCtrlPressed || _isZoomed,
          child: widget.builder(context, isScrollLocked),
        ),
      ),
    );
  }
}
