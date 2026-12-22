import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/calendar/domain/models/calendar_source.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';

List<MediaType> calendarMediaTypes(CalendarSource source, Set<MediaType> enabled) =>
    source.supportedMediaTypes.where(enabled.contains).toList();

class CalendarPrefsState {
  final CalendarSource source;
  final MediaType mediaType;
  final bool onlyInLibrary;
  final bool hideAired;

  const CalendarPrefsState({
    this.source = CalendarSource.anilist,
    this.mediaType = MediaType.ANIME,
    this.onlyInLibrary = false,
    this.hideAired = false,
  });

  CalendarPrefsState copyWith({
    CalendarSource? source,
    MediaType? mediaType,
    bool? onlyInLibrary,
    bool? hideAired,
  }) {
    return CalendarPrefsState(
      source: source ?? this.source,
      mediaType: mediaType ?? this.mediaType,
      onlyInLibrary: onlyInLibrary ?? this.onlyInLibrary,
      hideAired: hideAired ?? this.hideAired,
    );
  }
}

class CalendarPrefsNotifier extends Notifier<CalendarPrefsState> {
  static const _keySource = 'calendar_source';
  static const _keyMediaType = 'calendar_media_type';
  static const _keyOnlyInLibrary = 'calendar_only_in_library';
  static const _keyHideAired = 'calendar_hide_aired';

  @override
  CalendarPrefsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final sourceName = prefs.getString(_keySource);
    final source = CalendarSource.values.firstWhere(
      (s) => s.name == sourceName,
      orElse: () => CalendarSource.anilist,
    );

    final mediaTypeName = prefs.getString(_keyMediaType);
    MediaType mediaType = MediaType.ANIME;
    if (mediaTypeName != null) {
      try {
        mediaType = MediaType.values.firstWhere((t) => t.name == mediaTypeName);
      } catch (_) {}
    }
    final enabled = ref.watch(contentPrefsProvider.select((p) => p.enabledMediaTypes));
    final supported = calendarMediaTypes(source, enabled);
    if (!supported.contains(mediaType)) {
      mediaType = supported.firstOrNull ?? source.supportedMediaTypes.first;
    }

    final onlyInLibrary = prefs.getBool(_keyOnlyInLibrary) ?? false;
    final hideAired = prefs.getBool(_keyHideAired) ?? false;

    return CalendarPrefsState(
      source: source,
      mediaType: mediaType,
      onlyInLibrary: onlyInLibrary,
      hideAired: hideAired,
    );
  }

  void setSource(CalendarSource source) {
    var mediaType = state.mediaType;
    final supported = calendarMediaTypes(source, ref.read(contentPrefsProvider).enabledMediaTypes);
    if (!supported.contains(mediaType)) {
      mediaType = supported.firstOrNull ?? source.supportedMediaTypes.first;
      ref
          .read(sharedPreferencesProvider)
          .setString(_keyMediaType, mediaType.name);
    }
    state = state.copyWith(source: source, mediaType: mediaType);
    ref.read(sharedPreferencesProvider).setString(_keySource, source.name);
  }

  void setMediaType(MediaType type) {
    if (!calendarMediaTypes(state.source, ref.read(contentPrefsProvider).enabledMediaTypes).contains(type)) return;
    state = state.copyWith(mediaType: type);
    ref.read(sharedPreferencesProvider).setString(_keyMediaType, type.name);
  }

  void setOnlyInLibrary(bool value) {
    state = state.copyWith(onlyInLibrary: value);
    ref.read(sharedPreferencesProvider).setBool(_keyOnlyInLibrary, value);
  }

  void setHideAired(bool value) {
    state = state.copyWith(hideAired: value);
    ref.read(sharedPreferencesProvider).setBool(_keyHideAired, value);
  }
}

final calendarPrefsProvider =
    NotifierProvider.autoDispose<CalendarPrefsNotifier, CalendarPrefsState>(
      CalendarPrefsNotifier.new,
    );

final calendarMediaTypesProvider = Provider.autoDispose<List<MediaType>>((ref) {
  final source = ref.watch(calendarPrefsProvider.select((p) => p.source));
  final enabled = ref.watch(contentPrefsProvider.select((p) => p.enabledMediaTypes));
  return calendarMediaTypes(source, enabled);
});
