import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class DiscoveryPrefs {
  final List<String> activeSources;

  const DiscoveryPrefs({this.activeSources = const []});

  bool includes(SourceInfo source) => activeSources.any(source.matchesKey);
}

final legacyDiscoveryTrackerProvider = Provider.autoDispose<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final saved = prefs.getString('discovery_metadata_tracker_id');
  if (saved != null) return saved;
  final preferred = ref.watch(trackingPrefsProvider).primaryTracker;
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
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  DiscoveryPrefs build() {
    final saved = _storage.getStringList(storageKey);
    if (saved != null) return DiscoveryPrefs(activeSources: saved);
    final legacy = _storage.getStringList('discovery_active_sources') ?? [];
    final sourceMode = _storage.getString('discovery_mode') == 'source';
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
    return DiscoveryPrefs(activeSources: keys);
  }

  void setActiveSources(List<String> sources) {
    final keys = sources.toSet().toList();
    _storage.setStringList(storageKey, keys);
    state = DiscoveryPrefs(activeSources: keys);
  }

  void toggleSource(String key, {String? legacyId}) {
    final sources = [...state.activeSources];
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
