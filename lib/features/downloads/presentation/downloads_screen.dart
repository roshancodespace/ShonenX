import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/core/services/one_dm_service.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

enum OfflineMediaType { anime, manga }

enum _OfflineFilter { all, anime, manga }

sealed class OfflineItem {
  final String name;
  final OfflineMediaType mediaType;
  const OfflineItem(this.name, this.mediaType);
}

class OfflineFile extends OfflineItem {
  final FileSystemEntity entity;
  final int sizeBytes;
  final String? parentTitle;
  const OfflineFile(
    super.name,
    super.mediaType,
    this.entity,
    this.sizeBytes, {
    this.parentTitle,
  });

  File? get file => entity is File ? entity as File : null;
}

class OfflineFolder extends OfflineItem {
  final Directory directory;
  final List<OfflineFile> files;
  final int totalSizeBytes;
  const OfflineFolder(
    super.name,
    super.mediaType,
    this.directory,
    this.files,
    this.totalSizeBytes,
  );
}

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  int _selectedTab = 1;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(downloadTasksProvider);
    final managerAsync = ref.watch(downloadManagerProvider);

    final tasks = tasksAsync.value ?? const <DownloadTask>[];
    final hasActive = tasks.any(
      (t) =>
          t.status == DownloadStatus.downloading ||
          t.status == DownloadStatus.pending,
    );
    final hasUnfinished = tasks.any(
      (t) => t.status != DownloadStatus.completed,
    );
    final hasCompleted = tasks.any((t) => t.status == DownloadStatus.completed);
    final notifier = ref.read(downloadManagerProvider.notifier);
    final queueActions = [
      if (hasActive)
        AppActionItem(
          icon: Icons.pause_rounded,
          tooltip: 'Pause All',
          onTap: notifier.pauseAllDownloads,
        ),
      if (hasUnfinished)
        AppActionItem(
          icon: Icons.delete_sweep_outlined,
          label: 'Clear Unfinished',
          tooltip: 'Clear unfinished downloads',
          onTap: notifier.clearUnfinishedDownloads,
        ),
      if (hasCompleted)
        AppActionItem(
          icon: Icons.done_all_rounded,
          tooltip: 'Clear Completed',
          onTap: notifier.clearCompletedDownloads,
        ),
    ];

    return AppScaffold(
      showBackButton: false,
      title: context.l10n.downloadsTitle,
      actions: [
        if (queueActions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AppActionButtonGroup(items: queueActions),
          ),
      ],
      barBottom: PreferredSize(
        preferredSize: const Size.fromHeight(44),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: AppButtonGroup<int>(
            expandSegments: true,
            segments: [
              ButtonSegment(value: 0, label: Text(context.l10n.downloadsQueue)),
              ButtonSegment(
                value: 1,
                label: Text(context.l10n.downloadsOfflineFiles),
              ),
            ],
            selected: {_selectedTab},
            onSelectionChanged: (set) =>
                setState(() => _selectedTab = set.first),
          ),
        ),
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          tasksAsync.when(
            loading: () => const Center(
              child: AppProgressIndicator(
                type: AppProgressType.circular,
                strokeWidth: 2,
              ),
            ),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (tasks) {
              if (tasks.isEmpty) {
                return AppEmptyState(
                  icon: Icons.download_for_offline_outlined,
                  title: context.l10n.downloadsQueueEmpty,
                  subtitle: context.l10n.downloadsQueueEmptySubtitle,
                );
              }
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 10, bottom: 80),
                child: AppCardGroup(
                  children: [
                    for (final task in tasks) _DownloadTile(task: task),
                  ],
                ),
              );
            },
          ),
          const _DownloadedFilesTab(),
        ],
      ),
      floatingActionButton: managerAsync.isLoading || !kDebugMode
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: _DebugDownloadComboButton(
                onAddSingle: () => _addTestDownload(context, ref),
                onAddFailing: () => _addFailingDownload(context, ref),
                onAddBatch10: () => _addBatchTestDownloads(context, ref, 10),
              ),
            ),
    );
  }

  Future<Directory> _resolveTestDownloadDir(WidgetRef ref) async {
    final prefs = ref.read(downloadPrefsProvider).value;
    final customPath = prefs?.downloadPath;
    final path = (customPath != null && customPath.isNotEmpty)
        ? customPath
        : await ref
              .read(downloadPrefsProvider.notifier)
              .getDefaultDownloadPath();
    final saveDir = Directory(path);
    if (!await saveDir.exists()) await saveDir.create(recursive: true);
    return saveDir;
  }

  Future<void> _addTestDownload(BuildContext context, WidgetRef ref) async {
    final saveDir = await _resolveTestDownloadDir(ref);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'TestVideo_$ts.mp4';

    final task = DownloadTask()
      ..url =
          'https://avtshare01.rz.tu-ilmenau.de/avt-vqdb-uhd-1/test_1/segments/bigbuck_bunny_8bit_15000kbps_1080p_60.0fps_h264.mp4'
      ..mediaId = 'test_media'
      ..episodeNumber = 1.0
      ..fileName = fileName
      ..savePath = '${saveDir.path}/$fileName';

    await ref.read(downloadManagerProvider.notifier).startDownload(task);
    if (context.mounted) {
      AppSnackbar.info(context, 'Started test download');
    }
  }

  Future<void> _addFailingDownload(BuildContext context, WidgetRef ref) async {
    final saveDir = await _resolveTestDownloadDir(ref);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'FailTest_$ts.mp4';

    final task = DownloadTask()
      ..url = 'https://invalid.local/nonexistent_$ts.mp4'
      ..mediaId = 'test_fail_media'
      ..episodeNumber = 1.0
      ..fileName = fileName
      ..savePath = '${saveDir.path}/$fileName';

    await ref.read(downloadManagerProvider.notifier).startDownload(task);
    if (context.mounted) {
      AppSnackbar.info(context, 'Started failing test download');
    }
  }

  Future<void> _addBatchTestDownloads(
    BuildContext context,
    WidgetRef ref,
    int count,
  ) async {
    final saveDir = await _resolveTestDownloadDir(ref);
    final rng = math.Random();
    final baseTs = DateTime.now().millisecondsSinceEpoch;
    final notifier = ref.read(downloadManagerProvider.notifier);

    for (var i = 0; i < count; i++) {
      final ep = (i + 1).toDouble();
      final id = rng.nextInt(9999);
      final fileName = 'BatchTest_${baseTs}_${i + 1}_$id.mp4';
      final task = DownloadTask()
        ..url =
            'https://avtshare01.rz.tu-ilmenau.de/avt-vqdb-uhd-1/test_1/segments/bigbuck_bunny_8bit_15000kbps_1080p_60.0fps_h264.mp4'
        ..mediaId = 'test_batch_$id'
        ..episodeNumber = ep
        ..fileName = fileName
        ..savePath = '${saveDir.path}/$fileName';
      await notifier.startDownload(task);
    }
    if (context.mounted) {
      AppSnackbar.success(context, 'Queued $count random test downloads');
    }
  }
}

