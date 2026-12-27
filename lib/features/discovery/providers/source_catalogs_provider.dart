import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/adapters/base_source_adapter.dart';
import 'package:shonenx/source_engine/models/source_catalog.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

final sourceCatalogsProvider = FutureProvider.autoDispose
    .family<List<SourceCatalog>, SourceInfo>((ref, info) async {
      if (!info.canBrowse) return const [];
      if (info.isTrackerSource) {
        final tracker = ref.watch(discoveryTrackerProvider(info.id));
        return [
          for (final category in tracker.supportedCategories)
            SourceCatalog(
              category.id,
              '${category.id} ${info.mediaType.pluralDisplayName}',
              info.mediaType,
            ),
        ];
      }

      if (info.type == SourceType.metadata) {
        await ref.watch(shonenXExtensionServiceProvider.future);
        if (!ref.mounted) return const [];
      }
      final source = info.mediaType.usesAnimeSources
          ? ref.watch(animeSourceProvider(info))
          : ref.watch(readingSourceProvider(info));

      if (source is BaseSourceAdapter) {
        final catalogs = await source.session.getCatalogs();
        if (catalogs.isNotEmpty || source.source.capabilities.addonCatalog) {
          return [
            for (final catalog in catalogs)
              if (catalog.defaultBrowseExtras() != null)
                SourceCatalog(
                  'catalog:${catalog.type}:${catalog.id}',
                  catalog.name,
                  switch (catalog.type) {
                    'movie' => MediaType.MOVIE,
                    'series' || 'tv' => MediaType.TV,
                    'anime' => MediaType.ANIME,
                    'manga' => MediaType.MANGA,
                    'novel' => MediaType.NOVEL,
                    _ => info.mediaType,
                  },
                ),
          ];
        }
      }

      return [
        if (info.supportsPopular)
          SourceCatalog(
            'popular',
            'Popular ${info.mediaType.pluralDisplayName}',
            info.mediaType,
          ),
        if (info.supportsLatest)
          SourceCatalog(
            'latest',
            'Latest ${info.mediaType.pluralDisplayName}',
            info.mediaType,
          ),
      ];
    }, retry: (_, _) => null);
