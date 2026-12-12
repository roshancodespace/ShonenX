import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_metadata.dart';
import '../parts/card_thumbnail.dart';

class NeonCard extends StatelessWidget {
  const NeonCard({super.key, required this.content});

  final CardContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final radius = (GlobalUI.uiRoundness + UiRadius.sm).clamp(4.0, 18.0);
    final borderRadius = BorderRadius.circular(radius);
    final active = content.isActive;

    return AnimatedContainer(
      duration: Durations.short4,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: borderRadius,
        border: Border.all(
          color: active ? cs.primary : cs.outlineVariant,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withValues(
              alpha: active ? UiAlpha.glowBorder : UiAlpha.chip,
            ),
            blurRadius: active ? UiBlur.glowWide : UiBlur.soft,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (content.isWideMode)
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: content.width * 0.44,
                    child: _buildArtwork(cs),
                  ),
                  Expanded(child: _buildPanel(theme)),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildArtwork(cs)),
                  _buildPanel(theme),
                ],
              ),
            IgnorePointer(
              child: CustomPaint(
                painter: _NeonCorners(
                  primary: cs.primary,
                  tertiary: cs.tertiary,
                  radius: radius,
                  active: active,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtwork(ColorScheme cs) {
    final rating = content.isWideMode ? null : content.rating;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          CardThumbnail(
            imageUrl: content.media.cover ?? content.media.banner,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            borderRadius: BorderRadius.zero,
            heroTag: content.heroTag,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  cs.scrim.withValues(alpha: UiAlpha.chip),
                  Colors.transparent,
                  cs.scrim.withValues(alpha: UiAlpha.border),
                ],
              ),
            ),
          ),
          CardCornerBadges(
            topLeft:
                content.topLeftBadge ??
                cardFormatBadge(content.artworkLabel, radius: 3),
            topRight:
                content.topRightBadge ??
                (rating == null
                    ? null
                    : CardRatingBadge(
                        rating,
                        iconColor: cs.primary,
                        textColor: cs.primary,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: cs.primary.withValues(alpha: UiAlpha.border),
                          ),
                        ),
                      )),
            bottomLeft: content.bottomLeftBadge,
            bottomRight: content.bottomRightBadge,
          ),
        ],
      ),
    );
  }

  Widget _buildPanel(ThemeData theme) {
    final cs = theme.colorScheme;
    final rating = content.isWideMode ? content.rating : null;
    final details = [
      if (rating != null) '★ $rating',
      ?content.customSubtitle,
      ?content.year,
      ?content.status,
      ...content.genres.take(2),
    ].join('  /  ');
    final progress = content.progress;
    final progressText = content.progressText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UiSpace.md,
        vertical: UiSpace.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.surfaceContainerLow,
            Color.alphaBlend(
              cs.tertiary.withValues(alpha: UiAlpha.chip),
              cs.surfaceContainerHigh,
            ),
          ],
        ),
      ),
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
              fontSize: content.isWideMode ? 16 : 14,
              color: cs.onSurface,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.35,
              height: 1.08,
            ),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              details,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontFamily: 'monospace',
                fontSize: 10,
                height: 1.12,
              ),
            ),
          ],
          if (progress != null || progressText != null) ...[
            const SizedBox(height: 5),
            CardProgress(
              value: progress,
              label: progressText,
              color: cs.primary,
              height: 2,
            ),
          ],
        ],
      ),
    );
  }
}

class _NeonCorners extends CustomPainter {
  const _NeonCorners({
    required this.primary,
    required this.tertiary,
    required this.radius,
    required this.active,
  });

  final Color primary;
  final Color tertiary;
  final double radius;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 2.0;
    final corner = radius - inset;
    final width = size.width * 0.32;
    final height = size.height * 0.27;
    final end = Offset(inset + width, inset);
    final start = Offset(inset, inset + height);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(inset, inset + corner)
      ..quadraticBezierTo(inset, inset, inset + corner, inset)
      ..lineTo(end.dx, end.dy);

    _paintCorner(canvas, path, start, end, primary);
    canvas.save();
    canvas.translate(size.width, size.height);
    canvas.rotate(math.pi);
    _paintCorner(canvas, path, start, end, tertiary);
    canvas.restore();
  }

  void _paintCorner(
    Canvas canvas,
    Path path,
    Offset start,
    Offset end,
    Color color,
  ) {
    final light = color.withValues(
      alpha: active ? UiAlpha.strong : UiAlpha.solidSoft,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = active ? 4 : 3
      ..color = color.withValues(
        alpha: active ? UiAlpha.glowBorder : UiAlpha.subtle,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawPath(path, paint);
    paint
      ..maskFilter = null
      ..color = Colors.white
      ..strokeWidth = active ? 1.8 : 1.25
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [light.withValues(alpha: 0), light, light.withValues(alpha: 0)],
        stops: const [0, 0.54, 1],
      ).createShader(Rect.fromPoints(start, end));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_NeonCorners oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.tertiary != tertiary ||
      oldDelegate.radius != radius ||
      oldDelegate.active != active;
}
