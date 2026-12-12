import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class CinematicCard extends StatelessWidget {
  const CinematicCard({super.key, required this.content});

  final CardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(GlobalUI.uiRoundness);
    final cs = theme.colorScheme;
    final filmBlack = Color.alphaBlend(
      cs.scrim.withValues(alpha: UiAlpha.scrimStrong),
      cs.surfaceContainerHigh,
    );
    final accent = Color.lerp(cs.primary, Colors.white, UiAlpha.half)!;
    final artworkWidth = content.width * 0.57;

    return AnimatedContainer(
      duration: Durations.short4,
      decoration: BoxDecoration(
        color: filmBlack,
        borderRadius: radius,
        border: Border.all(
          color: accent.withValues(
            alpha: content.isActive ? UiAlpha.solidHigh : UiAlpha.subtle,
          ),
          width: content.isActive ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 5,
              bottom: 5,
              right: 0,
              width: artworkWidth,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CardThumbnail(
                    imageUrl: content.landscapeArtwork,
                    alignment: const Alignment(0.25, -0.2),
                    width: artworkWidth,
                    height: content.height - 10,
                    borderRadius: BorderRadius.zero,
                    heroTag: content.heroTag,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          filmBlack,
                          filmBlack.withValues(alpha: UiAlpha.glow),
                          filmBlack.withValues(alpha: UiAlpha.chip),
                        ],
                        stops: const [0, 0.48, 1],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    left: artworkWidth * 0.23,
                    child: Stack(
                      children: [
                        CardCornerBadges(
                          topLeft: content.topLeftBadge,
                          topRight:
                              content.topRightBadge ??
                              cardFormatBadge(content.artworkLabel, radius: 4),
                          bottomLeft: content.bottomLeftBadge,
                          bottomRight: content.bottomRightBadge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 14,
              top: 8,
              bottom: 8,
              width: content.width * 0.51,
              child: _buildCredits(theme, accent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCredits(ThemeData theme, Color accent) {
    final rating = content.rating;
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(2),
    ].join('  ·  ');
    final progress = content.progress;
    final progressText = content.progressText;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 26, height: 2, color: accent),
        const SizedBox(height: 5),
        Flexible(
          child: Text(
            content.media.title.getPreferedTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.55,
              fontSize: 17,
              height: 1.04,
            ),
          ),
        ),
        if (rating != null || details.isNotEmpty) ...[
          const SizedBox(height: 5),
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
                      color: Colors.white70,
                      fontSize: 10.5,
                    ),
                  ),
                ),
            ],
          ),
        ],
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
    );
  }
}
