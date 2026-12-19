import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

import 'package:shonenx/shared/widgets/app_group.dart';

export 'package:shonenx/shared/widgets/app_group.dart'
    show AppCardPosition, AppCardPositionRadius, AppCardScope;

class AppCardGroup extends AppGroup {
  const AppCardGroup({
    super.key,
    required super.children,
    super.direction,
    super.padding,
    super.gap,
    super.outerRadius,
    super.innerRadius,
    super.pressedRadius,
    super.selectedRadius,
    super.dividerIndent,
    super.dividerColor,
    super.maxWidth,
    super.header,
    super.footer,
  }) : super.cards();
}

class AppCardSurface extends ConsumerStatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? selectedColor;
  final bool selected;
  final bool enabled;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final BorderRadius? pressedBorderRadius;
  final BoxBorder? border;
  final double elevation;
  final Clip clipBehavior;
  final bool enableHaptics;
  final String? semanticLabel;

  const AppCardSurface({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.color,
    this.selectedColor,
    this.selected = false,
    this.enabled = true,
    this.padding,
    this.margin,
    this.borderRadius,
    this.pressedBorderRadius,
    this.border,
    this.elevation = 0.0,
    this.clipBehavior = Clip.antiAlias,
    this.enableHaptics = false,
    this.semanticLabel,
  });

  @override
  ConsumerState<AppCardSurface> createState() => _AppCardSurfaceState();
}

class _AppCardSurfaceState extends ConsumerState<AppCardSurface> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);

  late final FocusNode _focusNode = FocusNode();
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scope = AppCardScope.maybeOf(context);
    final SettingsStyle style =
        scope?.style ?? ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;
    final interactive =
        widget.enabled && (widget.onTap != null || widget.onLongPress != null);

    final radius = switch ((isClassic, _pressed, widget.selected)) {
      (true, _, _) => widget.borderRadius ?? BorderRadius.circular(10),
      (_, true, _) =>
        widget.pressedBorderRadius ??
            BorderRadius.circular(scope?.pressedRadius ?? 16),
      (_, _, true) =>
        widget.borderRadius ??
            BorderRadius.circular(scope?.selectedRadius ?? 24),
      _ =>
        widget.borderRadius ??
            scope?.restingRadius ??
            BorderRadius.circular(24),
    };

    final base = widget.selected
        ? (widget.selectedColor ??
              (isClassic
                  ? cs.primaryContainer.withValues(alpha: 0.45)
                  : cs.secondaryContainer))
        : (isClassic
              ? (widget.color ?? Colors.transparent)
              : (widget.color ?? cs.surfaceContainerHigh));

    final overlay = !interactive
        ? 0.0
        : (_pressed ? 0.12 : (_hovered ? 0.06 : 0.0));
    final overlayBaseColor = widget.selected
        ? cs.onSecondaryContainer
        : cs.onSurface;
    final fill = overlay == 0.0
        ? base
        : (base == Colors.transparent
              ? overlayBaseColor.withValues(alpha: overlay)
              : Color.alphaBlend(
                  overlayBaseColor.withValues(alpha: overlay),
                  base,
                ));

    final body = widget.padding != null
        ? Padding(padding: widget.padding!, child: widget.child)
        : widget.child;

    final shadows = widget.elevation > 0
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: widget.elevation * 3,
              offset: Offset(0, widget.elevation),
            ),
          ]
        : null;

    Widget surface = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: _morphCurve,
      margin: widget.margin,
      clipBehavior: widget.clipBehavior,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: _focused
            ? Border.all(color: cs.primary, width: 2)
            : widget.border,
        boxShadow: shadows,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: !interactive
            ? body
            : InkWell(
                focusNode: _focusNode,
                onTap: widget.onTap != null ? _handleTap : null,
                onLongPress: widget.onLongPress,
                borderRadius: radius,
                splashFactory: NoSplash.splashFactory,
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                onHighlightChanged: (v) {
                  if (_pressed != v) setState(() => _pressed = v);
                },
                onHover: (v) {
                  if (_hovered != v) setState(() => _hovered = v);
                },
                onFocusChange: (v) {
                  final showFocus =
                      v &&
                      _focusNode.hasPrimaryFocus &&
                      FocusManager.instance.highlightMode ==
                          FocusHighlightMode.traditional;
                  if (_focused != showFocus) {
                    setState(() => _focused = showFocus);
                  }
                },
                child: body,
              ),
      ),
    );

    if (widget.semanticLabel != null || interactive) {
      surface = Semantics(
        button: interactive,
        enabled: widget.enabled,
        selected: widget.selected,
        label: widget.semanticLabel,
        child: surface,
      );
    }

    return surface;
  }
}
