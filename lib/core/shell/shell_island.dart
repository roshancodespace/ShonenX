import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';

class ShellIsland extends StatelessWidget {
  final Widget child;
  final ShellTheme theme;
  final ShellLayoutMode layoutMode;
  final ShellEdge edge;
  final double hugCurveRadius;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  const ShellIsland({
    super.key,
    required this.child,
    required this.theme,
    required this.layoutMode,
    required this.edge,
    this.hugCurveRadius = 18.0,
    this.minHeight = 48.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    Widget inner = Padding(padding: padding, child: child);
    if (edge.isHorizontal && layoutMode != ShellLayoutMode.docked) {
      inner = ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Center(widthFactor: 1.0, child: inner),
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

    final radius = BorderRadius.circular(theme.outerRadius);
    return theme.wrapBlur(
      radius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.barColor,
          borderRadius: radius,
          boxShadow: theme.shadow,
        ),
        child: ClipRRect(borderRadius: radius, child: inner),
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
    final w = size.width;
    final h = size.height;
    final r = radius.clamp(2.0, (edge.isHorizontal ? h : w) * 0.5);
    final ear = radius.clamp(2.0, (edge.isHorizontal ? w * 0.25 : h * 0.25));
    final path = Path();

    switch (edge) {
      case ShellEdge.auto:
        return;
      case ShellEdge.top:
        path.moveTo(0, 0);
        path.arcToPoint(
          Offset(ear, ear.clamp(0.0, h)),
          radius: Radius.circular(ear),
          clockwise: true,
        );
        path.lineTo(ear, h - r);
        path.arcToPoint(
          Offset(ear + r, h),
          radius: Radius.circular(r),
          clockwise: false,
        );
        path.lineTo(w - ear - r, h);
        path.arcToPoint(
          Offset(w - ear, h - r),
          radius: Radius.circular(r),
          clockwise: false,
        );
        path.lineTo(w - ear, ear.clamp(0.0, h));
        path.arcToPoint(
          Offset(w, 0),
          radius: Radius.circular(ear),
          clockwise: true,
        );
      case ShellEdge.bottom:
        path.moveTo(0, h);
        path.arcToPoint(
          Offset(ear, (h - ear).clamp(0.0, h)),
          radius: Radius.circular(ear),
          clockwise: false,
        );
        path.lineTo(ear, r);
        path.arcToPoint(
          Offset(ear + r, 0),
          radius: Radius.circular(r),
          clockwise: true,
        );
        path.lineTo(w - ear - r, 0);
        path.arcToPoint(
          Offset(w - ear, r),
          radius: Radius.circular(r),
          clockwise: true,
        );
        path.lineTo(w - ear, (h - ear).clamp(0.0, h));
        path.arcToPoint(
          Offset(w, h),
          radius: Radius.circular(ear),
          clockwise: false,
        );
      case ShellEdge.left:
        path.moveTo(0, 0);
        path.arcToPoint(
          Offset(ear.clamp(0.0, w), ear),
          radius: Radius.circular(ear),
          clockwise: false,
        );
        path.lineTo(w - r, ear);
        path.arcToPoint(
          Offset(w, ear + r),
          radius: Radius.circular(r),
          clockwise: true,
        );
        path.lineTo(w, h - ear - r);
        path.arcToPoint(
          Offset(w - r, h - ear),
          radius: Radius.circular(r),
          clockwise: true,
        );
        path.lineTo(ear.clamp(0.0, w), h - ear);
        path.arcToPoint(
          Offset(0, h),
          radius: Radius.circular(ear),
          clockwise: false,
        );
      case ShellEdge.right:
        path.moveTo(w, 0);
        path.arcToPoint(
          Offset((w - ear).clamp(0.0, w), ear),
          radius: Radius.circular(ear),
          clockwise: true,
        );
        path.lineTo(r, ear);
        path.arcToPoint(
          Offset(0, ear + r),
          radius: Radius.circular(r),
          clockwise: false,
        );
        path.lineTo(0, h - ear - r);
        path.arcToPoint(
          Offset(r, h - ear),
          radius: Radius.circular(r),
          clockwise: false,
        );
        path.lineTo((w - ear).clamp(0.0, w), h - ear);
        path.arcToPoint(
          Offset(w, h),
          radius: Radius.circular(ear),
          clockwise: true,
        );
    }

    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _HugIslandPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.edge != edge ||
      oldDelegate.radius != radius;
}
