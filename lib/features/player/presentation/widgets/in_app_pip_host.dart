import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Manages the global in-app Picture-in-Picture state.
class InAppPipManager extends ChangeNotifier {
  InAppPipManager._();

  static final InAppPipManager instance = InAppPipManager._();

  Widget? _content;
  Future<void> Function()? _onDismiss;
  bool _dismissing = false;
  Widget? get content => _content;

  Object? _insetsOwner;
  EdgeInsets _shellInsets = EdgeInsets.zero;
  EdgeInsets get shellInsets => _shellInsets;

  void setShellInsets(Object owner, EdgeInsets insets) {
    _insetsOwner = owner;
    if (_shellInsets == insets) return;
    _shellInsets = insets;
    notifyListeners();
  }

  void clearShellInsets(Object owner) {
    if (!identical(owner, _insetsOwner)) return;
    setShellInsets(owner, EdgeInsets.zero);
    _insetsOwner = null;
  }

  bool get isVisible => _content != null;

  void show(Widget child, {Future<void> Function()? onDismiss}) {
    _content = child;
    _onDismiss = onDismiss;
    notifyListeners();
  }

  Future<void> dismiss() async {
    if (!isVisible || _dismissing) return;
    _dismissing = true;
    try {
      final onDismiss = _onDismiss;
      if (onDismiss == null) {
        hide();
      } else {
        await onDismiss();
      }
    } finally {
      _dismissing = false;
    }
  }

  void hide() {
    _content = null;
    _onDismiss = null;
    notifyListeners();
  }
}

/// Hosts the floating in-app player above [child].
class InAppPipHost extends StatefulWidget {
  final Widget child;

  const InAppPipHost({super.key, required this.child});

  @override
  State<InAppPipHost> createState() => _InAppPipHostState();
}

class _InAppPipHostState extends State<InAppPipHost> {
  Offset _placement = const Offset(1, 1);
  bool _dragging = false;
  bool _overDismiss = false;
  bool _dragReleased = false;

  @override
  void initState() {
    super.initState();
    InAppPipManager.instance.addListener(_onVisibilityChanged);
  }

  void _onVisibilityChanged() {
    if (!InAppPipManager.instance.isVisible && _dragging) {
      _snapToEdge();
    }
  }