class _DebugDownloadComboButton extends StatefulWidget {
  final VoidCallback onAddSingle;
  final VoidCallback onAddFailing;
  final VoidCallback onAddBatch10;

  const _DebugDownloadComboButton({
    required this.onAddSingle,
    required this.onAddFailing,
    required this.onAddBatch10,
  });

  @override
  State<_DebugDownloadComboButton> createState() =>
      _DebugDownloadComboButtonState();
}

class _DebugDownloadComboButtonState extends State<_DebugDownloadComboButton> {
  final GlobalKey<AppDropdownState<String>> _dropdownKey = GlobalKey();
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AppDropdown<String>(
      key: _dropdownKey,
      value: null,
      isExpanded: false,
      openOnTap: false,
      onMenuStateChanged: (open) => setState(() => _isOpen = open),
      items: const [
        DropdownMenuItem(value: 'single', child: Text('Add Test Download')),
        DropdownMenuItem(
          value: 'fail',
          child: Text('Fail Download on Purpose'),
        ),
        DropdownMenuItem(
          value: 'batch10',
          child: Text('Start 10 Random Downloads'),
        ),
      ],
      onChanged: (val) {
        switch (val) {
          case 'single':
            widget.onAddSingle();
          case 'fail':
            widget.onAddFailing();
          case 'batch10':
            widget.onAddBatch10();
        }
      },
      customTrigger: Material(
        color: Colors.transparent,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: cs.primary,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(28),
                right: Radius.circular(6),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onAddSingle,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, color: cs.onPrimary, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        'Test',
                        style: TextStyle(
                          color: cs.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.horizontal(
                  left: const Radius.circular(6),
                  right: Radius.circular(_isOpen ? 14 : 28),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => _dropdownKey.currentState?.openMenu(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 14, 14, 14),
                    child: AnimatedRotation(
                      turns: _isOpen ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: cs.onPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Download Queue Tile ──────────────────────────────────────────────────────

class _DownloadTile extends ConsumerStatefulWidget {
  final DownloadTask task;
  const _DownloadTile({required this.task});

  @override
  ConsumerState<_DownloadTile> createState() => _DownloadTileState();
}

class _DownloadTileState extends ConsumerState<_DownloadTile> {
  int _lastBytes = 0;
  DateTime _lastTime = DateTime.now();
  double _speedBps = 0.0;

  @override
  void didUpdateWidget(covariant _DownloadTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.status != DownloadStatus.downloading) {
      _speedBps = 0.0;
      return;
    }
    final now = DateTime.now();
    final diff = now.difference(_lastTime);
    if (diff.inSeconds >= 1) {
      final bytesDiff = widget.task.downloadedBytes - _lastBytes;
      if (bytesDiff >= 0) {
        _speedBps = bytesDiff / diff.inSeconds;
      }
      _lastBytes = widget.task.downloadedBytes;
      _lastTime = now;
    } else if (widget.task.downloadedBytes < _lastBytes) {
      // Reset if task restarted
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
    final isDone = status == DownloadStatus.completed;
    final isCanceled = status == DownloadStatus.canceled;
    final isFailed = status == DownloadStatus.failed;
    final statusColor = _statusColor(status, colors);

    return AppCardSurface(
      onTap: isFailed ? () => _showErrorDetailsSheet(context, ref, task) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (status == DownloadStatus.downloading)
                  AppProgressIndicator(
                    type: AppProgressType.circular,
                    value:
                        (task.totalBytes > 0 ||
                            (task.isManga && task.pageUrls.isNotEmpty))
                        ? task.progress
                        : null,
                    strokeWidth: 2.5,
                    color: colors.primary,
                    trackColor: colors.primary.withValues(alpha: 0.14),
                  ),
                Icon(_statusIcon(status), size: 22, color: statusColor),
              ],
            ),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _primaryMetaText(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isFailed
                              ? colors.error
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (_secondaryMetaText() != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        _secondaryMetaText()!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: status == DownloadStatus.downloading
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: status == DownloadStatus.downloading
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
                if (!isDone && !isCanceled) ...[
                  const SizedBox(height: 10),
                  AppProgressIndicator(
                    type: AppProgressType.linear,
                    value:
                        (task.totalBytes > 0 ||
                            (task.isManga && task.pageUrls.isNotEmpty))
                        ? task.progress
                        : null,
                    height: 3.5,
                    style: (status == DownloadStatus.downloading)
                        ? AppProgressStyle.wavy
                        : AppProgressStyle.classic,
                    color: _progressColor(status, colors),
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
          if (isDone)
            AppIconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              foregroundColor: colors.error,
              radius: 999,
              onPressed: () => ref
                  .read(downloadManagerProvider.notifier)
                  .cancelDownload(task.id),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status == DownloadStatus.downloading ||
                    status == DownloadStatus.pending)
                  AppIconButton(
                    icon: const Icon(Icons.pause_rounded),
                    foregroundColor: colors.onSurfaceVariant,
                    radius: 999,
                    onPressed: () => ref
                        .read(downloadManagerProvider.notifier)
                        .pauseDownload(task.id),
                  ),
                if (status == DownloadStatus.failed)
                  AppIconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    foregroundColor: colors.primary,
                    radius: 999,
                    onPressed: () => ref
                        .read(downloadManagerProvider.notifier)
                        .startDownload(task),
                  )
                else if (status == DownloadStatus.paused ||
                    status == DownloadStatus.canceled)
                  AppIconButton(
                    icon: const Icon(Icons.play_arrow_rounded),
                    foregroundColor: colors.onSurfaceVariant,
                    radius: 999,
                    onPressed: () => ref
                        .read(downloadManagerProvider.notifier)
                        .startDownload(task),
                  ),
                const SizedBox(width: 2),
                AppIconButton(
                  icon: const Icon(Icons.close_rounded),
                  foregroundColor: colors.error,
                  radius: 999,
                  onPressed: () => ref
                      .read(downloadManagerProvider.notifier)
                      .cancelDownload(task.id),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showErrorDetailsSheet(
    BuildContext context,
    WidgetRef ref,
    DownloadTask task,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final error = task.errorReason?.trim() ?? 'Unknown error occurred.';

    final isRateLimit =
        error.toLowerCase().contains('429') ||
        error.toLowerCase().contains('rate limit') ||
        error.toLowerCase().contains('throttl');
    final isForbidden =
        error.toLowerCase().contains('403') ||
        error.toLowerCase().contains('forbidden') ||
        error.toLowerCase().contains('expired');
    final isNetwork =
        error.toLowerCase().contains('network') ||
        error.toLowerCase().contains('connection') ||
        error.toLowerCase().contains('timeout') ||
        error.toLowerCase().contains('socket');

    final suggestion = isRateLimit
        ? 'Rate limited (HTTP 429). Wait a few seconds or lower concurrent downloads in Settings.'
        : isForbidden
        ? 'Stream URL expired (HTTP 403). Tap Resume to refresh or re-open the episode.'
        : isNetwork
        ? 'Connection dropped. Check your network and tap Resume.'
        : 'Tap Resume to retry downloading remaining segments.';

    AppBottomSheet.show(
      context: context,
      title: 'Download Interrupted',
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: colors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${(task.progress * 100).toStringAsFixed(0)}% preserved (${_mb(task.downloadedBytes)} MB)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: colors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        error,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                          height: 1.35,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: colors.onSurfaceVariant,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        suggestion,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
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
                  label: 'Resume',
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  onTap: () {
                    final notifier = ref.read(downloadManagerProvider.notifier);
                    Navigator.of(sheetContext).pop();
                    notifier.startDownload(task);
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
                  label: 'Delete',
                  tooltip: 'Delete',
                  isDestructive: true,
                  onTap: () {
                    final notifier = ref.read(downloadManagerProvider.notifier);
                    Navigator.of(sheetContext).pop();
                    notifier.cancelDownload(task.id);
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

  Color _progressColor(DownloadStatus s, ColorScheme c) => switch (s) {
    DownloadStatus.failed => c.error,
    DownloadStatus.paused => Colors.orange,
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
      return '${_mb(task.downloadedBytes)} / ${_mb(task.totalBytes)} MB';
    }
    if (task.totalSegments > 0) {
      return '${task.downloadedSegments} / ${task.totalSegments} seg';
    }
    return '${_mb(task.downloadedBytes)} MB';
  }

  String? _secondaryMetaText() {
    final task = widget.task;
    final hasDeterminate =
        task.totalBytes > 0 ||
        task.totalSegments > 0 ||
        (task.isManga && task.pageUrls.isNotEmpty);
    if (task.status == DownloadStatus.paused) {
      if (hasDeterminate) {
        return '${(task.progress * 100).toStringAsFixed(0)}% · Paused';
      }
      return 'Paused';
    }
    if (task.status == DownloadStatus.downloading) {
      final parts = <String>[];
      if (hasDeterminate) {
        parts.add('${(task.progress * 100).toStringAsFixed(0)}%');
      }
      if (_speedBps > 0) {
        parts.add(_formatSpeed(_speedBps));
        if (task.totalBytes > 0) {
          final remaining = task.totalBytes - task.downloadedBytes;
          if (remaining > 0) {
            final secs = remaining / _speedBps;
            if (!secs.isInfinite && !secs.isNaN) {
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

// ─── Offline Files Tab ────────────────────────────────────────────────────────

class _DownloadedFilesTab extends ConsumerStatefulWidget {
  const _DownloadedFilesTab();

  @override
  ConsumerState<_DownloadedFilesTab> createState() =>
      _DownloadedFilesTabState();
}

class _DownloadedFilesTabState extends ConsumerState<_DownloadedFilesTab> {
  late Future<List<OfflineItem>> _itemsFuture;
  _OfflineFilter _filter = _OfflineFilter.anime;
  bool _checkedLegacyMigration = false;

  static const _mediaTypeFolders = {'anime', 'manga', 'movie', 'tv', 'novel'};

  @override
  void initState() {
    super.initState();
    _itemsFuture = _getItems();
  }

  static bool _isVideoFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') || lower.endsWith('.mkv');
  }

  static bool _isCbzFile(String path) => path.toLowerCase().endsWith('.cbz');

  static bool _isImageFile(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }

  Future<int> _dirSize(Directory dir) async {
    int total = 0;
    await for (final entity in dir.list(recursive: false)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  Future<void> _checkLegacyRootItems(Directory rootDir) async {
    final entities = await rootDir.list().toList();
    final legacyItems = entities.where((e) {
      final name = e.path.split('/').last;
      if (name.startsWith('.')) return false;
      return !(e is Directory &&
          _mediaTypeFolders.contains(name.toLowerCase()));
    }).toList();

    if (legacyItems.isEmpty || !mounted) return;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    await AppBottomSheet.show(
      context: context,
      title: 'Organize Existing Downloads',
      titleIcon: Icons.drive_file_move_outlined,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Downloads are now organized into media-type folders (Anime/, Manga/, etc.). '
              'Found ${legacyItems.length} item${legacyItems.length == 1 ? '' : 's'} directly in your root download folder.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Later',
                  variant: AppButtonVariant.outlined,
                  isExpanded: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Move to Anime/',
                  icon: Icons.drive_file_move_rounded,
                  isExpanded: true,
                  onPressed: () async {
                    Navigator.of(context).pop();
                    final animeDir = Directory('${rootDir.path}/Anime');
                    if (!await animeDir.exists()) {
                      await animeDir.create(recursive: true);
                    }
                    for (final entity in legacyItems) {
                      final name = entity.path.split('/').last;
                      final targetPath = '${animeDir.path}/$name';
                      try {
                        await entity.rename(targetPath);
                      } catch (_) {}
                    }
                    if (mounted) {
                      setState(() {
                        _itemsFuture = _getItems();
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<bool> _isImageChapterDir(Directory dir) async {
    await for (final entity in dir.list(recursive: false)) {
      if (entity is File && _isImageFile(entity.path)) return true;
    }
    return false;
  }

  Future<List<OfflineItem>> _getItems() async {
    final prefs = await ref.read(downloadPrefsProvider.future);
    final rootDir = Directory(prefs.downloadPath);
    if (!await rootDir.exists()) return [];

    if (!_checkedLegacyMigration) {
      _checkedLegacyMigration = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkLegacyRootItems(rootDir);
      });
    }

    final items = <OfflineItem>[];
    final dirsToScan = <(Directory, OfflineMediaType?)>[
      (rootDir, null),
      if (await Directory('${rootDir.path}/Anime').exists())
        (Directory('${rootDir.path}/Anime'), OfflineMediaType.anime),
      if (await Directory('${rootDir.path}/Manga').exists())
        (Directory('${rootDir.path}/Manga'), OfflineMediaType.manga),
    ];

    for (final (scanDir, forcedType) in dirsToScan) {
      final entities = await scanDir.list().toList();
      for (final entity in entities) {
        final baseName = entity.path.split('/').last;
        if (forcedType == null &&
            entity is Directory &&
            (baseName == 'Anime' || baseName == 'Manga')) {
          continue;
        }

        if (entity is File) {
          if (_isVideoFile(entity.path)) {
            final name = baseName.replaceAll(
              RegExp(r'\.(mp4|mkv)$', caseSensitive: false),
              '',
            );
            items.add(
              OfflineFile(
                name,
                forcedType ?? OfflineMediaType.anime,
                entity,
                await entity.length(),
              ),
            );
          } else if (_isCbzFile(entity.path)) {
            final name = baseName.replaceAll(
              RegExp(r'\.cbz$', caseSensitive: false),
              '',
            );
            items.add(
              OfflineFile(
                name,
                forcedType ?? OfflineMediaType.manga,
                entity,
                await entity.length(),
              ),
            );
          }
        } else if (entity is Directory) {
          if (await _isImageChapterDir(entity)) {
            final size = await _dirSize(entity);
            items.add(
              OfflineFile(
                baseName,
                forcedType ?? OfflineMediaType.manga,
                entity,
                size,
              ),
            );
            continue;
          }

          final subEntities = await entity.list(recursive: false).toList();
          final animeFiles = <OfflineFile>[];
          final mangaFiles = <OfflineFile>[];
          int animeSize = 0;
          int mangaSize = 0;

          for (final sub in subEntities) {
            final subName = sub.path.split('/').last;
            if (sub is File && _isVideoFile(sub.path)) {
              final name = subName.replaceAll(
                RegExp(r'\.(mp4|mkv)$', caseSensitive: false),
                '',
              );
              final size = await sub.length();
              animeFiles.add(
                OfflineFile(
                  name,
                  OfflineMediaType.anime,
                  sub,
                  size,
                  parentTitle: baseName,
                ),
              );
              animeSize += size;
            } else if (sub is File && _isCbzFile(sub.path)) {
              final name = subName.replaceAll(
                RegExp(r'\.cbz$', caseSensitive: false),
                '',
              );
              final size = await sub.length();
              mangaFiles.add(
                OfflineFile(
                  name,
                  OfflineMediaType.manga,
                  sub,
                  size,
                  parentTitle: baseName,
                ),
              );
              mangaSize += size;
            } else if (sub is Directory && await _isImageChapterDir(sub)) {
              final size = await _dirSize(sub);
              mangaFiles.add(
                OfflineFile(
                  subName,
                  OfflineMediaType.manga,
                  sub,
                  size,
                  parentTitle: baseName,
                ),
              );
              mangaSize += size;
            }
          }

          if (animeFiles.isNotEmpty) {
            animeFiles.sort((a, b) => a.name.compareTo(b.name));
            items.add(
              OfflineFolder(
                baseName,
                OfflineMediaType.anime,
                entity,
                animeFiles,
                animeSize,
              ),
            );
          }
          if (mangaFiles.isNotEmpty) {
            mangaFiles.sort((a, b) => a.name.compareTo(b.name));
            items.add(
              OfflineFolder(
                baseName,
                OfflineMediaType.manga,
                entity,
                mangaFiles,
                mangaSize,
              ),
            );
          }
        }
      }
    }

    items.sort((a, b) {
      if (a is OfflineFolder && b is OfflineFile) return -1;
      if (a is OfflineFile && b is OfflineFolder) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return items;
  }

  double _parseEpisodeNumber(String name, int fallback) {
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(name);
    return double.tryParse(match?.group(1) ?? '') ?? fallback.toDouble();
  }

  void _openItem(OfflineFile item, {List<OfflineFile>? siblings}) {
    if (item.mediaType == OfflineMediaType.manga) {
      context.pushReader(
        ReaderModeOffline(
          filePath: item.entity.path,
          title: item.parentTitle ?? item.name,
          chapterTitle: item.name,
        ),
      );
      return;
    }

    final tasks =
        ref.read(downloadTasksProvider).value ?? const <DownloadTask>[];
    final taskByPath = {for (final t in tasks) t.savePath: t};
    final matchedTask = taskByPath[item.entity.path];

    final files = siblings ?? [item];
    final episodes = <UnifiedEpisode>[];
    final filePaths = <String, String>{};
    UnifiedEpisode? activeEp;

    for (var i = 0; i < files.length; i++) {
      final f = files[i];
      final t = taskByPath[f.entity.path];
      final epNum = t?.episodeNumber ?? _parseEpisodeNumber(f.name, i + 1);
      final ep = UnifiedEpisode(
        id: f.entity.path,
        number: epNum,
        title: t?.chapterTitle.isNotEmpty == true ? t!.chapterTitle : f.name,
      );
      episodes.add(ep);
      filePaths[ep.id] = f.entity.path;
      if (f.entity.path == item.entity.path) activeEp = ep;
    }

    final title = matchedTask?.mediaTitle ?? item.parentTitle ?? item.name;
    final media = UnifiedMedia(
      id: matchedTask?.mediaId ?? 'local_${title.hashCode}',
      type: MediaType.ANIME,
      title: MediaTitle(english: title),
    );

    context.pushPlayer(
      PlayerModeOffline(
        filePath: item.entity.path,
        title: item.name,
        media: media,
        episode: activeEp,
        episodes: episodes,
        episodeFilePaths: filePaths,
      ),
    );
  }

  Future<void> _openExternal(File file) async {
    final result = await OpenFile.open(file.path);
    if (result.type != ResultType.done && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
    }
  }

  void _showDeleteSheet({
    required BuildContext context,
    required String title,
    required String message,
    required Future<void> Function() onDelete,
  }) {
    AppBottomSheet.show(
      context: context,
      title: title,
      useRootNavigator: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.tonal,
                  isExpanded: true,
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Delete',
                  variant: AppButtonVariant.destructive,
                  isExpanded: true,
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final nav = Navigator.of(context, rootNavigator: true);
                    try {
                      await onDelete();
                      nav.pop();
                    } catch (e) {
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text('Failed to delete: $e')),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDeleteFile(BuildContext context, OfflineFile item) {
    _showDeleteSheet(
      context: context,
      title: 'Delete Episode?',
      message: 'This will permanently remove ${item.name}.',
      onDelete: () async {
        await item.entity.delete(recursive: true);
        setState(() {
          _itemsFuture = _getItems();
        });
      },
    );
  }

  void _confirmDeleteFolder(BuildContext context, OfflineFolder item) {
    _showDeleteSheet(
      context: context,
      title: 'Delete Folder?',
      message:
          'This will permanently remove all ${item.files.length} episodes in ${item.name}.',
      onDelete: () async {
        await item.directory.delete(recursive: true);
        setState(() {
          _itemsFuture = _getItems();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    ref.listen<AsyncValue<List<DownloadTask>>>(downloadTasksProvider, (
      prev,
      next,
    ) {
      final prevCompleted =
          prev?.value
              ?.where((t) => t.status == DownloadStatus.completed)
              .length ??
          0;
      final nextCompleted =
          next.value
              ?.where((t) => t.status == DownloadStatus.completed)
              .length ??
          0;
      if (nextCompleted != prevCompleted && mounted) {
        setState(() => _itemsFuture = _getItems());
      }
    });

    ref.listen<AsyncValue<DownloadPrefs>>(downloadPrefsProvider, (prev, next) {
      if (prev?.value?.downloadPath != next.value?.downloadPath && mounted) {
        setState(() => _itemsFuture = _getItems());
      }
    });

    return FutureBuilder<List<OfflineItem>>(
      future: _itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
            ),
          );
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final allItems = snapshot.data ?? [];
        final items = switch (_filter) {
          _OfflineFilter.all => allItems,
          _OfflineFilter.anime =>
            allItems
                .where((i) => i.mediaType == OfflineMediaType.anime)
                .toList(),
          _OfflineFilter.manga =>
            allItems
                .where((i) => i.mediaType == OfflineMediaType.manga)
                .toList(),
        };

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppButtonGroup<_OfflineFilter>(
                  height: 32,
                  segments: const [
                    ButtonSegment(
                      value: _OfflineFilter.all,
                      label: Text('All'),
                    ),
                    ButtonSegment(
                      value: _OfflineFilter.anime,
                      label: Text('Anime'),
                    ),
                    ButtonSegment(
                      value: _OfflineFilter.manga,
                      label: Text('Manga'),
                    ),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (set) =>
                      setState(() => _filter = set.first),
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.video_library_outlined,
                      title: 'No downloaded files',
                      subtitle:
                          'Downloaded episodes and chapters will appear here.',
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 80, top: 6),
                      child: AppCardGroup(
                        children: items.map((item) {
                          if (item is OfflineFolder) {
                            final sizeStr =
                                (item.totalSizeBytes / (1024 * 1024))
                                    .toStringAsFixed(1);
                            final unit =
                                item.mediaType == OfflineMediaType.manga
                                ? 'chapters'
                                : 'episodes';
                            return AppCardSurface(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Theme(
                                  data: theme.copyWith(
                                    dividerColor: Colors.transparent,
                                  ),
                                  child: ExpansionTile(
                                    leading: Icon(
                                      item.mediaType == OfflineMediaType.manga
                                          ? Icons.menu_book_rounded
                                          : Icons.folder_open_rounded,
                                      color: colors.primary,
                                      size: 26,
                                    ),
                                    title: Text(
                                      item.name,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    subtitle: Text(
                                      '${item.files.length} $unit · $sizeStr MB',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                    childrenPadding: const EdgeInsets.only(
                                      left: 12,
                                    ),
                                    children: [
                                      for (final fileItem in item.files)
                                        _buildFileTile(
                                          context,
                                          fileItem,
                                          theme,
                                          colors,
                                          siblings: item.files,
                                        ),
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 12,
                                          bottom: 12,
                                        ),
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: AppButton(
                                            label: 'Delete Folder',
                                            icon: Icons.delete_outline_rounded,
                                            variant:
                                                AppButtonVariant.destructive,
                                            size: AppButtonSize.small,
                                            onPressed: () =>
                                                _confirmDeleteFolder(
                                                  context,
                                                  item,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          } else if (item is OfflineFile) {
                            return _buildFileTile(context, item, theme, colors);
                          }
                          return const SizedBox.shrink();
                        }).toList(),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFileTile(
    BuildContext context,
    OfflineFile item,
    ThemeData theme,
    ColorScheme colors, {
    List<OfflineFile>? siblings,
  }) {
    final sizeStr = (item.sizeBytes / (1024 * 1024)).toStringAsFixed(1);

    return AppCardSurface(
      onTap: () => _openItem(item, siblings: siblings),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(
            item.mediaType == OfflineMediaType.manga
                ? Icons.menu_book_rounded
                : Icons.play_circle_outline_rounded,
            size: 24,
            color: colors.primary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$sizeStr MB',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert_rounded,
              color: colors.onSurfaceVariant,
              size: 20,
            ),
            onSelected: (val) {
              if (val == 'play') _openItem(item, siblings: siblings);
              if (val == 'external' && item.file != null) {
                _openExternal(item.file!);
              }
              if (val == 'delete') _confirmDeleteFile(context, item);
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'play',
                child: Row(
                  children: [
                    Icon(
                      item.mediaType == OfflineMediaType.manga
                          ? Icons.menu_book_rounded
                          : Icons.play_arrow_rounded,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      item.mediaType == OfflineMediaType.manga
                          ? 'Read in ShonenX'
                          : 'Play in ShonenX',
                    ),
                  ],
                ),
              ),
              if (item.file != null)
                const PopupMenuItem(
                  value: 'external',
                  child: Row(
                    children: [
                      Icon(Icons.open_in_new_rounded, size: 20),
                      SizedBox(width: 12),
                      Text('Open Externally'),
                    ],
                  ),
                ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: colors.error,
                    ),
                    const SizedBox(width: 12),
                    Text('Delete', style: TextStyle(color: colors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
