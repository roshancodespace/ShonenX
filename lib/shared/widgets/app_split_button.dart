import 'package:flutter/services.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_button.dart';

class AppSplitButtonItem<T> {
  final T value;
  final String label;
  final String? subtitle;
  final String? trailingText;
  final IconData? icon;
  final String? group;
  final bool enabled;

  const AppSplitButtonItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.trailingText,
    this.icon,
    this.group,
    this.enabled = true,
  });
}

class AppSplitButton<T> extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final List<AppSplitButtonItem<T>> items;
  final ValueChanged<T>? onSelected;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final String? leadingTooltip;
  final String? trailingTooltip;
  final bool enableHaptics;

  const AppSplitButton({
    super.key,
    required this.label,
    required this.items,
    this.icon,
    this.onPressed,
    this.onLongPress,
    this.onSelected,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.leadingTooltip,
    this.trailingTooltip,
    this.enableHaptics = true,
  });

  M3EButtonSize get _m3eSize => switch (size) {
    AppButtonSize.small => M3EButtonSize.sm,
    AppButtonSize.medium => M3EButtonSize.md,
    AppButtonSize.large => M3EButtonSize.lg,
  };

  M3EButtonStyle get _m3eStyle => switch (variant) {
    AppButtonVariant.primary ||
    AppButtonVariant.destructive => M3EButtonStyle.filled,
    AppButtonVariant.tonal => M3EButtonStyle.tonal,
    AppButtonVariant.outlined ||
    AppButtonVariant.text => M3EButtonStyle.outlined,
  };

  List<M3EMenuNode> _buildMenuNodes() {
    M3EMenuEntry toEntry(AppSplitButtonItem<T> item) => M3EMenuEntry(
      label: item.label,
      supportingText: item.subtitle,
      trailingText: item.trailingText,
      leading: item.icon != null ? Icon(item.icon, size: 18) : null,
      enabled: item.enabled,
      value: item.value,
      onPressed: () {
        if (enableHaptics) HapticFeedback.selectionClick();
        onSelected?.call(item.value);
      },
    );

    final hasGroups = items.any((e) => e.group != null);
    if (!hasGroups) {
      return items.map(toEntry).toList();
    }

    final grouped = <String, List<AppSplitButtonItem<T>>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.group ?? '', () => []).add(item);
    }

    return grouped.entries
        .map(
          (entry) => M3EMenuGroup(children: entry.value.map(toEntry).toList()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return M3ESplitButton<T>(
      size: _m3eSize,
      style: _m3eStyle,
      enabled: !isLoading,
      leadingTooltip: leadingTooltip,
      trailingTooltip: trailingTooltip ?? 'More options',
      decoration: M3ESplitButtonDecoration(
        menuStyle: M3ESplitButtonMenuStyle.popup,
        popupDecoration: M3ESplitButtonPopupDecoration(
          backgroundColor: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
          elevation: 0,
          offset: const Offset(0, 6),
          padding: const EdgeInsets.all(6),
          selectedColor: cs.secondaryContainer,
          selectedBorderRadius: BorderRadius.circular(16),
        ),
      ),
      leadingIcon: isLoading ? Icons.hourglass_top_rounded : icon,
      label: isLoading ? 'Loading...' : label,
      onPressed: isLoading || onPressed == null
          ? null
          : () {
              if (enableHaptics) HapticFeedback.lightImpact();
              onPressed!();
            },
      onLongPress: isLoading ? null : onLongPress,
      items: null,
      m3eMenuBuilder: (_) => _buildMenuNodes(),
    );
  }
}
