import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/providers/shonenx_metrics_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class TrackerProfileStatsSection extends StatefulWidget {
  final TrackerType trackerType;
  final TrackerProfile profile;

  const TrackerProfileStatsSection({
    super.key,
    required this.trackerType,
    required this.profile,
  });

  @override
  State<TrackerProfileStatsSection> createState() =>
      _TrackerProfileStatsSectionState();
}

class _TrackerProfileStatsSectionState
    extends State<TrackerProfileStatsSection> {
  int _mediaTab = 0;

  @override
  void didUpdateWidget(covariant TrackerProfileStatsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trackerType != widget.trackerType) {
      _mediaTab = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final caps = TrackerProfileCapabilities.forType(widget.trackerType);
    final hasSecondary = caps.hasSecondaryMedia(widget.profile);
    final effectiveTab = hasSecondary ? _mediaTab : 0;

    final stats = effectiveTab == 0
        ? caps.buildPrimaryStats(widget.profile)
        : caps.buildSecondaryStats(widget.profile);
    final distCounts = effectiveTab == 0
        ? widget.profile.statusCounts
        : widget.profile.mangaStatusCounts;
    final distTitle = effectiveTab == 0
        ? '${caps.primaryMediaLabel} Status'
        : '${caps.secondaryMediaLabel ?? 'Manga'} Status';
    final hasDist = distCounts != null && distCounts.isNotEmpty;
    if (stats.isEmpty && !hasDist && !hasSecondary) {
      return const SizedBox.shrink();
    }

    final meanScore = effectiveTab == 0
        ? widget.profile.meanScore
        : widget.profile.mangaMeanScore;

    double? ringProgressFor(ProfileStat stat) {
      if (stat.label == 'Score' && meanScore != null && meanScore > 0) {
        final normalized = meanScore > 10 ? meanScore / 100 : meanScore / 10;
        return normalized.clamp(0.05, 1.0);
      }
      if (stat.label == 'Days' && widget.profile.minutesWatched != null) {
        return (widget.profile.minutesWatched! / (1440 * 30)).clamp(0.08, 1.0);
      }
      return null;
    }

    IconData iconFor(String label) => switch (label) {
      'Score' => Icons.star_rounded,
      'Episodes' => Icons.play_arrow_rounded,
      'Chapters' => Icons.menu_book_rounded,
      'Days' => Icons.schedule_rounded,
      _ => Icons.video_library_rounded,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasSecondary) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: AppButtonGroup<int>(
              height: 36,
              selected: {effectiveTab},
              segments: [
                ButtonSegment(value: 0, label: Text(caps.primaryMediaLabel)),
                ButtonSegment(value: 1, label: Text(caps.secondaryMediaLabel!)),
              ],
              onSelectionChanged: (sel) {
                if (sel.isNotEmpty) setState(() => _mediaTab = sel.first);
              },
            ),
          ),
        ],
        if (stats.isNotEmpty) ...[
          if (hasSecondary) const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 560 ? stats.length.clamp(2, 4) : 2;
              return AppCardGrid.count(
                crossAxisCount: cols,
                padding: EdgeInsets.zero,
                gap: 4,
                outerRadius: 20,
                innerRadius: 8,
                items: [
                  for (final stat in stats)
                    AppCardGridItem(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: _BentoStatTile(
                        icon: iconFor(stat.label),
                        value: stat.value,
                        label: stat.label,
                        ringProgress: ringProgressFor(stat),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        if (hasDist) ...[
          const SizedBox(height: 10),
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              AppCardSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: _StatusDistribution(
                  title: distTitle,
                  counts: distCounts,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class TrackerLocalTelemetryCard extends StatelessWidget {
  final ShonenxLocalMetrics metrics;

  const TrackerLocalTelemetryCard({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'LOCAL ACTIVITY',
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 560 ? 4 : 2;
            return AppCardGrid.count(
              crossAxisCount: cols,
              padding: EdgeInsets.zero,
              gap: 4,
              outerRadius: 20,
              innerRadius: 8,
              items: [
                AppCardGridItem(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: _BentoStatTile(
                    icon: Icons.play_circle_outline_rounded,
                    value: '${metrics.streamedSessions}',
                    label: 'Sessions',
                  ),
                ),
                AppCardGridItem(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: _BentoStatTile(
                    icon: Icons.timer_outlined,
                    value: '${metrics.hoursWatched.toStringAsFixed(1)}h',
                    label: 'Playtime',
                  ),
                ),
                AppCardGridItem(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: _BentoStatTile(
                    icon: Icons.video_library_outlined,
                    value: '${metrics.uniqueSeriesTracked}',
                    label: 'Series',
                  ),
                ),
                AppCardGridItem(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: _BentoStatTile(
                    icon: Icons.menu_book_rounded,
                    value: '${metrics.chaptersRead}',
                    label: 'Chapters',
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _BentoStatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final double? ringProgress;

  const _BentoStatTile({
    required this.icon,
    required this.value,
    required this.label,
    this.ringProgress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        if (ringProgress != null)
          SizedBox(
            width: 36,
            height: 36,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ringProgress!),
              duration: const Duration(milliseconds: 480),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => Stack(
                alignment: Alignment.center,
                children: [
                  AppProgressIndicator(
                    type: AppProgressType.circular,
                    style: AppProgressStyle.classic,
                    value: value,
                    size: 36,
                    strokeWidth: 3.5,
                  ),
                  Icon(icon, size: 15, color: cs.primary),
                ],
              ),
            ),
          )
        else
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: cs.primary),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                label.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: cs.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusDistribution extends StatelessWidget {
  final String title;
  final Map<String, int> counts;

  const _StatusDistribution({required this.title, required this.counts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final total = counts.values.fold<int>(0, (prev, val) => prev + val);
    if (total == 0) return const SizedBox.shrink();

    Color colorFor(String status) {
      return switch (status.toUpperCase()) {
        'CURRENT' || 'WATCHING' || 'READING' => cs.primary,
        'COMPLETED' => cs.tertiary,
        'PLANNING' ||
        'PLAN_TO_WATCH' ||
        'PLAN_TO_READ' => cs.secondaryContainer,
        'PAUSED' || 'ON_HOLD' => cs.primaryContainer,
        'DROPPED' => cs.error,
        _ => cs.outlineVariant,
      };
    }

    String labelFor(String status) {
      return switch (status.toUpperCase()) {
        'CURRENT' => 'Active',
        'PLANNING' || 'PLAN_TO_WATCH' || 'PLAN_TO_READ' => 'Planning',
        'PAUSED' || 'ON_HOLD' => 'Paused',
        _ => status[0].toUpperCase() + status.substring(1).toLowerCase(),
      };
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              '$total total',
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                for (final e in counts.entries)
                  if ((e.value * 100 ~/ total) > 0)
                    Expanded(
                      flex: e.value * 100 ~/ total,
                      child: Container(color: colorFor(e.key)),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final e in counts.entries)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorFor(e.key),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${labelFor(e.key)} (${e.value})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
