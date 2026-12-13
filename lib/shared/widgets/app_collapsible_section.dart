import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';

class AppCollapsibleSection extends StatelessWidget {
  final String title;
  final int? count;
  final String? countLabel;
  final bool highlightCount;
  final bool uppercaseTitle;
  final IconData? icon;
  final Color? iconColor;
  final bool expanded;
  final ValueChanged<bool>? onExpansionChanged;
  final Widget? trailing;
  final List<Widget> children;

  const AppCollapsibleSection({
    super.key,
    required this.title,
    this.count,
    this.countLabel,
    this.highlightCount = false,
    this.uppercaseTitle = true,
    this.icon,
    this.iconColor,
    required this.expanded,
    required this.onExpansionChanged,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final badgeText = countLabel ?? (count != null ? '$count' : null);
    final canToggle = onExpansionChanged != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: canToggle ? () => onExpansionChanged!(!expanded) : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: iconColor ?? cs.primary),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            uppercaseTitle ? title.toUpperCase() : title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: uppercaseTitle ? 12 : 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: uppercaseTitle ? 0.9 : 0.2,
                              color: icon != null
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: highlightCount
                                  ? cs.primaryContainer
                                  : cs.surfaceContainerHighest.withValues(
                                      alpha: 0.75,
                                    ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: highlightCount
                                    ? cs.onPrimaryContainer
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    trailing!,
                    const SizedBox(width: 4),
                  ],
                  if (canToggle)
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: expanded ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.fastOutSlowIn,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: AppCardGroup(
                      padding: EdgeInsets.zero,
                      gap: 2.0,
                      outerRadius: 20.0,
                      innerRadius: 6.0,
                      selectedRadius: 6.0,
                      children: children,
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}
