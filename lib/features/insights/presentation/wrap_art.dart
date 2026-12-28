import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../insights_summary.dart';
import 'insights_visuals.dart';
import 'wrap_timeline.dart';

typedef WrapPalette = ({Color background, Color foreground, Color accent});

WrapPalette wrapPalette(ColorScheme cs, WrapScene scene) => switch (scene) {
  WrapScene.opening ||
  WrapScene.constellation ||
  WrapScene.closing ||
  WrapScene.finale => (
    background: const Color(0xff101016),
    foreground: const Color(0xfff4f0eb),
    accent: cs.brightness == Brightness.dark ? cs.primary : cs.primaryContainer,
  ),
  WrapScene.time => (
    background: cs.primaryContainer,
    foreground: cs.onPrimaryContainer,
    accent: cs.primary,
  ),
  WrapScene.mix => (
    background: cs.tertiaryContainer,
    foreground: cs.onTertiaryContainer,
    accent: cs.tertiary,
  ),
  WrapScene.favourites => (
    background: cs.surface,
    foreground: cs.onSurface,
    accent: cs.primary,
  ),
  WrapScene.rhythm => (
    background: cs.secondaryContainer,
    foreground: cs.onSecondaryContainer,
    accent: cs.secondary,
  ),
  WrapScene.genres => (
    background: cs.surface,
    foreground: cs.onSurface,
    accent: cs.tertiary,
  ),
};

double wrapEase(double t) => Curves.easeInOutCubic.transform(t.clamp(0.0, 1.0));
double _lerp(double a, double b, double t) => a + (b - a) * t;

typedef _Orbit = ({
  double x,
  double y,
  double radius,
  double strength,
  double tilt,
});

_Orbit _orbit(WrapScene scene) => switch (scene) {
  WrapScene.opening => (x: .5, y: .51, radius: .22, strength: 1.0, tilt: -.34),
  WrapScene.time => (x: .5, y: .48, radius: .32, strength: .13, tilt: -.24),
  WrapScene.mix => (x: .73, y: .26, radius: .21, strength: .1, tilt: -.32),
  WrapScene.favourites => (
    x: .5,
    y: .45,
    radius: .21,
    strength: .17,
    tilt: -.42,
  ),
  WrapScene.rhythm => (x: .5, y: .45, radius: .2, strength: .08, tilt: -.3),
  WrapScene.genres => (x: .88, y: .64, radius: .27, strength: .12, tilt: -.5),
  WrapScene.constellation => (
    x: .5,
    y: .5,
    radius: .17,
    strength: .75,
    tilt: -.24,
  ),
  WrapScene.closing => (x: .5, y: .53, radius: .245, strength: 1.0, tilt: -.36),
  WrapScene.finale => (x: .5, y: .46, radius: .24, strength: .38, tilt: -.42),
};

typedef _Particle = ({
  double angle,
  double radius,
  double speed,
  double height,
  int band,
});

class WrapBlackHolePainter extends CustomPainter {
  WrapBlackHolePainter({required this.timeline, required this.colors})
    : super(repaint: timeline);

  final WrapTimeline timeline;
  final ColorScheme colors;

