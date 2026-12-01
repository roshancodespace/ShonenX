import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:skeletonizer/skeletonizer.dart';

class DiscoverResultsGrid extends ConsumerWidget {
  final AsyncValue<dynamic>? searchState;
  final List<UnifiedMedia> items;
  final bool hasNextPage;
  final bool isLoading;
  final bool isLoadingMore;
  final Object? error;
  final String query;
  final bool hasActiveFilters;
  final ScrollController scrollController;
  final VoidCallback onRetry;
  final VoidCallback onResetAll;

  const DiscoverResultsGrid({
    super.key,
    this.searchState,
    required this.items,
    required this.hasNextPage,
    required this.isLoading,
    required this.isLoadingMore,
    this.error,
    required this.query,
    required this.hasActiveFilters,
    required this.scrollController,
    required this.onRetry,
    required this.onResetAll,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (error != null) {
      return AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Failed to load results',
        subtitle: error.toString(),
        action: AppButton(
          label: 'Retry',
          icon: Icons.refresh_rounded,
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.small,
          onPressed: onRetry,
        ),
      );
    }

    if (!isLoading && items.isEmpty) {
      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: query.isNotEmpty
            ? 'No results for "$query"'
            : 'No media matches the current filters',
        subtitle: 'Try a different search term or clear active filters.',
        action: (query.isNotEmpty || hasActiveFilters)
            ? AppButton(
                label: 'Reset All',
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: onResetAll,
              )
            : null,
      );
    }

    final style = ref.watch(uiPrefsProvider.select((s) => s.cardStyle));
    final isWideMode = ref.watch(
      uiPrefsProvider.select((s) => s.isMediaCardWide(style.name)),
    );
    final layout = style.getScaledLayout(
      GlobalUI.uiScaleFactor,
      isWideMode: isWideMode,
    );

    final gridDelegate = SliverGridDelegateWithMinCrossAxisExtent(
      minCrossAxisExtent: layout.width,
      childAspectRatio: layout.aspectRatio,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    );

    if (isLoading) {
      return Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: AppProgressIndicator(type: AppProgressType.linear),
          ),
          Expanded(
            child: Skeletonizer(
              enabled: true,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 136),
                gridDelegate: gridDelegate,
                itemCount: 12,
                itemBuilder: (context, index) => MediaCard(
                  media: UnifiedMedia(
                    id: 'skeleton-$index',
                    type: MediaType.ANIME,
                    title: const MediaTitle(english: 'Placeholder Title'),
                    format: 'TV',
                    score: 8.5,
                    year: 2026,
                  ),
                  tag: 'skeleton-$index',
                  style: style,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      clipBehavior: Clip.none,
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 136),
          sliver: SliverGrid(
            gridDelegate: gridDelegate,
            delegate: SliverChildBuilderDelegate((context, index) {
              final media = items[index];
              return MediaCard(
                media: media,
                tag: 'browse-${media.id}',
                style: style,
                onTap: () => context.pushDetails(
                  mediaType: media.type,
                  media: media,
                  tag: 'browse-${media.id}',
                ),
              );
            }, childCount: items.length),
          ),
        ),
        if (isLoadingMore && hasNextPage)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: AppProgressIndicator(
                    type: AppProgressType.circular,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
