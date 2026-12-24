
import 'dart:async';
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/presentation/download_layout.dart';
import 'package:shonenx/features/downloads/presentation/offline_item_row.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_group.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

class OfflineLibrary extends ConsumerStatefulWidget {
  const OfflineLibrary({
    super.key,
    required this.isVisible,
    required this.onOpenFolder,
    this.filter,
    this.sidebarHeader,
    this.selectedFolder,
  });

  final bool isVisible;
  final ValueChanged<OfflineFolder> onOpenFolder;
  final OfflineMediaType? filter;
  final Widget? sidebarHeader;
  final OfflineFolder? selectedFolder;

  @override
  ConsumerState<OfflineLibrary> createState() => _OfflineLibraryState();
}

class _OfflineLibraryState extends ConsumerState<OfflineLibrary> {
  final _promptedPaths = <String>{};

  Future<void> _refresh() async {
    try {
      ref.invalidate(offlineDownloadsProvider);
      await ref.read(offlineDownloadsProvider.future);
    } catch (_) {}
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

    var move = false;
    await ConfirmationBottomSheet.show(
      context,
      title: context.t.downloads.organizeExistingDownloads,
      message: context.t.downloads.moveExistingDownloadsIntoAnime,
      confirmText: 'Move Files',
      cancelText: 'Later',
      onConfirm: () => move = true,
    );
    if (!mounted || !move) return;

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

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    final state = ref.watch(offlineDownloadsProvider);
    final data = state.value;
    final allItems = data?.items ?? const <OfflineItem>[];
    final filter = widget.filter;
    final items = filter == null
        ? allItems
        : allItems.where((item) => item.mediaType == filter).toList();

    final header = widget.sidebarHeader;
    if (header == null &&
        !state.isLoading &&
        !state.hasError &&
        data != null &&
        data.legacyItems.isNotEmpty &&
        !_promptedPaths.contains(data.rootPath)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_offerLegacyMigration(data));
      });
    }

    final showGrid = header == null && useWideDownloadsLayout(context);
    final padding = header == null
        ? downloadListPadding(context)
        : EdgeInsetsDirectional.only(
            start: AppPageInsets.horizontal,
            bottom: AppPageInsets.bottomOf(context),
          );
    final selected = widget.selectedFolder;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        key: PageStorageKey(
          header == null ? 'offline-downloads' : 'offline-downloads-sidebar',
        ),
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (header != null)
            SliverPadding(
              padding: const EdgeInsetsDirectional.only(
                start: AppPageInsets.horizontal,
                top: AppPageInsets.top,
                bottom: 16,
              ),
              sliver: SliverToBoxAdapter(child: header),
            ),
          if (state.hasError && items.isNotEmpty)
            SliverPadding(
              padding: padding
                  .resolve(Directionality.of(context))
                  .copyWith(bottom: 8),
              sliver: SliverToBoxAdapter(
                child: Text('Could not refresh downloads: ${state.error}'),
              ),
            ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(
                state,
                isFiltered: filter != null && allItems.isNotEmpty,
              ),
            )
          else if (showGrid)
            SliverPadding(
              padding: padding,
              sliver: _OfflineGrid(
                items: items,
                onOpenFolder: widget.onOpenFolder,
              ),
            )
          else
            DownloadCardSliver(
              padding: padding,
              itemCount: items.length,
              itemKey: (index) => offlineItemKey(items[index]),
              itemBuilder: (_, index) => OfflineItemRow(
                item: items[index],
                selected:
                    selected != null &&
                    offlineItemKey(items[index]) == offlineItemKey(selected),
                onOpenFolder: widget.onOpenFolder,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    AsyncValue<OfflineDownloads> state, {
    required bool isFiltered,
  }) {
    if (state.hasError) {
      return AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: context.t.downloads.couldNotLoadFiles,
        subtitle: state.error.toString(),
        action: AppButton(
          label: context.t.common.retry,
          icon: Icons.refresh_rounded,
          variant: AppButtonVariant.tonal,
          onPressed: _refresh,
        ),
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
    if (isFiltered) {
      return AppEmptyState(
        icon: Icons.video_library_outlined,
        title: context.t.downloads.noMatchingFiles,
        subtitle: context.t.downloads.chooseDifferentMediaFilterSee,
      );
    }
    return AppEmptyState(
      icon: Icons.video_library_outlined,
      title: context.t.downloads.noFiles,
      subtitle: context.t.downloads.downloadedFilesSubtitle,
    );
  }
}

class OfflineFilters extends StatelessWidget {
  const OfflineFilters({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final OfflineMediaType? selected;
  final ValueChanged<OfflineMediaType?> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppGroup.chips(
      runSpacing: 6,
      children: [
        for (final (filter, label) in [
          (null, 'All'),
          (OfflineMediaType.anime, 'Video'),
          (OfflineMediaType.manga, 'Manga'),
          (OfflineMediaType.novel, 'Novel'),
        ])
          AppChip(
            label: label,
            selected: selected == filter,
            showCheckmark: false,
            showBorder: false,
            onSelected: (_) => onChanged(filter),
          ),
      ],
    );
  }
}

class _OfflineGrid extends ConsumerWidget {
  const _OfflineGrid({required this.items, required this.onOpenFolder});

  final List<OfflineItem> items;
  final ValueChanged<OfflineFolder> onOpenFolder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(
      uiPrefsProvider.select((prefs) => prefs.settingsStyle),
    );
    final isClassic = style == SettingsStyle.classic;
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = scaler.scale(
      theme.textTheme.titleSmall?.fontSize ?? 14,
    );
    final detailHeight = scaler.scale(
      theme.textTheme.bodySmall?.fontSize ?? 12,
    );
    final rowHeight = (24 + titleHeight * 3 + detailHeight * 1.5).clamp(
      86.0,
      double.infinity,
    );
    final gap = isClassic ? 6.0 : 3.0;
    final indices = {
      for (var index = 0; index < items.length; index++)
        offlineItemKey(items[index]): index,
    };

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.crossAxisExtent >= 900 ? 3 : 2;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: rowHeight,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
          ),
          itemCount: items.length,
          findChildIndexCallback: (key) => indices[key],
          itemBuilder: (_, index) => AppCardScope(
            key: offlineItemKey(items[index]),
            style: style,
            position: AppCardPosition.single,
            child: OfflineItemRow(
              item: items[index],
              onOpenFolder: onOpenFolder,
              borderRadius: AppCardGrid.radiusForIndex(
                index: index,
                itemCount: items.length,
                crossAxisCount: columns,
                isClassic: isClassic,
              ),
              border: isClassic
                  ? Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.28,
                      ),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
