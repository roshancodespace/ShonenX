import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/discovery/providers/home_sections_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/content_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class HomeFeedSection {
  final String id;
  final String title;
  final HomeSectionType type;
  final MediaType mediaType;
  final SourceInfo? sourceInfo;
  final HomeSection? homeSection;

  const HomeFeedSection({
    required this.id,
    required this.title,
    this.type = HomeSectionType.discovery,
    this.mediaType = MediaType.ANIME,
    this.sourceInfo,
    this.homeSection,
  });

  bool get isDiscovery => type == HomeSectionType.discovery;
  bool get isContinueMedia => type == HomeSectionType.continueMedia;
  bool get isLibraryStatus => type == HomeSectionType.libraryStatus;

  String getLocalizedTitle(BuildContext context) {
    final tr = context.t;
    if (homeSection?.customTitle == true) return title;
    if (isContinueMedia) {
      if (mediaType == MediaType.NOVEL) return 'Continue Reading Novels';
      if (mediaType == MediaType.TV || mediaType == MediaType.MOVIE) {
        return '${tr.home.continueWatching} · ${mediaType.pluralDisplayName}';
      }
      return mediaType.contentCategory == ContentCategory.reading
          ? tr.home.continueReading
          : tr.home.continueWatching;
    }
    if (isLibraryStatus && homeSection?.libraryStatus != null) {
      return homeSection!.libraryStatus!.getLocalizedLabelForMedia(
        context,
        mediaType,
      );
    }

    final category = sourceInfo?.type == SourceType.metadata
        ? TrackerCategory.tryFromId(homeSection?.catalogId)
        : null;
    if (category != null) {
      if (mediaType == MediaType.ANIME) {
        switch (category) {
          case TrackerCategory.trending:
            return tr.home.trendingAnime;
          case TrackerCategory.popular:
            return tr.home.popularAnime;
          case TrackerCategory.topRated:
            return tr.home.topRatedAnime;
          case TrackerCategory.recentlyUpdated:
            return tr.home.recentlyUpdated;
          case TrackerCategory.popularThisSeason:
          case TrackerCategory.upcoming:
            return '${category.id} ${mediaType.pluralDisplayName}';
        }
      }
      if (mediaType == MediaType.MANGA) {
        switch (category) {
          case TrackerCategory.trending:
            return tr.home.trendingManga;
          case TrackerCategory.popular:
            return tr.home.popularManga;
          case TrackerCategory.topRated:
            return tr.home.topRatedManga;
          case TrackerCategory.recentlyUpdated:
            return tr.home.recentlyUpdated;
          case TrackerCategory.popularThisSeason:
          case TrackerCategory.upcoming:
            return '${category.id} ${mediaType.pluralDisplayName}';
        }
      }
      return category == TrackerCategory.recentlyUpdated
          ? tr.home.recentlyUpdated
          : '${category.id} ${mediaType.pluralDisplayName}';
    }

    final lower = title.toLowerCase();
    if (lower.contains('airing')) {
      return tr.home.airingToday;
    } else if (lower.contains('recent episodes')) {
      return tr.home.recentEpisodes;
    } else if (lower.contains('recent chapters')) {
      return tr.home.recentChapters;
    }
    return title;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeFeedSection &&
        other.id == id &&
        other.title == title &&
        other.type == type &&
        other.mediaType == mediaType &&
        other.sourceInfo == sourceInfo &&
        other.homeSection?.id == homeSection?.id;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, type, mediaType, sourceInfo, homeSection?.id);
}

final homeFeedSectionsProvider = Provider.autoDispose<List<HomeFeedSection>>((
  ref,
) {
  final enabled = ref.watch(
    contentPrefsProvider.select((p) => p.enabledMediaTypes),
  );
  final sources = ref.watch(selectedDiscoverySourcesProvider);
  final sections = ref.watch(homeSectionsProvider);
  final result = <HomeFeedSection>[];
  for (final section in sections) {
    final type = section.targetMediaType ?? MediaType.ANIME;
    if (section.disabled || !enabled.contains(type)) continue;
    SourceInfo? source;
    if (section.type == HomeSectionType.discovery) {
      source = sources
          .where(
            (s) =>
                s.matchesKey(section.sourceKey ?? '') && s.supportsType(type),
          )
          .firstOrNull;
      if (source == null) continue;
      final catalogs = ref.watch(sourceCatalogsProvider(source));
      if (catalogs.hasValue &&
          !catalogs.value!.any(
            (c) => c.id == section.catalogId && c.mediaType == type,
          ))
        continue;
    }
    result.add(
      HomeFeedSection(
        id: section.id,
        title: section.title,
        type: section.type,
        mediaType: type,
        homeSection: section,
        sourceInfo: source,
      ),
    );
  }
  return result;
});

final homeSectionFeedProvider = FutureProvider.autoDispose
    .family<List<UnifiedMedia>, HomeFeedSection>((ref, section) async {
      retainProviderFor(ref, const Duration(minutes: 5));
      final source = section.sourceInfo;
      if (source == null || !section.isDiscovery) return const [];
      final catalogId = section.homeSection?.catalogId;
      final result = await fetchSourcePage(
        ref,
        SearchArgs(
          type: section.mediaType,
          source: source.key,
          category: catalogId,
        ),
        source,
        1,
      );
      return result.items;
    }, retry: (_, _) => null);

final homeSpotlightItemsProvider =
    FutureProvider.autoDispose<List<UnifiedMedia>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final sections = ref.watch(homeFeedSectionsProvider);
        final firstDiscovery = sections.where((s) => s.isDiscovery).firstOrNull;
        if (firstDiscovery == null) return const [];
        return ref.watch(homeSectionFeedProvider(firstDiscovery).future);
      },
    );
