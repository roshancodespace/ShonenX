import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Manages the global in-app Picture-in-Picture state.
class InAppPipManager extends ChangeNotifier {
  InAppPipManager._();

  static final InAppPipManager instance = InAppPipManager._();

  Widget? _content;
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

  void show(Widget child) {
    _content = child;
    notifyListeners();
  }

  void hide() {
    _content = null;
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
                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: _dragging
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            left: gap + travel.dx * _placement.dx,
                            top: gap + travel.dy * _placement.dy,
                            width: width,
                            height: height,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (_) =>
                                  setState(() => _dragging = true),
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
                                });
                              },
                              onPanEnd: (_) => _snapToEdge(),
                              onPanCancel: _snapToEdge,
                              child: Material(
                                color: Colors.black,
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

  void _snapToEdge() {
    setState(() {
      _dragging = false;
      _placement = Offset(_placement.dx < 0.5 ? 0 : 1, _placement.dy);
    });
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
