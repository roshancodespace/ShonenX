import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';
import 'package:shonenx/shared/widgets/marquee_text.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class MaterialCard extends StatelessWidget {
  final CardContent content;

  const MaterialCard({super.key, required this.content});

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

    return SizedBox(
      width: content.width,
      height: content.height,
      child: Card(
        elevation: content.isActive ? UiElevation.active : UiElevation.resting,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UiRadius.wide),
          side: BorderSide(
            color: content.isActive
                ? cs.primary
                : cs.outlineVariant.withValues(alpha: UiAlpha.faint),
            width: content.isActive ? 2 : 0.8,
          ),
        ),
        color: content.isActive ? cs.secondaryContainer : cs.surfaceContainer,
        surfaceTintColor: cs.primary,
        shadowColor: cs.shadow.withValues(alpha: 0.34),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  fit: StackFit.expand,
                  children: [
                    CardThumbnail(
                      imageUrl: content.media.cover ?? content.media.banner,
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      borderRadius: BorderRadius.zero,
                      heroTag: content.heroTag,
                      isActive: content.isActive,
                      progress: content.progress,
                    ),
                    _buildPortraitBadges(
                      theme,
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, thickness: 1, color: cs.outlineVariant),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      content.media.title.getPreferedTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.15,
                        color: cs.onSurface,
                        height: 1.2,
                      ),
                    ),
                    if (content.hasMetadata) ...[
                      const SizedBox(height: 4),
                      CardCaption(
                        subtitle: content.customSubtitle,
                        year: content.year,
                        status: content.status,
                        genres: content.genres,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWide(ThemeData theme) {
    final cs = theme.colorScheme;
    final thumbW = content.width * 0.38;

    return SizedBox(
      width: content.width,
      height: content.height,
      child: Card(
        elevation: content.isActive ? UiElevation.active : UiElevation.resting,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UiRadius.wide),
          side: BorderSide(
            color: content.isActive ? cs.primary : Colors.transparent,
            width: content.isActive ? 2 : 0,
          ),
        ),
        color: content.isActive ? cs.secondaryContainer : cs.surfaceContainer,
        surfaceTintColor: cs.primary,
        shadowColor: cs.shadow.withValues(alpha: 0.34),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Row(
            children: [
              SizedBox(
                width: thumbW,
                height: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CardThumbnail(
                      imageUrl: content.media.cover ?? content.media.banner,
                      width: thumbW,
                      height: content.height,
                      borderRadius: BorderRadius.circular(UiRadius.card),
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
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: _buildWideMetadata(theme),
                      ),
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

  Widget _buildPortraitBadges(
    ThemeData theme, {
    required double width,
    required double height,
  }) {
    final cs = theme.colorScheme;
    final horizontal = width > height * 1.35;
    final rating = horizontal ? null : content.rating;
    final progress = horizontal ? null : content.progressLabel;
    return CardCornerBadges(
      topLeft: content.topLeftBadge ?? cardFormatBadge(content.artworkLabel),
      topRight:
          content.topRightBadge ??
          (rating == null
              ? null
              : CardRatingBadge(
                  rating,
                  iconSize: 11,
                  iconColor: cs.primary,
                  textColor: cs.onSecondaryContainer,
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer.withValues(
                      alpha: UiAlpha.strong,
                    ),
                    borderRadius: BorderRadius.circular(UiRadius.md),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(
                        alpha: UiAlpha.medium,
                      ),
                    ),
                  ),
                )),
      bottomLeft:
          content.bottomLeftBadge ??
          (progress == null || progress.isEmpty
              ? null
              : IgnorePointer(
                  child: CardProgressBadge(
                    progress,
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(
                        alpha: UiAlpha.strong,
                      ),
                      borderRadius: BorderRadius.circular(UiRadius.md),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(
                          alpha: UiAlpha.medium,
                        ),
                        width: 1.0,
                      ),
                    ),
                    textColor: cs.onSecondaryContainer,
                    iconColor: cs.primary,
                  ),
                )),
      bottomRight: content.bottomRightBadge,
    );
  }

  Widget _buildWideMetadata(ThemeData theme) {
    final cs = theme.colorScheme;
    final titleColor = cs.onSurface;
    final mutedColor = cs.onSurfaceVariant;
    final details = [
      ?content.year,
      ?content.status,
      ?content.customSubtitle,
    ].join(' • ');
    final rating = content.rating;
    final genres = content.genres;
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
              child: MarqueeText(
                text: content.media.title.getPreferedTitle,
                style:
                    theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: titleColor,
                      height: 1.18,
                    ) ??
                    TextStyle(color: titleColor),
              ),
            ),
            if (content.topRightBadge case final badge?) ...[
              const SizedBox(width: 6),
              Flexible(child: badge),
            ],
          ],
        ),
        if (rating != null || details.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              if (rating != null)
                CardInlineRating(rating, textColor: titleColor),
              if (rating != null && details.isNotEmpty)
                const SizedBox(width: 6),
              if (details.isNotEmpty)
                Expanded(
                  child: Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: mutedColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (genres.isNotEmpty && content.height >= 105) ...[
          const SizedBox(height: 5),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final genre in genres.take(2)) CardGenreChip(genre),
            ],
          ),
        ],
        if (progress != null || progressText != null) ...[
          const SizedBox(height: 6),
          CardProgress(value: progress, label: progressText),
        ],
      ],
    );
  }
}
