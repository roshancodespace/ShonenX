import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/home_layout_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/content_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/features/discovery/providers/discovery_tracker_error_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';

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
    final l10n = context.l10n;
    if (isContinueMedia) {
      return mediaType.contentCategory == ContentCategory.reading
          ? l10n.homeContinueReading
          : l10n.homeContinueWatching;
    }
    if (isLibraryStatus && homeSection?.libraryStatus != null) {
      return homeSection!.libraryStatus!.getLocalizedLabelForMedia(
        context,
        mediaType,
      );
    }

    final category =
        homeSection?.trackerCategory ?? TrackerCategory.tryFromId(title);
    if (category != null) {
      if (mediaType == MediaType.ANIME) {
        switch (category) {
          case TrackerCategory.trending:
            return l10n.homeTrendingAnime;
          case TrackerCategory.popular:
            return l10n.homePopularAnime;
          case TrackerCategory.topRated:
            return l10n.homeTopRatedAnime;
          case TrackerCategory.recentlyUpdated:
            return l10n.homeRecentlyUpdated;
          case TrackerCategory.popularThisSeason:
          case TrackerCategory.upcoming:
            return '${category.id} ${mediaType.pluralDisplayName}';
        }
      }
      if (mediaType == MediaType.MANGA) {
        switch (category) {
          case TrackerCategory.trending:
            return l10n.homeTrendingManga;
          case TrackerCategory.popular:
            return l10n.homePopularManga;
          case TrackerCategory.topRated:
            return l10n.homeTopRatedManga;
          case TrackerCategory.recentlyUpdated:
            return l10n.homeRecentlyUpdated;
          case TrackerCategory.popularThisSeason:
          case TrackerCategory.upcoming:
            return '${category.id} ${mediaType.pluralDisplayName}';
        }
      }
      return category == TrackerCategory.recentlyUpdated
          ? l10n.homeRecentlyUpdated
          : '${category.id} ${mediaType.pluralDisplayName}';
    }

    final lower = title.toLowerCase();
    if (lower.contains('airing')) {
      return l10n.homeAiringToday;
    } else if (lower.contains('recent episodes')) {
      return l10n.homeRecentEpisodes;
    } else if (lower.contains('recent chapters')) {
      return l10n.homeRecentChapters;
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
        other.sourceInfo?.id == sourceInfo?.id &&
        other.homeSection?.id == homeSection?.id;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, type, mediaType, sourceInfo?.id, homeSection?.id);
}

final singleSourceFeedProvider =
    FutureProvider.family<List<UnifiedMedia>, (SourceInfo, MediaType)>(
      retry: (retryCount, error) => null,
      (ref, arg) async {
        final (info, mediaType) = arg;
        try {
          final source = mediaType == MediaType.ANIME
              ? ref.read(animeSourceProvider(info))
              : ref.read(mangaSourceProvider(info));

          var items = await source.getTrending();
          if (items.isEmpty) items = await source.search('', mediaType);
          return items;
        } catch (e) {
          try {
            final source = mediaType == MediaType.ANIME
                ? ref.read(animeSourceProvider(info))
                : ref.read(mangaSourceProvider(info));
            return await source.search('', mediaType);
          } catch (_) {
            return const [];
          }
        }
      },
    );

final homeFeedSectionsProvider = Provider.autoDispose<List<HomeFeedSection>>((
  ref,
) {
  final mode = ref.watch(discoveryPrefsProvider.select((p) => p.mode));

  if (mode == MetadataMode.source) {
    final prefs = ref.watch(discoveryPrefsProvider);
    final allAnime = ref.watch(availableAnimeSourcesProvider).value ?? [];
    final allManga = ref.watch(availableMangaSourcesProvider).value ?? [];

    final activeAnime = allAnime.where(
      (s) => prefs.activeSources.contains(s.id),
    );
    final activeManga = allManga.where(
      (s) => prefs.activeSources.contains(s.id),
    );

    final sections = <HomeFeedSection>[];

    final continueAnime = const HomeFeedSection(
      id: 'continue-watching',
      title: 'Continue Watching',
      type: HomeSectionType.continueMedia,
      mediaType: MediaType.ANIME,
    );

    final continueManga = const HomeFeedSection(
      id: 'continue-reading',
      title: 'Continue Reading',
      type: HomeSectionType.continueMedia,
      mediaType: MediaType.MANGA,
    );

    if (activeAnime.isNotEmpty) {
      final list = activeAnime.toList();
      for (int i = 0; i < list.length; i++) {
        sections.add(
          HomeFeedSection(
            id: 'src-anime-${list[i].id}',
            title: '${list[i].name} (Anime)',
            type: HomeSectionType.discovery,
            mediaType: MediaType.ANIME,
            sourceInfo: list[i],
          ),
        );
        if (i == 1 || (i == 0 && list.length == 1)) {
          sections.add(continueAnime);
          if (activeManga.isNotEmpty) {
            sections.add(continueManga);
          }
        }
      }
    } else {
      sections.add(continueAnime);
      if (activeManga.isNotEmpty) {
        sections.add(continueManga);
      }
    }

    for (final info in activeManga) {
      sections.add(
        HomeFeedSection(
          id: 'src-manga-${info.id}',
          title: '${info.name} (Manga)',
          type: HomeSectionType.discovery,
          mediaType: MediaType.MANGA,
          sourceInfo: info,
        ),
      );
    }

    return sections;
  } else {
    final userSections = ref
        .watch(userHomeLayoutProvider)
        .where((s) => !s.disabled)
        .toList();

    return userSections.map((s) {
      return HomeFeedSection(
        id: s.id,
        title: s.title,
        type: s.type,
        mediaType: s.targetMediaType ?? MediaType.ANIME,
        homeSection: s,
      );
    }).toList();
  }
});

final homeSectionFeedProvider =
    FutureProvider.family<
      List<UnifiedMedia>,
      HomeFeedSection
    >(retry: (retryCount, error) => null, (ref, section) async {
      // 1. Source extension mode
      if (section.sourceInfo != null) {
        return ref.watch(
          singleSourceFeedProvider((
            section.sourceInfo!,
            section.mediaType,
          )).future,
        );
      }

      // 2. Tracker mode
      final hs = section.homeSection;
      if (hs == null || hs.type != HomeSectionType.discovery) return const [];

      final tracker = ref.watch(metadataSourceProvider);

      // Guard: don't call a tracker with a media type it doesn't support.
      // This prevents e.g. AniList receiving TV/MOVIE from stale section definitions.
      if (!tracker.supportsMediaType(section.mediaType)) {
        return const [];
      }

      final adultMode = ref.watch(contentPrefsProvider).adultContentMode;
      final category = hs.trackerCategory ?? TrackerCategory.trending;
      final prefs = ref.watch(discoveryPrefsProvider);
      final isAuto = prefs.metadataTrackerId == null;
      final primaryTracker = ref.watch(primaryTrackerProvider);

      try {
        final result = await tracker.getCategoryItems(
          category,
          type: section.mediaType,
          adultMode: adultMode,
          cacheDuration: const Duration(hours: 12),
        );
        return result.items;
      } catch (e) {
        Future.microtask(() {
          ref
              .read(discoveryTrackerErrorProvider.notifier)
              .reportError(
                trackerType: tracker.type,
                error: e,
                isAuto: isAuto,
                primaryTrackerType: primaryTracker.type,
              );
        });
        rethrow;
      }
    });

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
