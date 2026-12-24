import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/services/one_dm_service.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/presentation/download_layout.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

mixin _QueueActionState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _busy = false;

  Future<void> _runAction(Future<void> Function() action) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        AppSnackbar.info(context, 'Could not update the queue: $error');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class DownloadQueueActions extends ConsumerStatefulWidget {
  const DownloadQueueActions({super.key});

  @override
  ConsumerState<DownloadQueueActions> createState() =>
      _DownloadQueueActionsState();
}

class _DownloadQueueActionsState extends ConsumerState<DownloadQueueActions>
    with _QueueActionState<DownloadQueueActions> {
  @override
  Widget build(BuildContext context) {
    final (hasActive, hasUnfinished, hasCompleted) = ref.watch(
      downloadTasksProvider.select((state) {
        final tasks = state.value ?? const <DownloadTask>[];
        return (
          tasks.any(
            (task) =>
                task.status == DownloadStatus.downloading ||
                task.status == DownloadStatus.pending,
          ),
          tasks.any((task) => task.status != DownloadStatus.completed),
          tasks.any((task) => task.status == DownloadStatus.completed),
        );
      }),
    );

    final notifier = ref.read(downloadManagerProvider.notifier);
    final items = [
      if (hasActive)
        AppActionItem(
          icon: Icons.pause_rounded,
          tooltip: context.t.downloads.pauseAll,
          onTap: () => _runAction(notifier.pauseAllDownloads),
        ),
      if (hasUnfinished)
        AppActionItem(
          icon: Icons.delete_sweep_outlined,
          tooltip: context.t.downloads.clearUnfinishedDownloads,
          isDestructive: true,
          onTap: () => ConfirmationBottomSheet.show(
            context,
            title: context.t.downloads.clearUnfinishedDownloads2,
            message: context.t.downloads.cancelRemoveAllActiveQueued,
            confirmText: 'Clear Unfinished',
            isDestructive: true,
            onConfirm: () => _runAction(notifier.clearUnfinishedDownloads),
          ),
        ),
      if (hasCompleted)
        AppActionItem(
          icon: Icons.done_all_rounded,
          tooltip: context.t.downloads.clearCompleted,
          onTap: () => ConfirmationBottomSheet.show(
            context,
            title: context.t.downloads.clearCompletedTasks,
            message: context.t.downloads.removesCompletedEntriesQueueList,
            confirmText: 'Clear',
            onConfirm: () => _runAction(notifier.clearCompletedDownloads),
          ),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return AbsorbPointer(
      absorbing: _busy,
      child: AppActionButtonGroup(items: items),
    );
  }
}

class DownloadQueue extends ConsumerWidget {
  const DownloadQueue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(downloadTasksProvider)
        .when(
          loading: () => const Center(
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
            ),
          ),
          error: (error, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: context.t.downloads.failedLoadQueue,
            subtitle: error.toString(),
            action: AppButton(
              label: context.t.common.retry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: () => ref.invalidate(downloadTasksProvider),
            ),
          ),
          data: (tasks) {
            if (tasks.isEmpty) {
              return AppEmptyState(
                icon: Icons.download_for_offline_outlined,
                title: context.t.downloads.queueEmpty,
                subtitle: context.t.downloads.queueEmptySubtitle,
              );
            }

            return CustomScrollView(
              key: const PageStorageKey('download-queue'),
              physics: const BouncingScrollPhysics(),
              slivers: [
                DownloadCardSliver(
                  padding: downloadListPadding(context),
                  itemCount: tasks.length,
                  itemKey: (index) => ValueKey(tasks[index].id),
                  itemBuilder: (context, index) =>
                      _DownloadTile(task: tasks[index]),
                ),
              ],
            );
          },
        );
  }
}

class _DownloadTile extends ConsumerStatefulWidget {
  final DownloadTask task;
  const _DownloadTile({required this.task});

  @override
  ConsumerState<_DownloadTile> createState() => _DownloadTileState();
}

