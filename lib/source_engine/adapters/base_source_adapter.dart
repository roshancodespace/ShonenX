import 'dart:async';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';
import 'package:shonenx/source_engine/utils/parsers.dart';

abstract class BaseSourceAdapter implements MediaSource {
  @override
  final SourceInfo sourceInfo;
  final fw.ExtensionSource source;
  final fw.ExtensionSession session;

  BaseSourceAdapter({
    required this.sourceInfo,
    required this.source,
    required this.session,
  });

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
            final options =
                pref.entryValues.isNotEmpty ? pref.entryValues : pref.entries;
            settings.add(
              SourceSetting(
                id: pref.key,
                name: pref.title.isNotEmpty ? pref.title : pref.key,
                description: pref.summary ?? '',
                type: SettingType.select,
                defaultValue: pref.value?.toString() ??
                    (options.isNotEmpty ? options.first : ''),
                options: options,
              ),
            );
          case 'multi_select':
            final options =
                pref.entryValues.isNotEmpty ? pref.entryValues : pref.entries;
            settings.add(
              SourceSetting(
                id: pref.key,
                name: pref.title.isNotEmpty ? pref.title : pref.key,
                description: pref.summary ?? '',
                type: SettingType.multiSelect,
                defaultValue: pref.value is List ? pref.value : const [],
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
                defaultValue: pref.value?.toString() ?? '',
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

      final targetPref = pref ??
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
    if (raw.isEmpty) return const [];

    final groups = <FilterGroup>[];
    final standaloneOptions = <FilterOption>[];

    for (final item in raw) {
      if (item is! Map) continue;
      final name = item['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;
      final typeStr = (item['type'] ?? '').toString().toLowerCase();
      if (typeStr == 'header' || typeStr == 'separator') continue;
      final values = item['values'] ?? (item['state'] is List ? item['state'] : null);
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

  UnifiedMedia _toUnifiedMedia(fw.MediaItem e) {
    return UnifiedMedia(
      id: '${e.url}|${e.title}',
      origin: MediaRef.extension(
        sourceInfo.id,
        '${e.url}|${e.title}',
        engineId: sourceInfo.engineId,
      ),
      type: mediaType,
      needsTypeSelection: _needsTypeSelection,
      sourceId: sourceInfo.id,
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
  }) {
    if (rawFilters.isEmpty) return const [];
    final selected = <String>{
      for (final g in genres) g.trim().toLowerCase(),
      for (final t in tags) t.trim().toLowerCase(),
      for (final s in sort) s.trim().toLowerCase(),
    }..removeWhere((e) => e.isEmpty || e == 'search_match');
    if (selected.isEmpty) return const [];

    bool anyChanged = false;

    Map<String, dynamic> mapNode(dynamic node) {
      if (node is! Map) return <String, dynamic>{};
      final type = (node['type'] ?? '').toString();
      final name = (node['name'] ?? '').toString().trim().toLowerCase();
      final currentState = node['state'];

      switch (type) {
        case 'CheckBox':
          final match = selected.contains(name);
          if (match) anyChanged = true;
          return {'state': match || (currentState == true)};
        case 'TriState':
          final match = selected.contains(name);
          if (match) anyChanged = true;
          return {'state': match ? 1 : (currentState is int ? currentState : 0)};
        case 'Select':
          final values = (node['values'] as List?)
                  ?.map((e) => e.toString().trim().toLowerCase())
                  .toList() ??
              const <String>[];
          final idx = values.indexWhere(selected.contains);
          if (idx >= 0) {
            anyChanged = true;
            return {'state': idx};
          }
          return {'state': currentState is int ? currentState : 0};
        case 'Sort':
          final values = (node['values'] as List?)
                  ?.map((e) => e.toString().trim().toLowerCase())
                  .toList() ??
              const <String>[];
          final idx = values.indexWhere(selected.contains);
          if (idx >= 0) {
            anyChanged = true;
            return {
              'state': {'index': idx, 'ascending': false},
            };
          }
          return {'state': currentState};
        case 'Group':
          final children = (currentState is List) ? currentState : const [];
          return {'state': children.map(mapNode).toList()};
        default:
          return {'state': currentState};
      }
    }

    final payload = rawFilters.map(mapNode).toList();
    return anyChanged ? payload : const [];
  }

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
        query, type, page: page, isAdult: isAdult, sort: sort,
        genres: genres, tags: tags, forceRefresh: forceRefresh,
      );
      _lastHasNextPage = result.hasNextPage;
      return result.items;
    } catch (_) {
      _lastHasNextPage = false;
      rethrow;
    }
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
  }) async {
    final methodLog = log.child('search');
    try {
      methodLog.i('[${sourceInfo.name}] query="$query" page=$page');
      List<dynamic> filters = const [];
      if (genres.isNotEmpty ||
          tags.isNotEmpty ||
          sort.any((s) => s != 'SEARCH_MATCH')) {
        final raw = await _getRawFilters();
        filters = _buildFilterPayload(
          rawFilters: raw,
          genres: genres,
          tags: tags,
          sort: sort,
        );
      }
      final results = await session.search(query, page, filters: filters);
      methodLog.d(
        '[${sourceInfo.name}] results=${results.items.length} hasNext=${results.hasNextPage}',
      );
      return (items: results.items.map(_toUnifiedMedia).toList(), hasNextPage: results.hasNextPage);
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
      var results = await session.getPopular(page);
      if (results.items.isEmpty) {
        results = await session.getLatest(page);
      }
      if (results.items.isNotEmpty) {
        return (
          items: results.items.map(_toUnifiedMedia).toList(),
          hasNextPage: results.hasNextPage,
        );
      }
    } catch (e, st) {
      log.child('getTrending').e('Trending failed, falling back to search', e, st);
    }
    return searchPage('', mediaType, page: page);
  }

  Future<fw.MediaDetail> getRawDetail(String providerId) async {
    final parts = providerId.split('|');
    return session.getDetail(
      fw.MediaItem(url: parts[0], title: parts.length > 1 ? parts[1] : ''),
    );
  }

  @override
  Future<UnifiedMedia> getDetails(String providerId, MediaType type) async {
    final methodLog = log.child('getDetails');
    try {
      final detail = await getRawDetail(providerId);
      final extraInfo = detail.item.toMediaInfo();
      final parts = providerId.split('|');
      return UnifiedMedia(
        id: providerId,
        origin: MediaRef.extension(
          sourceInfo.id,
          providerId,
          engineId: sourceInfo.engineId,
        ),
        type: mediaType,
        needsTypeSelection: _needsTypeSelection,
        idMal: extraInfo?.malId?.toString(),
        sourceId: sourceInfo.id,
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
