import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/providers/shonenx_metrics_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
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
    final favs = effectiveTab == 0
        ? widget.profile.favorites
        : widget.profile.mangaFavorites;
    final hasFavorites = favs != null && favs.isNotEmpty;

    if (stats.isEmpty && !hasDist && !hasFavorites && !hasSecondary) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasSecondary) ...[
          const SizedBox(height: 18),
          Center(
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
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: 24,
            runSpacing: 12,
            children: [
              for (final stat in stats)
                _StatPill(value: stat.value, label: stat.label),
            ],
          ),
        ],
        if (hasDist) ...[
          const SizedBox(height: 20),
          _StatusDistribution(title: distTitle, counts: distCounts),
        ],
        if (hasFavorites) ...[
          const SizedBox(height: 22),
          Center(
            child: Text(
              'Favorites',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: favs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, idx) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SmartImage(
                  imageUrl: favs[idx],
                  width: 62,
                  height: 92,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 62,
                    height: 92,
                    color: cs.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_rounded,
                      size: 20,
                      color: cs.outline,
                    ),
                  ),
                ),
              ),
            ),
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

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          AppCardSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.analytics_outlined, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      'ShonenX Local Telemetry',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Device-only playback & reading activity',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _TelemetryItem(
                      icon: Icons.play_circle_outline_rounded,
                      value: '${metrics.streamedSessions}',
                      label: 'Sessions',
                    ),
                    _TelemetryItem(
                      icon: Icons.timer_outlined,
                      value: '${metrics.hoursWatched.toStringAsFixed(1)}h',
                      label: 'Playtime',
                    ),
                    _TelemetryItem(
                      icon: Icons.video_library_outlined,
                      value: '${metrics.uniqueSeriesTracked}',
                      label: 'Series',
                    ),
                    _TelemetryItem(
                      icon: Icons.menu_book_rounded,
                      value: '${metrics.chaptersRead}',
                      label: 'Chapters',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value;
  final String label;

  const _StatPill({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TelemetryItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _TelemetryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: cs.primary),
            const SizedBox(width: 5),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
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
        Center(
          child: Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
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
          alignment: WrapAlignment.center,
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
