import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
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

enum _OfflineFilter { all, video, manga }

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  int _selectedTab = 1;

  @override
  Widget build(BuildContext context) {
    final isOffline = _selectedTab == 1;
    final managerReady = ref.watch(
      downloadManagerProvider.select((state) => state.hasValue),
    );
    final showDebugButton = kDebugMode && managerReady;

    return AppScaffold(
      showBackButton: false,
      title: context.l10n.downloadsTitle,
      actions: [
        if (isOffline)
          IconButton(
            tooltip: context.l10n.commonRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(offlineDownloadsProvider),
          )
        else
          const _QueueActions(),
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
          if (isOffline) const SizedBox.shrink() else const _DownloadQueue(),
          _DownloadedFilesTab(isVisible: isOffline),
        ],
      ),
      floatingActionButton: !showDebugButton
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

class _QueueActions extends ConsumerWidget {
  const _QueueActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          tooltip: context.l10n.downloadsPauseAll,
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
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: AppActionButtonGroup(items: items),
    );
  }
}

class _DownloadQueue extends ConsumerWidget {
  const _DownloadQueue();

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
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (tasks) {
            if (tasks.isEmpty) {
              return AppEmptyState(
                icon: Icons.download_for_offline_outlined,
                title: context.l10n.downloadsQueueEmpty,
                subtitle: context.l10n.downloadsQueueEmptySubtitle,
              );
            }

            return CustomScrollView(
              key: const PageStorageKey('download-queue'),
              physics: const BouncingScrollPhysics(),
              slivers: [
                _DownloadCardSliver(
                  topPadding: 10,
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

class _DownloadCardSliver extends ConsumerWidget {
  const _DownloadCardSliver({
    required this.topPadding,
    required this.itemCount,
    required this.itemKey,
    required this.itemBuilder,
  });

  final double topPadding;
  final int itemCount;
  final Key Function(int index) itemKey;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(
      uiPrefsProvider.select((prefs) => prefs.settingsStyle),
    );
    final isClassic = style == SettingsStyle.classic;
    final horizontal = isClassic ? 10.0 : 12.0;
    final dividerColor = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.35);
    final indices = {
      for (var index = 0; index < itemCount; index++) itemKey(index): index,
    };

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(horizontal, topPadding, horizontal, 80),
      sliver: SliverList.builder(
        itemCount: itemCount,
        findChildIndexCallback: (key) => indices[key],
        itemBuilder: (context, index) => AppCardScope(
          key: itemKey(index),
          style: style,
          position: AppCardPosition.at(index, itemCount),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (index > 0)
                isClassic
                    ? Divider(height: 1, indent: 64, color: dividerColor)
                    : const SizedBox(height: 2),
              itemBuilder(context, index),
            ],
          ),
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
    final isDone = status == DownloadStatus.completed;
    final isCanceled = status == DownloadStatus.canceled;
    final isFailed = status == DownloadStatus.failed;
    final statusColor = _statusColor(status, colors);
    final secondaryMeta = _secondaryMetaText();
    final progress =
        task.totalBytes > 0 ||
            task.totalSegments > 0 ||
            (task.isManga && task.pageUrls.isNotEmpty)
        ? task.progress
        : null;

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
                    value: progress,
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
                    if (secondaryMeta != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        secondaryMeta,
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
                    value: progress,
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
  const _DownloadedFilesTab({required this.isVisible});

  final bool isVisible;

  @override
  ConsumerState<_DownloadedFilesTab> createState() =>
      _DownloadedFilesTabState();
}

class _DownloadedFilesTabState extends ConsumerState<_DownloadedFilesTab> {
  _OfflineFilter _filter = _OfflineFilter.all;
  final _promptedPaths = <String>{};

  Future<void> _refresh() async {
    try {
      ref.invalidate(offlineDownloadsProvider);
      await ref.read(offlineDownloadsProvider.future);
    } catch (_) {
      // The provider's error state is displayed in the tab.
    }
  }

  Future<void> _offerLegacyMigration(OfflineDownloads downloads) async {
    if (!mounted ||
        !widget.isVisible ||
        ref.read(downloadPrefsProvider).value?.downloadPath !=
            downloads.rootPath ||
        !TickerMode.of(context) ||
        ModalRoute.of(context)?.isCurrent != true ||
        !_promptedPaths.add(downloads.rootPath)) {
      return;
    }

    final move = await AppBottomSheet.show<bool>(
      context: context,
      title: 'Organize Existing Downloads',
      titleIcon: Icons.drive_file_move_outlined,
      child: Builder(
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Move existing downloads into the Anime and Manga folders?',
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Later',
                    variant: AppButtonVariant.outlined,
                    isExpanded: true,
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Move Files',
                    icon: Icons.drive_file_move_rounded,
                    isExpanded: true,
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (!mounted || move != true) return;

    try {
      final unfinished = await ref
          .read(downloadRepositoryProvider)
          .getUnfinishedTasks();
      if (!mounted ||
          ref.read(downloadPrefsProvider).value?.downloadPath !=
              downloads.rootPath) {
        return;
      }

      final activePaths = unfinished
          .map((task) => p.normalize(p.absolute(task.savePath)))
          .toList();
      var skipped = 0;
      for (final (:entity, :mediaType) in downloads.legacyItems) {
        final source = p.normalize(p.absolute(entity.path));
        final destination = Directory(
          DownloadFolders.typePath(downloads.rootPath, mediaType.defaultType),
        );
        final target = p.join(destination.path, p.basename(source));

        try {
          if (activePaths.any(
                (path) => path == source || p.isWithin(source, path),
              ) ||
              await FileSystemEntity.type(target, followLinks: false) !=
                  FileSystemEntityType.notFound) {
            skipped++;
            continue;
          }
          await destination.create(recursive: true);
          await entity.rename(target);
        } on FileSystemException {
          skipped++;
        }
      }

      if (mounted && skipped > 0) {
        AppSnackbar.info(
          context,
          '$skipped items stayed in the original folder.',
        );
      }
    } catch (error) {
      if (mounted) {
        AppSnackbar.info(context, 'Could not move downloads: $error');
      }
    } finally {
      if (mounted) unawaited(_refresh());
    }
  }

  double _parseEpisodeNumber(String name, int fallback) {
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(name);
    return double.tryParse(match?.group(1) ?? '') ?? fallback.toDouble();
  }

  Future<void> _openItem(
    OfflineFile item, {
    List<OfflineFile>? siblings,
  }) async {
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

    final tasks = await ref
        .read(downloadRepositoryProvider)
        .getCompletedTasks();
    if (!mounted) return;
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
      type: item.folderType ?? item.mediaType.defaultType,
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

  Future<void> _confirmDelete(
    OfflineItem item, {
    required String title,
    required String message,
  }) async {
    final delete = await AppBottomSheet.show<bool>(
      context: context,
      title: title,
      child: Builder(
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: Theme.of(sheetContext).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.tonal,
                    isExpanded: true,
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Delete',
                    variant: AppButtonVariant.destructive,
                    isExpanded: true,
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (!mounted || delete != true) return;

    try {
      await item.entity.delete(recursive: true);
      if (mounted) await _refresh();
    } catch (error) {
      if (mounted) AppSnackbar.info(context, 'Failed to delete: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offlineDownloadsProvider);
    final data = state.value;
    final allItems = data?.items ?? const <OfflineItem>[];
    final items = switch (_filter) {
      _OfflineFilter.all => allItems,
      _OfflineFilter.video =>
        allItems
            .where((item) => item.mediaType == OfflineMediaType.anime)
            .toList(),
      _OfflineFilter.manga =>
        allItems
            .where((item) => item.mediaType == OfflineMediaType.manga)
            .toList(),
    };

    if (widget.isVisible &&
        !state.isLoading &&
        !state.hasError &&
        data != null &&
        data.legacyItems.isNotEmpty &&
        !_promptedPaths.contains(data.rootPath)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_offerLegacyMigration(data));
      });
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppButtonGroup<_OfflineFilter>(
              height: 32,
              segments: const [
                ButtonSegment(value: _OfflineFilter.all, label: Text('All')),
                ButtonSegment(
                  value: _OfflineFilter.video,
                  label: Text('Video'),
                ),
                ButtonSegment(
                  value: _OfflineFilter.manga,
                  label: Text('Manga'),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (selection) =>
                  setState(() => _filter = selection.first),
            ),
          ),
        ),
        if (state.hasError && items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Could not refresh downloads: ${state.error}'),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              key: const PageStorageKey('offline-downloads'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(state),
                  )
                else
                  _DownloadCardSliver(
                    topPadding: 6,
                    itemCount: items.length,
                    itemKey: (index) => _itemKey(items[index]),
                    itemBuilder: (context, index) {
                      final theme = Theme.of(context);
                      return switch (items[index]) {
                        final OfflineFolder folder => _buildFolderTile(
                          context,
                          folder,
                          theme,
                        ),
                        final OfflineFile file => _buildFileTile(
                          context,
                          file,
                          theme,
                          theme.colorScheme,
                        ),
                      };
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(AsyncValue<OfflineDownloads> state) {
    if (state.hasError) {
      return AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Could not load downloaded files',
        subtitle: state.error.toString(),
      );
    }
    if (state.isLoading && !state.hasValue) {
      return const Center(
        child: AppProgressIndicator(
          type: AppProgressType.circular,
          strokeWidth: 2,
        ),
      );
    }
    return const AppEmptyState(
      icon: Icons.video_library_outlined,
      title: 'No downloaded files',
      subtitle: 'Downloaded episodes and chapters will appear here.',
    );
  }

  PageStorageKey<(String, OfflineMediaType)> _itemKey(OfflineItem item) =>
      PageStorageKey((item.entity.path, item.mediaType));

  Widget _buildFolderTile(
    BuildContext context,
    OfflineFolder item,
    ThemeData theme,
  ) {
    final colors = theme.colorScheme;
    final size = (item.totalSizeBytes / (1024 * 1024)).toStringAsFixed(1);
    final unit = item.mediaType == OfflineMediaType.manga
        ? 'chapters'
        : 'episodes';

    return AppCardSurface(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: _itemKey(item),
            leading: Icon(
              item.mediaType == OfflineMediaType.manga
                  ? Icons.menu_book_rounded
                  : Icons.folder_open_rounded,
              color: colors.primary,
              size: 26,
            ),
            title: Text(
              item.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              '${item.files.length} $unit · $size MB',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            childrenPadding: const EdgeInsets.only(left: 12),
            children: [
              for (final file in item.files)
                _buildFileTile(
                  context,
                  file,
                  theme,
                  colors,
                  siblings: item.files,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AppButton(
                    label: 'Delete Folder',
                    icon: Icons.delete_outline_rounded,
                    variant: AppButtonVariant.destructive,
                    size: AppButtonSize.small,
                    onPressed: () => _confirmDelete(
                      item,
                      title: 'Delete Folder?',
                      message:
                          'This will permanently remove the folder ${item.name} and all of its files.',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
              if (val == 'delete') {
                _confirmDelete(
                  item,
                  title: item.mediaType == OfflineMediaType.manga
                      ? 'Delete Chapter?'
                      : 'Delete Episode?',
                  message: 'This will permanently remove ${item.name}.',
                );
              }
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
