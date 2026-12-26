import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_catalog.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

String homeCatalogId(String sourceKey, MediaType type, String catalogId) =>
    '$sourceKey:${type.id}:$catalogId';

HomeSection catalogSection(
  SourceInfo source,
  SourceCatalog catalog, {
  bool disabled = false,
}) => HomeSection(
  id: homeCatalogId(source.key, catalog.mediaType, catalog.id),
  title: catalog.title,
  type: HomeSectionType.discovery,
  targetMediaType: catalog.mediaType,
  sourceKey: source.key,
  catalogId: catalog.id,
  disabled: disabled,
);

HomeSection continueSection(MediaType type) => HomeSection(
  id: 'continue_${type.id}',
  title: type == MediaType.NOVEL || type == MediaType.MANGA
      ? 'Continue Reading ${type.pluralDisplayName}'
      : 'Continue Watching ${type.pluralDisplayName}',
  type: HomeSectionType.continueMedia,
  targetMediaType: type,
);

HomeSection migrateHomeSection(HomeSection section, String trackerId) {
  if (section.type != HomeSectionType.discovery || section.sourceKey != null)
    return section;
  final addon = fw.CatalogRef.tryParse(section.addonCatalogRef);
  final key = addon?.sourceId ?? 'metadata:$trackerId';
  final catalog = addon == null
      ? (section.trackerCategory ?? TrackerCategory.trending).id
      : 'catalog:${addon.type}:${addon.catalogId}';
  return section.copyWith(
    id: homeCatalogId(key, section.targetMediaType ?? MediaType.ANIME, catalog),
    sourceKey: key,
    catalogId: catalog,
    targetMediaType: section.targetMediaType ?? MediaType.ANIME,
  );
}

final homeCatalogSectionsProvider = Provider.autoDispose<List<HomeSection>>((
  ref,
) {
  final sources = ref.watch(selectedDiscoverySourcesProvider);
  return [
    for (final source in sources)
      for (final catalog
          in ref.watch(sourceCatalogsProvider(source)).value ??
              const <SourceCatalog>[])
        catalogSection(source, catalog),
  ];
});

class HomeSectionsNotifier extends Notifier<List<HomeSection>> {
  static const storageKey = 'home_sections';
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  static List<HomeSection> _decode(List<String> rows) {
    final sections = <HomeSection>[];
    for (final row in rows) {
      try {
        sections.add(HomeSection.fromJson(row));
      } catch (_) {}
    }
    return sections;
  }

  static List<HomeSection> _activity() => [
    for (final type in MediaType.values) continueSection(type),
  ];

  @override
  List<HomeSection> build() {
    final catalogs = ref.watch(homeCatalogSectionsProvider);
    final sources = ref.watch(selectedDiscoverySourcesProvider);
    final saved = _storage.getStringList(storageKey);
    final sourceMode = _storage.getString('discovery_mode') == 'source';
    final trackerId = saved == null && !sourceMode
        ? ref.read(legacyDiscoveryTrackerProvider)
        : 'anilist';
    final legacy = saved == null
        ? _storage.getStringList(
            sourceMode
                ? 'home_layout_source'
                : 'home_layout_tracker_$trackerId',
          )
        : null;
    final rows = saved != null
        ? _decode(saved)
        : legacy != null
        ? _decode(legacy)
              .where(
                (s) =>
                    !sourceMode ||
                    s.type != HomeSectionType.discovery ||
                    s.addonCatalogRef != null,
              )
              .map((s) => migrateHomeSection(s, trackerId))
              .toList()
        : _activity();
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final key = row.sourceKey;
      if (key == null || sources.any((s) => s.key == key)) continue;
      final source = sources.where((s) => s.id == key).firstOrNull;
      if (source == null) continue;
      rows[i] = row.copyWith(
        sourceKey: source.key,
        id: homeCatalogId(
          source.key,
          row.targetMediaType ?? MediaType.ANIME,
          row.catalogId ?? '',
        ),
      );
    }
    final existing = {
      for (final row in rows)
        if (row.sourceKey != null)
          (row.sourceKey, row.targetMediaType, row.catalogId),
    };
    final configured = {
      for (final row in rows)
        if (row.sourceKey != null) (row.sourceKey, row.targetMediaType),
    };
    final added = <HomeSection>[];
    for (final catalog in catalogs) {
      final key = (
        catalog.sourceKey,
        catalog.targetMediaType,
        catalog.catalogId,
      );
      if (!existing.add(key)) continue;
      final enabled = configured.add((
        catalog.sourceKey,
        catalog.targetMediaType,
      ));
      added.add(catalog.copyWith(disabled: !enabled));
    }
    final defaultsOnly =
        rows.isNotEmpty &&
        rows.every(
          (row) => row.type == HomeSectionType.continueMedia && !row.disabled,
        );
    final result = defaultsOnly ? [...added, ...rows] : [...rows, ...added];
    if (saved == null || added.isNotEmpty) {
      _storage.setStringList(
        storageKey,
        result.map((s) => s.toJson()).toList(),
      );
    }
    return result;
  }

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    setSections(list);
  }

  void addSection(HomeSection section) {
    if (state.any((s) => s.id == section.id)) {
      updateSection(section);
    } else {
      setSections([...state, section]);
    }
  }

  void reorderVisible(List<String> ids, int oldIndex, int newIndex) {
    final order = [...ids];
    final moved = order.removeAt(oldIndex);
    if (newIndex > oldIndex) newIndex--;
    order.insert(newIndex, moved);
    final byId = {for (final section in state) section.id: section};
    final reordered = order
        .map((id) => byId[id])
        .whereType<HomeSection>()
        .iterator;
    final visible = ids.toSet();
    setSections([
      for (final section in state)
        if (visible.contains(section.id) && reordered.moveNext())
          reordered.current
        else
          section,
    ]);
  }

  void replaceSection(String oldId, HomeSection updated) => setSections([
    for (final section in state)
      if (section.id == oldId)
        updated
      else if (section.id != updated.id)
        section,
  ]);

  void removeSection(String id) {
    final row = state.where((s) => s.id == id).firstOrNull;
    if (row?.type == HomeSectionType.discovery) {
      updateSection(row!.copyWith(disabled: true));
    } else {
      setSections(state.where((s) => s.id != id).toList());
    }
  }

  void updateSection(HomeSection updated) => setSections([
    for (final s in state)
      if (s.id == updated.id) updated else s,
  ]);

  void reset() {
    _storage.setStringList(
      storageKey,
      _activity().map((s) => s.toJson()).toList(),
    );
    ref.invalidateSelf();
  }

  void setSections(List<HomeSection> sections) {
    state = sections;
    _storage.setStringList(
      storageKey,
      sections.map((s) => s.toJson()).toList(),
    );
  }
}

final homeSectionsProvider =
    NotifierProvider.autoDispose<HomeSectionsNotifier, List<HomeSection>>(
      HomeSectionsNotifier.new,
    );
