import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/nav_bar_theme.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';

class NavBarSelectablesBar extends StatelessWidget {
  final NavBarSelectables selectables;
  final NavBarStyle navBarStyle;

  const NavBarSelectablesBar({
    super.key,
    required this.selectables,
    required this.navBarStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (selectables.items.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final effectiveStyle = navBarStyle == NavBarStyle.docked
        ? NavBarStyle.material
        : navBarStyle;
    final themeData = NavBarThemeData.resolve(effectiveStyle, cs, false);
    const inset = 5.0;
    const approxBarHeight = 44.0;
    final outerRadius = BorderRadius.circular(
      themeData.barRadius(approxBarHeight),
    );
    final innerRadius = BorderRadius.circular(
      themeData.itemRadius(approxBarHeight - 2 * inset),
    );

    final row = Container(
      padding: const EdgeInsets.all(inset),
      decoration: themeData.barDecoration.copyWith(borderRadius: outerRadius),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in selectables.items)
              _SelectablePill(
                item: item,
                isSelected: item.id == selectables.selectedId,
                themeData: themeData,
                radius: innerRadius,
                onTap: () => selectables.onSelected(item.id),
              ),
          ],
        ),
      ),
    );

    if (themeData.blurSigma == null) return row;

    return ClipRRect(
      borderRadius: outerRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: themeData.blurSigma!,
          sigmaY: themeData.blurSigma!,
        ),
        child: row,
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  final NavBarSelectableItem item;
  final bool isSelected;
  final NavBarThemeData themeData;
  final BorderRadius radius;
  final VoidCallback onTap;

  const _SelectablePill({
    required this.item,
    required this.isSelected,
    required this.themeData,
    required this.radius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final decoration = isSelected
        ? themeData.activeItemDecoration
        : themeData.inactiveItemDecoration;

    final hasFill = decoration.color != null &&
        decoration.color != Colors.transparent;
    final effectiveDecoration = isSelected && !hasFill
        ? BoxDecoration(color: cs.primaryContainer, borderRadius: radius)
        : decoration.copyWith(borderRadius: radius);

    final iconColor = isSelected
        ? themeData.activeIconColor
        : themeData.inactiveIconColor;
    final textColor = isSelected
        ? themeData.activeTextColor
        : themeData.inactiveIconColor;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: effectiveDecoration,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 17, color: iconColor),
            const SizedBox(width: 6),
            Text(
              item.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: textColor,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
