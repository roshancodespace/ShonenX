import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../insights_summary.dart';
import 'insights_visuals.dart';
import 'wrap_art.dart';

TextStyle _display(BuildContext context, Color color, double size) =>
    Theme.of(context).textTheme.displayLarge!.copyWith(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w900,
      height: .98,
      letterSpacing: -size * .055,
    );

class WrapChapter extends StatelessWidget {
  const WrapChapter({
    super.key,
    required this.scene,
    required this.summary,
    required this.color,
    required this.reveal,
    required this.finale,
  });
  final WrapScene scene;
  final InsightsSummary summary;
  final Color color;
  final double reveal;
  final Widget finale;

  @override
  Widget build(BuildContext context) {
    if (scene == WrapScene.finale) return finale;
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (_, constraints) {
        final height = constraints.maxHeight;
        final size = math
            .min(constraints.maxWidth * .19, height * .15)
            .clamp(32.0, 94.0);
        final display = _display(context, color, size);
        final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          color: color.withValues(alpha: .78),
          fontWeight: FontWeight.w600,
        );
        Widget label(String value) => Text(
          value,
          style: labelStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
        Widget big(String value, [double scale = 1]) => Text(
          value,
          style: display.copyWith(fontSize: size * scale),
          maxLines: 2,
        );
        Widget section(double top, double bottom, Widget child) => Positioned(
          top: height * top,
          bottom: height * (1 - bottom),
          left: 24,
          right: 24,
          child: child,
        );
        Widget fitted(
          List<Widget> children, {
          Alignment alignment = Alignment.centerLeft,
        }) => FittedBox(
          alignment: alignment,
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        );
        Widget pair(String a, String b, String c, String d) => Row(
          children: [
            Expanded(child: fitted([label(b), big(a, .47)])),
            const SizedBox(width: 16),
            Expanded(child: fitted([label(d), big(c, .47)])),
          ],
        );

        return Stack(
          children: switch (scene) {
            WrapScene.opening => [
              section(
                .035,
                .28,
                fitted([
                  label(summary.period.label),
                  const SizedBox(height: 8),
                  big('Your Wrap.', .92),
                ]),
              ),
            ],
            WrapScene.time => [
              section(
                .04,
                .31,
                fitted([
                  label('Time spent'),
                  const SizedBox(height: 10),
                  big(activityDuration((summary.durationMs * reveal).round())),
                ]),
              ),
              section(
                .74,
                .96,
                pair(
                  activityDuration(summary.watchingMs),
                  'Watching',
                  activityDuration(summary.readingMs),
                  'Reading',
                ),
              ),
            ],
            WrapScene.mix => [
              section(.035, .19, fitted([big('Your mix.', .8)])),
              section(
                .44,
                .97,
                _Breakdown(
                  entries:
                      (summary.breakdown.entries
                              .where((entry) => entry.value > 0)
                              .toList()
                            ..sort((a, b) => b.value.compareTo(a.value)))
                          .map(
                            (entry) => (
                              label: entry.key.label,
                              value: entry.value,
                              color: mediaColor(cs, entry.key),
                            ),
                          )
                          .toList(),
                  total: summary.durationMs,
                  foreground: color,
                  reveal: reveal,
                  percentages: true,
                ),
              ),
            ],
            WrapScene.favourites => [
              section(.03, .18, fitted([big('Your favourite.', .69)])),
              section(
                .76,
                .97,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: math.max(1.0, constraints.maxWidth - 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          summary.favoriteTitles.first.session.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: display.copyWith(fontSize: size * .58),
                        ),
                        const SizedBox(height: 6),
                        label(
                          activityDuration(
                            summary.favoriteTitles.first.durationMs,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            WrapScene.rhythm => [
              section(.04, .19, fitted([big('Your rhythm.', .76)])),
              section(
                .22,
                .68,
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: WrapRhythmPainter(
                          summary.startsByTime,
                          color,
                          reveal,
                        ),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: .48,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              summary.preferredTime ?? 'Active',
                              style: display.copyWith(fontSize: size * .36),
                            ),
                            if (summary.preferredTime != null)
                              label('Peak session time'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              section(
                .73,
                .97,
                fitted([
                  big('${summary.longestStreak} days', .8),
                  const SizedBox(height: 8),
                  label('Longest streak'),
                ]),
              ),
            ],
            WrapScene.genres => [
              section(.035, .22, fitted([big('Your taste.', .82)])),
              section(
                .27,
                .94,
                _Breakdown(
                  entries: [
                    for (final (i, genre)
                        in summary.favoriteGenres.take(4).indexed)
                      (
                        label: genre.label,
                        value: genre.durationMs,
                        color: [
                          cs.primary,
                          cs.tertiary,
                          cs.secondary,
                          cs.outline,
                        ][i],
                      ),
                  ],
                  total: summary.favoriteGenres.first.durationMs,
                  foreground: color,
                  reveal: reveal,
                  percentages: false,
                ),
              ),
            ],
            WrapScene.constellation => [
              section(
                .025,
                .24,
                fitted([
                  big('${summary.uniqueTitles}', .98),
                  label('Titles explored'),
                ]),
              ),
              section(
                .8,
                .98,
                pair(
                  '${summary.episodes + summary.movies}',
                  'Videos completed',
                  '${summary.chapters}',
                  'Chapters completed',
                ),
              ),
            ],
            WrapScene.closing => [
              section(.04, .28, fitted([big("That's a Wrap.", .86)])),
            ],
            WrapScene.finale => [],
          },
        );
      },
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({
    required this.entries,
    required this.total,
    required this.foreground,
    required this.reveal,
    required this.percentages,
  });

  final List<({String label, int value, Color color})> entries;
  final int total;
  final Color foreground;
  final double reveal;
  final bool percentages;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final entry in entries)
          Expanded(
            child: LayoutBuilder(
              builder: (_, constraints) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.label,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            percentages
                                ? '${(entry.value / total * 100).round()}%'
                                : activityDuration(entry.value),
                            style: text.labelLarge?.copyWith(color: foreground),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      LinearProgressIndicator(
                        value: (entry.value / total * reveal).clamp(0.0, 1.0),
                        color: entry.color,
                        backgroundColor: foreground.withValues(alpha: .1),
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class WrapRecapCard extends StatelessWidget {
  const WrapRecapCard({
    super.key,
    required this.summary,
    required this.preview,
    required this.showTitles,
  });

  final InsightsSummary summary;
  final bool preview;
  final bool showTitles;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = cs.onPrimaryContainer;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: cs.primaryContainer,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: InsightShapePainter(
                  color: cs.primary.withValues(alpha: .14),
                  phase: .3,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: fg, fontSize: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ShonenX / Wrap',
                      style: TextStyle(
                        color: fg,
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      preview
                          ? 'Sample · ${summary.period.label}'
                          : summary.period.label,
                    ),
                    const SizedBox(height: 20),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        activityDuration(summary.durationMs),
                        style: _display(context, fg, 65),
                      ),
                    ),
                    const Text('Time spent'),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _RecapValue(
                            '${summary.uniqueTitles}',
                            'Titles',
                            fg,
                          ),
                        ),
                        Expanded(
                          child: _RecapValue(
                            '${summary.longestStreak}d',
                            'Streak',
                            fg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _RecapValue(
                            '${summary.episodes + summary.movies}',
                            'Videos completed',
                            fg,
                          ),
                        ),
                        Expanded(
                          child: _RecapValue(
                            '${summary.chapters}',
                            'Chapters completed',
                            fg,
                          ),
                        ),
                      ],
                    ),
                    if (showTitles && summary.favoriteTitles.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text('Most time spent with'),
                      Text(
                        summary.favoriteTitles.first.session.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fg,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecapValue extends StatelessWidget {
  const _RecapValue(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
      ),
      Text(label),
    ],
  );
}
