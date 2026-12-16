import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

enum AppCardPosition {
  single,
  first,
  middle,
  last;

  static AppCardPosition at(int index, int count) {
    if (count == 1) return single;
    if (index == 0) return first;
    if (index == count - 1) return last;
    return middle;
  }
}

extension AppCardPositionRadius on AppCardPosition {
  BorderRadius get expressiveRadius => radiusFor();

  BorderRadius radiusFor({
    double outer = 24.0,
    double inner = 8.0,
    Axis direction = Axis.vertical,
  }) {
    final outerR = Radius.circular(outer);
    final innerR = Radius.circular(inner);
    if (direction == Axis.horizontal) {
      return switch (this) {
        AppCardPosition.single => BorderRadius.all(outerR),
        AppCardPosition.first => BorderRadius.horizontal(
          left: outerR,
          right: innerR,
        ),
        AppCardPosition.middle => BorderRadius.all(innerR),
        AppCardPosition.last => BorderRadius.horizontal(
          left: innerR,
          right: outerR,
        ),
      };
    }
    return switch (this) {
      AppCardPosition.single => BorderRadius.all(outerR),
      AppCardPosition.first => BorderRadius.vertical(
        top: outerR,
        bottom: innerR,
      ),
      AppCardPosition.middle => BorderRadius.all(innerR),
      AppCardPosition.last => BorderRadius.vertical(
        top: innerR,
        bottom: outerR,
      ),
    };
  }
}

class AppCardScope extends InheritedWidget {
  final SettingsStyle style;
  final AppCardPosition position;
  final Axis direction;
  final double outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final double selectedRadius;

  const AppCardScope({
    super.key,
    required this.style,
    required this.position,
    this.direction = Axis.vertical,
    this.outerRadius = 24.0,
    this.innerRadius = 8.0,
    this.pressedRadius = 16.0,
    this.selectedRadius = 24.0,
    required super.child,
  });

  static AppCardScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppCardScope>();

  static BorderRadius radiusOf(
    BuildContext context, {
    bool pressed = false,
    bool selected = false,
  }) {
    final scope = maybeOf(context);
    if (scope?.style == SettingsStyle.classic) {
      return BorderRadius.circular(10.0);
    }
    if (pressed) {
      return BorderRadius.circular(scope?.pressedRadius ?? 16.0);
    }
    if (selected) {
      return BorderRadius.circular(scope?.selectedRadius ?? 24.0);
    }
    return (scope?.position ?? AppCardPosition.single).radiusFor(
      outer: scope?.outerRadius ?? 24.0,
      inner: scope?.innerRadius ?? 8.0,
      direction: scope?.direction ?? Axis.vertical,
    );
  }

  @override
  bool updateShouldNotify(AppCardScope oldWidget) =>
      style != oldWidget.style ||
      position != oldWidget.position ||
      direction != oldWidget.direction ||
      outerRadius != oldWidget.outerRadius ||
      innerRadius != oldWidget.innerRadius ||
      pressedRadius != oldWidget.pressedRadius ||
      selectedRadius != oldWidget.selectedRadius;
}

class AppCardGroup extends ConsumerWidget {
  final List<Widget> children;
  final Axis direction;
  final EdgeInsetsGeometry? padding;
  final double gap;
  final double outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final double selectedRadius;
  final double dividerIndent;
  final Color? dividerColor;
  final double? maxWidth;
  final Widget? header;
  final Widget? footer;

  const AppCardGroup({
    super.key,
    required this.children,
    this.direction = Axis.vertical,
    this.padding,
    this.gap = 2.0,
    this.outerRadius = 24.0,
    this.innerRadius = 8.0,
    this.pressedRadius = 16.0,
    this.selectedRadius = 24.0,
    this.dividerIndent = 64.0,
    this.dividerColor,
    this.maxWidth,
    this.header,
    this.footer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (children.isEmpty) return const SizedBox.shrink();
    final style = ref.watch(uiPrefsProvider.select((s) => s.settingsStyle));
    final isClassic = style == SettingsStyle.classic;
    final cs = Theme.of(context).colorScheme;
    final effectiveDividerColor =
        dividerColor ?? cs.outlineVariant.withValues(alpha: 0.35);

    Widget content = Padding(
      padding:
          padding ??
          (isClassic
              ? const EdgeInsets.symmetric(horizontal: 10)
              : const EdgeInsets.symmetric(horizontal: 12)),
      child: direction == Axis.horizontal
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (header != null) ...[header!, const SizedBox(height: 8)],
                Row(
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      if (i > 0) SizedBox(width: gap),
                      Expanded(
                        child: AppCardScope(
                          style: style,
                          position: AppCardPosition.at(i, children.length),
                          direction: Axis.horizontal,
                          outerRadius: outerRadius,
                          innerRadius: innerRadius,
                          pressedRadius: pressedRadius,
                          selectedRadius: selectedRadius,
                          child: children[i],
                        ),
                      ),
                    ],
                  ],
                ),
                if (footer != null) ...[const SizedBox(height: 8), footer!],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (header != null) ...[header!, const SizedBox(height: 8)],
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    isClassic
                        ? Divider(
                            height: 1,
                            indent: dividerIndent,
                            color: effectiveDividerColor,
                          )
                        : SizedBox(height: gap),
                  AppCardScope(
                    style: style,
                    position: AppCardPosition.at(i, children.length),
                    direction: Axis.vertical,
                    outerRadius: outerRadius,
                    innerRadius: innerRadius,
                    pressedRadius: pressedRadius,
                    selectedRadius: selectedRadius,
                    child: children[i],
                  ),
                ],
                if (footer != null) ...[const SizedBox(height: 8), footer!],
              ],
            ),
    );

    if (maxWidth != null) {
      content = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: content,
        ),
      );
    }

    return content;
  }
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
    final style =
        scope?.style ??
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle));
    final isClassic = style == SettingsStyle.classic;
    final interactive =
        widget.enabled && (widget.onTap != null || widget.onLongPress != null);

    final radius = isClassic
        ? (widget.borderRadius ?? BorderRadius.circular(10.0))
        : (_pressed
              ? (widget.pressedBorderRadius ??
                    BorderRadius.circular(scope?.pressedRadius ?? 16.0))
              : (widget.borderRadius ??
                    (widget.selected
                        ? BorderRadius.circular(scope?.selectedRadius ?? 24.0)
                        : (scope?.position ?? AppCardPosition.single).radiusFor(
                            outer: scope?.outerRadius ?? 24.0,
                            inner: scope?.innerRadius ?? 8.0,
                          ))));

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
