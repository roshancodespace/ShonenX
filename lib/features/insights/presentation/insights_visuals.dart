import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

import '../insights_summary.dart';

Color mediaColor(ColorScheme cs, InsightsMedia type) => switch (type) {
  InsightsMedia.anime => cs.primary,
  InsightsMedia.movie => cs.tertiary,
  InsightsMedia.tv => cs.secondary,
  InsightsMedia.manga => Color.lerp(cs.primary, cs.tertiary, .5)!,
  InsightsMedia.novel => Color.lerp(cs.secondary, cs.tertiary, .5)!,
  _ => cs.outline,
};

class InsightCover extends StatelessWidget {
  const InsightCover({
    super.key,
    required this.title,
    this.radius = 16,
    this.fadeInDuration = const Duration(milliseconds: 220),
  });
  final InsightTitle title;
  final double radius;
  final Duration fadeInDuration;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final seed = title.session.title.codeUnits.fold(0, (a, b) => a + b);
    final colors = [
      cs.primaryContainer,
      cs.tertiaryContainer,
      cs.secondaryContainer,
    ];
    final fallback = ColoredBox(
      color: colors[seed % colors.length],
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _CoverArtPainter(
              color: cs.onSurface.withValues(alpha: .18),
              accent: cs.primary.withValues(alpha: .65),
              motif: seed % 5,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(9),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title.session.title,
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: title.session.cover?.isNotEmpty == true
          ? SmartImage(
              imageUrl: title.session.cover,
              width: double.infinity,
              height: double.infinity,
              fadeInDuration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : fadeInDuration,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            )
          : fallback,
    );
  }
}

class _CoverArtPainter extends CustomPainter {
  const _CoverArtPainter({
    required this.color,
    required this.accent,
    required this.motif,
  });
  final Color color;
  final Color accent;
  final int motif;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 150);
    final fill = Paint()..color = color;
    final highlight = Paint()..color = accent;
    final line = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    switch (motif) {
      case 0:
        canvas.drawCircle(const Offset(65, 45), 38, fill);
        canvas.drawCircle(const Offset(39, 54), 20, highlight);
        for (var i = 0; i < 4; i++) {
          canvas.drawCircle(const Offset(65, 45), 25 + i * 6, line);
        }
      case 1:
        for (var i = 0; i < 11; i++) {
          canvas.drawLine(
            Offset(i * 13 - 26, 0),
            Offset(i * 13 + 35, 120),
            line,
          );
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(30, 25, 45, 65),
            const Radius.circular(24),
          ),
          highlight,
        );
      case 2:
        final star = Path();
        for (var i = 0; i < 16; i++) {
          final angle = i * math.pi / 8;
          final radius = i.isEven ? 46.0 : 10.0;
          final point = Offset(
            50 + math.cos(angle) * radius,
            55 + math.sin(angle) * radius,
          );
          if (i == 0) {
            star.moveTo(point.dx, point.dy);
          } else {
            star.lineTo(point.dx, point.dy);
          }
        }
        canvas.drawPath(star..close(), highlight);
        canvas.drawCircle(const Offset(50, 55), 36, line);
      case 3:
        canvas.translate(50, 50);
        canvas.rotate(-.45);
        for (var i = 0; i < 5; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: 70 + i * 12,
              height: 20 + i * 9,
            ),
            line,
          );
        }
        canvas.drawCircle(Offset.zero, 25, highlight);
      case 4:
        canvas.drawCircle(const Offset(72, 38), 26, highlight);
        canvas.drawPath(
          Path()
            ..moveTo(0, 110)
            ..lineTo(0, 58)
            ..lineTo(45, 25)
            ..lineTo(100, 92)
            ..lineTo(100, 130)
            ..close(),
          fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0, 112)
            ..lineTo(60, 61)
            ..lineTo(100, 108)
            ..lineTo(100, 140)
            ..close(),
          highlight,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoverArtPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.accent != accent ||
      oldDelegate.motif != motif;
}

class InsightShapePainter extends CustomPainter {
  const InsightShapePainter({required this.color, this.phase = 0});
  final Color color;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.max(size.width, size.height) * .54;
    final center = Offset(size.width * .66, size.height * .32);
    final path = Path();
    for (var i = 0; i <= 240; i++) {
      final angle = i / 240 * math.pi * 2;
      final r =
          radius * (.78 + .17 * math.cos(angle * 6 + phase * 2 * math.pi));
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawCircle(
      center,
      radius * .39,
      Paint()
        ..color = color.withValues(alpha: color.a * .7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(InsightShapePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.phase != phase;
}

class ActivityBars extends StatelessWidget {
  const ActivityBars({super.key, required this.buckets, required this.color});
  final List<ActivityBucket> buckets;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) return const SizedBox.shrink();
    final max = buckets.fold(
      1,
      (value, bucket) => math.max(value, bucket.durationMs),
    );
    final format = buckets.length <= 7 ? DateFormat.E() : DateFormat.MMMd();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 104,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final bucket in buckets)
                Expanded(
                  child: Tooltip(
                    message:
                        '${DateFormat.yMMMd().format(bucket.day)} · ${activityDuration(bucket.durationMs)}',
                    child: Semantics(
                      label:
                          '${DateFormat.yMMMd().format(bucket.day)}, ${activityDuration(bucket.durationMs)}',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: bucket.durationMs / max),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 550),
                          curve: Curves.easeOutCubic,
                          builder: (_, value, _) => Container(
                            height: 4 + 100 * value,
                            decoration: BoxDecoration(
                              color: color.withValues(
                                alpha: bucket.durationMs == 0 ? .16 : .9,
                              ),
                              borderRadius: BorderRadius.circular(5),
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
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              format.format(buckets.first.day),
              style: Theme.of(context).textTheme.labelSmall,
            ),
            if (buckets.length > 2)
              Text(
                format.format(buckets[buckets.length ~/ 2].day),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            Text(
              format.format(buckets.last.day),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ],
    );
  }
}

class ActivityCalendar extends StatelessWidget {
  const ActivityCalendar({
    super.key,
    required this.summary,
    required this.now,
    required this.color,
  });
  final InsightsSummary summary;
  final DateTime now;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final keys = summary.daily.keys.toList()..sort();
    if (keys.isEmpty) return const SizedBox.shrink();
    final today = activityDay(now);
    final periodEnd =
        summary.period.end?.subtract(const Duration(days: 1)) ?? today;
    final last = periodEnd.isBefore(today) ? periodEnd : today;
    final periodStart = summary.period.start ?? keys.first;
    final limit = last.subtract(const Duration(days: 90));
    final start = periodStart.isAfter(limit) ? periodStart : limit;
    if (last.isBefore(start)) return const SizedBox.shrink();
    final count = last.difference(start).inDays + 1;
    final max = summary.daily.values.fold(1, math.max);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${DateFormat.MMMd().format(start)} – ${DateFormat.MMMd().format(last)}',
          style: theme.textTheme.labelSmall,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: List.generate(count, (i) {
            final day = start.add(Duration(days: i));
            final ms = summary.daily[day] ?? 0;
            return Tooltip(
              message:
                  '${DateFormat.MMMd().format(day)} · ${activityDuration(ms)}',
              child: Semantics(
                label:
                    '${DateFormat.MMMd().format(day)}, ${activityDuration(ms)}',
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: color.withValues(
                      alpha: ms == 0 ? .10 : .30 + .70 * ms / max,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        const Text('Each square is one day', style: TextStyle(fontSize: 11)),
      ],
    );
  }
}
