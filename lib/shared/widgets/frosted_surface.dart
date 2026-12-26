import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/cached_blurred_image.dart';
import 'package:shonenx/shared/widgets/static_noise_overlay.dart';

/// Shared frosted-glass grain and diagonal sheen overlay.
///
/// Can be layered either on top of a [CachedBlurredImage] (no live GPU blur)
/// or inside a live `BackdropFilter` (such as `ShellIsland`).
class FrostedSheenOverlay extends StatelessWidget {
  const FrostedSheenOverlay({
    super.key,
    this.noiseOpacity = 0.045,
    this.darkTopLeftAlpha = 0.14,
    this.lightTopLeftAlpha = 0.36,
    this.darkBottomRightAlpha = 0.04,
    this.lightBottomRightAlpha = 0.14,
    this.midStop = 0.48,
  });

  final double noiseOpacity;
  final double darkTopLeftAlpha;
  final double lightTopLeftAlpha;
  final double darkBottomRightAlpha;
  final double lightBottomRightAlpha;
  final double midStop;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (noiseOpacity > 0)
            StaticNoiseOverlay(color: Colors.white, opacity: noiseOpacity),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(
                    alpha: dark ? darkTopLeftAlpha : lightTopLeftAlpha,
                  ),
                  Colors.transparent,
                  Colors.white.withValues(
                    alpha: dark ? darkBottomRightAlpha : lightBottomRightAlpha,
                  ),
                ],
                stops: [0.0, midStop, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable frosted background backed by a [CachedBlurredImage] rather than a
/// live `ImageFiltered` or `BackdropFilter`.
class FrostedImageBackdrop extends StatelessWidget {
  const FrostedImageBackdrop({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.sigma = 24.0,
    this.cacheWidth = 96,
    this.referenceWidth,
    this.darkTintAlpha = 0.56,
    this.lightTintAlpha = 0.66,
    this.noiseOpacity = 0.045,
    this.tintColor,
    this.alignment = Alignment.center,
    this.fit = BoxFit.cover,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final double sigma;
  final int cacheWidth;
  final double? referenceWidth;
  final double darkTintAlpha;
  final double lightTintAlpha;
  final double noiseOpacity;
  final Color? tintColor;
  final Alignment alignment;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final tint = (tintColor ?? cs.surface).withValues(
      alpha: dark ? darkTintAlpha : lightTintAlpha,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        CachedBlurredImage(
          imageUrl: imageUrl,
          width: width,
          height: height,
          sigma: sigma,
          cacheWidth: cacheWidth,
          referenceWidth: referenceWidth ?? width,
          alignment: alignment,
          fit: fit,
          fallback: DecoratedBox(
            decoration: BoxDecoration(color: cs.surfaceContainerHighest),
          ),
        ),
        DecoratedBox(decoration: BoxDecoration(color: tint)),
        FrostedSheenOverlay(noiseOpacity: noiseOpacity),
      ],
    );
  }
}
