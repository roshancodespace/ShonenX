import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

import '../activity_session.dart';
import '../insights_repository.dart';
import '../insights_sample.dart';
import '../insights_summary.dart';
import 'insights_visuals.dart';
import 'warp_screen.dart';

final _insightsSessionsProvider =
    StreamProvider.autoDispose<List<ActivitySession>>(
      (ref) => ref.watch(insightsRepositoryProvider).watch(),
    );

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key, this.preview = false});
  final bool preview;

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  InsightsRange _range = InsightsRange.month;
  InsightsMedia _media = InsightsMedia.all;
  int _offset = 0;
  late final _sample = sampleInsightsSessions();

  @override
  Widget build(BuildContext context) {
    final prefs = widget.preview
        ? const SecurityPrefs()
        : ref.watch(securityPrefsProvider);
    final now = widget.preview ? insightsSampleDate : DateTime.now();
    final AsyncValue<List<ActivitySession>> sessions = widget.preview
        ? AsyncData(_sample)
        : prefs.incognitoMode
        ? const AsyncData([])
        : ref.watch(_insightsSessionsProvider);
    return AppScaffold(
      title: 'Insights',
      subtitle: widget.preview
          ? 'Sample data · never saved'
          : 'On-device activity',
      body: !widget.preview && prefs.incognitoMode
          ? const AppEmptyState(
              icon: Icons.visibility_off_outlined,
              title: 'Incognito is on',
              subtitle: 'Insights are hidden while browsing privately.',
            )
          : sessions.when(
              loading: () => const Center(
                child: AppProgressIndicator(type: AppProgressType.circular),
              ),
              error: (error, _) => AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load Insights',
                action: AppButton(
                  label: 'Retry',
                  onPressed: () => ref.invalidate(_insightsSessionsProvider),
                ),
              ),
              data: (rows) =>
                  _content(context, rows, now, prefs.recordActivity),
            ),
    );
  }

  Widget _content(
    BuildContext context,
    List<ActivitySession> rows,
    DateTime now,
    bool recording,
  ) {
    final period = InsightsPeriod.at(_range, now, offset: _offset);
    final summary = InsightsSummary(
      period: period,
      media: _media,
      sessions: rows,
      asOf: now,
    );
    final hasEarlier =
        period.start != null &&
        rows.any(
          (row) =>
              _media.matches(row) && sessionDay(row).isBefore(period.start!),
        );
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 830;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final range in InsightsRange.values)
                          AppChip(
                            label: range.label,
                            selected: _range == range,
                            showCheckmark: false,
                            onSelected: (_) => setState(() {
                              _range = range;
                              _offset = 0;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (_range != InsightsRange.all)
                          IconButton(
                            tooltip: 'Previous period',
                            onPressed: hasEarlier
                                ? () => setState(() => _offset--)
                                : null,
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                        Expanded(
                          child: Text(
                            period.label,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (_range != InsightsRange.all)
                          IconButton(
                            tooltip: 'Next period',
                            onPressed: _offset < 0
                                ? () => setState(() => _offset++)
                                : null,
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                      ],
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final type in InsightsMedia.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: AppChip(
                                label: type.label,
                                selected: _media == type,
                                showCheckmark: false,
                                onSelected: (_) => setState(() {
                                  _media = type;
                                  _offset = 0;
                                }),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!recording && !widget.preview)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Activity recording is paused. Existing activity is still available.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      ),
                    if (summary.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: AppEmptyState(
                          icon: Icons.insights_outlined,
                          title: 'No activity in this period',
                          subtitle:
                              'Watch or read something to start building your Insights. Historical progress is not counted as time spent.',
                          action: !recording && !widget.preview
                              ? AppButton(
                                  label: 'Privacy settings',
                                  onPressed: () =>
                                      context.push('/settings/security'),
                                )
                              : null,
                        ),
                      )
                    else ...[
                      _HeroSummary(summary: summary, now: now),
                      const SizedBox(height: 12),
                      _WarpEntry(
                        summary: summary,
                        preview: widget.preview,
                        now: now,
                      ),
                      const SizedBox(height: 24),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _Highlights(summary: summary)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _Rhythm(summary: summary, now: now),
                            ),
                          ],
                        )
                      else ...[
                        _Highlights(summary: summary),
                        const SizedBox(height: 20),
                        _Rhythm(summary: summary, now: now),
                      ],
                      const SizedBox(height: 20),
                      _Favorites(summary: summary),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroSummary extends StatelessWidget {
  const _HeroSummary({required this.summary, required this.now});
  final InsightsSummary summary;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final prior = summary.previousMs;
    final change = prior == 0
        ? null
        : ((summary.durationMs - prior) / prior * 100).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: ColoredBox(
        color: cs.primaryContainer,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: WarpShapePainter(
                  color: cs.primary.withValues(alpha: .09),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: cs.onPrimaryContainer),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Time spent',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        activityDuration(summary.durationMs),
                        style: text.displayMedium?.copyWith(
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                        ),
                      ),
                    ),
                    if (change != null)
                      Text(
                        '${change >= 0 ? '+' : ''}$change% vs previous ${summary.period.range.label.toLowerCase()}',
                      ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 20,
                      runSpacing: 10,
                      children: [
                        _Value(
                          label: 'Watching',
                          value: activityDuration(summary.watchingMs),
                        ),
                        _Value(
                          label: 'Reading',
                          value: activityDuration(summary.readingMs),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Theme(
                      data: Theme.of(context).copyWith(
                        textTheme: text.apply(
                          bodyColor: cs.onPrimaryContainer,
                          displayColor: cs.onPrimaryContainer,
                        ),
                      ),
                      child: ActivityBars(
                        buckets: summary.chart(now),
                        color: cs.onPrimaryContainer,
                      ),
                    ),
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

class _WarpEntry extends StatelessWidget {
  const _WarpEntry({
    required this.summary,
    required this.preview,
    required this.now,
  });
  final InsightsSummary summary;
  final bool preview;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppCardSurface(
      color: cs.tertiaryContainer,
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) =>
              WarpScreen(summary: summary, preview: preview, now: now),
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: cs.tertiary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: cs.onTertiary,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Warp',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cs.onTertiaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Your ${summary.period.range == InsightsRange.all ? 'journey' : 'recap'} in motion',
                  style: TextStyle(color: cs.onTertiaryContainer),
                ),
              ],
            ),
          ),
          Icon(
            Icons.play_arrow_rounded,
            color: cs.onTertiaryContainer,
            size: 32,
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
        ),
      ),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.summary});
  final InsightsSummary summary;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Highlights', style: text.titleLarge),
        const SizedBox(height: 10),
        AppCardSurface(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              _Value(
                label: 'Titles explored',
                value: '${summary.uniqueTitles}',
              ),
              _Value(label: 'Episodes finished', value: '${summary.episodes}'),
              _Value(label: 'Movies finished', value: '${summary.movies}'),
              _Value(label: 'Chapters finished', value: '${summary.chapters}'),
              if (summary.revisitedTitles > 0)
                _Value(
                  label: 'Titles revisited',
                  value: '${summary.revisitedTitles}',
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCardSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Media mix', style: text.titleMedium),
              const SizedBox(height: 12),
              if (summary.durationMs > 0)
                Row(
                  children: [
                    for (final entry in summary.breakdown.entries.where(
                      (e) => e.value > 0,
                    ))
                      Expanded(
                        flex: entry.value,
                        child: Container(
                          height: 12,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: mediaColor(
                              Theme.of(context).colorScheme,
                              entry.key,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              for (final entry in summary.breakdown.entries.where(
                (e) => e.value > 0,
              ))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: mediaColor(
                          Theme.of(context).colorScheme,
                          entry.key,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.key.label)),
                      Text(activityDuration(entry.value)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Rhythm extends StatelessWidget {
  const _Rhythm({required this.summary, required this.now});
  final InsightsSummary summary;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Your rhythm', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        AppCardSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 22,
                runSpacing: 14,
                children: [
                  _Value(
                    label: 'Longest streak',
                    value: '${summary.longestStreak}d',
                  ),
                  _Value(
                    label: 'Active days',
                    value: '${summary.daily.length}',
                  ),
                  if (summary.mostActiveDay != null)
                    _Value(
                      label: 'Most active day',
                      value: DateFormat.MMMd().format(summary.mostActiveDay!),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              ActivityCalendar(
                summary: summary,
                now: now,
                color: theme.colorScheme.primary,
              ),
              if (summary.preferredTime != null) ...[
                const SizedBox(height: 20),
                Text(
                  'When you start sessions',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 84,
                          child: Text(
                            InsightsSummary.timeLabels[i],
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value:
                                summary.startsByTime[i] /
                                summary.startsByTime.reduce((a, b) => a + b),
                            borderRadius: BorderRadius.circular(8),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${summary.startsByTime[i]}'),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Favorites extends StatelessWidget {
  const _Favorites({required this.summary});
  final InsightsSummary summary;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Favourites', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        AppCardSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final title in summary.favoriteTitles.take(5))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        height: 68,
                        child: InsightCover(title: title, radius: 10),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title.session.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              title.session.mediaType.toUpperCase(),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(activityDuration(title.durationMs)),
                    ],
                  ),
                ),
              if (summary.favoriteGenres.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Top genres', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final genre in summary.favoriteGenres.take(5))
                      AppChip(label: genre.label, showBorder: false),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
