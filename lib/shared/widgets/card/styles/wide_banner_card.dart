import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class WideBannerCard extends StatelessWidget {
  const WideBannerCard({super.key, required this.content});

  final CardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness + UiRadius.sm);
    final accent = Color.lerp(cs.primary, Colors.white, UiAlpha.half)!;
    final progress = content.progress;
    final progressText = content.progressText;

    return AnimatedContainer(
      duration: Durations.short4,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: radius,
        border: Border.all(
          color: content.isActive ? cs.primary : cs.outlineVariant,
          width: content.isActive ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: UiAlpha.subtle),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CardThumbnail(
              imageUrl: content.landscapeArtwork,
              alignment: const Alignment(0, -0.38),
              width: content.width,
              height: content.height,
              borderRadius: BorderRadius.zero,
              heroTag: content.heroTag,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.24, 0.55, 1],
                  colors: [
                    cs.scrim.withValues(alpha: UiAlpha.outline),
                    Colors.transparent,
                    cs.scrim.withValues(alpha: UiAlpha.half),
                    cs.scrim.withValues(alpha: UiAlpha.strong),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(theme, accent),
                  if (progress != null || progressText != null) ...[
                    const SizedBox(height: 5),
                    CardProgress(
                      value: progress,
                      label: progressText,
                      color: accent,
                      height: 2.5,
                    ),
                  ],
                ],
              ),
            ),
            Positioned.fill(
              bottom: progress != null || progressText != null ? 72 : 56,
              child: Stack(
                children: [
                  CardCornerBadges(
                    topLeft:
                        content.topLeftBadge ??
                        cardFormatBadge(content.artworkLabel),
                    topRight: content.topRightBadge,
                    bottomLeft: content.bottomLeftBadge,
                    bottomRight: content.bottomRightBadge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(ThemeData theme, Color accent) {
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(2),
    ].join('  ·  ');
    final rating = content.rating;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                content.media.title.getPreferedTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 21,
                  letterSpacing: -0.65,
                  height: 1.08,
                ),
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (rating != null) ...[
          const SizedBox(width: 10),
          CardInlineRating(rating, textColor: accent),
        ],
      ],
    );
  }
}
