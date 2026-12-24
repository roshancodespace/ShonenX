import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';

class GroupedChapterTile extends StatelessWidget {
  final String title;
  final List<UnifiedEpisode> episodes;
  final UnifiedEpisode? currentEpisode;
  final String? preferredScanlator;
  final void Function(UnifiedEpisode) onEpisodeTap;
  final bool isCurrentChapterNum;
  final double uiRoundness;

  const GroupedChapterTile({
    super.key,
    required this.title,
    required this.episodes,
    required this.currentEpisode,
    required this.preferredScanlator,
    required this.onEpisodeTap,
    required this.isCurrentChapterNum,
    required this.uiRoundness,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    UnifiedEpisode target = episodes.first;
    if (preferredScanlator != null) {
      target =
          episodes
              .where((e) => e.scanlator == preferredScanlator)
              .firstOrNull ??
          target;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppExpandable(
        initiallyExpanded: isCurrentChapterNum,
        selected: isCurrentChapterNum,
        onHeaderTap: () => onEpisodeTap(target),
        expandTooltip: 'Show scanlators',
        collapseTooltip: 'Hide scanlators',
        headerPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        childrenPadding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
        titleWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: isCurrentChapterNum
                          ? FontWeight.w800
                          : FontWeight.w600,
                      fontSize: 14.5,
                      color: isCurrentChapterNum
                          ? theme.colorScheme.onSecondaryContainer
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AppChip(
                  label: '${episodes.length} Scanlators',
                  showBorder: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                ),
              ],
            ),
            if (isCurrentChapterNum) ...[
              const SizedBox(height: 6),
              AppChip(
                label: context.t.reader.current,
                selected: true,
                showCheckmark: false,
                showBorder: false,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              ),
            ],
          ],
        ),
        children: episodes.map((ep) {
          final isCurrent = ep.id == currentEpisode?.id;
          return AppCardSurface(
            selected: isCurrent,
            color: theme.colorScheme.surfaceContainer,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            onTap: () => onEpisodeTap(ep),
            child: Row(
              children: [
                Icon(
                  Icons.group_rounded,
                  size: 16,
                  color: isCurrent
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ep.scanlator ?? ep.title ?? 'Unknown Scanlator',
                        style: TextStyle(
                          fontWeight: isCurrent
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13.5,
                          color: isCurrent
                              ? theme.colorScheme.onSecondaryContainer
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      if (formatDateString(ep.uploadDate ?? ep.airDate)
                          case final formattedDate?
                          when formattedDate.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            formattedDate,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isCurrent
                                  ? theme.colorScheme.onSecondaryContainer
                                        .withValues(alpha: 0.78)
                                  : theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isCurrent)
                  Icon(
                    Icons.play_arrow_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
