import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/downloads/presentation/offline_item_actions.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class OfflineFolderScreen extends ConsumerWidget {
  const OfflineFolderScreen({super.key, required this.initialFolder});

  final OfflineFolder initialFolder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineAsync = ref.watch(offlineDownloadsProvider);
    final folder = _resolveFolder(offlineAsync.value) ?? initialFolder;
    final folderMissing =
        offlineAsync.hasValue && _resolveFolder(offlineAsync.value) == null;

    if (folderMissing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final hPad = isWide ? 28.0 : 16.0;
    final bannerUrl = folder.banner ?? folder.cover;
    final isManga = folder.mediaType == OfflineMediaType.manga;
    final unit = isManga ? 'chapters' : 'episodes';
    final totalMb = (folder.totalSizeBytes / (1024 * 1024)).toStringAsFixed(1);
    final typeLabel = (folder.folderType?.name ?? folder.mediaType.name)
        .toUpperCase();

    return AppScaffold(
      title: folder.displayTitle,
      subtitle: '${folder.files.length} $unit · $totalMb MB',
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                if (bannerUrl != null)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.16,
                      child: SmartImage(
                        imageUrl: bannerUrl,
                        fit: BoxFit.cover,
                        fadeFromBottom: true,
                        fadeStops: const [0.0, 0.35, 1.0],
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 20),
                  child: _FolderHero(
                    folder: folder,
                    typeLabel: typeLabel,
                    unit: unit,
                    totalMb: totalMb,
                    onPlayFirst: folder.files.isEmpty
                        ? null
                        : () => openOfflineFile(
                            context,
                            ref,
                            folder.files.first,
                            siblings: folder.files,
                            folderTitle: folder.displayTitle,
                          ),
                    onDeleteFolder: () async {
                      final deleted = await confirmDeleteOfflineItem(
                        context,
                        ref,
                        folder,
                        title: 'Delete Folder?',
                        message:
                            'This will permanently remove ${folder.displayTitle} and all of its files.',
                      );
                      if (deleted &&
                          context.mounted &&
                          Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
              child: Text(
                isManga ? 'CHAPTERS' : 'EPISODES',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (folder.files.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                icon: Icons.folder_off_outlined,
                title: 'Folder is empty',
                subtitle: 'No downloaded files remain in this folder.',
              ),
            )
          else ...[
            for (final group in _groupBySeason(folder.files, isManga)) ...[
              if (group.label != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 8),
                    child: Text(
                      group.label!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 20),
                sliver: SliverToBoxAdapter(
                  child: AppCardGroup(
                    children: [
                      for (final file in group.files)
                        _OfflineEpisodeTile(
                          file: file,
                          isManga: isManga,
                          onTap: () => openOfflineFile(
                            context,
                            ref,
                            file,
                            siblings: folder.files,
                            folderTitle: folder.displayTitle,
                          ),
                          onOpenExternal: file.file == null
                              ? null
                              : () => openOfflineExternal(context, file.file!),
                          onDelete: () => confirmDeleteOfflineItem(
                            context,
                            ref,
                            file,
                            title: isManga
                                ? 'Delete Chapter?'
                                : 'Delete Episode?',
                            message:
                                'This will permanently remove ${file.displayTitle}.',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ],
        ],
      ),
    );
  }

  List<({String? label, List<OfflineFile> files})> _groupBySeason(
    List<OfflineFile> files,
    bool isManga,
  ) {
    final hasSeasons = files.any((f) => f.season != null);
    if (!hasSeasons) {
      return [(label: null, files: files)];
    }
    final grouped = <int?, List<OfflineFile>>{};
    for (final file in files) {
      grouped.putIfAbsent(file.season, () => []).add(file);
    }
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => (a ?? -1).compareTo(b ?? -1));
    return [
      for (final season in sortedKeys)
        (
          label: switch (season) {
            null => isManga ? 'OTHER CHAPTERS' : 'OTHER EPISODES',
            0 => 'SPECIALS',
            final s => 'SEASON $s',
          },
          files: grouped[season]!,
        ),
    ];
  }

  OfflineFolder? _resolveFolder(OfflineDownloads? data) {
    if (data == null) return null;
    for (final item in data.items) {
      if (item is OfflineFolder &&
          item.entity.path == initialFolder.entity.path &&
          item.mediaType == initialFolder.mediaType) {
        return item;
      }
    }
    return null;
  }
}

class _FolderHero extends StatelessWidget {
  const _FolderHero({
    required this.folder,
    required this.typeLabel,
    required this.unit,
    required this.totalMb,
    required this.onPlayFirst,
    required this.onDeleteFolder,
  });

  final OfflineFolder folder;
  final String typeLabel;
  final String unit;
  final String totalMb;
  final VoidCallback? onPlayFirst;
  final VoidCallback onDeleteFolder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isManga = folder.mediaType == OfflineMediaType.manga;
    final posterRadius = BorderRadius.circular(
      GlobalUI.uiRoundness.clamp(8.0, 20.0),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 96,
          height: 144,
          decoration: BoxDecoration(
            borderRadius: posterRadius,
            color: colors.surfaceContainerHigh,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: folder.cover != null
              ? SmartImage(
                  imageUrl: folder.cover,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => _PosterFallback(isManga: isManga),
                )
              : _PosterFallback(isManga: isManga),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                typeLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                folder.displayTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${folder.files.length} $unit · $totalMb MB',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onPlayFirst != null)
                    AppButton(
                      label: isManga ? 'Read' : 'Play',
                      icon: isManga
                          ? Icons.menu_book_rounded
                          : Icons.play_arrow_rounded,
                      size: AppButtonSize.small,
                      onPressed: onPlayFirst,
                    ),
                  AppButton(
                    label: 'Delete Folder',
                    icon: Icons.delete_outline_rounded,
                    variant: AppButtonVariant.destructive,
                    size: AppButtonSize.small,
                    onPressed: onDeleteFolder,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({required this.isManga});

  final bool isManga;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Icon(
        isManga ? Icons.menu_book_rounded : Icons.movie_outlined,
        size: 36,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}

class _OfflineEpisodeTile extends StatelessWidget {
  const _OfflineEpisodeTile({
    required this.file,
    required this.isManga,
    required this.onTap,
    required this.onOpenExternal,
    required this.onDelete,
  });

  final OfflineFile file;
  final bool isManga;
  final VoidCallback onTap;
  final VoidCallback? onOpenExternal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sizeStr = (file.sizeBytes / (1024 * 1024)).toStringAsFixed(1);
    final dateStr = file.downloadedAt != null
        ? DateFormat.yMMMd().format(file.downloadedAt!.toLocal())
        : null;
    final subtitle = dateStr != null ? '$sizeStr MB · $dateStr' : '$sizeStr MB';

    final epNum = file.episodeNumber;
    final epLabel = epNum == null
        ? null
        : epNum % 1 == 0
        ? epNum.toInt().toString()
        : epNum.toString();

    return AppCardSurface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (epLabel != null)
            SizedBox(
              width: 52,
              child: Text(
                '${isManga ? 'CH' : 'EP'} $epLabel',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: colors.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Icon(
                isManga
                    ? Icons.menu_book_rounded
                    : Icons.play_circle_outline_rounded,
                size: 24,
                color: colors.primary,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  file.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppDropdown<String>(
            value: null,
            isExpanded: false,
            compact: true,
            customTrigger: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.more_vert_rounded,
                color: colors.onSurfaceVariant,
                size: 20,
              ),
            ),
            onChanged: (val) {
              if (val == 'play') onTap();
              if (val == 'external') onOpenExternal?.call();
              if (val == 'delete') onDelete();
            },
            items: [
              DropdownMenuItem(
                value: 'play',
                child: Text(isManga ? 'Read' : 'Play'),
              ),
              if (onOpenExternal != null)
                const DropdownMenuItem(
                  value: 'external',
                  child: Text('Open External'),
                ),
              const DropdownMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}
