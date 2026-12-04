import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';

enum AppActionGroupVariant { outlined, tonal, filled, surface }

class AppActionItem {
  final IconData icon;
  final String? label;
  final String? tooltip;
  final String? badge;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final bool isSelected;
  final bool isDestructive;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final double? iconSize;
  final String? semanticLabel;

  const AppActionItem({
    required this.icon,
    this.label,
    this.tooltip,
    this.badge,
    required this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.isSelected = false,
    this.isDestructive = false,
    this.foregroundColor,
    this.backgroundColor,
    this.iconSize,
    this.semanticLabel,
  });
}

class AppActionButtonGroup extends ConsumerWidget {
  final List<AppActionItem> items;
  final bool outlined;
  final AppActionGroupVariant? variant;
  final double height;
  final Color? foregroundColor;
  final Color? borderColor;
  final Color? backgroundColor;
  final double gap;
  final double? outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final bool expandItems;
  final bool enableHaptics;
  final double iconSize;
  final EdgeInsetsGeometry? itemPadding;

  const AppActionButtonGroup({
    super.key,
    required this.items,
    this.outlined = true,
    this.variant,
    this.height = 38,
    this.foregroundColor,
    this.borderColor,
    this.backgroundColor,
    this.gap = 2.0,
    this.outerRadius,
    this.innerRadius = 8.0,
    this.pressedRadius = 14.0,
    this.expandItems = false,
    this.enableHaptics = true,
    this.iconSize = 19.0,
    this.itemPadding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) return const SizedBox.shrink();
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;
    final resolvedVariant =
        variant ??
        (outlined
            ? AppActionGroupVariant.outlined
            : AppActionGroupVariant.surface);
    final effectiveOuter = outerRadius ?? (height / 2);

    if (isClassic) {
      final cs = Theme.of(context).colorScheme;
      final effectiveBorder = borderColor ?? cs.outlineVariant;
      final bg =
          backgroundColor ??
          switch (resolvedVariant) {
            AppActionGroupVariant.outlined => Colors.transparent,
            AppActionGroupVariant.tonal => cs.secondaryContainer,
            AppActionGroupVariant.filled => cs.primary,
            AppActionGroupVariant.surface => cs.surfaceContainerHighest,
          };

      return Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(effectiveOuter),
          border: resolvedVariant == AppActionGroupVariant.outlined
              ? Border.all(color: effectiveBorder)
              : null,
        ),
        child: Row(
          mainAxisSize: expandItems ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Container(
                  width: 1,
                  height: height,
                  color: effectiveBorder.withValues(alpha: 0.6),
                ),
              _wrapExpanded(
                expandItems,
                _AppActionButton(
                  item: items[i],
                  isFirst: i == 0,
                  isLast: i == items.length - 1,
                  isClassic: true,
                  variant: resolvedVariant,
                  height: height,
                  outerRadius: effectiveOuter,
                  innerRadius: innerRadius,
                  pressedRadius: pressedRadius,
                  foregroundColor: foregroundColor,
                  borderColor: borderColor,
                  backgroundColor: Colors.transparent,
                  enableHaptics: enableHaptics,
                  iconSize: iconSize,
                  itemPadding: itemPadding,
                  expand: expandItems,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: expandItems ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          _wrapExpanded(
            expandItems,
            _AppActionButton(
              item: items[i],
              isFirst: i == 0,
              isLast: i == items.length - 1,
              isClassic: false,
              variant: resolvedVariant,
              height: height,
              outerRadius: effectiveOuter,
              innerRadius: innerRadius,
              pressedRadius: pressedRadius,
              foregroundColor: foregroundColor,
              borderColor: borderColor,
              backgroundColor: backgroundColor,
              enableHaptics: enableHaptics,
              iconSize: iconSize,
              itemPadding: itemPadding,
              expand: expandItems,
            ),
          ),
        ],
      ],
    );
  }

  Widget _wrapExpanded(bool expand, Widget child) {
    return expand ? Expanded(child: child) : child;
  }
}

class _AppActionButton extends StatefulWidget {
  final AppActionItem item;
  final bool isFirst;
  final bool isLast;
  final bool isClassic;
  final AppActionGroupVariant variant;
  final double height;
  final double outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final Color? foregroundColor;
  final Color? borderColor;
  final Color? backgroundColor;
  final bool enableHaptics;
  final double iconSize;
  final EdgeInsetsGeometry? itemPadding;
  final bool expand;

  const _AppActionButton({
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.isClassic,
    required this.variant,
    required this.height,
    required this.outerRadius,
    required this.innerRadius,
    required this.pressedRadius,
    this.foregroundColor,
    this.borderColor,
    this.backgroundColor,
    required this.enableHaptics,
    required this.iconSize,
    this.itemPadding,
    required this.expand,
  });

