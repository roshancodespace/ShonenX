import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({super.key, required this.content});

  final CardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness * 1.65);
    final wide = content.isWideMode;
    final rating = content.rating;
    final label = content.artworkLabel;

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
            color: cs.shadow.withValues(alpha: UiAlpha.subtle),
            offset: const Offset(0, 4),
            blurRadius: UiBlur.glowWide,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: LiquidGlassView(
          pixelRatio: 0.75,
          refreshRate: LiquidGlassRefreshRate.low,
          backgroundWidget: Stack(
            fit: StackFit.expand,
            children: [
              CardThumbnail(
                imageUrl: wide
                    ? content.landscapeArtwork
                    : content.media.cover ?? content.media.banner,
                width: content.width,
                height: content.height,
                alignment: wide
                    ? const Alignment(-0.25, -0.25)
                    : Alignment.center,
                borderRadius: BorderRadius.zero,
                heroTag: content.heroTag,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: wide ? Alignment.centerLeft : Alignment.topCenter,
                    end: wide ? Alignment.centerRight : Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      cs.scrim.withValues(alpha: UiAlpha.outline),
                      cs.scrim.withValues(alpha: UiAlpha.scrim),
                    ],
                    stops: const [0.25, 0.55, 1],
                  ),
                ),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              LiquidGlassBlender(
                smoothness: 24,
                style: _material(cs),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (wide)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: UiSpace.sm,
                          ),
                          child: SizedBox(
                            width: content.width * 0.56,
                            child: _buildLenses(theme, rating, label),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        left: UiSpace.sm,
                        right: UiSpace.sm,
                        bottom: UiSpace.sm,
                        child: _buildLenses(theme, rating, label),
                      ),
                  ],
                ),
              ),
              Positioned.fill(
                right: wide ? content.width * 0.56 + UiSpace.sm : 0,
                bottom: wide ? 0 : (content.progressLabel == null ? 88 : 102),
                child: Stack(
                  children: [
                    CardCornerBadges(
                      topLeft:
                          content.topLeftBadge ??
                          (rating == null ? null : cardFormatBadge(label)),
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
      ),
    );
  }

  LiquidGlassStyle _material(ColorScheme colors) {
    return LiquidGlassStyle(
      specular: const LiquidGlassLight.specular(
        thickness: 4.5,
        sharpness: 0.7,
        angle: 42,
        spread: 0.85,
        intensity: 1.2,
      ),
      glow: const LiquidGlassLight.glow(
        thickness: 7,
        angle: 142,
        spread: 0.6,
        intensity: 0.5,
      ),
      refractionIndex: 1.14,
      refractionWidth: 18,
      magnification: 1.06,
      dispersion: 1.5,
      blur: 1.1,
      saturation: 1.18,
      color: colors.scrim.withValues(alpha: UiAlpha.outline),
    );
  }

  Widget _buildLenses(ThemeData theme, String? rating, String? label) {
    final wide = content.isWideMode;
    final bubbleText = rating != null
        ? '★ $rating'
        : content.topLeftBadge == null
        ? label?.toUpperCase()
        : null;
    final bubbleWidth = bubbleText == null || bubbleText.isEmpty ? 24.0 : 50.0;
    const bubbleHeight = 28.0;
    final gap = content.isActive ? -2.0 : 7.0;

    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        LiquidGlassLens(
          style: const LiquidGlassStyle(
            shape: LiquidGlassShape.squircle(cornerRadius: UiSpace.lg),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UiSpace.md,
              vertical: UiSpace.sm,
            ),
            child: _buildCaption(theme),
          ),
        ),
        AnimatedPositioned(
          duration: Durations.short4,
          curve: Curves.easeOutCubic,
          top: wide ? UiSpace.sm : -bubbleHeight - gap,
          left: wide ? -bubbleWidth - gap : null,
          right: wide ? null : UiSpace.sm,
          width: bubbleWidth,
          height: bubbleHeight,
          child: IgnorePointer(
            child: LiquidGlassLens(
              style: const LiquidGlassStyle(
                shape: LiquidGlassShape.roundedRectangle(
                  cornerRadius: bubbleHeight / 2,
                ),
              ),
              child: Center(
                child: bubbleText == null || bubbleText.isEmpty
                    ? null
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: UiSpace.xs,
                        ),
                        child: Text(
                          bubbleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            shadows: _textShadow,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static const _textShadow = [
    Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(0, 1)),
  ];

  Widget _buildCaption(ThemeData theme) {
    final details = [
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(2),
    ].join(' · ');
    final progress = content.progress;
    final progressText = content.progressText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          content.media.title.getPreferedTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            height: 1.1,
            shadows: _textShadow,
          ),
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: UiSpace.xs),
          Text(
            details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              shadows: _textShadow,
            ),
          ),
        ],
        if (progress != null || progressText != null) ...[
          const SizedBox(height: UiSpace.xs),
          CardProgress(
            value: progress,
            label: progressText,
            color: Colors.white,
            height: 2,
          ),
        ],
      ],
    );
  }
}
