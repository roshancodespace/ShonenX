import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart'
    show TorrentStats;
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

String formatTorrentBytes(num bytes) {
  const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(unit == 0 || value >= 100 ? 0 : 1)} ${units[unit]}';
}

String _speed(double bytes) => '${formatTorrentBytes(bytes)}/s';

class TorrentStatusSummary extends StatelessWidget {
  const TorrentStatusSummary({super.key, required this.stats});
  final TorrentStats stats;

  @override
  Widget build(BuildContext context) {
    final speed = stats.downloadBytesPerSecond;
    final progress = stats.preloadProgress;
    final labels = [
      if (stats.peers != null) '${stats.peers} peers',
      if (stats.seeders != null) '${stats.seeders} seeds',
      if (speed != null) _speed(speed),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labels.isNotEmpty)
          Text(
            labels.join('  ·  '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (progress != null && progress < 1) ...[
          const SizedBox(height: 8),
          AppProgressIndicator(type: AppProgressType.linear, value: progress),
          const SizedBox(height: 4),
          Text(
            'Preloading ${(progress * 100).round()}%',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

void showTorrentStatusSheet(
  BuildContext context, {
  required ValueListenable<TorrentStats?> stats,
  String? streamTitle,
  bool isLive = true,
}) {
  AppSheet.show(
    context: context,
    title: 'Torrent status',
    subtitle: streamTitle,
    child: SingleChildScrollView(
      child: ValueListenableBuilder<TorrentStats?>(
        valueListenable: stats,
        builder: (_, value, _) => value == null
            ? const _UnavailableStats()
            : TorrentStatusDetails(stats: value, isLive: isLive),
      ),
    ),
  );
}

class _UnavailableStats extends StatelessWidget {
  const _UnavailableStats();

  @override
  Widget build(BuildContext context) {
    return AppCardSurface(
      padding: EdgeInsets.all(16),
      child: Text(context.t.player.waitingForLiveTorrentStatistics),
    );
  }
}

class TorrentStatusDetails extends StatelessWidget {
  const TorrentStatusDetails({
    super.key,
    required this.stats,
    this.isLive = true,
  });
  final TorrentStats stats;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final speeds = [
      if (stats.downloadBytesPerSecond case final speed?)
        _metric('Download', _speed(speed), Icons.arrow_downward_rounded),
      if (stats.uploadBytesPerSecond case final speed?)
        _metric('Upload', _speed(speed), Icons.arrow_upward_rounded),
    ];
    final peers = [
      if (stats.peers case final count?)
        _metric('Active peers', '$count', Icons.people_outline),
      if (stats.seeders case final count?)
        _metric('Seeders', '$count', Icons.cloud_done_outlined),
      if (stats.totalPeers case final count?) _metric('Total peers', '$count'),
      if (stats.pendingPeers case final count?)
        _metric('Pending peers', '$count'),
      if (stats.halfOpenPeers case final count?) _metric('Half-open', '$count'),
    ];
    final transfer = [
      if (stats.loadedBytes case final size?)
        _metric('Loaded', formatTorrentBytes(size)),
      if (stats.torrentBytes case final size?)
        _metric('Torrent size', formatTorrentBytes(size)),
      if (stats.fileCount case final count?) _metric('Files', '$count'),
    ];
    final progress = stats.preloadProgress;
    final loaded = stats.preloadedBytes;
    final target = stats.preloadSize;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isLive) ...[
          Text(
            context.t.player.lastKnownStatistics,
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (stats.status case final status?) ...[
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: cs.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(status, style: theme.textTheme.labelLarge)),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (speeds.isNotEmpty) _section(context, 'Transfer speed', speeds),
        if (progress != null) ...[
          const SizedBox(height: 8),
          AppCardSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.t.player.preload,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AppProgressIndicator(
                  type: AppProgressType.linear,
                  value: progress,
                ),
                if (loaded != null && target != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${formatTorrentBytes(loaded)} / ${formatTorrentBytes(target)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (peers.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(context, 'Connections', peers),
        ],
        if (transfer.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(context, 'Torrent data', transfer),
        ],
        if (speeds.isEmpty &&
            peers.isEmpty &&
            transfer.isEmpty &&
            progress == null &&
            stats.status == null)
          const _UnavailableStats(),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<AppCardGridItem> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        AppCardGrid.count(crossAxisCount: 2, items: items),
      ],
    );
  }

  AppCardGridItem _metric(String label, String value, [IconData? icon]) {
    return AppCardGridItem(
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