  static final List<_Particle> _particles = (() {
    final random = math.Random(72);
    return List.generate(
      760,
      (_) => (
        angle: random.nextDouble() * math.pi * 2,
        radius: .94 + math.pow(random.nextDouble(), 1.7).toDouble() * 1.38,
        speed: .13 + random.nextDouble() * .19,
        height: (random.nextDouble() - .5) * .12,
        band: random.nextInt(4),
      ),
    );
  })();
  static final _stars = (() {
    final random = math.Random(93);
    return List.generate(
      120,
      (_) => (
        x: random.nextDouble(),
        y: random.nextDouble(),
        phase: random.nextDouble() * math.pi * 2,
        brightness: random.nextDouble(),
      ),
    );
  })();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = wrapEase(timeline.transition);
    final from = _orbit(timeline.previous);
    final to = _orbit(timeline.scene);
    final previous = wrapPalette(colors, timeline.previous);
    final current = wrapPalette(colors, timeline.scene);
    final accent = Color.lerp(previous.accent, current.accent, t)!;
    final initial = timeline.index == 0 && timeline.previousIndex == 0;
    final strength = _lerp(from.strength, to.strength, t) * (initial ? t : 1);
    final center = Offset(
      size.width * _lerp(from.x, to.x, t),
      size.height * _lerp(from.y, to.y, t),
    );
    final radius =
        size.shortestSide *
        _lerp(from.radius, to.radius, t) *
        (initial ? _lerp(.5, 1, t) : 1);
    final tilt = _lerp(from.tilt, to.tilt, t);
    final phase = timeline.phase;
    final pixel = math.max(1.25, size.shortestSide / 190);
    final hot = Color.lerp(accent, const Color(0xffffe8bc), .62)!;
    final cool = Color.lerp(accent, const Color(0xff8b7ccc), .35)!;
    final dark = Color.lerp(previous.background, current.background, t)!;
    final shadow = Color.lerp(dark, const Color(0xff08090e), strength)!;

    Offset snap(Offset p) =>
        Offset((p.dx / pixel).round() * pixel, (p.dy / pixel).round() * pixel);

    final glow = Rect.fromCircle(center: center, radius: radius * 2.6);
    canvas.drawRect(
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: strength * .17),
            cool.withValues(alpha: strength * .09),
            accent.withValues(alpha: 0),
          ],
          stops: const [0, .55, 1],
        ).createShader(glow),
    );

    final stars = Paint()..isAntiAlias = false;
    for (final star in _stars) {
      final scintillation = .7 + .3 * math.sin(star.phase + phase * .53);
      stars.color = hot.withValues(
        alpha: strength * star.brightness * scintillation * .47,
      );
      final p = snap(Offset(size.width * star.x, size.height * star.y));
      canvas.drawRect(Rect.fromLTWH(p.dx, p.dy, pixel, pixel), stars);
    }

    final cos = math.cos(tilt);
    final sin = math.sin(tilt);
    Offset project(double angle, double ring, double height) {
      final x = math.cos(angle) * radius * ring;
      final sy = math.sin(angle);
      final lens = math.pow(math.max(0, 1.65 - ring), 2).toDouble();
      final y = sy * radius * ring * .32 - (sy < 0 ? lens * radius * .37 : 0);
      return snap(
        center + Offset(x * cos - y * sin, x * sin + y * cos + height * radius),
      );
    }

    void disk(bool foreground) {
      final groups = List.generate(4, (_) => <Offset>[]);
      for (final particle in _particles) {
        final angle = particle.angle + phase * particle.speed / particle.radius;
        if ((math.sin(angle) >= 0) != foreground) continue;
        groups[particle.band].add(
          project(angle, particle.radius, particle.height),
        );
      }
      for (var ring = 0; ring < 5; ring++) {
        final r = 1.06 + ring * .18;
        for (var i = 0; i < 150; i++) {
          final angle = i / 150 * math.pi * 2;
          if ((math.sin(angle) >= 0) != foreground) continue;
          final turbulence = math.sin(angle * 17 + phase * .7 + ring * 2);
          if (turbulence < -.65) continue;
          groups[ring < 2 ? 3 : 1].add(project(angle, r, turbulence * .016));
        }
      }
      for (var arm = 0; arm < 3; arm++) {
        for (var i = 0; i < 145; i++) {
          final r = 1.02 + i / 145 * 1.36;
          final angle = arm * math.pi * 2 / 3 + r * 2.9 + phase * .18;
          if ((math.sin(angle) >= 0) != foreground) continue;
          groups[i < 50 ? 3 : 0].add(
            project(angle, r, .023 * math.sin(i * .8)),
          );
        }
      }
      final palette = [cool, accent, hot, hot];
      for (var i = 0; i < groups.length; i++) {
        canvas.drawPoints(
          ui.PointMode.points,
          groups[i],
          Paint()
            ..strokeWidth = pixel * (i == 3 ? 1.3 : 1)
            ..strokeCap = StrokeCap.square
            ..isAntiAlias = false
            ..color = palette[i].withValues(alpha: strength * (.23 + i * .2)),
        );
      }
    }

    disk(false);
    final horizon = radius * .86;
    final shadowPaint = Paint()
      ..color = shadow
      ..isAntiAlias = false;
    for (var y = -horizon; y <= horizon; y += pixel) {
      final x = math.sqrt(math.max(0, horizon * horizon - y * y));
      final p = snap(center + Offset(-x, y));
      canvas.drawRect(Rect.fromLTWH(p.dx, p.dy, x * 2, pixel), shadowPaint);
    }

    final halo = <Offset>[];
    final outer = <Offset>[];
    for (var i = 0; i < 220; i++) {
      final angle = i / 220 * math.pi * 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      if (math.sin(angle + .65) < .75) {
        halo.add(snap(center + direction * (horizon + pixel)));
      }
      if (math.sin(angle * 5 + phase * .32) > -.2) {
        outer.add(snap(center + direction * (horizon + pixel * 3)));
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      outer,
      Paint()
        ..color = accent.withValues(alpha: strength * .25)
        ..strokeWidth = pixel
        ..strokeCap = StrokeCap.square
        ..isAntiAlias = false,
    );
    canvas.drawPoints(
      ui.PointMode.points,
      halo,
      Paint()
        ..color = hot.withValues(alpha: strength * .74)
        ..strokeWidth = pixel
        ..strokeCap = StrokeCap.square
        ..isAntiAlias = false,
    );
    disk(true);
  }

  @override
  bool shouldRepaint(WrapBlackHolePainter oldDelegate) =>
      oldDelegate.timeline != timeline || oldDelegate.colors != colors;
}

