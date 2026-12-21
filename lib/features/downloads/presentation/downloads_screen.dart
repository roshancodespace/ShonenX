import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/shell/shell_floating_insets.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/presentation/debug_download_button.dart';
import 'package:shonenx/features/downloads/presentation/download_layout.dart';
import 'package:shonenx/features/downloads/presentation/download_queue.dart';
import 'package:shonenx/features/downloads/presentation/offline_folder_view.dart';
import 'package:shonenx/features/downloads/presentation/offline_item_row.dart';
import 'package:shonenx/features/downloads/presentation/offline_library.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_sidebar.dart';
import 'package:shonenx/shared/widgets/app_group.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key, this.initialQueue, this.initialFilePath});

  final bool? initialQueue;
  final String? initialFilePath;

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  late bool _isOffline = widget.initialQueue != true;

  bool _openedNotificationFolder = false;

  @override
  void initState() {
    super.initState();
    final path = widget.initialFilePath;
    if (path != null) {
      ref.listenManual(offlineDownloadsProvider, (_, next) {
        if (!mounted || _openedNotificationFolder) return;
        final data = next.value;
        if (data == null) return;
        _openedNotificationFolder = true;
        final folder = data.items
            .whereType<OfflineFolder>()
            .where(
              (folder) =>
                  folder.files.any((file) => p.equals(file.entity.path, path)),
            )
            .firstOrNull;
        if (folder != null) _openFolder(folder);
      }, fireImmediately: true);
    }
  }

  @override
  void didUpdateWidget(covariant DownloadsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQueue != null &&
        widget.initialQueue != oldWidget.initialQueue) {
      _isOffline = !widget.initialQueue!;
      _selectedFolder = null;
    }
  }

  OfflineMediaType? _filter;
  OfflineFolder? _selectedFolder;

  void _openFolder(OfflineFolder folder) =>
      setState(() => _selectedFolder = folder);

  void _closeFolder() => setState(() => _selectedFolder = null);

  void _filterLibrary(OfflineMediaType? filter) {
    setState(() {
      _filter = filter;
      if (filter != null && _selectedFolder?.mediaType != filter) {
        _selectedFolder = null;
      }
    });
  }

  OfflineFolder? _findFolder(OfflineDownloads data, OfflineFolder selection) {
    final key = offlineItemKey(selection);
    return data.items
        .whereType<OfflineFolder>()
        .where((folder) => offlineItemKey(folder) == key)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = useWideDownloadsLayout(context);
    const padding = AppPageInsets.horizontal;
    final managerReady = ref.watch(
      downloadManagerProvider.select((state) => state.hasValue),
    );
    final queueCount = ref.watch(
      downloadTasksProvider.select((state) => state.value?.length ?? 0),
    );
    final offlineCount = ref.watch(
      offlineDownloadsProvider.select(
        (state) => state.value?.items.length ?? 0,
      ),
    );
    final l10n = context.l10n;
    final tabs = [
      AppActionItem(
        icon: Icons.downloading_rounded,
        label: l10n.downloadsQueue,
        badge: queueCount == 0 ? null : '$queueCount',
        isSelected: !_isOffline,
        onTap: () => setState(() => _isOffline = false),
      ),
      AppActionItem(
        icon: Icons.folder_outlined,
        activeIcon: Icons.folder_rounded,
        label: l10n.downloadsOfflineFiles,
        badge: offlineCount == 0 ? null : '$offlineCount',
        isSelected: _isOffline,
        onTap: () => setState(() => _isOffline = true),
      ),
    ];
    final filters = OfflineFilters(
      selected: _filter,
      onChanged: _filterLibrary,
    );
    void refresh() => ref.invalidate(offlineDownloadsProvider);

    final selection = _selectedFolder;
    OfflineFolder? folder;
    if (selection != null) {
      ref.listen(offlineDownloadsProvider, (_, next) {
        if (next case AsyncData(:final value)
            when _findFolder(value, selection) == null &&
                identical(selection, _selectedFolder)) {
          _closeFolder();
        }
      });
      if (_isOffline) {
        folder = ref.watch(
          offlineDownloadsProvider.select((state) {
            final data = state.value;
            return data == null ? selection : _findFolder(data, selection);
          }),
        );
      }
    }
    final showFolder = folder != null;
    final compactDetail = !isWide && showFolder;

    final library = IndexedStack(
      index: _isOffline ? 1 : 0,
      children: [
        if (_isOffline) const SizedBox.shrink() else const DownloadQueue(),
        OfflineLibrary(
          isVisible: _isOffline,
          filter: _filter,
          onOpenFolder: _openFolder,
        ),
      ],
    );

    final content = Stack(
      fit: StackFit.expand,
      children: [
        Visibility(visible: !showFolder, maintainState: true, child: library),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            fit: StackFit.expand,
            children: [
              for (final child in [...previous, ?current])
                ExcludeFocus(
                  key: child.key,
                  excluding: child != current,
                  child: ExcludeSemantics(
                    excluding: child != current,
                    child: IgnorePointer(
                      ignoring: child != current,
                      child: child,
                    ),
                  ),
                ),
            ],
          ),
          child: folder == null
              ? const SizedBox.shrink()
              : Padding(
                  key: offlineItemKey(folder),
                  padding: EdgeInsets.only(
                    top: isWide ? 0 : ShellFloatingInsets.of(context).top,
                  ),
                  child: OfflineFolderView(
                    folder: folder,
                    onClose: _closeFolder,
                    isActive: () =>
                        mounted &&
                        _isOffline &&
                        identical(selection, _selectedFolder),
                  ),
                ),
        ),
      ],
    );

    late final sidebarControls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGroup.cards(
          padding: EdgeInsets.zero,
          children: [
            for (final (index, tab) in tabs.indexed)
              AppSidebarTile(
                title: tab.label!,
                icon: tab.isSelected ? tab.activeIcon ?? tab.icon : tab.icon,
                count: tab.badge == null
                    ? null
                    : index == 0
                    ? queueCount
                    : offlineCount,
                selected: tab.isSelected,
                onTap: tab.onTap,
              ),
          ],
        ),
        const SizedBox(height: 16),
        _DownloadOverview(isOffline: _isOffline),
        const SizedBox(height: 16),
        if (_isOffline) ...[
          AppSidebarSection(title: l10n.commonFilter, child: filters),
          const SizedBox(height: 12),
          AppButton(
            label: l10n.commonRefresh,
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.tonal,
            onPressed: refresh,
          ),
        ] else
          const Align(
            alignment: Alignment.centerLeft,
            child: DownloadQueueActions(),
          ),
      ],
    );

    return PopScope(
      canPop: !showFolder,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && showFolder) _closeFolder();
      },
      child: AppScaffold(
        showBackButton: false,
        title: compactDetail ? null : l10n.downloadsTitle,
        actions: isWide || compactDetail
            ? null
            : [
                if (_isOffline)
                  IconButton(
                    tooltip: l10n.commonRefresh,
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed: refresh,
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(right: padding),
                    child: const DownloadQueueActions(),
                  ),
              ],
        barBottom: isWide || compactDetail
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(50),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(padding, 0, padding, 10),
                  child: AppActionButtonGroup(
                    expandItems: true,
                    variant: AppActionGroupVariant.surface,
                    height: 40,
                    items: tabs,
                  ),
                ),
              ),
        body: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 280,
                    child: showFolder
                        ? OfflineLibrary(
                            isVisible: true,
                            filter: _filter,
                            onOpenFolder: _openFolder,
                            selectedFolder: folder,
                            sidebarHeader: sidebarControls,
                          )
                        : AppSidebar(child: sidebarControls),
                  ),
                  const SizedBox(width: AppPageInsets.paneGap),
                  Expanded(child: content),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isOffline && !showFolder)
                    Padding(
                      padding: AppPageInsets.sides.copyWith(
                        top: AppPageInsets.top,
                        bottom: 6,
                      ),
                      child: filters,
                    ),
                  Expanded(child: content),
                ],
              ),
        floatingActionButton: !showFolder && kDebugMode && managerReady
            ? const DebugDownloadButton()
            : null,
      ),
    );
  }
}

