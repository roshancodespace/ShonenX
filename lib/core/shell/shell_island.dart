import 'dart:math' as math;

import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/shared/widgets/static_noise_overlay.dart';

class ShellIsland extends StatelessWidget {
  final Widget child;
  final ShellTheme theme;
  final ShellLayoutMode layoutMode;
  final ShellEdge edge;
  final double hugCurveRadius;
  final double? cornerRadiusOverride;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  const ShellIsland({
    super.key,
    required this.child,
    required this.theme,
    required this.layoutMode,
    required this.edge,
    this.hugCurveRadius = 18.0,
    this.cornerRadiusOverride,
    this.minHeight = 48.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    Widget inner = Padding(padding: padding, child: child);
    if (edge.isHorizontal && layoutMode != ShellLayoutMode.docked) {
      inner = ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Center(widthFactor: 1.0, heightFactor: 1.0, child: inner),
      );
    }

    if (layoutMode == ShellLayoutMode.docked) return inner;

    if (layoutMode == ShellLayoutMode.hug) {
      final ear = hugCurveRadius;
      final pad = edge.isHorizontal
          ? EdgeInsets.symmetric(horizontal: ear)
          : EdgeInsets.symmetric(vertical: ear);

      return CustomPaint(
        painter: _HugIslandPainter(
          color: theme.barColor,
          edge: edge,
          radius: ear,
        ),
        child: Padding(padding: pad, child: inner),
      );
    }

    final outerR = cornerRadiusOverride ?? theme.outerRadius;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (theme.useLiquidGlass) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(outerR),
          border: theme.border,
          boxShadow: theme.shadow,
        ),
        child: LiquidGlassLens(
          style: LiquidGlassStyle(
            shape: LiquidGlassShape.continuousRoundedRectangle(
              cornerRadius: outerR,
            ),
            specular: LiquidGlassLight.specular(
              thickness: isDark ? 4.5 : 2.8,
              sharpness: 0.55,
              angle: 39,
              spread: 0.85,
              intensity: isDark ? 1.0 : 0.45,
            ),
            glow: LiquidGlassLight.glow(
              thickness: isDark ? 8 : 5,
              angle: 129,
              spread: 0.5,
              intensity: isDark ? 0.45 : 0.16,
            ),
            refractionIndex: 1.03,
            refractionWidth: isDark ? 20 : 14,
            blur: isDark ? 4 : 10,
            saturation: isDark ? 1.3 : 1.15,
            color: theme.barColor,
          ),
          child: inner,
        ),
      );
    }

    final radius = BorderRadius.circular(outerR);
    return theme.wrapBlur(
      radius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.barColor,
          borderRadius: radius,
          border: theme.border,
          boxShadow: theme.shadow,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: theme.useFrostedSheen
              ? Stack(
                  fit: StackFit.passthrough,
                  children: [
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: StaticNoiseOverlay(
                          color: Colors.white,
                          opacity: 0.04,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(
                                  alpha: isDark ? 0.11 : 0.34,
                                ),
                                Colors.transparent,
                                Colors.white.withValues(
                                  alpha: isDark ? 0.03 : 0.12,
                                ),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                    inner,
                  ],
                )
              : inner,
        ),
      ),
    );
  }
}

class _HugIslandPainter extends CustomPainter {
  final Color color;
  final ShellEdge edge;
  final double radius;

  const _HugIslandPainter({
    required this.color,
    required this.edge,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (edge == ShellEdge.auto) return;

    final w = size.width;
    final h = size.height;
    final length = edge.isHorizontal ? w : h;
    final depth = edge.isHorizontal ? h : w;

    final r = radius.clamp(2.0, depth * 0.5);
    final ear = radius.clamp(2.0, length * 0.25);

    final path = Path()
      ..moveTo(0, 0)
      ..arcToPoint(
        Offset(ear, ear.clamp(0.0, depth)),
        radius: Radius.circular(ear),
        clockwise: true,
      )
      ..lineTo(ear, depth - r)
      ..arcToPoint(
        Offset(ear + r, depth),
        radius: Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(length - ear - r, depth)
      ..arcToPoint(
        Offset(length - ear, depth - r),
        radius: Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(length - ear, ear.clamp(0.0, depth))
      ..arcToPoint(
        Offset(length, 0),
        radius: Radius.circular(ear),
        clockwise: true,
      )
      ..close();

    canvas.save();
    switch (edge) {
      case ShellEdge.top:
      case ShellEdge.auto:
        break;
      case ShellEdge.bottom:
        canvas.translate(w, h);
        canvas.rotate(math.pi);
      case ShellEdge.left:
        canvas.translate(0, h);
        canvas.rotate(-math.pi / 2);
      case ShellEdge.right:
        canvas.translate(w, 0);
        canvas.rotate(math.pi / 2);
    }
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HugIslandPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.edge != edge ||
      oldDelegate.radius != radius;
}
