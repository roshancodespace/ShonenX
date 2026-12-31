import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_credentials.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_auth_mode.dart';

class TrackingPrefsState {
  final Map<TrackerType, bool> enabledTrackers;
  final Map<MediaType, TrackerType> primaryTrackers;
  final TrackerType? profileTracker;
  final bool autoLink;
  final double syncThreshold;
  final Map<TrackerType, TrackerCredentials> customCredentials;
  final TrackerAuthMode authMode;

  TrackingPrefsState({
    this.enabledTrackers = const {},
    this.primaryTrackers = const {},
    this.profileTracker,
    this.autoLink = false,
    this.syncThreshold = 0.8,
    this.customCredentials = const {},
    this.authMode = TrackerAuthMode.auto,
  });

  TrackingPrefsState copyWith({
    Map<TrackerType, bool>? enabledTrackers,
    Map<MediaType, TrackerType>? primaryTrackers,
    TrackerType? profileTracker,
    bool? autoLink,
    double? syncThreshold,
    Map<TrackerType, TrackerCredentials>? customCredentials,
    TrackerAuthMode? authMode,
  }) {
    return TrackingPrefsState(
      enabledTrackers: enabledTrackers ?? this.enabledTrackers,
      primaryTrackers: primaryTrackers ?? this.primaryTrackers,
      profileTracker: profileTracker ?? this.profileTracker,
      autoLink: autoLink ?? this.autoLink,
      syncThreshold: syncThreshold ?? this.syncThreshold,
      customCredentials: customCredentials ?? this.customCredentials,
      authMode: authMode ?? this.authMode,
    );
  }

  TrackerType? primaryFor(MediaType type) => primaryTrackers[type];

  static Map<MediaType, TrackerType> _readPrimaryTrackers(Map<String, dynamic> map) {
    final saved = map['primaryTrackers'];
    final legacy = TrackerType.tryFromId(map['primaryTracker']?.toString() ?? '');
    final result = <MediaType, TrackerType>{};
    for (final type in MediaType.values) {
      final tracker = saved is Map
          ? TrackerType.tryFromId(saved[type.id]?.toString() ?? '')
          : legacy;
      if (tracker != null && tracker.mediaTypes.contains(type)) {
        result[type] = tracker;
      }
    }
    return Map.unmodifiable(result);
  }

  bool isTrackerEnabled(TrackerType trackerType) {
    if (trackerType == TrackerType.local) return true;
    return enabledTrackers[trackerType] ?? false;
  }

  Map<String, dynamic> toMap() {
    return {
      'enabledTrackers': enabledTrackers.map(
        (key, value) => MapEntry(key.id, value),
      ),
      'primaryTrackers': primaryTrackers.map((type, tracker) => MapEntry(type.id, tracker.id)),
      'profileTracker': profileTracker?.id,
      'autoLink': autoLink,
      'syncThreshold': syncThreshold,
      'customCredentials': customCredentials.map(
        (key, value) => MapEntry(key.id, value.toMap()),
      ),
      'authMode': authMode.name,
    };
  }

