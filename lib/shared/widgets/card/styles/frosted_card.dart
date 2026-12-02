import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import '../components/card_content.dart';
import '../components/card_metadata.dart';

class FrostedCard extends StatelessWidget {
  final CardContent content;

  const FrostedCard({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = _GlassPalette.of(theme);
    if (content.isWideMode) {
      return _buildWide(theme, glass);
    }
    return _buildPortrait(theme, glass);
  }

  Widget _frame({
    required ThemeData theme,
    required _GlassPalette glass,
    required double radius,
    required double shadowScale,
    required Widget child,
  }) {
    final cs = theme.colorScheme;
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
                ? cs.primary.withValues(alpha: 0.34 * shadowScale)
                : glass.shadow.withValues(alpha: glass.shadow.a * shadowScale),
            blurRadius: active ? 24 : 18,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: _GlassRim(
          radius: radius,
          strokeWidth: 1.2,
          colors: glass.rim,
          child: child,
        ),
      ),
    );
  }

  Widget _buildPortrait(ThemeData theme, _GlassPalette glass) {
    final cs = theme.colorScheme;
    final radius = GlobalUI.uiRoundness;
    const inset = 6.0;
    final innerRadius = (radius - inset).clamp(8.0, 999.0);

    return _frame(
      theme: theme,
      glass: glass,
      radius: radius,
      shadowScale: 1.0,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred full-bleed cover behind the frosted glass shell
          ImageFiltered(
            imageFilter: _glassFilter(sigma: 18, saturation: 1.35),
            child: CardMediaStack(
              content: content,
              styleName: 'frosted_bg',
              thumbWidth: content.width,
              thumbHeight: content.height,
              radiusOverride: 0,
            ),
          ),
          // Frosted glass tint & sheen across the entire card frame
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [glass.tintStart, glass.tintEnd],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.85, -1.05),
                    radius: 1.2,
                    colors: [glass.sheen, Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          // Crisp poster inset inside the frosted glass frame
          Padding(
            padding: const EdgeInsets.all(inset),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(innerRadius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CardMediaStack(
                    content: content,
                    styleName: 'frosted',
                    thumbWidth: content.width - inset * 2,
                    thumbHeight: content.height - inset * 2,
                    radiusOverride: 0,
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.48, 1.0],
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.36),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 5,
                    right: 5,
                    bottom: 5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        (innerRadius - 5).clamp(6.0, 999.0),
                      ),
                      child: BackdropFilter(
                        filter: _glassFilter(sigma: 16, saturation: 1.4),
                        child: _GlassRim(
                          radius: (innerRadius - 5).clamp(6.0, 999.0),
                          strokeWidth: 1.0,
                          colors: glass.rim,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [glass.tintStart, glass.tintEnd],
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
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
                                      color: cs.onSurface,
                                      height: 1.2,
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
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWide(ThemeData theme, _GlassPalette glass) {
    final radius = GlobalUI.uiRoundness;
    const inset = 6.0;
    final thumbRadius = (radius - inset).clamp(8.0, 999.0);
    final thumbW = content.width * 0.42;

    return _frame(
      theme: theme,
      glass: glass,
      radius: radius,
      shadowScale: 0.5,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.45,
            child: ImageFiltered(
              imageFilter: _glassFilter(sigma: 22, saturation: 1.45),
              child: CardMediaStack(
                content: content,
                styleName: 'frosted_wide_bg',
                thumbWidth: content.width,
                thumbHeight: content.height,
                radiusOverride: 0,
              ),
            ),
          ),
          BackdropFilter(
            filter: _glassFilter(sigma: 20, saturation: 1.45),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [glass.tintStart, glass.tintEnd],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.95, -1.15),
                            radius: 1.25,
                            colors: [glass.sheen, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(inset),
                    child: Row(
                      children: [
                        CardMediaStack(
                          content: content,
                          styleName: 'frosted_wide',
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

ImageFilter _glassFilter({required double sigma, required double saturation}) {
  const lr = 0.2126;
  const lg = 0.7152;
  const lb = 0.0722;
  final inv = 1 - saturation;

  return ImageFilter.compose(
    outer: ColorFilter.matrix(<double>[
      lr * inv + saturation,
      lg * inv,
      lb * inv,
      0,
      0,
      lr * inv,
      lg * inv + saturation,
      lb * inv,
      0,
      0,
      lr * inv,
      lg * inv,
      lb * inv + saturation,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
    inner: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  );
}

class _GlassPalette {
  final Color tintStart;
  final Color tintEnd;
  final Color sheen;
  final Color shadow;
  final List<Color> rim;

  const _GlassPalette._({
    required this.tintStart,
    required this.tintEnd,
    required this.sheen,
    required this.shadow,
    required this.rim,
  });

  factory _GlassPalette.of(ThemeData theme) {
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final base = isDark ? cs.surfaceContainerHigh : cs.surface;
    final lifted = Color.alphaBlend(
      Colors.white.withValues(alpha: isDark ? 0.07 : 0.35),
      base,
    );
    final tinted = Color.alphaBlend(
      cs.primary.withValues(alpha: isDark ? 0.08 : 0.05),
      base,
    );
    final edge = isDark ? Colors.white : cs.outlineVariant;

    return _GlassPalette._(
      tintStart: lifted.withValues(alpha: isDark ? 0.62 : 0.70),
      tintEnd: tinted.withValues(alpha: isDark ? 0.42 : 0.48),
      sheen: Colors.white.withValues(alpha: isDark ? 0.10 : 0.50),
      shadow: Colors.black.withValues(alpha: isDark ? 0.34 : 0.14),
      rim: [
        Colors.white.withValues(alpha: isDark ? 0.42 : 0.95),
        Colors.white.withValues(alpha: isDark ? 0.07 : 0.20),
        edge.withValues(alpha: isDark ? 0.05 : 0.28),
        edge.withValues(alpha: isDark ? 0.24 : 0.55),
      ],
    );
  }
}

class _GlassRim extends StatelessWidget {
  final double radius;
  final double strokeWidth;
  final List<Color> colors;
  final Widget child;

  const _GlassRim({
    required this.radius,
    required this.strokeWidth,
    required this.colors,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _RimPainter(
        radius: radius,
        strokeWidth: strokeWidth,
        colors: colors,
      ),
      child: child,
    );
  }
}

class _RimPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final List<Color> colors;

  const _RimPainter({
    required this.radius,
    required this.strokeWidth,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular((radius - strokeWidth / 2).clamp(0.0, 999.0)),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.35, 0.65, 1.0],
        colors: colors,
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.colors != colors;
}