class _DownloadTileState extends ConsumerState<_DownloadTile>
    with _QueueActionState<_DownloadTile> {
  int _lastBytes = 0;
  DateTime _lastTime = DateTime.now();
  double _speedBps = 0.0;

  @override
  void didUpdateWidget(covariant _DownloadTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.status != DownloadStatus.downloading ||
        oldWidget.task.status != DownloadStatus.downloading ||
        widget.task.downloadedBytes < _lastBytes) {
      _lastBytes = widget.task.downloadedBytes;
      _lastTime = DateTime.now();
      _speedBps = 0.0;
      return;
    }
    final now = DateTime.now();
    final diff = now.difference(_lastTime);
    if (diff.inMilliseconds >= 1000) {
      final bytesDiff = widget.task.downloadedBytes - _lastBytes;
      _speedBps = bytesDiff * 1000 / diff.inMilliseconds;
      _lastBytes = widget.task.downloadedBytes;
      _lastTime = now;
    }
  }

  @override
  void initState() {
    super.initState();
    _lastBytes = widget.task.downloadedBytes;
    _lastTime = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = task.status;
    final isFailed = status == DownloadStatus.failed;
    final statusColor = _statusColor(status, colors);
    final progress =
        task.totalBytes > 0 ||
            task.totalSegments > 0 ||
            (task.isManga && task.pageUrls.isNotEmpty)
        ? task.progress
        : null;

    final secondaryMeta = _secondaryMetaText(progress);
    final manager = ref.read(downloadManagerProvider.notifier);
    final primaryAction = switch (status) {
      DownloadStatus.downloading || DownloadStatus.pending => (
        Icons.pause_rounded,
        'Pause',
        () => manager.pauseDownload(task.id),
      ),
      DownloadStatus.failed => (
        Icons.refresh_rounded,
        'Retry',
        () => manager.startDownload(task),
      ),
      DownloadStatus.paused || DownloadStatus.canceled => (
        Icons.play_arrow_rounded,
        'Resume',
        () => manager.startDownload(task),
      ),
      DownloadStatus.completed => null,
    };
    final isDone = status == DownloadStatus.completed;
    final removeLabel = isDone ? 'Remove from queue' : 'Cancel download';
    void confirmRemoval() {
      if (!mounted || _busy) return;
      ConfirmationBottomSheet.show(
        context,
        title: '$removeLabel?',
        message: isDone
            ? 'Remove ${task.fileName} from the queue and keep the downloaded file.'
            : 'Cancel ${task.fileName} and remove it from the queue.',
        confirmText: isDone ? 'Remove' : 'Cancel Download',
        cancelText: 'Keep',
        isDestructive: true,
        onConfirm: () => _runAction(() => manager.cancelDownload(task.id)),
      );
    }

    return AppCardSurface(
      onTap: isFailed && !_busy
          ? () => _showErrorDetailsSheet(context, task, confirmRemoval)
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 40,
            child: Icon(_statusIcon(status), size: 22, color: statusColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  task.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [_primaryMetaText(), ?secondaryMeta].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isFailed ? colors.error : colors.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (status == DownloadStatus.downloading ||
                    (!isDone &&
                        status != DownloadStatus.canceled &&
                        progress != null)) ...[
                  const SizedBox(height: 10),
                  AppProgressIndicator(
                    type: AppProgressType.linear,
                    value: progress,
                    height: 3.5,
                    style: (status == DownloadStatus.downloading)
                        ? AppProgressStyle.wavy
                        : AppProgressStyle.classic,
                    color: statusColor,
                    trackColor: colors.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                  ),
                ],
                if (isFailed &&
                    task.errorReason != null &&
                    task.errorReason!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    task.errorReason!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (primaryAction case (final icon, final label, final action))
            AppIconButton(
              tooltip: label,
              icon: Icon(icon),
              onPressed: _busy ? null : () => _runAction(action),
            ),
          AppIconButton(
            tooltip: removeLabel,
            icon: Icon(
              isDone ? Icons.delete_outline_rounded : Icons.close_rounded,
            ),
            foregroundColor: colors.error,
            onPressed: _busy ? null : confirmRemoval,
          ),
        ],
      ),
    );
  }

  void _showErrorDetailsSheet(
    BuildContext context,
    DownloadTask task,
    VoidCallback confirmRemoval,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final error = task.errorReason?.trim() ?? 'Unknown error occurred.';

    final reason = error.toLowerCase();
    final isRateLimit = ['429', 'rate limit', 'throttl'].any(reason.contains);
    final isForbidden = ['403', 'forbidden', 'expired'].any(reason.contains);
    final isNetwork = [
      'network',
      'connection',
      'timeout',
      'socket',
    ].any(reason.contains);

    final suggestion = isRateLimit
        ? 'Rate limited (HTTP 429). Wait a few seconds or lower concurrent downloads in Settings.'
        : isForbidden
        ? 'Stream URL expired (HTTP 403). Tap Resume to refresh or re-open the episode.'
        : isNetwork
        ? 'Connection dropped. Check your network and tap Resume.'
        : 'Tap Resume to retry downloading remaining segments.';

    AppSheet.show(
      context: context,
      title: context.t.downloads.downloadInterrupted,
      titleIcon: Icons.warning_amber_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            task.fileName.isNotEmpty
                ? task.fileName
                : 'Episode ${task.episodeNumber}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (final (icon, text, color) in [
                (
                  Icons.check_circle_outline_rounded,
                  '${(task.progress * 100).toStringAsFixed(0)}% preserved (${_mb(task.downloadedBytes)} MB)',
                  colors.primary,
                ),
                (Icons.error_outline_rounded, error, colors.error),
                (
                  Icons.lightbulb_outline_rounded,
                  suggestion,
                  colors.onSurfaceVariant,
                ),
              ])
                ListTile(
                  dense: true,
                  leading: Icon(icon, color: color, size: 18),
                  title: Text(text, style: theme.textTheme.bodySmall),
                ),
            ],
          ),
          const SizedBox(height: 16),

          Builder(
            builder: (sheetContext) => AppActionButtonGroup(
              expandItems: true,
              height: 44,
              iconSize: 18,
              itemPadding: const EdgeInsets.symmetric(horizontal: 8),
              variant: AppActionGroupVariant.surface,
              items: [
                AppActionItem(
                  icon: Icons.refresh_rounded,
                  label: context.t.common.resume,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _runAction(
                      () => ref
                          .read(downloadManagerProvider.notifier)
                          .startDownload(task),
                    );
                  },
                ),
                if (Platform.isAndroid)
                  AppActionItem(
                    icon: Icons.open_in_new_rounded,
                    label: '1DM',
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      await OneDMService.instance.download(
                        url: task.url,
                        fileName: task.fileName,
                        headers: task.headersMap,
                      );
                    },
                  ),
                AppActionItem(
                  icon: Icons.delete_outline_rounded,
                  label: context.t.common.delete,
                  tooltip: context.t.common.delete,
                  isDestructive: true,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    confirmRemoval();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  IconData _statusIcon(DownloadStatus s) => switch (s) {
    DownloadStatus.completed => Icons.check_circle_outline_rounded,
    DownloadStatus.failed => Icons.error_outline_rounded,
    DownloadStatus.paused => Icons.play_arrow_outlined,
    DownloadStatus.canceled => Icons.cancel_outlined,
    _ => Icons.pause,
  };

  Color _statusColor(DownloadStatus s, ColorScheme c) => switch (s) {
    DownloadStatus.completed => Colors.green,
    DownloadStatus.failed => c.error,
    DownloadStatus.paused => Colors.orange,
    DownloadStatus.canceled => c.outline,
    _ => c.primary,
  };

  String _primaryMetaText() {
    final task = widget.task;
    if (task.status == DownloadStatus.completed) {
      final sizeMb = _mb(
        task.totalBytes > 0 ? task.totalBytes : task.downloadedBytes,
      );
      return '$sizeMb MB';
    }
    if (task.status == DownloadStatus.failed) {
      return 'Failed · Tap for details';
    }
    if (task.status == DownloadStatus.canceled) {
      return 'Canceled';
    }
    if (task.status == DownloadStatus.pending) {
      return 'Queued';
    }
    if (task.isManga && task.pageUrls.isNotEmpty) {
      final donePages = (task.progress * task.pageUrls.length).round();
      return '$donePages / ${task.pageUrls.length} pages · ${_mb(task.downloadedBytes)} MB';
    }
    if (task.totalBytes > 0) {
      return '${_mb(task.downloadedBytes)} / ${task.isM3u8 ? '~' : ''}${_mb(task.totalBytes)} MB';
    }
    if (task.totalSegments > 0) {
      return '${task.downloadedSegments} / ${task.totalSegments} seg';
    }
    return '${_mb(task.downloadedBytes)} MB';
  }

  String? _secondaryMetaText(double? progress) {
    final task = widget.task;
    final percentage = progress == null
        ? null
        : '${task.isM3u8 ? '~' : ''}${(progress * 100).floor()}%';
    if (task.status == DownloadStatus.paused) {
      return percentage == null ? 'Paused' : '$percentage · Paused';
    }
    if (task.status == DownloadStatus.downloading) {
      final parts = [if (percentage != null) percentage];
      if (_speedBps > 0) {
        parts.add(_formatSpeed(_speedBps));
        if (task.totalBytes > 0) {
          final remaining = task.totalBytes - task.downloadedBytes;
          if (remaining > 0) {
            final secs = remaining / _speedBps;
            if (secs.isFinite) {
              parts.add(_formatDuration(Duration(seconds: secs.toInt())));
            }
          }
        }
      }
      return parts.isEmpty ? null : parts.join(' · ');
    }
    return null;
  }

  String _formatSpeed(double speedBps) {
    if (speedBps >= 1024 * 1024) {
      return '${(speedBps / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    } else if (speedBps >= 1024) {
      return '${(speedBps / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${speedBps.toInt()} B/s';
    }
  }

  String _formatDuration(Duration d) {
    final parts = <String>[];
    if (d.inHours > 0) parts.add('${d.inHours}h');
    if (d.inMinutes.remainder(60) > 0) {
      parts.add('${d.inMinutes.remainder(60)}m');
    }
    parts.add('${d.inSeconds.remainder(60)}s');
    return parts.join(' ');
  }

  String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);
}