  factory TrackingPrefsState.fromMap(Map<String, dynamic> map) {
    return TrackingPrefsState(
      enabledTrackers:
          (map['enabledTrackers'] as Map?)?.map(
            (key, value) => MapEntry(
              TrackerType.values.firstWhere(
                (e) => e.id == key,
                orElse: () => TrackerType.anilist,
              ),
              value as bool,
            ),
          ) ??
          {},
      primaryTrackers: _readPrimaryTrackers(map),
      profileTracker: TrackerType.tryFromId(
        (map['profileTracker'] ?? map['primaryTracker'])?.toString() ?? '',
      ),
      autoLink: map['autoLink'] ?? map['autoTrackPrimary'] ?? false,
      syncThreshold: (map['syncThreshold'] as num?)?.toDouble() ?? 0.8,
      customCredentials:
          (map['customCredentials'] as Map?)?.map(
            (key, value) => MapEntry(
              TrackerType.values.firstWhere(
                (e) => e.id == key,
                orElse: () => TrackerType.anilist,
              ),
              TrackerCredentials.fromMap(
                Map<String, dynamic>.from(value as Map),
              ),
            ),
          ) ??
          {},
      authMode: TrackerAuthMode.values.firstWhere(
        (e) => e.name == map['authMode'],
        orElse: () => TrackerAuthMode.auto,
      ),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory TrackingPrefsState.fromJson(String source) =>
      TrackingPrefsState.fromMap(jsonDecode(source));
}

class TrackingPrefsNotifier extends Notifier<TrackingPrefsState> {
  static const _trackingPrefsKey = 'app_tracking_prefs';

  @override
  TrackingPrefsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    migrateLegacyIncognito(prefs);
    final jsonString = prefs.getString(_trackingPrefsKey);

    TrackingPrefsState stateVal;
    if (jsonString != null) {
      try {
        stateVal = TrackingPrefsState.fromJson(jsonString);
      } catch (e) {
        stateVal = TrackingPrefsState(
          enabledTrackers: {
            TrackerType.anilist: true,
            TrackerType.myanimelist: true,
            TrackerType.kitsu: true,
          },
        );
      }
    } else {
      stateVal = TrackingPrefsState(
        enabledTrackers: {
          TrackerType.anilist: true,
          TrackerType.myanimelist: true,
          TrackerType.kitsu: true,
        },
      );
    }

    return stateVal;
  }

  void setPrimaryTracker(MediaType mediaType, TrackerType? tracker) {
    if (tracker != null && !tracker.mediaTypes.contains(mediaType)) return;
    final assignments = {...state.primaryTrackers};
    if (tracker == null) {
      assignments.remove(mediaType);
    } else {
      assignments[mediaType] = tracker;
    }
    state = state.copyWith(primaryTrackers: Map.unmodifiable(assignments));
    _saveDb();
  }

  void setProfileTracker(TrackerType type) {
    state = state.copyWith(profileTracker: type);
    _saveDb();
  }

  void toggleAutoLink() {
    state = state.copyWith(autoLink: !state.autoLink);
    _saveDb();
  }

  void updateSyncThreshold(double threshold) {
    state = state.copyWith(syncThreshold: threshold);
    _saveDb();
  }

  void toggleTracker(TrackerType type, bool isEnabled) {
    final updatedMap = Map<TrackerType, bool>.from(state.enabledTrackers);
    updatedMap[type] = isEnabled;

    state = state.copyWith(enabledTrackers: updatedMap);
    _saveDb();
  }

  void setCustomCredentials(
    TrackerType type,
    String clientId,
    String clientSecret,
  ) {
    final cleanId = clientId.trim();
    final cleanSecret = clientSecret.trim();

    if (cleanId.isEmpty && cleanSecret.isEmpty) {
      clearCustomCredentials(type);
      return;
    }

    final updatedMap = Map<TrackerType, TrackerCredentials>.from(
      state.customCredentials,
    );
    updatedMap[type] = TrackerCredentials(
      clientId: cleanId,
      clientSecret: cleanSecret,
    );
    state = state.copyWith(customCredentials: updatedMap);
    _saveDb();
  }

  void clearCustomCredentials(TrackerType type) {
    final updatedMap = Map<TrackerType, TrackerCredentials>.from(
      state.customCredentials,
    );
    updatedMap.remove(type);
    state = state.copyWith(customCredentials: updatedMap);
    _saveDb();
  }

  void setAuthMode(TrackerAuthMode mode) {
    state = state.copyWith(authMode: mode);
    _saveDb();
  }

  void _saveDb() {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_trackingPrefsKey, state.toJson());
  }
}

final trackingPrefsProvider =
    NotifierProvider.autoDispose<TrackingPrefsNotifier, TrackingPrefsState>(
      TrackingPrefsNotifier.new,
    );
