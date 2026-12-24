import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/downloads/presentation/download_layout.dart';
import 'package:shonenx/features/downloads/presentation/offline_item_actions.dart';
import 'package:shonenx/features/downloads/presentation/offline_item_row.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class OfflineFolderView extends ConsumerStatefulWidget {
  const OfflineFolderView({
    super.key,
    required this.folder,
    required this.onClose,
    required this.isActive,
  });

  final OfflineFolder folder;
  final VoidCallback onClose;
  final bool Function() isActive;

  @override
  ConsumerState<OfflineFolderView> createState() => _OfflineFolderViewState();
}

class _OfflineFolderViewState extends ConsumerState<OfflineFolderView> {
  bool _busy = false;

  Future<void> _runAction(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) AppSnackbar.info(context, 'Could not open download: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final folder = widget.folder;
    const padding = AppPageInsets.horizontal;
    final theme = Theme.of(context);
    final isReading = folder.mediaType.isReading;
    final banner = folder.banner ?? folder.cover;
    final colors = theme.colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final headerHeight = 200 * textScale.clamp(1.0, double.infinity);
    final seasons = <int?, List<OfflineFile>>{};
    for (final file in folder.files) {
      seasons.putIfAbsent(file.season, () => []).add(file);
    }

    return CustomScrollView(
      primary: false,
      slivers: [
        SliverAppBar(
          pinned: true,
          primary: false,
          automaticallyImplyLeading: false,
          forceMaterialTransparency: true,
          backgroundColor: Colors.transparent,
          expandedHeight: kToolbarHeight + headerHeight,
          leadingWidth: padding + 38,
          leading: Padding(
            padding: EdgeInsetsDirectional.only(start: padding),
            child: Center(
              child: AppIconButton(
                size: 38,
                radius: 19,
                icon: const Icon(Icons.arrow_back_ios_new),
                backgroundColor: colors.surface.withValues(alpha: 0.48),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: widget.onClose,
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (banner != null)
                  Opacity(
                    opacity: 0.42,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black, Colors.transparent],
                      ).createShader(bounds),
                      child: SmartImage(
                        imageUrl: banner,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    padding,
                    kToolbarHeight,
                    padding,
                    16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          OfflinePoster(
                            imageUrl: folder.cover,
                            width: 84,
                            height: 126,
                            fallback: isReading
                                ? Icons.menu_book_rounded
                                : Icons.movie_outlined,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  folder.displayTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  offlineFolderSummary(folder),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AbsorbPointer(
                        absorbing: _busy,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (folder.files.isNotEmpty)
                              AppButton(
                                label: isReading ? 'Read' : 'Play',
                                icon: isReading
                                    ? Icons.menu_book_rounded
                                    : Icons.play_arrow_rounded,
                                size: AppButtonSize.small,
                                onPressed: () => _runAction(
                                  () => openOfflineFile(
                                    context,
                                    ref,
                                    folder.files.first,
                                    siblings: folder.files,
                                    folderTitle: folder.displayTitle,
                                    canOpen: widget.isActive,
                                  ),
                                ),
                              ),
                            AppButton(
                              label: context.t.downloads.deleteFolder,
                              icon: Icons.delete_outline_rounded,
                              variant: AppButtonVariant.destructive,
                              size: AppButtonSize.small,
                              onPressed: () => _runAction(
                                () => confirmDeleteOfflineItem(context, folder),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (folder.files.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.folder_off_outlined,
              title: context.t.downloads.emptyFolder,
              subtitle: context.t.downloads.noDownloadedFilesRemainInThisFolder,
            ),
          ),
        for (final MapEntry(key: season, value: files) in seasons.entries) ...[
          if (season != null || seasons.length > 1)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padding, 4, padding, 8),
              sliver: SliverToBoxAdapter(
                child: Text(switch (season) {
                  null => isReading ? 'Other chapters' : 'Other episodes',
                  0 => 'Specials',
                  final number => 'Season $number',
                }, style: theme.textTheme.labelMedium),
              ),
            ),
          DownloadCardSliver(
            padding: AppPageInsets.sides.copyWith(
              bottom: season == seasons.keys.last ? 0 : 20,
            ),
            itemCount: files.length,
            itemKey: (index) => offlineItemKey(files[index]),
            itemBuilder: (_, index) => OfflineItemRow(
              item: files[index],
              folder: folder,
              canOpen: widget.isActive,
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: SizedBox(height: AppPageInsets.bottomOf(context)),
        ),
      ],
    );
  }
}
