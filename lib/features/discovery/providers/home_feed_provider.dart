import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/home_layout_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/content_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx/features/discovery/providers/discovery_tracker_error_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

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

    final category =
        homeSection?.trackerCategory ?? TrackerCategory.tryFromId(title);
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

final singleSourceFeedProvider = FutureProvider.autoDispose
    .family<List<UnifiedMedia>, (SourceInfo, MediaType)>(
      retry: (retryCount, error) => null,
      (ref, arg) async {
        retainProviderFor(ref, const Duration(minutes: 5));
        final forceRefresh = ref.isRefresh;
        final (info, mediaType) = arg;
        try {
          final source = mediaType.usesAnimeSources
              ? ref.read(animeSourceProvider(info))
              : ref.read(readingSourceProvider(info));

          List<UnifiedMedia> items;
          try {
            items = await source.getTrending();
          } on UnsupportedError {
            items = const [];
          }
          if (items.isEmpty && ref.mounted) {
            return await source.search(
              '',
              mediaType,
              forceRefresh: forceRefresh,
            );
          }
          return items;
        } catch (error, stackTrace) {
          Error.throwWithStackTrace(
            SourceRequestFailure.from(
              error,
              sourceName: info.name,
              baseUrl: info.baseUrl,
            ),
            stackTrace,
          );
        }
      },
    );

final homeFeedSectionsProvider = Provider.autoDispose<List<HomeFeedSection>>((
  ref,
) {
  final mode = ref.watch(discoveryPrefsProvider.select((p) => p.mode));

  final enabled = ref.watch(
    contentPrefsProvider.select((p) => p.enabledMediaTypes),
  );
  if (mode == MetadataMode.source) {
    final activeIds = ref
        .watch(discoveryPrefsProvider.select((prefs) => prefs.activeSources))
        .toSet();
    final sources = ref.watch(allAvailableSourcesProvider).value ?? [];
    final watching = <HomeFeedSection>[];
    final reading = <HomeFeedSection>[];

    for (final source in sources) {
      if (!activeIds.contains(source.id)) continue;
      final type = source.mediaType;
      if (!enabled.contains(type)) continue;
      if (ShonenXExtensionService.instance?.isDirectStreamOnly(
            id: source.id,
            name: source.name,
            engineId: source.engineId,
          ) ==
          true) {
        continue;
      }
      final section = HomeFeedSection(
        id: 'src-${type.id}-${source.id}',
        title: '${source.name} (${type.displayName})',
        type: HomeSectionType.discovery,
        mediaType: type,
        sourceInfo: source,
      );
      final sections = type.usesAnimeSources ? watching : reading;
      sections.add(section);
    }

    return [
      ...watching.take(2),
      for (final type in MediaType.values.where(enabled.contains))
        HomeFeedSection(
          id: 'continue-${type.id}',
          title: type.contentCategory == ContentCategory.watching
              ? 'Continue Watching'
              : 'Continue Reading',
          type: HomeSectionType.continueMedia,
          mediaType: type,
        ),
      ...watching.skip(2),
      ...reading,
    ];
  } else {
    final userSections = ref
        .watch(userHomeLayoutProvider)
        .where(
          (s) =>
              !s.disabled &&
              enabled.contains(s.targetMediaType ?? MediaType.ANIME),
        )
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

Future<List<UnifiedMedia>> _fetchAddonCatalog(
  String catalogRef,
  MediaType mediaType,
) async {
  final parts = catalogRef.split('|');
  if (parts.length < 3) return const [];
  final service = ShonenXExtensionService.instance;
  if (service == null) return const [];
  final ext = service.findInstalledSource(id: parts[0]);
  if (ext == null || !ext.isEnabled) return const [];

  final session = service.framework.openSession(ext);
  try {
    final catalogs = await session.getCatalogs();
    final descriptor = catalogs
        .where((c) => c.type == parts[1] && c.id == parts[2])
        .firstOrNull;
    if (descriptor == null) return const [];
    final extras = descriptor.defaultBrowseExtras() ?? const {};
    final page = await session.getCatalog(descriptor, extras: extras);
    return page.items
        .map(
          (e) => UnifiedMedia(
            id: '${e.url}|${e.title}',
            origin: MediaRef.extension(
              ext.id,
              '${e.url}|${e.title}',
              engineId: ext.engineId,
            ),
            type: mediaType,
            needsTypeSelection: ext.mediaType == fw.MediaType.video,
            sourceId: ext.id,
            sourceName: ext.name,
            providerId: e.url,
            url: e.url,
            title: MediaTitle(english: e.title),
            cover: e.coverUrl,
            description: e.description,
          ),
        )
        .toList();
  } finally {
    await session.dispose();
  }
}

final homeSectionFeedProvider = FutureProvider.autoDispose
    .family<List<UnifiedMedia>, HomeFeedSection>(
      retry: (retryCount, error) => null,
      (ref, section) async {
        retainProviderFor(ref, const Duration(minutes: 5));
        // 1. Source extension mode
        if (section.sourceInfo != null) {
          return ref.watch(
            singleSourceFeedProvider((section.sourceInfo!, section.mediaType))
                .future,
          );
        }

        // 2. Tracker mode (and optional pinned addon catalog rows)
        final hs = section.homeSection;
        if (hs == null || hs.type != HomeSectionType.discovery) return const [];

        final catalogRef = hs.addonCatalogRef;
        if (catalogRef != null && catalogRef.isNotEmpty) {
          return _fetchAddonCatalog(catalogRef, section.mediaType);
        }

        final tracker = ref.watch(metadataSourceProvider);

        // Guard: don't call a tracker with a media type it doesn't support.
        // This prevents e.g. AniList receiving TV/MOVIE from stale section definitions.
        if (!tracker.supportsMediaType(section.mediaType)) {
          return const [];
        }

        final adultMode = ref.watch(
          contentPrefsProvider.select((p) => p.adultContentMode),
        );
        final category = hs.trackerCategory ?? TrackerCategory.trending;
        final isAuto = ref.watch(
          discoveryPrefsProvider.select((p) => p.metadataTrackerId == null),
        );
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
            if (!ref.mounted) return;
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
      },
    );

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
