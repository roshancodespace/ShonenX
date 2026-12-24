import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/discovery/presentation/widgets/continue/continue_media_mixin.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/presentation/continue_history_formatters.dart';
import 'package:shonenx/features/history/providers/continue_history_resolver.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/content_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

enum _ItemHistorySort { recent, number }

class ContinueHistoryItemsScreen extends ConsumerStatefulWidget {
  final MediaType type;
  final String mediaId;

  const ContinueHistoryItemsScreen({
    super.key,
    required this.type,
    required this.mediaId,
  });

  @override
  ConsumerState<ContinueHistoryItemsScreen> createState() =>
      _ContinueHistoryItemsScreenState();
}

class _ContinueHistoryItemsScreenState
    extends ConsumerState<ContinueHistoryItemsScreen>
    with ContinueMediaMixin<ContinueHistoryItemsScreen> {
  _ItemHistorySort _sortBy = _ItemHistorySort.recent;
  int? _resolvingEntryId;

  Future<void> _resumeItem(HistoryEntry entry) async {
    if (_resolvingEntryId != null) return;
    final isWatching = widget.type.contentCategory == ContentCategory.watching;
    setState(() => _resolvingEntryId = entry.id);
    AppSnackbar.info(
      context,
      'Resolving ${entry.mediaTitle} · ${formatContinueItemCode(entry, isWatching)}...',
    );
    try {
      await handleResumeMedia(
        resolveAndPlay: () async {
          final mode = await ref
              .read(continueHistoryResolverProvider)
              .resolve(entry);
          if (!mounted) return;
          ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
          if (mode is ReaderModeOffline) {
            context.pushReader(mode);
            return;
          }
          if (mode is PlayerModeOffline) {
            context.pushPlayer(mode);
            return;
          }
          context.pushDetails(
            mediaType: mode.media.type,
            media: mode.media,
            initialTabIndex: 1,
            autoPlayMode: mode,
          );
        },
        mediaType: widget.type,
        mediaTitle: entry.mediaTitle,
        availableSourcesProvider: widget.type.availableSourcesProvider,
      );
    } finally {
      if (mounted) {
        setState(() => _resolvingEntryId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWatching = widget.type.contentCategory == ContentCategory.watching;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;
    const horizontalPad = AppPageInsets.horizontal;
    final threshold = ref.watch(
      trackingPrefsProvider.select((p) => p.syncThreshold),
    );

    final historyAsync = ref
        .watch(historyForMediaProvider(widget.mediaId))
        .whenData((data) => data.toList());

    final fallbackTitle = isWatching ? 'Watch History' : 'Read History';

    return historyAsync.when(
      loading: () => AppScaffold(
        title: fallbackTitle,
        body: const Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
      ),
      error: (err, _) => AppScaffold(
        title: fallbackTitle,
        body: AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: context.t.history.failedLoad,
          subtitle: err.toString(),
          action: AppButton(
            label: context.t.common.back,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.small,
            onPressed: () {
              if (context.canPop()) context.pop();
            },
          ),
        ),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return AppScaffold(
            title: fallbackTitle,
            body: AppEmptyState(
              icon: isWatching
                  ? Icons.play_circle_outline_rounded
                  : Icons.auto_stories_rounded,
              title: context.t.history.empty,
              subtitle: context.t.history.pickUpWhereYouLeftOff,
              action: AppButton(
                label: context.t.common.back,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: () {
                  if (context.canPop()) context.pop();
                },
              ),
            ),
          );
        }

        final sorted = List<HistoryEntry>.from(entries);
        if (_sortBy == _ItemHistorySort.recent) {
          sorted.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
        } else {
          sorted.sort((a, b) => b.itemNumber.compareTo(a.itemNumber));
        }

        final latestEntry = entries.reduce(
          (a, b) => a.lastUpdated.isAfter(b.lastUpdated) ? a : b,
        );
        final title = latestEntry.mediaTitle;
        final bannerUrl =
            latestEntry.banner ?? latestEntry.cover ?? latestEntry.thumbnailUrl;
        final coverUrl = latestEntry.cover ?? bannerUrl ?? '';
        final imageUrl = bannerUrl ?? coverUrl;
        final posterRadius = BorderRadius.circular(
          GlobalUI.uiRoundness.clamp(8.0, 16.0),
        );

        final totalWatched = entries.length;
        String totalTimeStr = '';
        if (isWatching) {
          final totalMillis = entries.fold<int>(0, (sum, e) => sum + e.total);
          final duration = Duration(milliseconds: totalMillis);
          final hours = duration.inHours;
          final mins = duration.inMinutes % 60;
          totalTimeStr = hours > 0 ? '${hours}h ${mins}m' : '${mins}m';
        } else {
          final totalPages = entries.fold<int>(0, (sum, e) => sum + e.total);
          totalTimeStr = '$totalPages Pages';
        }

        final screenWidth = MediaQuery.sizeOf(context).width;
        final crossAxisCount = screenWidth >= 1200
            ? 3
            : (screenWidth >= 720 ? 2 : 1);

        return AppScaffold(
          body: AbsorbPointer(
            absorbing: _resolvingEntryId != null,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: isWideScreen ? 270 : 250,
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  leadingWidth: 64,
                  leading: Center(
                    child: AppActionButtonGroup(
                      outlined: false,
                      height: 38,
                      backgroundColor: cs.surface.withValues(alpha: 0.48),
                      foregroundColor: cs.onSurface,
                      items: [
                        AppActionItem(
                          icon: Icons.arrow_back_ios_new_rounded,
                          tooltip: context.t.common.back,
                          onTap: () {
                            if (context.canPop()) context.pop();
                          },
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: AppActionButtonGroup(
                        outlined: false,
                        height: 38,
                        backgroundColor: cs.surface.withValues(alpha: 0.48),
                        foregroundColor: cs.onSurface,
                        items: [
                          AppActionItem(
                            icon: _sortBy == _ItemHistorySort.recent
                                ? Icons.schedule_rounded
                                : Icons.format_list_numbered_rounded,
                            tooltip: _sortBy == _ItemHistorySort.recent
                                ? 'Sorted by Recent'
                                : 'Sorted by Number',
                            onTap: () => setState(() {
                              _sortBy = _sortBy == _ItemHistorySort.recent
                                  ? _ItemHistorySort.number
                                  : _ItemHistorySort.recent;
                            }),
                          ),
                          AppActionItem(
                            icon: Icons.delete_sweep_outlined,
                            tooltip: context.t.common.remove,
                            onTap: () {
                              ConfirmationBottomSheet.show(
                                context,
                                title: context.t.common.remove,
                                message:
                                    'Remove all history entries for "$title"?',
                                confirmText: context.t.common.remove,
                                cancelText: context.t.common.cancel,
                                isDestructive: true,
                                onConfirm: () async {
                                  final removedMsg = context.t.history.removed;
                                  final router = GoRouter.of(context);
                                  await ref
                                      .read(historyRepositoryProvider)
                                      .deleteByMediaId(widget.mediaId);
                                  if (mounted) {
                                    AppSnackbar.success(
                                      this.context,
                                      removedMsg,
                                    );
                                    if (router.canPop()) router.pop();
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl.isNotEmpty)
                          ShaderMask(
                            shaderCallback: (rect) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x99000000),
                                Colors.black,
                                Color(0x66000000),
                                Colors.transparent,
                              ],
                              stops: [0.0, 0.25, 0.65, 1.0],
                            ).createShader(rect),
                            blendMode: BlendMode.dstIn,
                            child: SmartImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const SizedBox(),
                            ),
                          ),
                        Positioned(
                          left: horizontalPad,
                          right: horizontalPad,
                          bottom: 16,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: isWideScreen ? 84 : 70,
                                height: isWideScreen ? 126 : 105,
                                decoration: BoxDecoration(
                                  borderRadius: posterRadius,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: posterRadius,
                                  child: coverUrl.isNotEmpty
                                      ? SmartImage(
                                          imageUrl: coverUrl,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: cs.surfaceContainerHighest,
                                          child: Icon(
                                            isWatching
                                                ? Icons.movie_outlined
                                                : Icons.menu_book_outlined,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      isWatching
                                          ? 'WATCH HISTORY'
                                          : 'READ HISTORY',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.0,
                                            color: cs.primary,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      title,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.4,
                                            color: cs.onSurface,
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        isWatching
                                            ? '$totalWatched ${totalWatched == 1 ? 'Episode' : 'Episodes'}'
                                            : '$totalWatched ${totalWatched == 1 ? 'Chapter' : 'Chapters'}',
                                        totalTimeStr,
                                        formatContinueRelativeTime(
                                          latestEntry.lastUpdated,
                                        ),
                                      ].join('  ·  '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: cs.onSurfaceVariant,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        AppButton(
                                          label:
                                              _resolvingEntryId ==
                                                  latestEntry.id
                                              ? 'Loading...'
                                              : 'Resume ${formatContinueItemCode(latestEntry, isWatching)}',
                                          icon:
                                              _resolvingEntryId ==
                                                  latestEntry.id
                                              ? null
                                              : (isWatching
                                                    ? Icons.play_arrow_rounded
                                                    : Icons.menu_book_rounded),
                                          size: AppButtonSize.small,
                                          onPressed: _resolvingEntryId != null
                                              ? null
                                              : () => _resumeItem(latestEntry),
                                        ),
                                        const SizedBox(width: 8),
                                        AppActionButtonGroup(
                                          height: 34,
                                          outlined: false,
                                          items: [
                                            AppActionItem(
                                              icon: Icons.info_outline_rounded,
                                              tooltip:
                                                  context.t.history.openDetails,
                                              onTap: () => context.pushDetails(
                                                mediaType: widget.type,
                                                media: latestEntry
                                                    .toUnifiedMedia(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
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
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    12,
                    horizontalPad,
                    28,
                  ),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        isWatching
                            ? 'EPISODES · ${sorted.length}'
                            : 'CHAPTERS · ${sorted.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppCardGrid.count(
                        crossAxisCount: crossAxisCount,
                        padding: EdgeInsets.zero,
                        gap: 3,
                        items: [
                          for (final entry in sorted)
                            _buildHistoryGridItem(
                              context: context,
                              entry: entry,
                              isWatching: isWatching,
                              threshold: threshold,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  AppCardGridItem _buildHistoryGridItem({
    required BuildContext context,
    required HistoryEntry entry,
    required bool isWatching,
    required double threshold,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final progressRatio = entry.total > 0
        ? (entry.progress / entry.total).clamp(0.0, 1.0)
        : 0.0;
    final isCompleted =
        entry.total > 0 && entry.progress >= entry.total * threshold;
    final statusMicro = formatContinueStatusMicroLabel(
      entry: entry,
      isWatching: isWatching,
      progressRatio: progressRatio,
      isCompleted: isCompleted,
    );
    final rawThumb = entry.thumbnailUrl?.trim();
    final thumbUrl = (rawThumb != null && rawThumb.isNotEmpty)
        ? rawThumb
        : (entry.banner?.trim().isNotEmpty == true
              ? entry.banner!.trim()
              : (entry.cover?.trim() ?? ''));
    final hasThumb = thumbUrl.isNotEmpty;
    final itemCode = formatContinueItemCode(entry, isWatching);
    final itemLabel =
        (entry.itemTitle != null && entry.itemTitle!.trim().isNotEmpty)
        ? entry.itemTitle!.trim()
        : (isWatching
              ? 'Episode ${entry.itemNumber % 1 == 0 ? entry.itemNumber.toInt() : entry.itemNumber}'
              : 'Chapter ${entry.itemNumber % 1 == 0 ? entry.itemNumber.toInt() : entry.itemNumber}');
    final isResolving = _resolvingEntryId == entry.id;

    void onDelete() {
      ConfirmationBottomSheet.show(
        context,
        title: context.t.common.remove,
        message: 'Remove $itemCode ($itemLabel) from history?',
        confirmText: context.t.common.remove,
        cancelText: context.t.common.cancel,
        isDestructive: true,
        onConfirm: () async {
          final removedMsg = context.t.history.removed;
          await ref.read(historyRepositoryProvider).deleteEntry(entry.id);
          if (mounted) {
            AppSnackbar.success(this.context, removedMsg);
          }
        },
      );
    }

    return AppCardGridItem(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => _resumeItem(entry),
      child: Row(
        children: [
          if (isWatching && hasThumb) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(
                (GlobalUI.uiRoundness * 0.5).clamp(6.0, 12.0),
              ),
              child: SizedBox(
                width: 108,
                height: 61,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SmartImage(
                      imageUrl: thumbUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: cs.surfaceContainerHighest,
                        child: Icon(
                          Icons.play_circle_outline_rounded,
                          size: 20,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (entry.total > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: AppProgressIndicator(
                          type: AppProgressType.linear,
                          value: progressRatio,
                          height: 3,
                          trackColor: Colors.black.withValues(alpha: 0.35),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ] else ...[
            SizedBox(
              width: 56,
              child: Text(
                itemCode,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: cs.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  itemLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    if (isWatching && hasThumb) ...[
                      Text(
                        itemCode,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: cs.primary,
                        ),
                      ),
                      Text(
                        ' · ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (statusMicro != null) ...[
                      Text(
                        statusMicro,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          fontWeight: isCompleted
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isCompleted ? cs.primary : cs.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        ' · ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                    Expanded(
                      child: Text(
                        formatContinueRelativeTime(entry.lastUpdated),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!(isWatching && hasThumb) && entry.total > 0) ...[
                  const SizedBox(height: 6),
                  AppProgressIndicator(
                    type: AppProgressType.linear,
                    value: progressRatio,
                    height: 3,
                    trackColor: cs.surfaceContainerHighest,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppActionButtonGroup(
            height: 32,
            variant: AppActionGroupVariant.tonal,
            items: [
              AppActionItem(
                icon: isResolving
                    ? Icons.hourglass_top_rounded
                    : (isWatching
                          ? Icons.play_arrow_rounded
                          : Icons.menu_book_rounded),
                tooltip: isWatching ? 'Play' : 'Read',
                onTap: isResolving ? () {} : () => _resumeItem(entry),
              ),
              AppActionItem(
                icon: Icons.delete_outline_rounded,
                tooltip: context.t.common.remove,
                isDestructive: true,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
