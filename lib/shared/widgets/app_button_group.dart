import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final variant =
        this.variant ??
        (outlined
            ? AppActionGroupVariant.outlined
            : AppActionGroupVariant.surface);
    final (baseBg, baseFg) = switch (variant) {
      AppActionGroupVariant.outlined => (Colors.transparent, cs.onSurface),
      AppActionGroupVariant.tonal => (
        cs.secondaryContainer,
        cs.onSecondaryContainer,
      ),
      AppActionGroupVariant.filled => (cs.primary, cs.onPrimary),
      AppActionGroupVariant.surface => (
        cs.surfaceContainerHighest,
        cs.onSurface,
      ),
    };
    final outline = borderColor ?? cs.outlineVariant;
    final hasOutline = variant == AppActionGroupVariant.outlined;
    final row = _groupRow(
      count: items.length,
      expand: expandItems,
      separator: isClassic
          ? SizedBox(
              width: 1,
              height: height,
              child: ColoredBox(color: outline.withValues(alpha: 0.6)),
            )
          : SizedBox(width: gap),
      itemBuilder: (index) {
        final item = items[index];
        final (bg, fg) = switch (item) {
          AppActionItem(isDestructive: true) =>
            isClassic
                ? (Colors.transparent, cs.error)
                : (cs.errorContainer, cs.onErrorContainer),
          AppActionItem(isSelected: true) => (cs.primary, cs.onPrimary),
          _ => (baseBg, baseFg),
        };
        return _groupButton(
          theme: theme,
          index: index,
          count: items.length,
          height: height,
          outerRadius: outerRadius ?? height / 2,
          innerRadius: innerRadius,
          pressedRadius: pressedRadius,
          isClassic: isClassic,
          selected: item.isSelected,
          background:
              item.backgroundColor ??
              (isClassic ? Colors.transparent : backgroundColor ?? bg),
          foreground: item.foregroundColor ?? foregroundColor ?? fg,
          border:
              !isClassic &&
                  hasOutline &&
                  !item.isSelected &&
                  !item.isDestructive
              ? outline
              : null,
          padding:
              itemPadding ??
              EdgeInsets.symmetric(horizontal: item.label == null ? 8 : 14),
          iconSize: item.iconSize ?? iconSize,
          icon: Badge(
            label: item.badge == null ? null : Text(item.badge!),
            isLabelVisible: item.badge != null,
            backgroundColor: item.isSelected ? cs.onPrimary : cs.primary,
            textColor: item.isSelected ? cs.primary : cs.onPrimary,
            child: Icon(item.icon),
          ),
          label: item.label == null ? null : Text(item.label!),
          tooltip: item.tooltip,
          semanticLabel: item.semanticLabel,
          onPressed: item.enabled ? item.onTap : null,
          onLongPress: item.enabled && item.onTap != null
              ? item.onLongPress
              : null,
          enableHaptics: enableHaptics,
        );
      },
    );

    if (!isClassic) return row;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor ?? baseBg,
        borderRadius: BorderRadius.circular(outerRadius ?? height / 2),
        border: hasOutline ? Border.all(color: outline) : null,
      ),
      child: row,
    );
  }
}

class AppButtonGroup<T> extends ConsumerWidget {
  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final void Function(Set<T>)? onSelectionChanged;
  final bool expandSegments;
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

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return _groupRow(
      count: segments.length,
      expand: expandSegments,
      separator: SizedBox(width: gap),
      itemBuilder: (index) {
        final segment = segments[index];
        final isSelected = selected.contains(segment.value);
        return _groupButton(
          theme: theme,
          index: index,
          count: segments.length,
          height: height,
          outerRadius: outerRadius ?? height / 2,
          innerRadius: innerRadius,
          pressedRadius: pressedRadius,
          selected: isSelected,
          background: isSelected
              ? selectedBackgroundColor ?? cs.primary
              : unselectedBackgroundColor ??
                    (outlined
                        ? Colors.transparent
                        : cs.surfaceContainerHighest),
          foreground: isSelected
              ? selectedForegroundColor ?? cs.onPrimary
              : unselectedForegroundColor ?? cs.onSurfaceVariant,
          border: outlined && !isSelected
              ? borderColor ?? cs.outlineVariant
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          iconSize: 17,
          icon: isSelected && showSelectedIcon
              ? const Icon(Icons.check_rounded)
              : segment.icon,
          label: segment.label,
          tooltip: segment.tooltip,
          onPressed: segment.enabled && onSelectionChanged != null
              ? () => _handleSelection(segment.value, isSelected)
              : null,
          enableHaptics: enableHaptics,
        );
      },
    );
  }
}

