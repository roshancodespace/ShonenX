import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

typedef InteractionStateBuilder =
    Widget Function(BuildContext context, bool isFocused, bool isHovered);

class AppFocusHover extends StatefulWidget {
  final Widget? child;
  final InteractionStateBuilder? builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureLongPressStartCallback? onLongPressStart;
  final VoidCallback? onSecondaryTap;
  final GestureTapDownCallback? onSecondaryTapDown;
  final ValueChanged<bool>? onFocusChange;
  final ValueChanged<bool>? onHoverChange;
  final ValueChanged<bool>? onHighlightChanged;
  final bool autofocus;
  final bool canRequestFocus;
  final FocusNode? focusNode;
  final double scaleFactor;

  const AppFocusHover({
    super.key,
    this.child,
    this.builder,
    this.onTap,
    this.onLongPress,
    this.onLongPressStart,
    this.onSecondaryTap,
    this.onSecondaryTapDown,
    this.onFocusChange,
    this.onHoverChange,
    this.onHighlightChanged,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.focusNode,
    this.scaleFactor = 1.0,
  }) : assert(
         child != null || builder != null,
         'Either child or builder must be provided',
       );

  @override
  State<AppFocusHover> createState() => _AppFocusHoverState();
}

class _AppFocusHoverState extends State<AppFocusHover> {
  static const _activationShortcuts = {
    SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  bool _focused = false;
  bool _hovered = false;

  void _updateVisuals() {
    if (widget.builder != null || widget.scaleFactor != 1.0) {
      setState(() {});
    }
  }

  void _onFocusHighlight(bool focused) {
    _focused = focused;
    _updateVisuals();

    if (!focused) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_focused) return;
      final target = context.findRenderObject();
      if (target == null || !target.attached) return;
      Scrollable.maybeOf(context)?.position.ensureVisible(
        target,
        alignment: 0.5,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _onHoverHighlight(bool hovered) {
    _hovered = hovered;
    _updateVisuals();
    widget.onHoverChange?.call(hovered);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final onHighlightChanged = onTap == null ? null : widget.onHighlightChanged;
    Widget content =
        widget.builder?.call(context, _focused, _hovered) ?? widget.child!;

    if (widget.scaleFactor != 1.0) {
      content = AnimatedScale(
        scale: _focused || _hovered ? widget.scaleFactor : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: content,
      );
    }

    return FocusableActionDetector(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.canRequestFocus,
      onShowFocusHighlight: _onFocusHighlight,
      onShowHoverHighlight: _onHoverHighlight,
      onFocusChange: widget.onFocusChange,
      mouseCursor: onTap != null || widget.onLongPress != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      shortcuts: onTap == null ? null : _activationShortcuts,
      actions: onTap == null
          ? null
          : {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) => onTap(),
              ),
              ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
                onInvoke: (_) => onTap(),
              ),
            },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: onHighlightChanged == null
            ? null
            : (_) => onHighlightChanged(true),
        onTapUp: onHighlightChanged == null
            ? null
            : (_) => onHighlightChanged(false),
        onTapCancel: onHighlightChanged == null
            ? null
            : () => onHighlightChanged(false),
        onTap: onTap,
        onLongPress: widget.onLongPress,
        onLongPressStart: widget.onLongPressStart,
        onSecondaryTap: widget.onSecondaryTap,
        onSecondaryTapDown: widget.onSecondaryTapDown,
        child: content,
      ),
    );
  }
}
