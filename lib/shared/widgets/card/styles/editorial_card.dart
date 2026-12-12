import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class EditorialCard extends StatelessWidget {
  const EditorialCard({super.key, required this.content});

  final CardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final paper = Color.alphaBlend(
      cs.tertiary.withValues(alpha: UiAlpha.chip),
      cs.surfaceContainerLowest,
    );
    final ink = cs.onSurface;
    final accent = cs.tertiary;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness * 0.55);
    const padding = UiSpace.sm;

    return AnimatedContainer(
      duration: Durations.short4,
      padding: const EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: radius,
        border: Border.all(
          color: content.isActive ? cs.primary : cs.outlineVariant,
          width: content.isActive ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: content.isWideMode
          ? Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 1, 12, 1),
                    child: _buildStory(theme, ink, accent),
                  ),
                ),
                SizedBox(width: content.width * 0.36, child: _buildArtwork()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildArtwork()),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _buildStory(theme, ink, accent),
                ),
              ],
            ),
    );
  }

  Widget _buildArtwork() {
    final rating = content.isWideMode ? null : content.rating;

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          CardThumbnail(
            imageUrl: content.media.cover ?? content.media.banner,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            borderRadius: BorderRadius.circular(3),
            alignment: const Alignment(0, -0.2),
            heroTag: content.heroTag,
            isActive: content.isActive,
            progress: content.isWideMode ? null : content.progress,
          ),
          CardCornerBadges(
            topLeft:
                content.topLeftBadge ??
                cardFormatBadge(content.artworkLabel, radius: 3),
            topRight:
                content.topRightBadge ??
                (rating == null ? null : CardRatingBadge(rating)),
            bottomLeft: content.bottomLeftBadge,
            bottomRight: content.bottomRightBadge,
          ),
        ],
      ),
    );
  }

  Widget _buildStory(ThemeData theme, Color ink, Color accent) {
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(2),
    ].join('  /  ');
    final rating = content.isWideMode ? content.rating : null;
    final progress = content.progress;
    final progressText = content.progressText;
    final title = Text(
      content.media.title.getPreferedTitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleMedium?.copyWith(
        fontFamily: 'serif',
        fontFamilyFallback: const ['Georgia', 'Noto Serif'],
        color: ink,
        fontSize: content.isWideMode ? 20 : 17,
        fontWeight: FontWeight.w700,
        height: 1.02,
        letterSpacing: -0.4,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 26, height: 2, color: accent),
        const SizedBox(height: 5),
        if (content.isWideMode) Flexible(child: title) else title,
        if (rating != null || details.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              if (rating != null)
                Text(
                  '★ $rating',
                  style: TextStyle(
                    color: accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (rating != null && details.isNotEmpty)
                const SizedBox(width: 6),
              if (details.isNotEmpty)
                Expanded(
                  child: Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (content.isWideMode &&
            (progress != null || progressText != null)) ...[
          const SizedBox(height: 4),
          CardProgress(
            value: progress,
            label: progressText,
            color: accent,
            height: 2,
          ),
        ] else if (content.progressLabel case final label?)
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: accent),
          ),
      ],
    );
  }
}
