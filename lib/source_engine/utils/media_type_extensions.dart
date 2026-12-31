import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';

extension MediaTypeSourceResolution on MediaType {
  FutureProvider<List<SourceInfo>> get availableSourcesProvider {
    if (this == MediaType.ANIME ||
        this == MediaType.MOVIE ||
        this == MediaType.TV) {
      return availableVideoSourcesProvider;
    } else if (this == MediaType.NOVEL) {
      return availableNovelSourcesProvider;
    } else {
      return availableMangaSourcesProvider;
    }
  }

  FutureProvider<List<SourceInfo>> get playbackSourcesProvider =>
      _playbackSourcesProvider(this);

  bool get usesAnimeSources {
    return this == MediaType.ANIME ||
        this == MediaType.MOVIE ||
        this == MediaType.TV;
  }
}


final _playbackSourcesProvider = FutureProvider.autoDispose
    .family<List<SourceInfo>, MediaType>((ref, type) async {
      final defaults = ref.watch(sourceDefaultsProvider);
      final storage = ref.watch(sharedPreferencesProvider);
      final sources = await ref.watch(type.availableSourcesProvider.future);
      final protocolType = switch (type) {
        MediaType.MOVIE => 'movie',
        MediaType.TV => 'series',
        MediaType.ANIME => 'anime',
        _ => type.id,
      };
      final compatible = sources.where((source) {
        if (!source.canPlay || !source.supportsType(type)) return false;
        if (!type.usesAnimeSources) return true;
        final caps = ShonenXExtensionService.instance?.capabilitiesFor(
          id: source.id,
          name: source.name,
          engineId: source.engineId,
        );
        return caps == null ||
            caps.supportsTypeFor('stream', protocolType) ||
            (type == MediaType.ANIME &&
                caps.supportsTypeFor('stream', 'series'));
      }).toList();
      return prioritizeSource(compatible, defaultSourceKey(type, compatible, defaults, storage));
    });

final sourceDefaultsProvider =
    NotifierProvider<SourceDefaultsNotifier, Map<MediaType, String>>(
      SourceDefaultsNotifier.new,
    );

class SourceDefaultsNotifier extends Notifier<Map<MediaType, String>> {
  static const storageKey = 'source_defaults';

  @override
  Map<MediaType, String> build() {
    final storage = ref.watch(sharedPreferencesProvider);
    final raw = storage.getString(storageKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map;
      return {
        for (final type in MediaType.values)
          if (decoded[type.id] is String) type: decoded[type.id] as String,
      };
    } catch (_) {
      return const {};
    }
  }

  Future<void> setDefault(MediaType type, String? sourceKey) async {
    state = {...state, type: sourceKey ?? ''};
    await ref.read(sharedPreferencesProvider).setString(
      storageKey,
      jsonEncode(state.map((type, key) => MapEntry(type.id, key))),
    );
  }
}

List<SourceInfo> prioritizeSource(List<SourceInfo> sources, String? key) {
  final preferred = sources.where((source) => source.key == key).firstOrNull;
  if (preferred == null) return sources;
  return [preferred, ...sources.where((source) => source != preferred)];
}

String? defaultSourceKey(
  MediaType type,
  List<SourceInfo> sources,
  Map<MediaType, String> defaults,
  SharedPreferences storage,
) {
  if (defaults.containsKey(type)) return defaults[type];
  final key = switch (type) {
    MediaType.ANIME || MediaType.TV || MediaType.MOVIE => 'source_order_VIDEO',
    MediaType.MANGA => 'source_order_MANGA',
    MediaType.NOVEL => 'source_order_NOVEL',
  };
  final legacy = storage.getStringList(key) ??
      (key == 'source_order_VIDEO' ? storage.getStringList('source_order_ANIME') : null) ??
      const <String>[];
  for (final key in legacy) {
    final source = sources.where((source) => source.key == key).firstOrNull ??
        sources.where((source) => source.id == key).singleOrNull;
    if (source != null) return source.key;
  }
  return null;
}
