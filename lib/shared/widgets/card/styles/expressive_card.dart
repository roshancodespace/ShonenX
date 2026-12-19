import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';
import 'package:shonenx/shared/widgets/marquee_text.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class ExpressiveCard extends StatelessWidget {
  final CardContent content;

  const ExpressiveCard({super.key, required this.content});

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
      decoration: _decoration(cs),
      padding: const EdgeInsets.all(UiSpace.sm),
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
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(GlobalUI.uiRoundness),
                      topRight: Radius.circular(GlobalUI.uiRoundness * 0.4),
                      bottomLeft: Radius.circular(GlobalUI.uiRoundness * 0.4),
                      bottomRight: Radius.circular(GlobalUI.uiRoundness),
                    ),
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
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    content.media.title.getPreferedTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: cs.onSurface,
                      height: 1.08,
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
    );
  }

  Widget _buildWide(ThemeData theme) {
    final cs = theme.colorScheme;
    final thumbW = content.width * 0.43;

    return AnimatedContainer(
      duration: Durations.short4,
      width: content.width,
      height: content.height,
      decoration: _decoration(cs),
      padding: const EdgeInsets.all(UiSpace.sm),
      child: Row(
        children: [
          Stack(
            children: [
              CardThumbnail(
                imageUrl: content.media.cover ?? content.media.banner,
                width: thumbW,
                height: content.height,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(GlobalUI.uiRoundness),
                  topRight: Radius.circular(GlobalUI.uiRoundness * 0.4),
                  bottomLeft: Radius.circular(GlobalUI.uiRoundness * 0.4),
                  bottomRight: Radius.circular(GlobalUI.uiRoundness),
                ),
                heroTag: content.heroTag,
                isActive: content.isActive,
                progress: content.progress,
              ),
              CardCornerBadges(
                topLeft:
                    content.topLeftBadge ??
                    cardFormatBadge(
                      content.artworkLabel,
                      radius: UiRadius.wide,
                    ),
                bottomLeft: content.bottomLeftBadge,
                bottomRight: content.bottomRightBadge,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: _buildWideMetadata(theme),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _decoration(ColorScheme colors) {
    final radius = GlobalUI.uiRoundness;
    final isLight = colors.brightness == Brightness.light;
    final baseColor = isLight
        ? colors.surfaceContainer
        : colors.surfaceContainerLow;
    return BoxDecoration(
      color: content.isActive
          ? Color.alphaBlend(
              colors.primary.withValues(alpha: UiAlpha.chip),
              baseColor,
            )
          : baseColor,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(radius * 1.65),
        topRight: Radius.circular(radius * 0.75),
        bottomLeft: Radius.circular(radius * 0.75),
        bottomRight: Radius.circular(radius * 1.65),
      ),
      border: Border.all(
        color: content.isActive
            ? colors.primary
            : isLight
            ? colors.outlineVariant.withValues(alpha: UiAlpha.outline)
            : colors.primary.withValues(alpha: 0),
        width: content.isActive ? 2 : 1,
        strokeAlign: BorderSide.strokeAlignOutside,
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
      topLeft:
          content.topLeftBadge ??
          cardFormatBadge(content.artworkLabel, radius: UiRadius.wide),
      topRight:
          content.topRightBadge ??
          (rating == null
              ? null
              : CardRatingBadge(
                  rating,
                  iconSize: 11,
                  iconColor: cs.primary,
                  textColor: cs.onSurface,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(UiRadius.wide),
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
                      color: cs.surfaceContainerHigh.withValues(
                        alpha: UiAlpha.strong,
                      ),
                      borderRadius: BorderRadius.circular(UiRadius.wide),
                    ),
                    textColor: cs.onSurface,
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
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: titleColor,
                      height: 1.08,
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
