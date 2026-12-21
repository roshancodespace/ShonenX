import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';

class UserHomeLayoutNotifier extends Notifier<List<HomeSection>> {
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  String get _dataKey {
    final prefs = ref.read(discoveryPrefsProvider);
    if (prefs.mode == MetadataMode.source) {
      return 'home_layout_source';
    } else {
      final tracker = ref.read(metadataSourceProvider);
      return 'home_layout_tracker_${tracker.type.name}';
    }
  }

  @override
  List<HomeSection> build() {
    final prefs = ref.watch(discoveryPrefsProvider);
    RemoteTracker? tracker;
    if (prefs.mode == MetadataMode.tracker) {
      tracker = ref.watch(metadataSourceProvider);
    }

    final key = _dataKey;
    final json = _storage.getStringList(key);

    if (json != null) {
      var saved = json.map(HomeSection.fromJson).toList();
      // Add novel equivalents once for existing reading layouts. Preserve order
      // and disabled flags, and never re-add a section a user later removes.
      final migration = '${key}_novel_v1';
      if (tracker?.supportsMediaType(MediaType.NOVEL) == true &&
          !(_storage.getBool(migration) ?? false)) {
        if (!saved.any((s) => s.targetMediaType == MediaType.NOVEL)) {
          saved = [
            for (final section in saved) ...[
              section,
              if (section.targetMediaType == MediaType.MANGA &&
                  section.type != HomeSectionType.libraryStatus)
                section.copyWith(
                  id: '${section.id}_novel',
                  title: section.type == HomeSectionType.continueMedia
                      ? 'Continue Reading Novels'
                      : '${section.trackerCategory?.id ?? "Trending"} Novels',
                  targetMediaType: MediaType.NOVEL,
                ),
            ],
          ];
          _storage.setStringList(key, saved.map((s) => s.toJson()).toList());
        }
        _storage.setBool(migration, true);
      }
      return saved
          .where(
            (section) =>
                tracker == null ||
                section.type != HomeSectionType.discovery ||
                section.targetMediaType == null ||
                tracker.supportsMediaType(section.targetMediaType!),
          )
          .toList();
    }

    final mediaTypes = tracker?.supportedMediaTypes ?? MediaType.values;
    final categories = tracker?.supportedCategories ?? TrackerCategory.values;
    final category = categories.contains(TrackerCategory.trending)
        ? TrackerCategory.trending
        : categories.firstOrNull;
    return [
      if (category != null)
        for (final type in mediaTypes)
          HomeSection(
            id: '${category.name}_${type.id}',
            title: '${category.id} ${type.pluralDisplayName}',
            type: HomeSectionType.discovery,
            targetMediaType: type,
            trackerCategory: category,
          ),
      for (final type in MediaType.values)
        HomeSection(
          id: 'continue_${type.id}',
          title: type == MediaType.NOVEL
              ? 'Continue Reading Novels'
              : type == MediaType.MANGA
              ? 'Continue Reading Manga'
              : 'Continue Watching ${type.pluralDisplayName}',
          type: HomeSectionType.continueMedia,
          targetMediaType: type,
        ),
    ];
  }

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);

    state = list;
    _saveDb();
  }

  void addSection(HomeSection section) {
    state = [...state, section];
    _saveDb();
  }

  void removeSection(String id) {
    state = state.where((e) => e.id != id).toList();
    _saveDb();
  }

  void updateSection(HomeSection updated) {
    state = [
      for (final s in state)
        if (s.id == updated.id) updated else s,
    ];
    _saveDb();
  }

  void reset() {
    _storage.remove(_dataKey);
    ref.invalidateSelf();
  }

  void setSections(List<HomeSection> sections) {
    state = sections;
    _saveDb();
  }

  void setupHomeLayoutForMediaTypes(Set<MediaType> types) {
    _storage.remove(_dataKey);
    state = build()
        .where(
          (section) =>
              section.targetMediaType == null ||
              types.contains(section.targetMediaType),
        )
        .toList();
    _saveDb();
  }

  void _saveDb() {
    _storage.setStringList(_dataKey, state.map((e) => e.toJson()).toList());
    _storage.setBool('${_dataKey}_novel_v1', true);
  }
}

final userHomeLayoutProvider =
    NotifierProvider.autoDispose<UserHomeLayoutNotifier, List<HomeSection>>(
      UserHomeLayoutNotifier.new,
      name: 'userHomeLayoutProvider',
    );
