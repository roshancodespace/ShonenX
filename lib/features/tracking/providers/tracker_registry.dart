import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/engine/trackers/index.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/database_provider.dart';

class TrackerRegistry {
  static TrackingService createTracker(TrackerType type, Ref ref) {
    switch (type) {
      case TrackerType.anilist:
        return AnilistTracker(ref);
      case TrackerType.myanimelist:
        return MalTracker(ref);
      case TrackerType.kitsu:
        return KitsuTracker(ref);
      case TrackerType.simkl:
        return SimklTracker(ref);
      case TrackerType.trakt:
        return TraktTracker(ref);
      case TrackerType.mangabaka:
        return MangaBakaTracker(ref);
      case TrackerType.local:
        return LocalTracker(ref.watch(databaseProvider));
    }
  }

  static List<TrackingService> getAllTrackers(Ref ref) {
    return TrackerType.values.map((type) => createTracker(type, ref)).toList();
  }
}

final availableTrackersProvider = Provider.autoDispose<List<TrackingService>>(
  (ref) => TrackerRegistry.getAllTrackers(ref),
);

TrackerType resolvePrimaryTracker(
  MediaType mediaType,
  TrackerType? preferred,
  Iterable<TrackerType> connected,
) {
  if (preferred != null) {
    return preferred == TrackerType.local ||
            (preferred.mediaTypes.contains(mediaType) && connected.contains(preferred))
        ? preferred
        : TrackerType.local;
  }
  return TrackerType.values.firstWhere(
    (type) => type.mediaTypes.contains(mediaType) && connected.contains(type),
    orElse: () => TrackerType.local,
  );
}

final connectedTrackersProvider = Provider.autoDispose<Set<TrackerType>>((ref) {
  final profiles = ref.watch(trackerProfileProvider);
  final tokens = ref.watch(authTokensProvider).value ?? const {};
  final prefs = ref.watch(trackingPrefsProvider);
  return {
    for (final type in TrackerType.values)
      if (type != TrackerType.local && prefs.isTrackerEnabled(type) &&
          profiles.containsKey(type) && tokens.containsKey(type))
        type,
  };
});

final primaryTrackerTypeProvider = Provider.autoDispose.family<TrackerType, MediaType>((ref, mediaType) {
  final preferred = ref.watch(trackingPrefsProvider.select((p) => p.primaryFor(mediaType)));
  return resolvePrimaryTracker(mediaType, preferred, ref.watch(connectedTrackersProvider));
});

final primaryTrackerProvider = Provider.autoDispose.family<TrackingService, MediaType>((ref, mediaType) {
  final type = ref.watch(primaryTrackerTypeProvider(mediaType));
  return ref.watch(availableTrackersProvider).firstWhere((tracker) => tracker.type == type);
});

final profileTrackerProvider = Provider.autoDispose<TrackerType>((ref) {
  final preferred = ref.watch(trackingPrefsProvider.select((p) => p.profileTracker));
  final connected = ref.watch(connectedTrackersProvider);
  if (preferred == TrackerType.local || connected.contains(preferred)) {
    return preferred!;
  }
  return connected.firstOrNull ?? TrackerType.local;
});

final activeTrackersProvider =
    Provider.family<List<TrackingService>, MediaType>((ref, mediaType) {
      final availableTrackers = ref.watch(availableTrackersProvider);
      return availableTrackers
          .where((t) => t.supportsMediaType(mediaType))
          .toList();
    });
