import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class FrostedCard extends StatelessWidget {
  const FrostedCard({super.key, required this.content});

  final CardContent content;

  static final _diffusion = ImageFilter.blur(sigmaX: 13, sigmaY: 13);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final wide = content.isWideMode;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness + UiRadius.sm);
    final rating = content.rating;
    final badges = Stack(
      fit: StackFit.expand,
      children: [
        CardCornerBadges(
          topLeft:
              content.topLeftBadge ?? cardFormatBadge(content.artworkLabel),
          topRight:
              content.topRightBadge ??
              (wide || rating == null ? null : CardRatingBadge(rating)),
          bottomLeft: content.bottomLeftBadge,
          bottomRight: content.bottomRightBadge,
        ),
      ],
    );

    return AnimatedContainer(
      duration: Durations.short4,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: content.isActive ? cs.primary : cs.outlineVariant,
          width: content.isActive ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: UiAlpha.faint),
            blurRadius: UiBlur.glowWide,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CardThumbnail(
              imageUrl: wide
                  ? content.landscapeArtwork
                  : content.media.cover ?? content.media.banner,
              width: content.width,
              height: content.height,
              alignment: wide
                  ? const Alignment(-0.35, -0.22)
                  : const Alignment(0, -0.2),
              borderRadius: BorderRadius.zero,
              heroTag: content.heroTag,
            ),
            Padding(
              padding: const EdgeInsets.all(UiSpace.xs),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: badges),
                        SizedBox(
                          width: content.width * 0.54,
                          child: _buildPane(theme, rating),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: badges),
                        _buildPane(theme, null),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPane(ThemeData theme, String? rating) {
    final cs = theme.colorScheme;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness);
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(2),
    ].join(' · ');
    final progress = content.progress;
    final progressText = content.progressText;
    final dark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: _diffusion,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: cs.onSurface.withValues(alpha: UiAlpha.chip),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.surfaceContainerHighest.withValues(alpha: UiAlpha.solidSoft),
                cs.surfaceContainerHigh.withValues(
                  alpha: dark ? UiAlpha.scrimSoft : UiAlpha.scrim,
                ),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(UiSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  content.media.title.getPreferedTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: cs.onSurface,
                    fontSize: content.isWideMode ? 15 : 14,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                  ),
                ),
                if (rating != null || details.isNotEmpty) ...[
                  const SizedBox(height: UiSpace.xs),
                  Row(
                    children: [
                      if (rating != null)
                        Text(
                          '★ $rating',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.primary,
                          ),
                        ),
                      if (rating != null && details.isNotEmpty)
                        const SizedBox(width: UiSpace.xs),
                      if (details.isNotEmpty)
                        Expanded(
                          child: Text(
                            details,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (progress != null || progressText != null) ...[
                  const SizedBox(height: UiSpace.xs),
                  CardProgress(
                    value: progress,
                    label: progressText,
                    height: 2.5,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