class _DownloadOverview extends ConsumerWidget {
  const _DownloadOverview({required this.isOffline});

  final bool isOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = isOffline ? _offlineStats(ref) : _queueStats(ref);
    final theme = Theme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final (label, value) in stats)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.textTheme.labelSmall),
              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
      ],
    );
  }

  List<(String, String)> _offlineStats(WidgetRef ref) {
    final (files, bytes) = ref.watch(
      offlineDownloadsProvider.select((state) {
        var files = 0;
        var bytes = 0;
        for (final item in state.value?.items ?? const <OfflineItem>[]) {
          switch (item) {
            case OfflineFolder():
              files += item.files.length;
              bytes += item.totalSizeBytes;
            case OfflineFile():
              files++;
              bytes += item.sizeBytes;
          }
        }
        return (files, bytes);
      }),
    );
    return [('Files', '$files'), ('Storage', formatDownloadSize(bytes))];
  }

  List<(String, String)> _queueStats(WidgetRef ref) {
    final (active, failed, bytes) = ref.watch(
      downloadTasksProvider.select((state) {
        var active = 0;
        var failed = 0;
        var bytes = 0;
        for (final task in state.value ?? const <DownloadTask>[]) {
          bytes += task.downloadedBytes;
          switch (task.status) {
            case DownloadStatus.downloading || DownloadStatus.pending:
              active++;
            case DownloadStatus.failed:
              failed++;
            default:
              break;
          }
        }
        return (active, failed, bytes);
      }),
    );
    return [
      ('Active', '$active'),
      ('Failed', '$failed'),
      ('Received', formatDownloadSize(bytes)),
    ];
  }
}
