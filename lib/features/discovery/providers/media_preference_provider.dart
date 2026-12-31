// ignore_for_file: deprecated_member_use_from_same_package

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';
import 'package:shonenx/shared/providers/database_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_preference.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

const Object _sentinel = Object();

class MediaPreferenceState {
  final SourceInfo sourceInfo;
  final String? matchedMediaId;
  final String? matchedMediaTitle;
  final TrackerType? preferredTracker;
  final String? trackerMediaId;
  final bool hasExplicitSource;

  MediaPreferenceState({
    required this.sourceInfo,
    this.matchedMediaId,
    this.matchedMediaTitle,
    this.preferredTracker,
    this.trackerMediaId,
    this.hasExplicitSource = false,
  });

  MediaPreferenceState copyWith({
    SourceInfo? sourceInfo,
    Object? matchedMediaId = _sentinel,
    Object? matchedMediaTitle = _sentinel,
    Object? preferredTracker = _sentinel,
    Object? trackerMediaId = _sentinel,
    Object? hasExplicitSource = _sentinel,
  }) {
    return MediaPreferenceState(
      sourceInfo: sourceInfo ?? this.sourceInfo,
      matchedMediaId: matchedMediaId == _sentinel
          ? this.matchedMediaId
          : matchedMediaId as String?,
      matchedMediaTitle: matchedMediaTitle == _sentinel
          ? this.matchedMediaTitle
          : matchedMediaTitle as String?,
      preferredTracker: preferredTracker == _sentinel
          ? this.preferredTracker
          : preferredTracker as TrackerType?,
      trackerMediaId: trackerMediaId == _sentinel
          ? this.trackerMediaId
          : trackerMediaId as String?,
      hasExplicitSource: hasExplicitSource == _sentinel
          ? this.hasExplicitSource
          : hasExplicitSource as bool,
    );
  }

  @Deprecated('Use matchedMediaId instead')
  String? get manualOverrideId => matchedMediaId;

  @Deprecated('Use matchedMediaTitle instead')
  String? get manualOverrideTitle => matchedMediaTitle;

  @Deprecated('Use preferredTracker instead')
  TrackerType? get preferredAiringTracker => preferredTracker;

  @Deprecated('Use trackerMediaId instead')
  String? get manualAiringTrackerId => trackerMediaId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaPreferenceState &&
          runtimeType == other.runtimeType &&
          sourceInfo == other.sourceInfo &&
          matchedMediaId == other.matchedMediaId &&
          matchedMediaTitle == other.matchedMediaTitle &&
          preferredTracker == other.preferredTracker &&
          trackerMediaId == other.trackerMediaId &&
          hasExplicitSource == other.hasExplicitSource;

  @override
  int get hashCode => Object.hash(
    sourceInfo,
    matchedMediaId,
    matchedMediaTitle,
    preferredTracker,
    trackerMediaId,
    hasExplicitSource,
  );
}

class MediaPreferenceNotifier extends AsyncNotifier<MediaPreferenceState> {
  late final MediaArgs args;
  late final _isar = ref.read(databaseProvider);
  late final _log = AppLogger.scope(MediaPreferenceNotifier)
      .child(args.mediaTitle);

  MediaPreferenceNotifier(this.args);

  Future<MediaPreference> _migrateLegacyPreferences(
    MediaPreference pref,
  ) async {
    bool needsSave = false;

    if (pref.matchedMediaId == null && pref.manualOverrideId != null) {
      pref.matchedMediaId = pref.manualOverrideId;
      pref.manualOverrideId = null;
      needsSave = true;
    }

    if (pref.matchedMediaTitle == null && pref.manualOverrideTitle != null) {
      pref.matchedMediaTitle = pref.manualOverrideTitle;
      pref.manualOverrideTitle = null;
      needsSave = true;
    }

    if (pref.preferredTracker == null && pref.preferredAiringTracker != null) {
      pref.preferredTracker = pref.preferredAiringTracker;
      pref.preferredAiringTracker = null;
      needsSave = true;
    }

    if (pref.trackerMediaId == null && pref.manualAiringTrackerId != null) {
      pref.trackerMediaId = pref.manualAiringTrackerId;
      pref.manualAiringTrackerId = null;
      needsSave = true;
    }

    if (needsSave) {
      await _isar.writeTxn(() async => await _isar.mediaPreferences.put(pref));
      _log.i('Migrated legacy media preferences for "${pref.mediaTitle}"');
    }

    return pref;
  }