  @override
  void dispose() {
    InAppPipManager.instance.removeListener(_onVisibilityChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: InAppPipManager.instance,
      child: widget.child,
      builder: (context, appChild) {
        final manager = InAppPipManager.instance;
        final media = MediaQuery.of(context);
        final shell = manager.shellInsets;
        final safe = media.viewPadding;
        const gap = 10.0;

        return Stack(
          fit: StackFit.expand,
          children: [
            appChild!,
            if (manager.isVisible)
              Positioned.fill(
                left: math.max(shell.left, safe.left),
                top: math.max(shell.top, safe.top),
                right: math.max(shell.right, safe.right),
                bottom: math.max(
                  shell.bottom,
                  math.max(safe.bottom, media.viewInsets.bottom),
                ),
                child: ClipRect(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = constraints.biggest;
                      final width = math.max(
                        0.0,
                        math.min(
                          size.width > 700 ? 300.0 : 200.0,
                          math.min(
                            size.width - gap * 2,
                            (size.height - gap * 2) * 16 / 9,
                          ),
                        ),
                      );
                      if (width < 120) return const SizedBox.shrink();
                      final height = width * 9 / 16;
                      final travel = Offset(
                        size.width - width - gap * 2,
                        size.height - height - gap * 2,
                      );
                      final targetWidth = math.min(192.0, size.width - gap * 2);
                      const targetHeight = 52.0;
                      final target = Rect.fromLTWH(
                        (size.width - targetWidth) / 2,
                        size.height - targetHeight - gap,
                        targetWidth,
                        targetHeight,
                      );
                      final panel = Rect.fromLTWH(
                        gap + travel.dx * _placement.dx,
                        gap + travel.dy * _placement.dy,
                        width,
                        height,
                      );
                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: _dragging
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            left: panel.left,
                            top: panel.top,
                            width: width,
                            height: height,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (_) => setState(() {
                                _dragging = true;
                                _overDismiss = false;
                                _dragReleased = false;
                              }),
                              onPanUpdate: (details) {
                                setState(() {
                                  _placement = Offset(
                                    travel.dx <= 0
                                        ? _placement.dx
                                        : (_placement.dx +
                                                  details.delta.dx / travel.dx)
                                              .clamp(0.0, 1.0)
                                              .toDouble(),
                                    travel.dy <= 0
                                        ? _placement.dy
                                        : (_placement.dy +
                                                  details.delta.dy / travel.dy)
                                              .clamp(0.0, 1.0)
                                              .toDouble(),
                                  );
                                  final moved = Rect.fromLTWH(
                                    gap + travel.dx * _placement.dx,
                                    gap + travel.dy * _placement.dy,
                                    width,
                                    height,
                                  );
                                  final overDismiss =
                                      moved.center.dx >= target.left &&
                                      moved.center.dx <= target.right &&
                                      moved.bottom >= target.center.dy;
                                  if (overDismiss && !_overDismiss) {
                                    HapticFeedback.selectionClick();
                                  }
                                  _overDismiss = overDismiss;
                                });
                              },
                              onPanEnd: (_) {
                                if (_dragReleased && _overDismiss) {
                                  unawaited(_dismissAtTarget(manager));
                                } else {
                                  _snapToEdge();
                                }
                              },
                              onPanCancel: _snapToEdge,
                              child: Listener(
                                behavior: HitTestBehavior.opaque,
                                // Accepted pans can end on pointer cancellation.
                                onPointerUp: (_) => _dragReleased = true,
                                onPointerPanZoomEnd: (_) =>
                                    _dragReleased = true,
                                onPointerCancel: (_) => _dragReleased = false,
                                child: DecoratedBox(
                                  position: DecorationPosition.foreground,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: _overDismiss
                                        ? Border.all(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: Material(
                                    color: Colors.black,
                                    surfaceTintColor: Colors.transparent,
                                    elevation: _dragging ? 8 : 4,
                                    borderRadius: BorderRadius.circular(16),
                                    clipBehavior: Clip.antiAlias,
                                    child: MediaQuery(
                                      data: media.copyWith(
                                        size: size,
                                        padding: EdgeInsets.zero,
                                        viewPadding: EdgeInsets.zero,
                                        viewInsets: EdgeInsets.zero,
                                      ),
                                      child: manager.content!,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_dragging)
                            Positioned.fromRect(
                              rect: target,
                              child: IgnorePointer(
                                child: _PipDismissTarget(active: _overDismiss),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _dismissAtTarget(InAppPipManager manager) async {
    final content = manager.content;
    setState(() {
      _dragging = false;
      _overDismiss = false;
      _dragReleased = false;
      _placement = const Offset(0.5, 1);
    });
    try {
      await manager.dismiss();
    } finally {
      if (mounted && identical(manager.content, content)) _snapToEdge();
      if (mounted && !manager.isVisible) {
        _placement = const Offset(1, 1);
      }
    }
  }

  void _snapToEdge() {
    setState(() {
      _dragging = false;
      _overDismiss = false;
      _dragReleased = false;
      _placement = Offset(_placement.dx < 0.5 ? 0 : 1, _placement.dy);
    });
  }
}

class _PipDismissTarget extends StatelessWidget {
  const _PipDismissTarget({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = active ? colors.onError : colors.onSurface;
    return AnimatedContainer(
      key: const ValueKey('pip-dismiss-target'),
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: active ? colors.error : colors.surfaceContainerHigh,
        border: Border.all(
          color: active ? colors.error : colors.outlineVariant,
        ),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.close_rounded, size: 22, color: foreground),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              active ? 'Release to close' : 'Drag here to close',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class InAppPipBounds extends StatefulWidget {
  const InAppPipBounds({
    super.key,
    required this.active,
    required this.insets,
    required this.child,
  });

  final bool active;
  final EdgeInsets insets;
  final Widget child;

  @override
  State<InAppPipBounds> createState() => _InAppPipBoundsState();
}

class _InAppPipBoundsState extends State<InAppPipBounds> {
  @override
  void initState() {
    super.initState();
    _updateBounds();
  }

  @override
  void didUpdateWidget(InAppPipBounds oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active ||
        widget.insets != oldWidget.insets) {
      _updateBounds();
    }
  }

  void _updateBounds() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final manager = InAppPipManager.instance;
      if (widget.active) {
        manager.setShellInsets(this, widget.insets);
      } else {
        manager.clearShellInsets(this);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      InAppPipManager.instance.clearShellInsets(this);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
