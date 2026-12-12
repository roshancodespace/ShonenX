import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class CompactCard extends StatelessWidget {
  final CardContent content;

  const CompactCard({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (content.isWideMode) {
      return _buildWide(theme);
    }
    return _buildPortrait(theme);
  }

  Widget _buildPortrait(ThemeData theme) {
    final cs = theme.colorScheme;

    return AnimatedContainer(
      duration: Durations.short4,
      width: content.width,
      height: content.height,
      decoration: BoxDecoration(
        color: content.isActive
            ? cs.secondaryContainer
            : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(GlobalUI.uiRoundness * 0.62),
        border: Border.all(
          color: content.isActive
              ? cs.primary
              : cs.outlineVariant.withValues(alpha: UiAlpha.faint),
          width: content.isActive ? 2.0 : 1.0,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  CardThumbnail(
                    imageUrl: content.media.cover ?? content.media.banner,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    borderRadius: BorderRadius.circular(
                      (GlobalUI.uiRoundness * 0.48).clamp(2.0, 999.0),
                    ),
                    heroTag: content.heroTag,
                    isActive: content.isActive,
                    progress: content.progress,
                  ),
                  _buildPortraitBadges(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 5, 4, 3),
            child: Text(
              content.media.title.getPreferedTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.25,
                color: cs.onSurface,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWide(ThemeData theme) {
    final cs = theme.colorScheme;
    final thumbW = (content.height - 8) * 0.92;

    return AnimatedContainer(
      duration: Durations.short4,
      width: content.width,
      height: content.height,
      decoration: BoxDecoration(
        color: content.isActive
            ? cs.secondaryContainer
            : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(GlobalUI.uiRoundness * 0.62),
        border: Border.all(
          color: content.isActive
              ? cs.primary
              : cs.outlineVariant.withValues(alpha: UiAlpha.faint),
          width: content.isActive ? 2.0 : 1.0,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Stack(
            children: [
              CardThumbnail(
                imageUrl: content.media.cover ?? content.media.banner,
                width: thumbW,
                height: content.height - 8,
                borderRadius: BorderRadius.circular(
                  (GlobalUI.uiRoundness * 0.48).clamp(2.0, 999.0),
                ),
                heroTag: content.heroTag,
                isActive: content.isActive,
                progress: content.progress,
              ),
              CardCornerBadges(
                topLeft:
                    content.topLeftBadge ??
                    cardFormatBadge(content.artworkLabel),
                bottomLeft: content.bottomLeftBadge,
                bottomRight: content.bottomRightBadge,
              ),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _buildWideMetadata(theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitBadges({required double width, required double height}) {
    final horizontal = width > height * 1.35;
    final rating = horizontal ? null : content.rating;
    final progress = horizontal ? null : content.progressLabel;
    return CardCornerBadges(
      topLeft: content.topLeftBadge ?? cardFormatBadge(content.artworkLabel),
      topRight:
          content.topRightBadge ??
          (rating == null ? null : CardRatingBadge(rating)),
      bottomLeft:
          content.bottomLeftBadge ??
          (progress == null || progress.isEmpty
              ? null
              : IgnorePointer(child: CardProgressBadge(progress))),
      bottomRight: content.bottomRightBadge,
    );
  }

  Widget _buildWideMetadata(ThemeData theme) {
    final cs = theme.colorScheme;
    final rating = content.rating;
    final details = [
      if (rating != null) '★ $rating',
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(1),
    ].join(' · ');
    final progress = content.progress;
    final progressText = content.progressText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                content.media.title.getPreferedTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (content.topRightBadge case final badge?) ...[
              const SizedBox(width: 6),
              Flexible(child: badge),
            ],
          ],
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
        if (progress != null || progressText != null) ...[
          const SizedBox(height: 4),
          CardProgress(value: progress, label: progressText, height: 2.5),
        ],
      ],
    );
  }
}
