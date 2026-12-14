import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

class CardThumbnail extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final Alignment alignment;
  final bool isActive;
  final double? progress;
  final String? heroTag;

  const CardThumbnail({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.alignment = Alignment.center,
    this.isActive = false,
    this.progress,
    this.heroTag,
  });

  static BorderRadius _insetBorderRadius(BorderRadius br, double inset) {
    Radius insetCorner(Radius r) => r.x <= 0
        ? Radius.zero
        : Radius.circular((r.x - inset).clamp(0.0, 999.0));

    return BorderRadius.only(
      topLeft: insetCorner(br.topLeft),
      topRight: insetCorner(br.topRight),
      bottomLeft: insetCorner(br.bottomLeft),
      bottomRight: insetCorner(br.bottomRight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    if (progress == null) {
      return _buildImage(
        cs,
        dpr: dpr,
        w: width,
        h: height,
        borderRadius: borderRadius,
      );
    }

    final strokeW = isActive ? 3.5 : 2.8;
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(strokeW),
          child: _buildImage(
            cs,
            dpr: dpr,
            w: width == double.maxFinite ? width : width - (strokeW * 2),
            h: height - (strokeW * 2),
            borderRadius: _insetBorderRadius(borderRadius, strokeW),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _ProgressBorderPainter(
              progress: progress!.clamp(0.0, 1.0),
              color: cs.primary,
              trackColor: cs.primary.withValues(alpha: UiAlpha.subtle),
              strokeWidth: strokeW,
              borderRadius: borderRadius,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(
    ColorScheme cs, {
    required double dpr,
    required double w,
    required double h,
    required BorderRadius borderRadius,
  }) {
    final finalW = (w.isFinite && w > 0) ? w : double.infinity;
    final finalH = (h.isFinite && h > 0) ? h : double.infinity;
    final cacheW = (w.isFinite && w > 0)
        ? (w * dpr).round().clamp(1, 1024)
        : null;

    final url = imageUrl;
    if (url != null && url.isNotEmpty) {
      Widget img = SmartImage(
        imageUrl: url.trim(),
        width: finalW,
        height: finalH,
        memCacheWidth: cacheW,
        fit: BoxFit.cover,
        alignment: alignment,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholderFadeInDuration: const Duration(milliseconds: 120),
        placeholder: (_, __) => _buildPlaceholder(cs, finalW, finalH),
        errorWidget: (_, __, ___) => _buildFallback(cs, finalW, finalH),
      );

      if (heroTag != null && heroTag!.isNotEmpty) {
        img = Hero(tag: heroTag!, child: img);
      }
      return ClipRRect(
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: finalW, height: finalH, child: img),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: _buildFallback(cs, finalW, finalH),
    );
  }

  Widget _buildPlaceholder(ColorScheme cs, double w, double h) {
    return Container(
      width: w,
      height: h,
      color: cs.surfaceContainerHighest.withValues(alpha: UiAlpha.placeholder),
    );
  }

  Widget _buildFallback(ColorScheme cs, double w, double h) {
    return Container(
      width: w,
      height: h,
      color: cs.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_rounded,
        color: cs.onSurfaceVariant,
        size: 28,
      ),
    );
  }
}

class _ProgressBorderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;
  final BorderRadius borderRadius;

  _ProgressBorderPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final halfWidth = strokeWidth / 2;
    final insetBr = CardThumbnail._insetBorderRadius(borderRadius, halfWidth);
    final rrect = RRect.fromRectAndCorners(
      Rect.fromLTWH(
        halfWidth,
        halfWidth,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      topLeft: insetBr.topLeft,
      topRight: insetBr.topRight,
      bottomLeft: insetBr.bottomLeft,
      bottomRight: insetBr.bottomRight,
    );

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawRRect(rrect, trackPaint);

    if (progress > 0.0) {
      final path = Path()..addRRect(rrect);
      for (final metric in path.computeMetrics()) {
        final extractLength = metric.length * progress.clamp(0.0, 1.0);
        final subPath = metric.extractPath(0.0, extractLength);

        final progressPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

        canvas.drawPath(subPath, progressPaint);
        break;
      }
    }
  }

  @override
  bool shouldRepaint(_ProgressBorderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}
