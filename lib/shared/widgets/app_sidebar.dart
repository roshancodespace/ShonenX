import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_group.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: false,
    padding: EdgeInsetsDirectional.only(
      start: AppPageInsets.horizontal,
      top: AppPageInsets.top,
      bottom: AppPageInsets.bottomOf(context),
    ),
    child: child,
  );
}

class AppSidebarSection extends StatelessWidget {
  const AppSidebarSection({
    super.key,
    required this.title,
    required this.child,
  });

  AppSidebarSection.items({
    super.key,
    required this.title,
    required List<Widget> items,
  }) : child = AppGroup.cards(padding: EdgeInsets.zero, children: items);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class AppSidebarTile extends StatelessWidget {
  const AppSidebarTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.count,
    this.selected = false,
    this.highlighted = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final int? count;
  final bool selected;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = selected
        ? colors.onSecondaryContainer
        : colors.onSurface;
    final secondary = selected ? foreground : colors.onSurfaceVariant;
    return AppCardSurface(
      selected: selected,
      enableHaptics: true,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 24),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: selected ? foreground : colors.primary,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: highlighted && !selected
                          ? colors.primary
                          : foreground,
                      fontWeight: selected || highlighted
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                  if (subtitle case final text?)
                    Text(
                      text,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondary,
                      ),
                    ),
                ],
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 8),
              Text(
                '$count',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: secondary,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
