import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';

class DiscoveryPrefs {
  final List<String> activeSources;

  final bool autoTracker;
  final Map<MediaType, String> automaticMetadata;

  const DiscoveryPrefs({
    this.activeSources = const [],
    this.autoTracker = false,
    this.automaticMetadata = const {},
  });

  List<String> keysFor(MediaType type) => autoTracker
      ? [
          ...activeSources.where((key) => !key.startsWith('metadata:')),
          if (automaticMetadata[type] case final key?) key,
        ]
      : activeSources;

  bool includes(SourceInfo source) =>
      autoTracker && source.type == SourceType.metadata
      ? automaticMetadata[source.mediaType] == source.key
      : activeSources.any(source.matchesKey);
}

final legacyDiscoveryTrackerProvider = Provider.autoDispose<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final saved = prefs.getString('discovery_metadata_tracker_id');
  if (saved != null) return saved;
  final tracking = ref.watch(trackingPrefsProvider);
  final preferred = tracking.profileTracker ?? tracking.primaryFor(MediaType.ANIME) ?? TrackerType.local;
  if (preferred == TrackerType.local) return 'anilist';
  final profiles = ref.watch(trackerProfileProvider);
  if (profiles.containsKey(preferred)) return preferred.id;
  return profiles.keys
          .where((type) => type != TrackerType.local)
          .firstOrNull
          ?.id ??
      'anilist';
});

class DiscoveryPrefsNotifier extends Notifier<DiscoveryPrefs> {
  static const storageKey = 'discovery_sources';
  static const autoTrackerKey = 'discovery_auto_tracker';
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  DiscoveryPrefs build() {
    final saved = _storage.getStringList(storageKey);
    final sourceMode = _storage.getString('discovery_mode') == 'source';
    final explicitLegacy = _storage.getString('discovery_metadata_tracker_id');
    final legacyAuto =
        !sourceMode &&
        explicitLegacy == null &&
        (saved == null ||
            (_storage.getString('discovery_mode') == 'tracker' &&
                saved.where((key) => key.startsWith('metadata:')).length == 1));
    final auto = _storage.getBool(autoTrackerKey) ?? legacyAuto;
    if (!_storage.containsKey(autoTrackerKey)) {
      _storage.setBool(autoTrackerKey, auto);
    }
    final keys = saved ?? _migrateSources(sourceMode);
    if (!auto) return DiscoveryPrefs(activeSources: keys);

    final tracking = ref.watch(trackingPrefsProvider);
    final connected = ref.watch(trackerProfileProvider).keys;
    final metadata = ref.watch(metadataSourcesProvider);
    final preference = [
      ...TrackerType.values.where((type) => connected.contains(type) && tracking.isTrackerEnabled(type)).map((type) => type.id),
      cinemetaId,
      TrackerType.anilist.id,
      TrackerType.simkl.id,
      ...TrackerType.values.map((type) => type.id),
    ];
    final automatic = <MediaType, String>{};
    for (final type in MediaType.values) {
      final primary = tracking.primaryFor(type);
      for (final id in [
        if (primary != null && primary != TrackerType.local) primary.id,
        ...preference,
      ]) {
        final source = metadata
            .where((source) => source.id == id && source.supportsType(type))
            .firstOrNull;
        if (source == null) continue;
        automatic[type] = source.key;
        break;
      }
    }
    return DiscoveryPrefs(
      activeSources: keys,
      autoTracker: true,
      automaticMetadata: automatic,
    );
  }

  List<String> _migrateSources(bool sourceMode) {
    final legacy = _storage.getStringList('discovery_active_sources') ?? [];
    final legacyTracker = sourceMode
        ? 'anilist'
        : ref.read(legacyDiscoveryTrackerProvider);
    final selected = <String>[
      if (sourceMode) ...legacy else 'metadata:$legacyTracker',
    ];
    if (!sourceMode) {
      for (final json
          in _storage.getStringList('home_layout_tracker_$legacyTracker') ??
              const <String>[]) {
        try {
          final row = jsonDecode(json) as Map<String, dynamic>;
          final catalog = row['addonCatalogRef'] as String?;
          if (catalog != null) selected.add(catalog.split('|').first);
        } catch (_) {}
      }
    }
    final keys = selected.toSet().toList();
    _storage.setStringList(storageKey, keys);
    return keys;
  }

  void setAutoTracker(bool enabled) {
    if (enabled == state.autoTracker) return;
    _storage.setBool(autoTrackerKey, enabled);
    ref.invalidateSelf();
  }

  void setActiveSources(List<String> sources) {
    final keys = sources.toSet().toList();
    _storage.setStringList(storageKey, keys);
    ref.invalidateSelf();
  }

  void toggleSource(String key, {String? legacyId}) {
    final sources = [...state.activeSources];
    if (state.autoTracker && key.startsWith('metadata:')) {
      _storage.setBool(autoTrackerKey, false);
      sources.removeWhere((key) => key.startsWith('metadata:'));
      setActiveSources([...sources, key]);
      return;
    }
    final removed = sources.remove(key);
    final removedLegacy = legacyId != null && sources.remove(legacyId);
    if (!removed && !removedLegacy) sources.add(key);
    setActiveSources(sources);
  }
}

final discoveryPrefsProvider =
    NotifierProvider.autoDispose<DiscoveryPrefsNotifier, DiscoveryPrefs>(
      DiscoveryPrefsNotifier.new,
    );