  Future<MediaPreference?> _loadPreference(List<SourceInfo> sources) async {
    final saved = await _isar.mediaPreferences.getByMediaTitle(args.preferenceKey);
    if (saved != null) return saved;
    final legacy = await _isar.mediaPreferences.getByMediaTitle(args.mediaTitle);
    if (legacy == null) return null;

    final source = _savedSource(legacy, sources);
    final origin = args.toMedia().detailsRef;
    final tracker = legacy.preferredTracker ?? legacy.preferredAiringTracker;
    final trackerId = legacy.trackerMediaId ?? legacy.manualAiringTrackerId;
    final matchedId = legacy.matchedMediaId ?? legacy.manualOverrideId;
    final sameSource = source != null && origin?.origin == MediaOrigin.extension &&
        origin?.provider == source.id &&
        (origin?.engineId == null || origin?.engineId == source.engineId) &&
        args.providerId != null && args.providerId == matchedId;
    final sameTracker = args.type == MediaType.ANIME && tracker != null && trackerId != null &&
        ((origin?.origin == MediaOrigin.tracker &&
            origin?.provider == tracker && origin?.id == trackerId) ||
          args.toMedia().externalIds.get(tracker) == trackerId);
    final history = source == null || origin == null || matchedId == null
        ? <HistoryEntry>[]
        : await _isar.historyEntrys.filter()
            .mediaIdEqualTo(origin.storageKey(args.type)).findAll();
    final sameHistory = source != null && history.any((entry) =>
        source.matchesKey(entry.sourceId ?? '') &&
        entry.sourceName == source.name && entry.providerId == matchedId);
    if (!sameSource && !sameTracker && !sameHistory) return null;

    return _isar.writeTxn(() async {
      final existing = await _isar.mediaPreferences.getByMediaTitle(args.preferenceKey);
      if (existing != null) return existing;
      legacy.mediaTitle = args.preferenceKey;
      if (source != null) legacy.preferredSourceId = source.key;
      await _isar.mediaPreferences.put(legacy);
      return legacy;
    });
  }

  SourceInfo? _savedSource(MediaPreference? preference, List<SourceInfo> sources) {
    if (preference == null) return null;
    return sources.where((source) => source.key == preference.preferredSourceId).firstOrNull ??
        sources.where((source) =>
            source.id == preference.preferredSourceId &&
            source.type.name == preference.preferredSourceType &&
            source.name == preference.preferredSourceName).singleOrNull;
  }