typedef _CoverPose = ({
  double x,
  double y,
  double scale,
  double angle,
  double opacity,
});

const _collapsed = (x: .5, y: .49, scale: .05, angle: 1.2, opacity: 0.0);

_CoverPose _pose(WrapScene scene, int i, int count) {
  final side = i.isOdd ? -1.0 : 1.0;
  final rank = (i + 1) ~/ 2;
  return switch (scene) {
    WrapScene.opening => (
      x: i == 0 ? .5 : .5 + side * (.27 + (rank - 1) * .08),
      y: i == 0 ? .75 : .46 + (rank - 1) * .17,
      scale: i == 0 ? .63 : .52 - (rank - 1) * .06,
      angle: side * (.13 + rank * .1),
      opacity: i == 0 ? .83 : .65,
    ),
    WrapScene.time => (
      x: .5 + (i - (count - 1) / 2) * .14,
      y: .52 + (i.isOdd ? .03 : -.02),
      scale: .58,
      angle: (i - (count - 1) / 2) * .14,
      opacity: .9,
    ),
    WrapScene.mix => (
      x: .5 + (i - (count - 1) / 2) * .15,
      y: .29 + (i.isOdd ? .015 : -.015),
      scale: .48,
      angle: (i - (count - 1) / 2) * .11,
      opacity: .87,
    ),
    WrapScene.favourites => (
      x: i == 0 ? .5 : .5 + side * (.29 + (rank - 1) * .10),
      y: i == 0 ? .46 : .48 + (rank - 1) * .07,
      scale: i == 0 ? 1.64 : .88 - (rank - 1) * .22,
      angle: i == 0 ? -.025 : side * (.14 + rank * .075),
      opacity: rank > 1 ? 0 : 1,
    ),
    WrapScene.rhythm || WrapScene.genres => (
      x: .5 + side * .58,
      y: .45 + (rank - 1) * .12,
      scale: .7,
      angle: side * .3,
      opacity: 0,
    ),
    WrapScene.constellation => (
      x:
          .5 +
          (count == 1
              ? 0
              : math.cos(i * math.pi * 2 / count - math.pi / 2) * .29),
      y:
          .49 +
          (count == 1
              ? 0
              : math.sin(i * math.pi * 2 / count - math.pi / 2) * .18),
      scale: count <= 2 ? .98 : .78,
      angle: i.isOdd ? -.12 : .11,
      opacity: 1,
    ),
    WrapScene.closing || WrapScene.finale => _collapsed,
  };
}