  @override
  State<_AppActionButton> createState() => _AppActionButtonState();
}

class _AppActionButtonState extends State<_AppActionButton> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve _scaleCurve = Cubic(0.34, 1.2, 0.3, 1.0);

  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) {
      setState(() => _pressed = value);
    }
  }

  BorderRadius _resolveRadius() {
    if (widget.isClassic) return BorderRadius.zero;
    final outer = Radius.circular(widget.outerRadius);
    final inner = Radius.circular(widget.innerRadius);
    if (_pressed) {
      return BorderRadius.circular(widget.pressedRadius);
    }
    if (widget.item.isSelected || (widget.isFirst && widget.isLast)) {
      return BorderRadius.all(outer);
    }
    if (widget.isFirst) {
      return BorderRadius.horizontal(left: outer, right: inner);
    }
    if (widget.isLast) {
      return BorderRadius.horizontal(left: inner, right: outer);
    }
    return BorderRadius.all(inner);
  }

  (Color bg, Color fg, Color? border) _resolveColors(ColorScheme cs) {
    final item = widget.item;
    final enabled = item.enabled && item.onTap != null;

    Color baseBg;
    Color baseFg;
    Color? baseBorder;

    if (item.isDestructive) {
      baseBg = widget.isClassic ? Colors.transparent : cs.errorContainer;
      baseFg = widget.isClassic ? cs.error : cs.onErrorContainer;
    } else if (item.isSelected) {
      baseBg = cs.primary;
      baseFg = cs.onPrimary;
    } else {
      switch (widget.variant) {
        case AppActionGroupVariant.outlined:
          baseBg = Colors.transparent;
          baseFg = cs.onSurface;
          baseBorder = widget.borderColor ?? cs.outlineVariant;
        case AppActionGroupVariant.tonal:
          baseBg = cs.secondaryContainer;
          baseFg = cs.onSecondaryContainer;
        case AppActionGroupVariant.filled:
          baseBg = cs.primary;
          baseFg = cs.onPrimary;
        case AppActionGroupVariant.surface:
          baseBg = cs.surfaceContainerHighest;
          baseFg = cs.onSurface;
      }
    }

    final resolvedBg = item.backgroundColor ?? widget.backgroundColor ?? baseBg;
    final resolvedFg = item.foregroundColor ?? widget.foregroundColor ?? baseFg;

    if (!enabled) {
      return (
        resolvedBg == Colors.transparent
            ? Colors.transparent
            : cs.onSurface.withValues(alpha: 0.12),
        cs.onSurface.withValues(alpha: 0.38),
        baseBorder?.withValues(alpha: 0.25),
      );
    }

    return (resolvedBg, resolvedFg, baseBorder);
  }

  void _handleTap() {
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.item.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final item = widget.item;
    final enabled = item.enabled && item.onTap != null;
    final (baseBg, fg, borderColor) = _resolveColors(cs);
    final radius = _resolveRadius();

    final overlay = !enabled
        ? 0.0
        : (_pressed ? 0.14 : (_hovered ? 0.08 : 0.0));
    final fill = overlay == 0.0
        ? baseBg
        : (baseBg == Colors.transparent
              ? fg.withValues(alpha: overlay)
              : Color.alphaBlend(fg.withValues(alpha: overlay), baseBg));

    final effectivePadding =
        widget.itemPadding ??
        EdgeInsets.symmetric(horizontal: item.label != null ? 14 : 11);

    Widget btn = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: enabled ? (_) => _setPressed(true) : null,
      onPointerUp: enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: (!widget.isClassic && _pressed) ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: _scaleCurve,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: _morphCurve,
          height: widget.height,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: _focused
                ? Border.all(
                    color: item.isSelected ? cs.onPrimary : cs.primary,
                    width: 2,
                  )
                : (!widget.isClassic && borderColor != null)
                ? Border.all(color: borderColor)
                : null,
          ),
          child: AppFocusHover(
            onTap: enabled ? _handleTap : null,
            onLongPress: enabled ? item.onLongPress : null,
            canRequestFocus: enabled,
            scaleFactor: 1.0,
            onHoverChange: enabled
                ? (v) {
                    if (_hovered != v) setState(() => _hovered = v);
                  }
                : null,
            onFocusChange: enabled
                ? (v) {
                    if (_focused != v) setState(() => _focused = v);
                  }
                : null,
            child: Padding(
              padding: effectivePadding,
              child: Row(
                mainAxisSize: widget.expand
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Badge(
                    label: Text(item.badge ?? ''),
                    isLabelVisible: item.badge != null,
                    backgroundColor: item.isSelected
                        ? cs.onPrimary
                        : cs.primary,
                    textColor: item.isSelected ? cs.primary : cs.onPrimary,
                    child: Icon(
                      item.icon,
                      size: item.iconSize ?? widget.iconSize,
                      color: fg,
                    ),
                  ),
                  if (item.label != null) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        item.label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: item.isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    btn = Semantics(
      button: true,
      enabled: enabled,
      selected: item.isSelected,
      label: item.semanticLabel ?? item.label ?? item.tooltip,
      child: btn,
    );

    if (item.tooltip != null) {
      btn = Tooltip(message: item.tooltip!, child: btn);
    }

    return btn;
  }
}

class AppButtonGroup<T> extends ConsumerWidget {
  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final void Function(Set<T>)? onSelectionChanged;
  final bool expandSegments;
  final Map<T, int>? segmentFlex;
  final double height;
  final bool multiSelectionEnabled;
  final bool emptySelectionAllowed;
  final double gap;
  final double? outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final Color? selectedBackgroundColor;
  final Color? selectedForegroundColor;
  final Color? unselectedBackgroundColor;
  final Color? unselectedForegroundColor;
  final bool outlined;
  final Color? borderColor;
  final bool enableHaptics;
  final bool showSelectedIcon;

  const AppButtonGroup({
    super.key,
    required this.segments,
    required this.selected,
    this.onSelectionChanged,
    this.expandSegments = false,
    this.segmentFlex,
    this.height = 40,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.gap = 2.0,
    this.outerRadius,
    this.innerRadius = 8.0,
    this.pressedRadius = 12.0,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedBackgroundColor,
    this.unselectedForegroundColor,
    this.outlined = false,
    this.borderColor,
    this.enableHaptics = true,
    this.showSelectedIcon = false,
  });

  void _handleSelection(T value, bool isSelected) {
    if (onSelectionChanged == null) return;
    if (multiSelectionEnabled) {
      final next = Set<T>.from(selected);
      if (isSelected) {
        if (next.length > 1 || emptySelectionAllowed) {
          next.remove(value);
          onSelectionChanged!(next);
        }
      } else {
        next.add(value);
        onSelectionChanged!(next);
      }
    } else {
      if (isSelected) {
        if (emptySelectionAllowed) {
          onSelectionChanged!(<T>{});
        }
      } else {
        onSelectionChanged!({value});
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (segments.isEmpty) return const SizedBox.shrink();
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;

    if (isClassic) {
      final seg = SegmentedButton<T>(
        segments: segments,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: multiSelectionEnabled,
        emptySelectionAllowed: emptySelectionAllowed,
        showSelectedIcon: showSelectedIcon,
        style: SegmentedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          shape: const StadiumBorder(),
        ),
      );
      return expandSegments
          ? SizedBox(width: double.infinity, child: seg)
          : seg;
    }

    final effectiveOuter = outerRadius ?? (height / 2);

    return Row(
      mainAxisSize: expandSegments ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < segments.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          _buildSegment(i, effectiveOuter),
        ],
      ],
    );
  }

  Widget _buildSegment(int index, double effectiveOuter) {
    final segment = segments[index];
    final isSelected = selected.contains(segment.value);
    final enabled = segment.enabled && onSelectionChanged != null;

    final pill = _ExpressiveSegmentButton(
      icon: segment.icon,
      label: segment.label,
      tooltip: segment.tooltip,
      isSelected: isSelected,
      isFirst: index == 0,
      isLast: index == segments.length - 1,
      enabled: enabled,
      height: height,
      outerRadius: effectiveOuter,
      innerRadius: innerRadius,
      pressedRadius: pressedRadius,
      selectedBackgroundColor: selectedBackgroundColor,
      selectedForegroundColor: selectedForegroundColor,
      unselectedBackgroundColor: unselectedBackgroundColor,
      unselectedForegroundColor: unselectedForegroundColor,
      outlined: outlined,
      borderColor: borderColor,
      enableHaptics: enableHaptics,
      showSelectedIcon: showSelectedIcon,
      onTap: enabled ? () => _handleSelection(segment.value, isSelected) : null,
    );

    return expandSegments
        ? Expanded(flex: segmentFlex?[segment.value] ?? 1, child: pill)
        : pill;
  }
}

