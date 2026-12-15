import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_media_grid.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';

class LibraryGridWidget extends ConsumerWidget {
  const LibraryGridWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewState = ref.watch(libraryViewStateProvider);
    final filteredLibrary = ref.watch(filteredLibraryProvider);
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;
    final hPad = isWideScreen ? 28.0 : 16.0;
    final leftPad = isWideScreen ? 16.0 : 16.0;
    final topPad = isWideScreen ? 10.0 : 6.0;

    return filteredLibrary.when(
      loading: () => AppMediaGrid(
        itemCount: 0,
        isLoading: true,
        showLoadingIndicator: false,
        padding: EdgeInsets.fromLTRB(leftPad, topPad, hPad, 136),
        skeletonTagPrefix: 'skeleton-lib',
        itemBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
      error: (err, stack) => AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Failed to load library',
        subtitle: '$err',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          final hasSearch = viewState.searchQuery.trim().isNotEmpty;
          return AppEmptyState(
            icon: hasSearch
                ? Icons.search_off_rounded
                : Icons.collections_bookmark_outlined,
            title: hasSearch
                ? 'No matching titles'
                : context.l10n.libraryEmptyList,
            subtitle: hasSearch
                ? 'Try a different title or clear your search filter.'
                : 'Items you track or save will appear here.',
          );
        }

        final primaryTracker = ref.watch(
          trackingPrefsProvider.select((s) => s.primaryTracker),
        );
        final isCloudLoggedIn =
            ref.watch(trackerProfileProvider)[primaryTracker] != null;
        final isCloud =
            viewState.mode == LibraryMode.cloud &&
            primaryTracker != TrackerType.local &&
            isCloudLoggedIn;
        final cloudParams = (
          status: viewState.status,
          trackerType: null,
          mediaType: viewState.mediaType,
        );
        final isLoadingMore = isCloud
            ? ref.watch(cloudLibraryLoadingMoreProvider(cloudParams))
            : false;

        Future<void> onRefresh() async {
          if (isCloud) {
            ref.read(cloudLibraryProvider(cloudParams).notifier).refresh();
          } else {
            ref.invalidate(
              localLibraryListProvider((
                status: viewState.status,
                mediaType: viewState.mediaType,
              )),
            );
          }
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            if (isCloud &&
                scrollInfo.metrics.pixels >=
                    scrollInfo.metrics.maxScrollExtent - 200) {
              ref.read(cloudLibraryProvider(cloudParams).notifier).loadMore();
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: viewState.layout == LibraryLayout.list
                ? _LibraryEditorialList(
                    entries: entries,
                    viewState: viewState,
                    isLoadingMore: isLoadingMore,
                    leftPadding: leftPad,
                    rightPadding: hPad,
                    topPadding: topPad,
                  )
                : AppMediaGrid(
                    itemCount: entries.length,
                    isLoadingMore: isLoadingMore,
                    padding: EdgeInsets.fromLTRB(
                      leftPad,
                      topPad,
                      hPad,
                      isLoadingMore ? 16 : 136,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    itemBuilder: (context, index, cardStyle) {
                      final entry = entries[index];
                      final mediaType = entry.type != null
                          ? MediaType.fromId(entry.type!)
                          : viewState.mediaType;
                      final isAnime = mediaType == MediaType.ANIME;
                      final unit = isAnime ? 'EP' : 'CH';
                      final watched = entry.episodesWatched;
                      final total = entry.episodes;

                      final progressText = watched <= 0
                          ? null
                          : '$unit $watched${total != null && total > 0 ? ' / $total' : ''}';

                      final cardTag =
                          'library__${viewState.status.id}_${entry.providerId}_$index';

                      return MediaCard(
                        media: entry.toUnifiedMedia(),
                        tag: cardTag,
                        style: cardStyle,
                        progressText: progressText,
                        onTap: () {
                          context.pushDetails(
                            mediaType: mediaType,
                            media: entry.toUnifiedMedia(),
                            tag: cardTag,
                          );
                        },
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _LibraryEditorialList extends StatelessWidget {
  final List<LibraryEntry> entries;
  final LibraryViewState viewState;
  final bool isLoadingMore;
  final double leftPadding;
  final double rightPadding;
  final double topPadding;

  const _LibraryEditorialList({
    required this.entries,
    required this.viewState,
    required this.isLoadingMore,
    required this.leftPadding,
    required this.rightPadding,
    required this.topPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final uiRoundness = GlobalUI.uiRoundness;
    final posterRadius = (uiRoundness * 0.55).clamp(6.0, 14.0);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        leftPadding,
        topPadding,
        rightPadding,
        isLoadingMore ? 24 : 136,
      ),
      children: [
        StaggeredFadeIn(
          index: 0,
          child: AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (var index = 0; index < entries.length; index++)
                _buildListRow(
                  context: context,
                  theme: theme,
                  cs: cs,
                  entry: entries[index],
                  index: index,
                  posterRadius: posterRadius,
                ),
            ],
          ),
        ),
        if (isLoadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: AppProgressIndicator(type: AppProgressType.circular),
            ),
          ),
      ],
    );
  }

  Widget _buildListRow({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme cs,
    required LibraryEntry entry,
    required int index,
    required double posterRadius,
  }) {
    final mediaType = entry.type != null
        ? MediaType.fromId(entry.type!)
        : viewState.mediaType;
    final unit = mediaType == MediaType.ANIME ? 'EP' : 'CH';
    final watched = entry.episodesWatched;
    final total = entry.episodes;
    final progress = (total != null && total > 0 && watched > 0)
        ? (watched / total).clamp(0.0, 1.0)
        : null;
    final bannerUrl = (entry.banner != null && entry.banner!.isNotEmpty)
        ? entry.banner
        : entry.cover;
    final cardTag =
        'library__${viewState.status.id}_${entry.providerId}_$index';

    final metaParts = <String>[
      if (entry.format != null && entry.format!.isNotEmpty)
        entry.format!.toUpperCase(),
      if (entry.year != null && entry.year! > 0) '${entry.year}',
      if (entry.genres != null && entry.genres!.isNotEmpty)
        entry.genres!.take(2).join(' · '),
    ];

    return AppCardSurface(
      enableHaptics: true,
      padding: EdgeInsets.zero,
      onTap: () {
        context.pushDetails(
          media: entry.toUnifiedMedia(),
          mediaType: mediaType,
          tag: cardTag,
        );
      },
      child: Stack(
        children: [
          if (bannerUrl != null && bannerUrl.isNotEmpty)
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0.22, 1.0],
                ).createShader(bounds),
                child: Opacity(
                  opacity: 0.18,
                  child: SmartImage(
                    imageUrl: bannerUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 46,
                  height: 66,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(posterRadius),
                    child: Hero(
                      tag: cardTag,
                      child: SmartImage(
                        imageUrl: entry.cover,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: cs.surfaceContainerHighest),
                        errorWidget: (_, __, ___) => Container(
                          color: cs.surfaceContainerHighest,
                          child: Icon(
                            Icons.movie_outlined,
                            size: 18,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.22,
                          color: cs.onSurface,
                        ),
                      ),
                      if (metaParts.isNotEmpty ||
                          (entry.score != null && entry.score! > 0)) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            if (metaParts.isNotEmpty)
                              Flexible(
                                child: Text(
                                  metaParts.join('  ·  '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            if (entry.score != null && entry.score! > 0) ...[
                              if (metaParts.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    '·',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: cs.primary,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                entry.score!.toStringAsFixed(1),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$unit $watched',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: watched > 0
                                ? cs.onSurface
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        if (total != null && total > 0)
                          Text(
                            ' / $total',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                          ),
                      ],
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        progress >= 1.0
                            ? 'DONE'
                            : '${(progress * 100).round()}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: progress >= 1.0
                              ? cs.primary
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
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
