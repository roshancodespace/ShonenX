import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/widgets/source_failure_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_media_grid.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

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
  final VoidCallback? onLoadMore;
  final bool isListLayout;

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
    this.onLoadMore,
    this.isListLayout = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (error is SourceRequestFailure) {
      final failure = error! as SourceRequestFailure;
      return AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: failure.kind == SourceRequestFailureKind.verificationRequired
            ? 'Verification required'
            : 'Failed to load results',
        subtitle: failure.toString(),
        action: SourceFailureActions(failure: failure, onRetry: onRetry),
      );
    }
    if (error != null) {
      return AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: context.t.discovery.failedLoadResults,
        subtitle: error.toString(),
        action: AppButton(
          label: context.t.common.retry,
          icon: Icons.refresh_rounded,
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.small,
          onPressed: onRetry,
        ),
      );
    }

    if (!isLoading && !isLoadingMore && items.isEmpty) {
      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: query.isNotEmpty
            ? 'No results for "$query"'
            : 'No media matches the current filters',
        subtitle: context.t.discovery.tryDifferentSearch,
        action: hasNextPage && onLoadMore != null
            ? AppButton(
                label: context.t.discovery.searchMoreResults,
                icon: Icons.expand_more_rounded,
                onPressed: onLoadMore,
              )
            : (query.isNotEmpty || hasActiveFilters)
            ? AppButton(
                label: context.t.common.resetAll,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: onResetAll,
              )
            : null,
      );
    }

    final showBottomLoader = isLoading || (isLoadingMore && hasNextPage);
    final footer = hasNextPage && !showBottomLoader && onLoadMore != null
        ? AppButton(
            label: context.t.common.loadMore,
            size: AppButtonSize.small,
            onPressed: onLoadMore,
          )
        : null;

    return Stack(
      children: [
        isListLayout
            ? _DiscoverEditorialList(
                items: items,
                scrollController: scrollController,
                footer: footer,
              )
            : AppMediaGrid(
                itemCount: items.length,
                isLoading: false,
                isLoadingMore: false,
                footer: footer,
                scrollController: scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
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
          bottom: AppPageInsets.bottomOf(context),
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

class _DiscoverEditorialList extends StatelessWidget {
  final List<UnifiedMedia> items;
  final ScrollController scrollController;
  final Widget? footer;

  const _DiscoverEditorialList({
    required this.items,
    required this.scrollController,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final posterRadius = (GlobalUI.uiRoundness * 0.55).clamp(6.0, 14.0);

    return ListView(
      controller: scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: AppPageInsets.scroll(context),
      children: [
        StaggeredFadeIn(
          index: 0,
          child: AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (final media in items)
                _buildRow(
                  context: context,
                  theme: theme,
                  cs: cs,
                  media: media,
                  posterRadius: posterRadius,
                ),
            ],
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(child: footer),
          ),
      ],
    );
  }

  Widget _buildRow({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme cs,
    required UnifiedMedia media,
    required double posterRadius,
  }) {
    final bannerUrl = (media.banner != null && media.banner!.isNotEmpty)
        ? media.banner
        : media.cover;
    final tag = 'browse-${media.id}';
    final countText =
        (media.type == MediaType.MANGA || media.type == MediaType.NOVEL)
        ? (media.chapters != null ? '${media.chapters} chs' : null)
        : (media.episodes != null ? '${media.episodes} eps' : null);

    final metaParts = <String>[
      if (media.format != null && media.format!.isNotEmpty)
        media.format!.toUpperCase(),
      if (countText != null) countText,
      if (media.year != null && media.year! > 0) '${media.year}',
      if (media.genres != null && media.genres!.isNotEmpty)
        media.genres!.take(2).join(' · '),
    ];

    return AppCardSurface(
      enableHaptics: true,
      padding: EdgeInsets.zero,
      onTap: () =>
          context.pushDetails(mediaType: media.type, media: media, tag: tag),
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
                    child: SmartImage(
                      heroTag: tag,
                      imageUrl: media.cover ?? '',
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
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        media.title.getPreferedTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.22,
                          color: cs.onSurface,
                        ),
                      ),
                      if (metaParts.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          metaParts.join('  ·  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (media.score != null && media.score! > 0) ...[
                  const SizedBox(width: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 15, color: cs.primary),
                      const SizedBox(width: 3),
                      Text(
                        media.score!.toStringAsFixed(1),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
