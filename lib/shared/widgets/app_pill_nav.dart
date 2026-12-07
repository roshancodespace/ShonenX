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
  final bool outlineIndicator;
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
    this.outlineIndicator = false,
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
    final scale = (iconSize / 21.0).clamp(0.85, 1.35);

    final iconWidget = Badge(
      isLabelVisible: badgeCount > 0,
      label: Text('$badgeCount'),
      child: Icon(icon, size: iconSize, color: fg),
    );

    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: (vertical && constraints.hasBoundedWidth)
              ? double.infinity
              : null,
          padding: vertical
              ? EdgeInsets.symmetric(
                  vertical: (12 * scale).roundToDouble(),
                  horizontal: (10 * scale).roundToDouble(),
                )
              : EdgeInsets.symmetric(
                  horizontal: showLabel ? (14 * scale).roundToDouble() : (11 * scale).roundToDouble(),
                  vertical: horizontalVPadding,
                ),
          decoration: BoxDecoration(
            color: (active && !outlineIndicator)
                ? resolvedActiveBg
                : Colors.transparent,
            borderRadius: borderRadius,
            border: (active && outlineIndicator)
                ? Border.all(color: cs.primary, width: 1.5)
                : null,
          ),
          child: vertical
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
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: fg,
                                  fontSize: (12 * scale).clamp(10.0, 16.0),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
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
                          label,
                          maxLines: 1,
                          softWrap: false,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: fg,
                                fontSize: (14 * scale).clamp(11.0, 18.0),
                                fontWeight: active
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
    );
  }
}