class WrapCoverLayer extends StatefulWidget {
  const WrapCoverLayer({
    super.key,
    required this.timeline,
    required this.titles,
  });
  final WrapTimeline timeline;
  final List<InsightTitle> titles;

  @override
  State<WrapCoverLayer> createState() => _WrapCoverLayerState();
}

class _WrapCoverLayerState extends State<WrapCoverLayer> {
  late final _covers = [
    for (final title in widget.titles.take(6))
      RepaintBoundary(
        child: InsightCover(
          title: title,
          radius: 16,
          fadeInDuration: const Duration(milliseconds: 650),
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (_, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final cardWidth = math.min(width * .33, height * .22);
          final cardHeight = cardWidth * 1.48;
          return AnimatedBuilder(
            animation: widget.timeline,
            builder: (_, _) {
              final motion = widget.timeline;
              final initial = motion.index == 0 && motion.previousIndex == 0;
              final t = wrapEase(initial ? motion.reveal : motion.transition);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = _covers.length - 1; i >= 0; i--)
                    _cover(
                      i,
                      width,
                      height,
                      cardWidth,
                      cardHeight,
                      t,
                      initial
                          ? _collapsed
                          : _pose(motion.previous, i, _covers.length),
                      _pose(motion.scene, i, _covers.length),
                    ),
                ],
              );
            },
          );
        },
      ),
    ),
  );

  Widget _cover(
    int i,
    double width,
    double height,
    double cardWidth,
    double cardHeight,
    double t,
    _CoverPose from,
    _CoverPose to,
  ) {
    final opacity = _lerp(from.opacity, to.opacity, t);
    final float = widget.timeline.reducedMotion
        ? 0.0
        : math.sin(widget.timeline.phase * .8 + i * 1.7) * 3 * opacity;
    var x = _lerp(from.x, to.x, t);
    var y = _lerp(from.y, to.y, t);
    if (widget.timeline.scene == WrapScene.closing) {
      final turn = t * 2.2;
      final dx = from.x - to.x;
      final dy = from.y - to.y;
      x = to.x + (dx * math.cos(turn) - dy * math.sin(turn)) * (1 - t);
      y = to.y + (dx * math.sin(turn) + dy * math.cos(turn)) * (1 - t);
    }
    return Positioned(
      key: ValueKey(i),
      left: x * width - cardWidth / 2,
      top: y * height - cardHeight / 2 + float,
      width: cardWidth,
      height: cardHeight,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: _lerp(from.angle, to.angle, t),
          child: Transform.scale(
            scale: _lerp(from.scale, to.scale, t),
            child: _covers[i],
          ),
        ),
      ),
    );
  }
}

class WrapRhythmPainter extends CustomPainter {
  const WrapRhythmPainter(this.starts, this.color, this.reveal);
  final List<int> starts;
  final Color color;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final max = starts.fold(1, math.max);
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * .36;
    for (var i = 0; i < 4; i++) {
      final angle = -math.pi / 2 + i * math.pi / 2;
      final amount = starts[i] / max;
      final paint = Paint()
        ..color = color.withValues(alpha: .15 + amount * .8)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7 + 21 * amount * reveal;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle + .09,
        (math.pi / 2 - .18) * reveal,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WrapRhythmPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.starts != starts ||
      oldDelegate.reveal != reveal;
}