Widget _groupRow({
  required int count,
  required bool expand,
  required Widget separator,
  required Widget Function(int index) itemBuilder,
}) {
  return Row(
    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
    children: [
      for (var index = 0; index < count; index++) ...[
        if (index > 0) separator,
        if (expand) Expanded(child: itemBuilder(index)) else itemBuilder(index),
      ],
    ],
  );
}

Widget _groupButton({
  required ThemeData theme,
  required int index,
  required int count,
  required double height,
  required double outerRadius,
  required double innerRadius,
  required double pressedRadius,
  required bool selected,
  required Color background,
  required Color foreground,
  required Color? border,
  required EdgeInsetsGeometry padding,
  required double iconSize,
  required Widget? icon,
  required Widget? label,
  required String? tooltip,
  required VoidCallback? onPressed,
  required bool enableHaptics,
  bool isClassic = false,
  String? semanticLabel,
  VoidCallback? onLongPress,
}) {
  void handlePress() {
    if (enableHaptics) M3EHaptics.selection();
    onPressed!();
  }

  final textStyle = (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
    fontSize: 13,
    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
  );
  final colors = theme.colorScheme;
  final disabledBg = background == Colors.transparent
      ? Colors.transparent
      : colors.onSurface.withValues(alpha: 0.12);
  final disabledFg = colors.onSurface.withValues(alpha: 0.38);
  final content = Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) icon,
      if (icon != null && label != null) const SizedBox(width: 6),
      if (label != null)
        Flexible(
          child: DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: label,
          ),
        ),
    ],
  );

  if (isClassic) {
    final button = FilledButton(
      onPressed: onPressed == null ? null : handlePress,
      onLongPress: onLongPress,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: disabledBg,
        disabledForegroundColor: disabledFg,
        shape: const RoundedRectangleBorder(),
        padding: padding,
        minimumSize: Size(label == null ? height : 0, height),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        textStyle: textStyle,
        iconSize: iconSize,
      ),
      child: content,
    );
    Widget result = Semantics(
      selected: selected,
      label: semanticLabel,
      child: button,
    );
    if (tooltip != null) result = Tooltip(message: tooltip, child: result);
    return result;
  }

  final connected = count > 1 && outerRadius == height / 2;
  return M3EButton(
    onPressed: onPressed == null ? null : handlePress,
    onLongPress: onLongPress,
    isSelected: selected,
    size: M3EButtonSize.sm.copyWith(height: height, iconSize: iconSize),
    isGroupConnected: connected,
    isFirstInGroup: index == 0,
    isLastInGroup: index == count - 1,
    tooltip: tooltip,
    semanticLabel: semanticLabel,
    decoration: M3EButtonDecoration(
      padding: padding,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: Size(label == null ? height : 0, height),
      visualDensity: VisualDensity.standard,
      iconSize: iconSize,
      textStyle: textStyle,
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabledBg : background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabledFg : foreground,
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => border == null
            ? BorderSide.none
            : BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? border.withValues(alpha: 0.25)
                    : border,
              ),
      ),
      borderRadius: connected
          ? null
          : (selected || index == 0 || index == count - 1
                ? outerRadius
                : innerRadius),
      selectedRadius: outerRadius,
      connectedInnerRadius: innerRadius,
      pressedRadius: pressedRadius,
    ),
    child: content,
  );
}
