import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AppPillNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final int badgeCount;
  final bool vertical;
  final bool alwaysShowLabel;
  final bool hideLabel;
  final Color? activeBg;
  final Color? inactiveBg;
  final Color? activeFg;
  final Color? inactiveFg;
  final BorderRadiusGeometry? radius;
  final BorderRadiusGeometry? pressedRadius;
  final double iconSize;
  final bool showDotIndicator;
  final bool outlineIndicator;
  final double horizontalVPadding;
  final double? horizontalHPadding;
  final bool enableHaptics;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AppPillNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    this.badgeCount = 0,
    this.vertical = false,
    this.alwaysShowLabel = false,
    this.hideLabel = false,
    this.activeBg,
    this.inactiveBg,
    this.activeFg,
    this.inactiveFg,
    this.radius,
    this.pressedRadius,
    this.iconSize = 20,
    this.showDotIndicator = false,
    this.outlineIndicator = false,
    this.horizontalVPadding = 9.0,
    this.horizontalHPadding,
    this.enableHaptics = true,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<AppPillNavItem> createState() => _AppPillNavItemState();
}

class _AppPillNavItemState extends State<AppPillNavItem> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);

  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  void _handleTap() {
    if (widget.onTap == null) return;
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final resolvedActiveBg = widget.activeBg ?? cs.secondaryContainer;
    final resolvedInactiveBg = widget.inactiveBg ?? Colors.transparent;
    final resolvedActiveFg = widget.activeFg ?? cs.onSecondaryContainer;
    final resolvedInactiveFg = widget.inactiveFg ?? cs.onSurfaceVariant;
    final fg = widget.active ? resolvedActiveFg : resolvedInactiveFg;
    final showLabel =
        !widget.hideLabel && (widget.alwaysShowLabel || widget.active);
    final baseRadius = widget.radius ?? BorderRadius.circular(999);
    final pressRadius = widget.pressedRadius ?? BorderRadius.circular(12);
    final effectiveRadius = _pressed ? pressRadius : baseRadius;
    final scale = (widget.iconSize / 21.0).clamp(0.85, 1.35);

    final baseBg = (widget.active && !widget.outlineIndicator)
        ? resolvedActiveBg
        : resolvedInactiveBg;
    final effectiveBg = _pressed
        ? Color.alphaBlend(fg.withValues(alpha: 0.14), baseBg)
        : _hovered
        ? Color.alphaBlend(fg.withValues(alpha: 0.08), baseBg)
        : baseBg;

    final border = _focused
        ? Border.all(color: cs.primary, width: 2)
        : (widget.active && widget.outlineIndicator)
        ? Border.all(color: cs.primary, width: 1.5)
        : null;

    final iconWidget = Badge(
      isLabelVisible: widget.badgeCount > 0,
      label: Text('${widget.badgeCount}'),
      child: Icon(widget.icon, size: widget.iconSize, color: fg),
    );

    Widget pill = LayoutBuilder(
      builder: (context, constraints) => FocusableActionDetector(
        enabled: widget.onTap != null || widget.onLongPress != null,
        mouseCursor: widget.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) {
          if (_hovered != v) setState(() => _hovered = v);
        },
        onShowFocusHighlight: (v) {
          if (_focused != v) setState(() => _focused = v);
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap != null ? _handleTap : null,
          onLongPress: widget.onLongPress,
          onTapDown: (_) {
            if (!_pressed) setState(() => _pressed = true);
          },
          onTapUp: (_) {
            if (_pressed) setState(() => _pressed = false);
          },
          onTapCancel: () {
            if (_pressed) setState(() => _pressed = false);
          },
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: _morphCurve,
            width: (widget.vertical && constraints.hasBoundedWidth)
                ? double.infinity
                : null,
            padding: widget.vertical
                ? EdgeInsets.symmetric(
                    vertical: (12 * scale).roundToDouble(),
                    horizontal: (10 * scale).roundToDouble(),
                  )
                : EdgeInsets.symmetric(
                    horizontal: widget.horizontalHPadding ??
                        (showLabel
                            ? (14 * scale).roundToDouble()
                            : (11 * scale).roundToDouble()),
                    vertical: widget.horizontalVPadding,
                  ),
            decoration: BoxDecoration(
              color: effectiveBg,
              borderRadius: effectiveRadius,
              border: border,
            ),
            child: widget.vertical
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      iconWidget,
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: showLabel ? 1.0 : 0.0),
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        builder: (context, t, child) {
                          if (t <= 0.01) return const SizedBox.shrink();
                          return ClipRect(
                            child: Align(
                              alignment: Alignment.topCenter,
                              heightFactor: t.clamp(0.0, 1.0),
                              child: Opacity(
                                opacity: t.clamp(0.0, 1.0),
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: RotatedBox(
                            quarterTurns: -1,
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: fg,
                                    fontSize: (12 * scale).clamp(10.0, 16.0),
                                    fontWeight: widget.active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.showDotIndicator && widget.active) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: fg,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      iconWidget,
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: showLabel ? 1.0 : 0.0),
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        builder: (context, t, child) {
                          if (t <= 0.01) return const SizedBox.shrink();
                          return ClipRect(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              widthFactor: t.clamp(0.0, 1.0),
                              child: Opacity(
                                opacity: t.clamp(0.0, 1.0),
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: fg,
                                  fontSize: (14 * scale).clamp(11.0, 18.0),
                                  fontWeight: widget.active
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    if (!showLabel) {
      pill = Tooltip(message: widget.label, child: pill);
    }

    return Semantics(
      button: widget.onTap != null,
      selected: widget.active,
      label: widget.label,
      child: pill,
    );
  }
}
