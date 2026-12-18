import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';
import 'package:shonenx/shared/widgets/static_noise_overlay.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class FrostedCard extends StatelessWidget {
  const FrostedCard({super.key, required this.content});

  final CardContent content;

  static final _frostBlur = ImageFilter.blur(sigmaX: 24, sigmaY: 24);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final wide = content.isWideMode;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness + UiRadius.sm);
    final innerRadius = BorderRadius.circular(
      (GlobalUI.uiRoundness * 0.85).clamp(8.0, 18.0),
    );
    final artwork = wide
        ? content.landscapeArtwork
        : (content.media.cover ?? content.media.banner);
    final rating = content.rating;
    final formatLabel = content.artworkLabel;

    final poster = LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: innerRadius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.38 : 0.18),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CardThumbnail(
              imageUrl: artwork,
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              borderRadius: innerRadius,
              heroTag: content.heroTag,
              isActive: content.isActive,
              progress: content.progress,
            ),
            CardCornerBadges(
              topLeft:
                  content.topLeftBadge ??
                  (formatLabel == null || formatLabel.isEmpty
                      ? null
                      : cardFormatBadge(formatLabel)),
              topRight:
                  content.topRightBadge ??
                  (wide || rating == null ? null : CardRatingBadge(rating)),
              bottomLeft: content.bottomLeftBadge,
              bottomRight: content.bottomRightBadge,
            ),
          ],
        ),
      ),
    );

    return AnimatedContainer(
      duration: Durations.short4,
      width: content.width,
      height: content.height,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: UiAlpha.faint),
            blurRadius: UiBlur.glowWide,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: content.isActive
              ? cs.primary
              : Colors.white.withValues(alpha: dark ? 0.16 : 0.45),
          width: content.isActive ? 2.0 : 1.0,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (Skeletonizer.maybeOf(context)?.enabled != true) ...[
              ImageFiltered(
                imageFilter: _frostBlur,
                child: Transform.scale(
                  scale: 1.15,
                  child: CardThumbnail(
                    imageUrl: artwork,
                    width: content.width,
                    height: content.height,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: dark ? 0.56 : 0.66),
                ),
              ),
              const IgnorePointer(
                child: StaticNoiseOverlay(color: Colors.white, opacity: 0.045),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: dark ? 0.14 : 0.36),
                      Colors.transparent,
                      Colors.white.withValues(alpha: dark ? 0.04 : 0.14),
                    ],
                    stops: const [0.0, 0.48, 1.0],
                  ),
                ),
              ),
            ] else
              DecoratedBox(
                decoration: BoxDecoration(color: cs.surfaceContainerLow),
              ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: content.width * 0.42, child: poster),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) => FittedBox(
                              alignment: Alignment.centerLeft,
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: constraints.maxWidth,
                                child: _buildMetadata(theme, rating),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: poster),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: _buildMetadata(theme, null),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadata(ThemeData theme, String? rating) {
    final cs = theme.colorScheme;
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
    ].join(' · ');
    final genres = content.genres.take(2).toList();
    final progress = content.progress;
    final progressText = content.progressText;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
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
              fontSize: content.isWideMode ? 15 : 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              height: 1.14,
            ),
          ),
          if (rating != null || details.isNotEmpty) ...[
            const SizedBox(height: 3),
            Row(
              children: [
                if (rating != null) ...[
                  Icon(Icons.star_rounded, size: 12, color: cs.primary),
                  const SizedBox(width: 3),
                  Text(
                    rating,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (details.isNotEmpty) const SizedBox(width: 6),
                ],
                if (details.isNotEmpty)
                  Expanded(
                    child: Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: cs.onSurface.withValues(alpha: 0.72),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (genres.isNotEmpty && content.isWideMode) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final genre in genres)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: cs.onSurface.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      genre,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (progress != null || progressText != null) ...[
            const SizedBox(height: 6),
            CardProgress(value: progress, label: progressText, height: 2.5),
          ],
        ],
      ),
    );
  }
}