  @override
  Future<MediaPreferenceState> build() async {
    final log = _log.child('build');
    retainProviderFor(ref, const Duration(minutes: 5));
    final buildRef = ref;
    final defaults = ref.watch(sourceDefaultsProvider);
    final storage = ref.watch(sharedPreferencesProvider);
    try {
      final availableSources = await buildRef.watch(
        args.type.playbackSourcesProvider.future,
      );
      if (!buildRef.mounted) throw StateError('Preference request superseded');
      final rawPref = await _loadPreference(availableSources);

      final savedPreference = rawPref == null
          ? null
          : await _migrateLegacyPreferences(rawPref);

      if (!buildRef.mounted) throw StateError('Preference request superseded');

      if (availableSources.isEmpty) {
        throw StateError('no-sources');
      }

      final hasVideoIdentity = args.externalIds?.get('imdb') != null ||
          args.externalIds?.tmdb != null;
      final directSource = hasVideoIdentity &&
              (args.type == MediaType.MOVIE || args.type == MediaType.TV)
          ? availableSources.where((source) {
              if (!source.directById) return false;
              final caps = ShonenXExtensionService.instance?.capabilitiesFor(
                id: source.id,
                name: source.name,
                engineId: source.engineId,
              );
              return caps == null || caps.supportsIdentity(
                'stream',
                fw.MediaIdentity(
                  type: args.type == MediaType.MOVIE ? 'movie' : 'series',
                  imdbId: args.externalIds?.get('imdb'),
                  tmdbId: args.externalIds?.tmdb,
                ),
              );
            }).firstOrNull
          : null;
      final preferredDefault = defaultSourceKey(args.type, availableSources, defaults, storage);
      final defaultSource = availableSources
          .where((source) => source.key == preferredDefault)
          .firstOrNull ?? directSource ?? availableSources.first;

      final originSource = availableSources.where((source) =>
          source.matchesKey(args.sourceId ?? '') &&
          (args.origin?.engineId == null || source.engineId == args.origin?.engineId))
          .singleOrNull;
      final savedSource = _savedSource(savedPreference, availableSources);
      final resolvedSource = savedSource ?? originSource ?? defaultSource;
      final savedMatchApplies = savedSource != null && savedSource == resolvedSource;
      final matchInfo =
          savedMatchApplies && savedPreference?.matchedMediaTitle != null
          ? ', saved match: "${savedPreference!.matchedMediaTitle}"'
          : '';
      log.i(
        'Resolved source "${resolvedSource.name}" (${resolvedSource.id} ${resolvedSource.type.name})$matchInfo',
      );

      TrackerType? preferredTracker;
      if (savedPreference?.preferredTracker != null) {
        preferredTracker = TrackerType.tryFromId(
          savedPreference!.preferredTracker!,
        );
      }

      return MediaPreferenceState(
        sourceInfo: resolvedSource,
        matchedMediaId: savedMatchApplies
            ? savedPreference?.matchedMediaId
            : null,
        matchedMediaTitle: savedMatchApplies
            ? savedPreference?.matchedMediaTitle
            : null,
        preferredTracker: preferredTracker,
        trackerMediaId: savedPreference?.trackerMediaId,
        hasExplicitSource: savedMatchApplies,
      );
    } catch (e, st) {
      log.e('Build failed', e, st);
      rethrow;
    }
  }

  Future<void> updateSource(SourceInfo sourceInfo) async {
    final log = _log.child('updateSource');

    log.i('Switching source to "${sourceInfo.name}" (${sourceInfo.id})');

    final operationRef = ref;
    final initialState = state.value ?? await future;
    if (!operationRef.mounted) return;
    final currentState = state.value ?? initialState;

    state = AsyncData(
      currentState.copyWith(
        sourceInfo: sourceInfo,
        hasExplicitSource: true,
        matchedMediaId: null,
        matchedMediaTitle: null,
      ),
    );

    await _saveToDb();
  }

  Future<void> setManualMatch(
    String matchedMediaId,
    String matchedMediaTitle,
  ) async {
    final log = _log.child('setManualMatch');

    log.i('Setting manual match: "$matchedMediaTitle" ($matchedMediaId)');

    final operationRef = ref;
    final initialState = state.value ?? await future;
    if (!operationRef.mounted) return;
    final currentState = state.value ?? initialState;

    state = AsyncData(
      currentState.copyWith(
        matchedMediaId: matchedMediaId,
        matchedMediaTitle: matchedMediaTitle,
      ),
    );

    await _saveToDb();
  }

  @Deprecated('Use setManualMatch instead')
  Future<void> setManualOverrides(
    String matchedMediaId,
    String matchedMediaTitle,
  ) {
    return setManualMatch(matchedMediaId, matchedMediaTitle);
  }

  Future<void> saveAutoMatch(
    String matchedMediaId,
    String matchedMediaTitle, {
    SourceInfo? expectedSource,
  }) async {
    final currentState = state.value;
    if (currentState == null ||
        currentState.matchedMediaId != null ||
        (expectedSource != null && currentState.sourceInfo != expectedSource)) {
      return;
    }
    await _persistMatch(
      currentState.sourceInfo,
      matchedMediaId,
      matchedMediaTitle,
      logScope: 'saveAutoMatch',
      actionLabel: 'Cached auto-match',
    );
  }

  Future<void> setPreferredTracker(TrackerType trackerType) async {
    final log = _log.child('setPreferredTracker');
    log.i('Setting preferred tracker to ${trackerType.displayName}');

    final operationRef = ref;
    final initialState = state.value ?? await future;
    if (!operationRef.mounted) return;
    final currentState = state.value ?? initialState;
    state = AsyncData(currentState.copyWith(preferredTracker: trackerType));

    await _saveToDb();
  }

