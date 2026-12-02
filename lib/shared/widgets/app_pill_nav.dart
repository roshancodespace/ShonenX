import 'package:material_ui/material_ui.dart';

class AppPillNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final int badgeCount;
  final bool vertical;
  final bool alwaysShowLabel;
  final bool hideLabel;
  final Color? activeBg;
  final Color? activeFg;
  final Color? inactiveFg;
  final BorderRadius? radius;
  final double iconSize;
  final bool showDotIndicator;
  final double horizontalVPadding;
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
    this.activeFg,
    this.inactiveFg,
    this.radius,
    this.iconSize = 20,
    this.showDotIndicator = false,
    this.horizontalVPadding = 9.0,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final resolvedActiveBg = activeBg ?? cs.secondaryContainer;
    final resolvedActiveFg = activeFg ?? cs.onSecondaryContainer;
    final resolvedInactiveFg = inactiveFg ?? cs.onSurfaceVariant;
    final fg = active ? resolvedActiveFg : resolvedInactiveFg;
    final showLabel = !hideLabel && (alwaysShowLabel || active);
    final borderRadius = radius ?? BorderRadius.circular(999);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: vertical ? double.infinity : null,
        padding: vertical
            ? const EdgeInsets.symmetric(vertical: 12, horizontal: 6)
            : EdgeInsets.symmetric(
                horizontal: showLabel ? 14 : 11,
                vertical: horizontalVPadding,
              ),
        decoration: BoxDecoration(
          color: active ? resolvedActiveBg : Colors.transparent,
          borderRadius: borderRadius,
        ),
        child: vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Badge(
                    isLabelVisible: badgeCount > 0,
                    label: Text('$badgeCount'),
                    child: Icon(icon, size: iconSize, color: fg),
                  ),
                  if (showLabel) ...[
                    const SizedBox(height: 8),
                    RotatedBox(
                      quarterTurns: -1,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: fg, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  if (showDotIndicator && active) ...[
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
                  Badge(
                    isLabelVisible: badgeCount > 0,
                    label: Text('$badgeCount'),
                    child: Icon(icon, size: iconSize, color: fg),
                  ),
                  if (showLabel) ...[
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
