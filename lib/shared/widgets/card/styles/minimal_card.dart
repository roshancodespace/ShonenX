import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class MinimalCard extends StatelessWidget {
  const MinimalCard({super.key, required this.content});

  final CardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness * 0.85);
    final wide = content.isWideMode;
    final progress = content.progress;
    final progressText = content.progressText;
    final hasProgress = progress != null || progressText != null;
    final labelClearance = hasProgress ? 66.0 : 52.0;

    return AnimatedContainer(
      duration: Durations.short4,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: content.isActive ? cs.primary : Colors.transparent,
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CardThumbnail(
              imageUrl: content.media.cover ?? content.media.banner,
              alignment: wide ? const Alignment(0, -0.5) : Alignment.center,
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
                  stops: const [0.32, 0.66, 1],
                  colors: [
                    Colors.transparent,
                    cs.scrim.withValues(alpha: UiAlpha.medium),
                    cs.scrim.withValues(alpha: UiAlpha.strong),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              bottom: labelClearance,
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
            Positioned(
              left: 10,
              right: 10,
              bottom: 9,
              child: _buildLabel(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(ThemeData theme) {
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(content.isWideMode ? 2 : 1),
    ].join(' · ');
    final rating = content.rating;
    final progress = content.progress;
    final progressText = content.progressText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          content.media.title.getPreferedTitle,
          maxLines: content.isWideMode ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontSize: content.isWideMode ? 16 : 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            height: 1.12,
          ),
        ),
        if (details.isNotEmpty || rating != null) ...[
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ),
              if (rating != null)
                Text(
                  '★ $rating',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 10,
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
            height: 2,
            color: Colors.white,
          ),
        ],
      ],
    );
  }
}