  Future<void> syncDirectMatchToDb(
    SourceInfo sourceInfo,
    String matchedMediaId,
    String matchedMediaTitle,
  ) async {
    await _persistMatch(
      sourceInfo,
      matchedMediaId,
      matchedMediaTitle,
      logScope: 'syncDirectMatchToDb',
      actionLabel: 'Synced direct match to DB',
    );
  }

  Future<void> _persistMatch(
    SourceInfo sourceInfo,
    String matchedMediaId,
    String matchedMediaTitle, {
    required String logScope,
    required String actionLabel,
  }) async {
    final log = _log.child(logScope);
    final operationRef = ref;
    final isar = _isar;
    try {
      await isar.writeTxn(() async {
        final existing = await isar.mediaPreferences.getByMediaTitle(
          args.preferenceKey,
        );
        if (!operationRef.mounted) return;
        final current = state.value;
        if (current == null || current.sourceInfo != sourceInfo) return;
        if (logScope == 'saveAutoMatch' &&
            (current.matchedMediaId != null ||
                (existing?.matchedMediaId != null &&
                    existing?.preferredSourceId == sourceInfo.key))) {
          return;
        }
        final pref =
            existing ?? (MediaPreference()..mediaTitle = args.preferenceKey);
        pref.preferredSourceId = sourceInfo.key;
        pref.preferredSourceName = sourceInfo.name;
        pref.preferredSourceType = sourceInfo.type.name;
        pref.matchedMediaId = matchedMediaId;
        pref.matchedMediaTitle = matchedMediaTitle;
        await isar.mediaPreferences.put(pref);
      });

      log.s(
        '$actionLabel: "$matchedMediaTitle" ($matchedMediaId) on "${sourceInfo.name}"',
      );
    } catch (e, st) {
      log.e('Failed to persist match', e, st);
    }
  }

  Future<void> updatePrefs(
    SourceInfo sourceInfo,
    String matchedMediaId,
    String matchedMediaTitle,
  ) async {
    final operationRef = ref;
    final initialState = state.value ?? await future;
    if (!operationRef.mounted) return;
    final currentState = state.value ?? initialState;
    state = AsyncData(
      currentState.copyWith(
        sourceInfo: sourceInfo,
        hasExplicitSource: true,
        matchedMediaId: matchedMediaId,
        matchedMediaTitle: matchedMediaTitle,
      ),
    );
    await _saveToDb();
  }

  Future<void> _saveToDb() async {
    final log = _log.child('saveToDb');

    final currentState = state.value;
    if (currentState == null) return;

    try {
      final pref = MediaPreference()
        ..mediaTitle = args.preferenceKey
        ..preferredSourceId = currentState.sourceInfo.key
        ..preferredSourceName = currentState.sourceInfo.name
        ..preferredSourceType = currentState.sourceInfo.type.name
        ..matchedMediaId = currentState.matchedMediaId
        ..matchedMediaTitle = currentState.matchedMediaTitle
        ..preferredTracker = currentState.preferredTracker?.id
        ..trackerMediaId = currentState.trackerMediaId;

      await _isar.writeTxn(() async => await _isar.mediaPreferences.put(pref));
    } catch (e, st) {
      log.e('Failed to save preferences for "${args.mediaTitle}"', e, st);
    }
  }

  Future<void> clearPreference() async {
    final log = _log.child('clearPreference');
    final operationRef = ref;
    try {
      await _isar.writeTxn(
        () async =>
            await _isar.mediaPreferences.deleteByMediaTitle(args.preferenceKey),
      );

      log.s('Cleared saved preferences for "${args.mediaTitle}"');

      if (operationRef.mounted) operationRef.invalidateSelf();
    } catch (e, st) {
      log.e('Failed to clear preferences', e, st);
    }
  }

  Future<void> setTrackerMediaId(String trackerMediaId) async {
    final operationRef = ref;
    final initialState = state.value ?? await future;
    if (!operationRef.mounted) return;
    final current = state.value ?? initialState;
    state = AsyncData(current.copyWith(trackerMediaId: trackerMediaId));
    await _saveToDb();
  }
}

final mediaPreferenceProvider = AsyncNotifierProvider.autoDispose
    .family<MediaPreferenceNotifier, MediaPreferenceState, MediaArgs>(
      MediaPreferenceNotifier.new,
      name: 'mediaPreferenceProvider',
    );
