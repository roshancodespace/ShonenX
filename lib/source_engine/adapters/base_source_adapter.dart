import 'package:shonenx/source_engine/utils/source_filter_payload.dart';

import 'dart:async';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/source_engine/utils/parsers.dart';

abstract class BaseSourceAdapter implements MediaSource {
  @override
  final SourceInfo sourceInfo;
  final fw.ExtensionSource source;
  final fw.ExtensionSession session;
  final void Function(String operation, Object? error)? onRequest;

  BaseSourceAdapter({
    required this.sourceInfo,
    required this.source,
    required this.session,
    this.onRequest,
  });

  Future<T> observeRequest<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    final T result;
    try {
      result = await request();
    } catch (error) {
      onRequest?.call(operation, error);
      rethrow;
    }
    onRequest?.call(operation, null);
    return result;
  }

  ScopedLogger get log;

  MediaType get mediaType => sourceInfo.mediaType;

  bool get _needsTypeSelection => source.mediaType == fw.MediaType.video;

  final Map<String, fw.SourcePreference> _preferencesCache = {};

  @override
  Future<List<SourceSetting>> getSettingsSchema() async {
    final methodLog = log.child('getSettingsSchema');
    try {
      final schema = await session.getPreferences();
      _preferencesCache.clear();
      final settings = <SourceSetting>[];

      for (final pref in schema) {
        if (pref.key.isEmpty) continue;
        _preferencesCache[pref.key] = pref;

        switch (pref.type) {
          case 'switch' || 'checkbox':
            settings.add(
              SourceSetting(
                id: pref.key,
                name: pref.title.isNotEmpty ? pref.title : pref.key,
                description: pref.summary ?? '',
                type: SettingType.boolean,
                defaultValue: pref.value is bool
                    ? pref.value
                    : (pref.defaultValue is bool ? pref.defaultValue : false),
              ),
            );
          case 'list':
            final options = pref.entryValues.isNotEmpty
                ? pref.entryValues
                : pref.entries;
            settings.add(
              SourceSetting(
                id: pref.key,
                name: pref.title.isNotEmpty ? pref.title : pref.key,
                description: pref.summary ?? '',
                type: SettingType.select,
                defaultValue:
                    (pref.value ?? pref.defaultValue)?.toString() ??
                    (options.isNotEmpty ? options.first : ''),
                options: options,
              ),
            );
          case 'multi_select':
            final options = pref.entryValues.isNotEmpty
                ? pref.entryValues
                : pref.entries;
            settings.add(
              SourceSetting(
                id: pref.key,
                name: pref.title.isNotEmpty ? pref.title : pref.key,
                description: pref.summary ?? '',
                type: SettingType.multiSelect,
                defaultValue: pref.value is List
                    ? pref.value
                    : (pref.defaultValue is List
                          ? pref.defaultValue
                          : const []),
                options: options,
              ),
            );
          case 'text':
            settings.add(
              SourceSetting(
                id: pref.key,
                name: pref.title.isNotEmpty ? pref.title : pref.key,
                description: pref.summary ?? '',
                type: SettingType.text,
                defaultValue:
                    (pref.value ?? pref.defaultValue)?.toString() ?? '',
              ),
            );
          default:
            methodLog.w(
              '[${sourceInfo.name}] Unsupported setting type: ${pref.type}',
            );
        }
      }

      return settings;
    } catch (e, st) {
      methodLog.e(
        '[${sourceInfo.name}] Failed to fetch settings schema',
        e,
        st,
      );
      return [];
    }
  }

  Future<bool> saveSetting(String settingId, dynamic value) async {
    final methodLog = log.child('saveSetting');
    try {
      var pref = _preferencesCache[settingId];
      if (pref == null) {
        final schema = await session.getPreferences();
        for (final p in schema) {
          if (p.key.isNotEmpty) {
            _preferencesCache[p.key] = p;
          }
        }
        pref = _preferencesCache[settingId];
      }

      final targetPref =
          pref ??
          fw.SourcePreference(
            key: settingId,
            title: settingId,
            type: value is bool ? 'switch' : 'text',
          );

      methodLog.i(
        '[${sourceInfo.name}] Saving setting $settingId to source ${sourceInfo.id}',
      );
      return await session.setPreference(targetPref, value);
    } catch (e, st) {
      methodLog.e(
        '[${sourceInfo.name}] Failed to save setting $settingId',
        e,
        st,
      );
      return false;
    }
  }

  @override
  Future<List<FilterGroup>> getFilterSchema() async {
    final raw = await _getRawFilters();
    if (raw.isEmpty) {
      if (source.engineId != 'stremio') return const [];
      final catalogs = await session.getCatalogs();
      final genres = {
        for (final catalog in catalogs)
          if (catalog.defaultBrowseExtras() != null)
            for (final extra in catalog.extras)
              if (extra.name == 'genre' && !extra.isRequired) ...extra.options,
      };
      return [
        if (genres.isNotEmpty)
          FilterGroup(
            id: 'genre',
            label: 'Genre',
            type: FilterControlType.singleSelect,
            showInQuickBrowse: true,
            options: [
              const FilterOption(id: 'all', label: 'All'),
              for (final genre in genres) FilterOption(id: genre, label: genre),
            ],
            defaultValue: 'all',
          ),
      ];
    }

    final groups = <FilterGroup>[];
    final standaloneOptions = <FilterOption>[];

    for (final item in raw) {
      if (item is! Map) continue;
      final name = item['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;
      final typeStr = (item['type'] ?? '').toString().toLowerCase();
      if (typeStr == 'header' || typeStr == 'separator') continue;
      final values =
          item['values'] ?? (item['state'] is List ? item['state'] : null);
      if (values is List && values.isNotEmpty) {
        final options = <FilterOption>[];
        for (final child in values) {
          if (child is Map) {
            final label = child['name']?.toString().trim() ?? '';
            if (label.isEmpty) continue;
            final val = child['value']?.toString();
            options.add(
              FilterOption(
                id: (val != null && val.isNotEmpty) ? val : label,
                label: label,
              ),
            );
          } else {
            final label = child.toString().trim();
            if (label.isNotEmpty) {
              options.add(FilterOption(id: label, label: label));
            }
          }
        }
        if (options.isNotEmpty) {
          final isSingle =
              typeStr.contains('select') || typeStr.contains('sort');
          groups.add(
            FilterGroup(
              id: name.toLowerCase().replaceAll(RegExp(r'\s+'), '_'),
              label: name,
              type: isSingle
                  ? FilterControlType.singleSelect
                  : (options.length > 15
                        ? FilterControlType.searchableMultiSelect
                        : FilterControlType.multiSelect),
              options: options,
            ),
          );
        }
      } else {
        standaloneOptions.add(FilterOption(id: name, label: name));
      }
    }

    if (standaloneOptions.isNotEmpty) {
      groups.add(
        FilterGroup(
          id: 'filters',
          label: 'Filters',
          type: FilterControlType.multiSelect,
          options: standaloneOptions,
        ),
      );
    }

    return groups;
  }

  List<dynamic>? _cachedRawFilters;

  Future<List<dynamic>> _getRawFilters() async {
    if (_cachedRawFilters != null) return _cachedRawFilters!;
    try {
      _cachedRawFilters = await session.getFilterList();
      return _cachedRawFilters!;
    } catch (e, st) {
      log.w('[${sourceInfo.name}] Failed to fetch filters', e, st);
      return const [];
    }
  }

  MediaType? _protocolMediaType(fw.MediaItem item) =>
      switch (item.metadata['type']) {
        'movie' => MediaType.MOVIE,
        'series' || 'tv' => MediaType.TV,
        'anime' => MediaType.ANIME,
        'manga' => MediaType.MANGA,
        'novel' => MediaType.NOVEL,
        _ => null,
      };

  MediaExternalIds _externalIds(fw.MediaItem item) {
    final embedded = item.toMediaInfo();
    final imdb = item.metadata['imdbId']?.toString() ?? embedded?.imdbId;
    return MediaExternalIds(
      tmdb: item.metadata['tmdbId']?.toString() ?? embedded?.tmdbId?.toString(),
      anilist: embedded?.anilistId?.toString(),
      mal: embedded?.malId?.toString(),
      kitsu: embedded?.kitsuId?.toString(),
      extra: {if (imdb != null && imdb.isNotEmpty) 'imdb': imdb},
    );
  }

  int? _releaseYear(fw.MediaItem item) => int.tryParse(
    RegExp(r'\b\d{4}\b')
            .firstMatch(item.metadata['releaseInfo']?.toString() ?? '')
            ?.group(0) ??
        '',
  );

  UnifiedMedia _toUnifiedMedia(fw.MediaItem e, {MediaType? type}) {
    final resolvedType = type ?? _protocolMediaType(e);
    return UnifiedMedia(
      id: '${e.url}|${e.title}',
      origin: MediaRef.extension(
        sourceInfo.id,
        '${e.url}|${e.title}',
        engineId: sourceInfo.engineId,
      ),
      type: resolvedType ?? mediaType,
      needsTypeSelection: resolvedType == null && _needsTypeSelection,
      sourceId: sourceInfo.metadataOnly ? null : sourceInfo.id,
      externalIds: _externalIds(e),
      year: _releaseYear(e),
      banner: e.metadata['background']?.toString(),
      score: double.tryParse(e.metadata['imdbRating']?.toString() ?? ''),
      genres: e.genres,
      sourceName: sourceInfo.name,
      providerId: e.url,
      url: e.url,
      title: MediaTitle(english: e.title),
      cover: e.coverUrl,
      description: e.description,
    );
  }

  bool _lastHasNextPage = false;

  /// Whether the most recent [search] or [getTrending] page reported a next page.
  bool get lastHasNextPage => _lastHasNextPage;

  List<dynamic> _buildFilterPayload({
    required List<dynamic> rawFilters,
    required List<String> genres,
    required List<String> tags,
    required List<String> sort,
    Map<String, List<String>>? selections,
  }) => buildSourceFilterPayload(
    rawFilters,
    selections: selections,
    legacySelections: [...genres, ...tags, ...sort],
  );

  @override
  Future<List<UnifiedMedia>> search(
    String query,
    MediaType type, {
    int page = 1,
    bool isAdult = false,
    List<String> sort = const ['SEARCH_MATCH'],
    List<String> genres = const [],
    List<String> tags = const [],
    bool forceRefresh = false,
  }) async {
    try {
      final result = await searchPage(
        query,
        type,
        page: page,
        isAdult: isAdult,
        sort: sort,
        genres: genres,
        tags: tags,
        forceRefresh: forceRefresh,
      );
      _lastHasNextPage = result.hasNextPage;
      return result.items;
    } catch (_) {
      _lastHasNextPage = false;
      rethrow;
    }
  }

  Future<({List<UnifiedMedia> items, bool hasNextPage})?> _catalogGenrePage(
    String genre,
    MediaType type, {
    required int page,
    String query = '',
    String? catalogId,
  }) async {
    if (source.engineId != 'stremio' || genre.isEmpty || genre == 'all') {
      return null;
    }
    final protocolType = switch (type) {
      MediaType.MOVIE => 'movie',
      MediaType.TV => 'series',
      MediaType.ANIME => 'anime',
      _ => type.id,
    };
    final catalogs = (await session.getCatalogs())
        .where(
          (catalog) =>
              (catalog.type == protocolType ||
                  (type == MediaType.ANIME && catalog.type == 'series')) &&
              catalog.defaultBrowseExtras() != null &&
              catalog.extras.any(
                (extra) =>
                    extra.name == 'genre' && extra.options.contains(genre),
              ) &&
              (query.isEmpty || catalog.supportsSearch || catalogId != null),
        )
        .toList();
    final catalog = catalogId == 'latest'
        ? (catalogs.length > 1 ? catalogs[1] : catalogs.firstOrNull)
        : catalogId == null || catalogId == 'popular'
        ? catalogs.firstOrNull
        : catalogs
              .where((c) => 'catalog:${c.type}:${c.id}' == catalogId)
              .firstOrNull;
    if (catalog == null) return null;
    final isCinemeta = sourceInfo.id == cinemetaId;
    final requestCatalog = isCinemeta
        ? fw.CatalogDescriptor.fromJson({...catalog.toJson(), 'skipStep': 50})
        : catalog;
    final useNativeSearch = !isCinemeta && catalog.supportsSearch;
    final result = await observeRequest('Catalog', () => session.getCatalog(
      requestCatalog,
      page: page,
      extras: {
        ...?catalog.defaultBrowseExtras(),
        'genre': genre,
        if (query.isNotEmpty && useNativeSearch) 'search': query,
      },
    ));
    return (
      items: result.items
          .where(
            (item) =>
                query.isEmpty ||
                useNativeSearch ||
                item.title.toLowerCase().contains(query.toLowerCase()),
          )
          .map((item) => _toUnifiedMedia(item, type: type))
          .toList(),
      hasNextPage: result.hasNextPage,
    );
  }

  Future<({List<UnifiedMedia> items, bool hasNextPage})> searchPage(
    String query,
    MediaType type, {
    int page = 1,
    bool isAdult = false,
    List<String> sort = const ['SEARCH_MATCH'],
    List<String> genres = const [],
    List<String> tags = const [],
    bool forceRefresh = false,
    Map<String, List<String>>? filterSelections,
  }) async {
    final methodLog = log.child('search');
    try {
      methodLog.i('[${sourceInfo.name}] query="$query" page=$page');
      final genre =
          filterSelections?['genre']?.firstOrNull ?? genres.firstOrNull;
      if (genre != null) {
        final catalogResult = await _catalogGenrePage(
          genre,
          type,
          page: page,
          query: query,
        );
        if (catalogResult != null) return catalogResult;
      }
      List<dynamic> filters = const [];
      if (filterSelections?.isNotEmpty == true ||
          genres.isNotEmpty ||
          tags.isNotEmpty ||
          sort.any((s) => s != 'SEARCH_MATCH')) {
        final raw = await _getRawFilters();
        filters = _buildFilterPayload(
          rawFilters: raw,
          genres: genres,
          tags: tags,
          sort: sort,
          selections: filterSelections,
        );
      }
      final results = await observeRequest('Search', () => session.search(query, page, filters: filters));
      methodLog.d(
        '[${sourceInfo.name}] results=${results.items.length} hasNext=${results.hasNextPage}',
      );
      return (
        items: results.items.map(_toUnifiedMedia).toList(),
        hasNextPage: results.hasNextPage,
      );
    } catch (e, st) {
      methodLog.e('[${sourceInfo.name}] search failed', e, st);
      rethrow;
    }
  }

  @override
  Future<List<UnifiedMedia>> getTrending({int page = 1}) async {
    try {
      final result = await getTrendingPage(page: page);
      _lastHasNextPage = result.hasNextPage;
      return result.items;
    } catch (_) {
      _lastHasNextPage = false;
      rethrow;
    }
  }

  Future<({List<UnifiedMedia> items, bool hasNextPage})> getTrendingPage({
    int page = 1,
  }) async {
    try {
      var results = await observeRequest('Catalog', () => session.getPopular(page));
      if (results.items.isEmpty) {
        results = await observeRequest('Catalog', () => session.getLatest(page));
      }
      if (results.items.isNotEmpty) {
        return (
          items: results.items.map(_toUnifiedMedia).toList(),
          hasNextPage: results.hasNextPage,
        );
      }
    } catch (e, st) {
      if (SourceRequestFailure.from(e).kind !=
          SourceRequestFailureKind.unknown) {
        rethrow;
      }
      log
          .child('getTrending')
          .e('Trending failed, falling back to search', e, st);
    }
    return searchPage('', mediaType, page: page);
  }

  Future<({List<UnifiedMedia> items, bool hasNextPage})> getCatalogPage(
    String id,
    MediaType type, {
    int page = 1,
    String? genre,
    String query = '',
  }) async {
    if (genre != null) {
      final filtered = await _catalogGenrePage(
        genre,
        type,
        page: page,
        query: query,
        catalogId: id,
      );
      if (filtered != null) return filtered;
    }
    final fw.MediaPage result;
    if (id == 'popular') {
      result = await observeRequest('Catalog', () => session.getPopular(page));
    } else if (id == 'latest') {
      result = await observeRequest('Catalog', () => session.getLatest(page));
    } else {
      final catalogs = await session.getCatalogs();
      final catalog = catalogs
          .where((c) => 'catalog:${c.type}:${c.id}' == id)
          .firstOrNull;
      final extras = catalog?.defaultBrowseExtras();
      if (catalog == null || extras == null) {
        throw StateError('Catalog is unavailable');
      }
      result = await observeRequest('Catalog', () => session.getCatalog(catalog, page: page, extras: extras));
    }
    return (
      items: result.items
          .map(
            (item) => _toUnifiedMedia(
              item,
              type: id.startsWith('catalog:') ? type : null,
            ),
          )
          .toList(),
      hasNextPage: result.hasNextPage,
    );
  }

  Future<fw.MediaDetail> getRawDetail(String providerId) async {
    final parts = providerId.split('|');
    return observeRequest('Details', () => session.getDetail(
      fw.MediaItem(url: parts[0], title: parts.length > 1 ? parts[1] : ''),
    ));
  }

  @override
  Future<UnifiedMedia> getDetails(String providerId, MediaType type) async {
    final methodLog = log.child('getDetails');
    try {
      final detail = await getRawDetail(providerId);
      final resolvedType = _protocolMediaType(detail.item);
      final parts = providerId.split('|');
      return UnifiedMedia(
        id: providerId,
        origin: MediaRef.extension(
          sourceInfo.id,
          providerId,
          engineId: sourceInfo.engineId,
        ),
        type: resolvedType ?? type,
        needsTypeSelection: resolvedType == null && _needsTypeSelection,
        externalIds: _externalIds(detail.item),
        sourceId: sourceInfo.metadataOnly ? null : sourceInfo.id,
        year: _releaseYear(detail.item),
        banner: detail.item.metadata['background']?.toString(),
        score: double.tryParse(
          detail.item.metadata['imdbRating']?.toString() ?? '',
        ),
        episodes: detail.episodes.isEmpty ? null : detail.episodes.length,
        sourceName: sourceInfo.name,
        providerId: parts[0],
        url: parts[0],
        title: MediaTitle(english: detail.item.title),
        cover: detail.item.coverUrl,
        description: detail.item.description,
        genres: detail.item.genres,
      );
    } catch (e, st) {
      methodLog.e('[${sourceInfo.name}] getDetails failed', e, st);
      rethrow;
    }
  }
}
