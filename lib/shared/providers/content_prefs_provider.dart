import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';

enum AdultContentMode {
  safe('Safe'),
  mixed('Mixed'),
  adultOnly('Adult Only');

  final String label;
  const AdultContentMode(this.label);

  bool allows(bool? isAdult) => switch (this) {
    AdultContentMode.safe => isAdult != true,
    AdultContentMode.mixed => true,
    AdultContentMode.adultOnly => isAdult == true,
  };
}

enum EpisodeMetadataProviderType {
  auto('Auto (Tenrai + Kitsu + AniZip)'),
  tenrai('Tenrai'),
  kitsu('Kitsu'),
  anizip('AniZip'),
  disabled('Disabled'),
  @Deprecated('Jikan is disabled; use tenrai instead')
  jikan('Jikan (Disabled)');

  final String displayName;
  const EpisodeMetadataProviderType(this.displayName);
}

class ContentPrefs {
  static const allMediaTypes = {
    MediaType.ANIME, MediaType.MANGA, MediaType.NOVEL, MediaType.TV, MediaType.MOVIE,
  };
  final Set<MediaType> enabledMediaTypes;
  final AdultContentMode adultContentMode;
  final TitlePreference titlePreference;
  final EpisodeMetadataProviderType episodeMetadataProvider;

  const ContentPrefs({
    this.enabledMediaTypes = allMediaTypes,
    this.adultContentMode = AdultContentMode.safe,
    this.titlePreference = TitlePreference.english,
    this.episodeMetadataProvider = EpisodeMetadataProviderType.auto,
  });

  Map<String, dynamic> toJson() {
    return {
      'enabledMediaTypes': enabledMediaTypes.map((type) => type.name).toList(),
      'adultContentMode': adultContentMode.index,
      'titlePreference': titlePreference.name,
      'episodeMetadataProvider': episodeMetadataProvider.name,
    };
  }

  factory ContentPrefs.fromJson(Map<String, dynamic> json) {
    final storedTypes = json['enabledMediaTypes'];
    final enabled = storedTypes is List
        ? MediaType.values.where((type) => storedTypes.contains(type.name)).toSet()
        : allMediaTypes;
    return ContentPrefs(
      enabledMediaTypes: enabled.isEmpty ? allMediaTypes : Set.unmodifiable(enabled),
      adultContentMode:
          AdultContentMode.values.elementAtOrNull(
            json['adultContentMode'] as int? ?? 0,
          ) ??
          AdultContentMode.safe,
      titlePreference: TitlePreference.values.firstWhere(
        (e) => e.name == json['titlePreference'],
        orElse: () => TitlePreference.english,
      ),
      episodeMetadataProvider: EpisodeMetadataProviderType.values.firstWhere(
        (e) => e.name == json['episodeMetadataProvider'],
        orElse: () => EpisodeMetadataProviderType.auto,
      ),
    );
  }

  ContentPrefs copyWith({
    Set<MediaType>? enabledMediaTypes,
    AdultContentMode? adultContentMode,
    TitlePreference? titlePreference,
    EpisodeMetadataProviderType? episodeMetadataProvider,
  }) {
    return ContentPrefs(
      enabledMediaTypes: enabledMediaTypes ?? this.enabledMediaTypes,
      adultContentMode: adultContentMode ?? this.adultContentMode,
      titlePreference: titlePreference ?? this.titlePreference,
      episodeMetadataProvider:
          episodeMetadataProvider ?? this.episodeMetadataProvider,
    );
  }
}

class ContentPrefsNotifier extends Notifier<ContentPrefs> {
  static const _keyPrefs = 'content_prefs';

  @override
  ContentPrefs build() {
    final storage = ref.watch(sharedPreferencesProvider);
    final jsonStr = storage.getString(_keyPrefs);
    ContentPrefs prefs = const ContentPrefs();

    if (jsonStr != null) {
      try {
        prefs = ContentPrefs.fromJson(jsonDecode(jsonStr));
      } catch (_) {}
    }

    MediaTitle.preference = prefs.titlePreference;

    return prefs;
  }

  Future<void> _savePrefs(ContentPrefs prefs) async {
    state = prefs;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_keyPrefs, jsonEncode(prefs.toJson()));
  }

  Future<void> setEnabledMediaTypes(Set<MediaType> types) async {
    if (types.isEmpty) return;
    await _savePrefs(state.copyWith(enabledMediaTypes: Set.unmodifiable(types)));
  }

  Future<void> setMediaTypeEnabled(MediaType type, bool enabled) async {
    final types = {...state.enabledMediaTypes};
    if (enabled) {
      types.add(type);
    } else {
      types.remove(type);
    }
    await setEnabledMediaTypes(types);
  }

  Future<void> setAdultContentMode(AdultContentMode mode) async {
    await _savePrefs(state.copyWith(adultContentMode: mode));
  }

  Future<void> setTitlePreference(TitlePreference preference) async {
    await _savePrefs(state.copyWith(titlePreference: preference));
    MediaTitle.preference = preference;
  }

  Future<void> setEpisodeMetadataProvider(
    EpisodeMetadataProviderType providerType,
  ) async {
    await _savePrefs(state.copyWith(episodeMetadataProvider: providerType));
  }
}

final contentPrefsProvider =
    NotifierProvider.autoDispose<ContentPrefsNotifier, ContentPrefs>(
      () => ContentPrefsNotifier(),
    );
