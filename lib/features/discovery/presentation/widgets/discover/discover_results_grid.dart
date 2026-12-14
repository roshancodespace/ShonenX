import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_media_grid.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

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

    final showBottomLoader = isLoading || (isLoadingMore && hasNextPage);

    return Stack(
      children: [
        AppMediaGrid(
          itemCount: items.length,
          isLoading: false,
          isLoadingMore: false,
          scrollController: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemBuilder: (context, index, style) {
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
          },
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: MediaQuery.paddingOf(context).bottom + 96,
          child: IgnorePointer(
            ignoring: !showBottomLoader,
            child: AnimatedSlide(
              offset: showBottomLoader ? Offset.zero : const Offset(0, 2),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: showBottomLoader ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TickerMode(
                      enabled: showBottomLoader,
                      child: const AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
