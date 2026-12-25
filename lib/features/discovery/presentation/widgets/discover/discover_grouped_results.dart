import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/widgets/source_failure_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/horizontal_section.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_badge.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class DiscoverGroupedResults extends ConsumerWidget {
  final MultiSourceSearchState state;
  final String query;
  final bool hasActiveFilters;
  final ScrollController scrollController;
  final void Function(SourceInfo source) onOpenSource;
  final VoidCallback onRetry;
  final VoidCallback onResetAll;

  const DiscoverGroupedResults({
    super.key,
    required this.state,
    required this.query,
    required this.hasActiveFilters,
    required this.scrollController,
    required this.onOpenSource,
    required this.onRetry,
    required this.onResetAll,
  });

  String? _disambiguator(
    SourceInfo source,
    Map<(String, String), int> nameLangCounts,
  ) {
    final key = (source.name.trim().toLowerCase(), source.displayLang);
    if ((nameLangCounts[key] ?? 0) <= 1) return null;

    final rawUrl = source.baseUrl?.trim();
    if (rawUrl != null && rawUrl.isNotEmpty) {
      final host = Uri.tryParse(rawUrl)?.host;
      if (host != null && host.isNotEmpty) return host;
    }
    if (source.engineId != null && source.engineId!.isNotEmpty) {
      return source.engineId!.toUpperCase();
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isResolvingSources) {
      return const Center(
        child: AppProgressIndicator(type: AppProgressType.circular),
      );
    }

    if (state.totalSources == 0) {
      final activeIds = ref.watch(
        discoveryPrefsProvider.select((p) => p.activeSources),
      );
      final streamOnly = ref
          .watch(allAvailableSourcesProvider)
          .value
          ?.where(
            (s) =>
                activeIds.contains(s.id) &&
                ShonenXExtensionService.instance?.isDirectStreamOnly(
                      id: s.id,
                      name: s.name,
                      engineId: s.engineId,
                    ) ==
                    true,
          )
          .toList();
      if (streamOnly != null && streamOnly.isNotEmpty) {
        final names = streamOnly.map((s) => s.name).take(3).join(', ');
        final suffix = streamOnly.length > 3
            ? ' +${streamOnly.length - 3} more'
            : '';
        return AppEmptyState(
          icon: Icons.play_circle_outline_rounded,
          title: 'Stream-only sources selected',
          subtitle:
              '$names$suffix provide playback streams only (no search or catalog). Switch to Tracker mode to find titles and play with them.',
          action: AppButton(
            label: 'Switch to Tracker',
            icon: Icons.cloud_rounded,
            size: AppButtonSize.small,
            onPressed: () => ref
                .read(discoveryPrefsProvider.notifier)
                .setMode(MetadataMode.tracker),
          ),
        );
      }
      return AppEmptyState(
        icon: Icons.extension_off_rounded,
        title: context.t.source.noSources,
        subtitle: context.t.discovery.installOrEnableSourcesToSearch,
      );
    }

    if (state.sections.isEmpty) {
      if (state.failedCount == state.totalSources && state.firstError != null) {
        return AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: context.t.discovery.failedLoadResults,
          subtitle: state.firstError.toString(),
          action: AppButton(
            label: context.t.common.retry,
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.small,
            onPressed: onRetry,
          ),
        );
      }

      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: query.isNotEmpty
            ? 'No results for "$query"'
            : 'No media matches the current filters',
        subtitle: context.t.discovery.tryDifferentSearch,
        action: (query.isNotEmpty || hasActiveFilters)
            ? AppButton(
                label: context.t.common.resetAll,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: onResetAll,
              )
            : null,
      );
    }

    final cs = Theme.of(context).colorScheme;
    final style = ref.watch(uiPrefsProvider.select((p) => p.cardStyle));
    final isWide = ref.watch(
      uiPrefsProvider.select((p) => p.isMediaCardWide(style.name)),
    );
    final rowHeight = style.getLayout(isWideMode: isWide).height;

    final nameLangCounts = <(String, String), int>{};
    for (final section in state.sections) {
      final key = (
        section.source.name.trim().toLowerCase(),
        section.source.displayLang,
      );
      nameLangCounts[key] = (nameLangCounts[key] ?? 0) + 1;
    }

    return CustomScrollView(
      controller: scrollController,
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
            top: 4,
            bottom: AppPageInsets.bottomOf(context),
          ),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final section = state.sections[index];
                final source = section.source;
                final extraBadge = _disambiguator(source, nameLangCounts);

                return Padding(
                  key: ValueKey(source.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HorizontalSection<UnifiedMedia>(
                    height: rowHeight,
                    headerPadding: AppPageInsets.sides.copyWith(
                      top: 8,
                      bottom: 8,
                    ),
                    titleWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SourceAvatarIcon(source: source, size: 20),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            source.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    headerActions: [
                      ExtensionBadge(
                        label: source.displayLang,
                        backgroundColor: cs.secondaryContainer,
                        foregroundColor: cs.onSecondaryContainer,
                      ),
                      if (extraBadge != null) ...[
                        const SizedBox(width: 6),
                        ExtensionBadge(
                          label: extraBadge,
                          backgroundColor: cs.surfaceContainerHighest,
                          foregroundColor: cs.onSurfaceVariant,
                        ),
                      ],
                      if (source.isNsfw) ...[
                        const SizedBox(width: 6),
                        ExtensionBadge(
                          label: '18+',
                          backgroundColor: cs.errorContainer.withValues(
                            alpha: 0.8,
                          ),
                          foregroundColor: cs.onErrorContainer,
                        ),
                      ],
                    ],
                    onMoreTap: () => onOpenSource(source),
                    data: section.items,
                    errorBuilder: (context, error, _) {
                      final failure = SourceRequestFailure.from(
                        error,
                        sourceName: source.name,
                        baseUrl: source.baseUrl,
                      );
                      return Center(
                        child: Padding(
                          padding: AppPageInsets.sides,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                failure.message,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              SourceFailureActions(
                                failure: failure,
                                onRetry: onRetry,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    skeletonItemBuilder: (context, skeletonIndex) {
                      return MediaCard(
                        media: UnifiedMedia(
                          id: 'skeleton-${source.id}-$skeletonIndex',
                          type: source.mediaType,
                          title: const MediaTitle(english: 'Placeholder Title'),
                          cover: '',
                          format: 'TV',
                          score: 8.5,
                          year: 2026,
                        ),
                        tag: 'skeleton-${source.id}-$skeletonIndex',
                        style: style,
                        onTap: () {},
                      );
                    },
                    itemBuilder: (context, media) {
                      final tag = 'discover-${source.id}-${media.id}';
                      return MediaCard(
                        media: media,
                        tag: tag,
                        style: style,
                        onTap: () => context.pushDetails(
                          mediaType: media.type,
                          media: media,
                          tag: tag,
                        ),
                      );
                    },
                  ),
                );
              },
              findChildIndexCallback: (key) {
                if (key is ValueKey<String>) {
                  final index = state.sections.indexWhere(
                    (s) => s.source.id == key.value,
                  );
                  return index == -1 ? null : index;
                }
                return null;
              },
              childCount: state.sections.length,
            ),
          ),
        ),
      ],
    );
  }
}
