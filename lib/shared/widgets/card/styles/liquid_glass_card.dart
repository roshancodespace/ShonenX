import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import '../components/card_content.dart';
import '../components/card_metadata.dart';

class LiquidGlassCard extends StatelessWidget {
  final CardContent content;

  const LiquidGlassCard({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (content.isWideMode) {
      return _buildWide(theme);
    }
    return _buildPortrait(theme);
  }

  Widget _frame({
    required ThemeData theme,
    required double radius,
    required Widget child,
  }) {
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final active = content.isActive;

    return AnimatedContainer(
      duration: Durations.short4,
      curve: Curves.easeOutCubic,
      width: content.width,
      height: content.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: active ? cs.primary : Colors.transparent,
          width: 2.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: [
          BoxShadow(
            color: active
                ? cs.primary.withValues(alpha: 0.34)
                : Colors.black.withValues(alpha: isDark ? 0.32 : 0.14),
            blurRadius: active ? 24 : 18,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }

  LiquidGlassStyle _lensStyle(ThemeData theme, double cornerRadius) {
    final isDark = theme.brightness == Brightness.dark;

    return LiquidGlassStyle(
      shape: LiquidGlassShape.continuousRoundedRectangle(
        cornerRadius: cornerRadius,
      ),
      specular: const LiquidGlassLight.specular(
        thickness: 4.5,
        sharpness: 0.6,
        angle: 39,
        spread: 0.9,
        intensity: 1.15,
      ),
      glow: LiquidGlassLight.glow(
        thickness: 9,
        angle: 129,
        spread: 0.55,
        intensity: isDark ? 0.55 : 0.4,
      ),
      refractionIndex: 1.07,
      refractionWidth: 24,
      magnification: 1.04,
      dispersion: 1.25,
      blur: 2.2,
      saturation: 1.4,
      color: isDark
          ? Colors.black.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.18),
    );
  }

  Widget _buildPortrait(ThemeData theme) {
    final radius = GlobalUI.uiRoundness;
    const inset = 7.0;
    final panelRadius = (radius - inset).clamp(12.0, 999.0);

    return _frame(
      theme: theme,
      radius: radius,
      child: LiquidGlassView(
        pixelRatio: 0.75,
        realTimeCapture: true,
        refreshRate: LiquidGlassRefreshRate.low,
        regionCapture: true,
        backgroundWidget: Stack(
          fit: StackFit.expand,
          children: [
            CardMediaStack(
              content: content,
              styleName: 'liquid_glass',
              thumbWidth: content.width,
              thumbHeight: content.height,
              radiusOverride: 0,
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.55, 1.0],
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.25),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: LiquidGlassLite(
                  shape: LiquidGlassShape.continuousRoundedRectangle(
                    cornerRadius: radius,
                  ),
                  blur: 0,
                  borderAlpha: 0.75,
                  specular: const LiquidGlassLight.specular(
                    thickness: 4.0,
                    angle: 39,
                    spread: 0.9,
                    intensity: 1.0,
                  ),
                ),
              ),
            ),
            Positioned(
              left: inset,
              right: inset,
              bottom: inset,
              child: LiquidGlassLens(
                style: _lensStyle(theme, panelRadius),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        content.media.title.getPreferedTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                          color: Colors.white,
                          height: 1.2,
                          shadows: const [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 6,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      if (content.resolvedSubtitle != null) ...[
                        const SizedBox(height: 4),
                        PortraitMetadataRow(
                          media: content.media,
                          showRatings: content.showRatings,
                          showYear: content.showYear,
                          showGenres: content.showGenres,
                          subtitle: content.subtitle,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWide(ThemeData theme) {
    final radius = GlobalUI.uiRoundness;
    const inset = 6.0;
    final thumbRadius = (radius - inset).clamp(8.0, 999.0);
    final thumbW = content.width * 0.42;

    return _frame(
      theme: theme,
      radius: radius,
      child: LiquidGlassView(
        pixelRatio: 0.75,
        realTimeCapture: true,
        refreshRate: LiquidGlassRefreshRate.low,
        backgroundWidget: Opacity(
          opacity: 0.55,
          child: CardMediaStack(
            content: content,
            styleName: 'liquid_glass_wide_bg',
            thumbWidth: content.width,
            thumbHeight: content.height,
            radiusOverride: 0,
          ),
        ),
        child: LiquidGlassLens(
          style: _lensStyle(theme, radius),
          child: Padding(
            padding: const EdgeInsets.all(inset),
            child: Row(
              children: [
                CardMediaStack(
                  content: content,
                  styleName: 'liquid_glass_wide',
                  thumbWidth: thumbW,
                  thumbHeight: content.height - inset * 2,
                  radiusOverride: thumbRadius,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: WideMetadataColumn(
                      media: content.media,
                      showRatings: content.showRatings,
                      showYear: content.showYear,
                      showGenres: content.showGenres,
                      subtitle: content.subtitle,
                      height: content.height - 20,
                      progress: content.progress,
                      progressText: content.progressText,
                      topRightBadge: content.topRightBadge,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