class _ExpressiveSegmentButton extends StatefulWidget {
  final Widget? icon;
  final Widget? label;
  final String? tooltip;
  final bool isSelected;
  final bool isFirst;
  final bool isLast;
  final bool enabled;
  final double height;
  final double outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final Color? selectedBackgroundColor;
  final Color? selectedForegroundColor;
  final Color? unselectedBackgroundColor;
  final Color? unselectedForegroundColor;
  final bool outlined;
  final Color? borderColor;
  final bool enableHaptics;
  final bool showSelectedIcon;
  final VoidCallback? onTap;

  const _ExpressiveSegmentButton({
    this.icon,
    this.label,
    this.tooltip,
    required this.isSelected,
    required this.isFirst,
    required this.isLast,
    required this.enabled,
    required this.height,
    required this.outerRadius,
    required this.innerRadius,
    required this.pressedRadius,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedBackgroundColor,
    this.unselectedForegroundColor,
    required this.outlined,
    this.borderColor,
    required this.enableHaptics,
    required this.showSelectedIcon,
    this.onTap,
  });

  @override
  State<_ExpressiveSegmentButton> createState() =>
      _ExpressiveSegmentButtonState();
}

class _ExpressiveSegmentButtonState extends State<_ExpressiveSegmentButton> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve _scaleCurve = Cubic(0.34, 1.2, 0.3, 1.0);

  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) {
      setState(() => _pressed = value);
    }
  }

  BorderRadius _resolveRadius() {
    final outer = Radius.circular(widget.outerRadius);
    final inner = Radius.circular(widget.innerRadius);
    if (_pressed) {
      return BorderRadius.circular(widget.pressedRadius);
    }
    if (widget.isSelected || (widget.isFirst && widget.isLast)) {
      return BorderRadius.all(outer);
    }
    if (widget.isFirst) {
      return BorderRadius.horizontal(left: outer, right: inner);
    }
    if (widget.isLast) {
      return BorderRadius.horizontal(left: inner, right: outer);
    }
    return BorderRadius.all(inner);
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
    final radius = _resolveRadius();

    final baseBg = widget.isSelected
        ? (widget.selectedBackgroundColor ?? cs.primary)
        : (widget.unselectedBackgroundColor ??
              (widget.outlined
                  ? Colors.transparent
                  : cs.surfaceContainerHighest));

    final fg = widget.isSelected
        ? (widget.selectedForegroundColor ?? cs.onPrimary)
        : (widget.unselectedForegroundColor ?? cs.onSurfaceVariant);

    final effectiveBg = widget.enabled
        ? baseBg
        : (baseBg == Colors.transparent
              ? Colors.transparent
              : cs.onSurface.withValues(alpha: 0.12));
    final effectiveFg = widget.enabled
        ? fg
        : cs.onSurface.withValues(alpha: 0.38);

    final overlay = !widget.enabled
        ? 0.0
        : (_pressed ? 0.14 : (_hovered ? 0.08 : 0.0));
    final fill = overlay == 0.0
        ? effectiveBg
        : (effectiveBg == Colors.transparent
              ? effectiveFg.withValues(alpha: overlay)
              : Color.alphaBlend(
                  effectiveFg.withValues(alpha: overlay),
                  effectiveBg,
                ));

    final leadingIcon = widget.isSelected && widget.showSelectedIcon
        ? const Icon(Icons.check_rounded, size: 17)
        : widget.icon;

    Widget content = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: widget.enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: widget.enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: _scaleCurve,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: _morphCurve,
          height: widget.height,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: _focused
                ? Border.all(
                    color: widget.isSelected ? cs.onPrimary : cs.primary,
                    width: 2,
                  )
                : (widget.outlined && !widget.isSelected)
                ? Border.all(color: widget.borderColor ?? cs.outlineVariant)
                : null,
          ),
          child: AppFocusHover(
            onTap: widget.enabled ? _handleTap : null,
            canRequestFocus: widget.enabled,
            scaleFactor: 1.0,
            onHoverChange: widget.enabled
                ? (v) {
                    if (_hovered != v) setState(() => _hovered = v);
                  }
                : null,
            onFocusChange: widget.enabled
                ? (v) {
                    if (_focused != v) setState(() => _focused = v);
                  }
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: IconTheme(
                data: IconThemeData(color: effectiveFg, size: 17),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: effectiveFg,
                    fontSize: 13,
                    fontWeight: widget.isSelected
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leadingIcon != null) ...[
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          switchInCurve: _morphCurve,
                          child: KeyedSubtree(
                            key: ValueKey(
                              widget.isSelected && widget.showSelectedIcon,
                            ),
                            child: leadingIcon,
                          ),
                        ),
                        if (widget.label != null) const SizedBox(width: 6),
                      ],
                      if (widget.label != null) Flexible(child: widget.label!),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    content = Semantics(
      button: true,
      enabled: widget.enabled,
      selected: widget.isSelected,
      child: content,
    );

    if (widget.tooltip != null) {
      content = Tooltip(message: widget.tooltip!, child: content);
    }

    return content;
  }
}
