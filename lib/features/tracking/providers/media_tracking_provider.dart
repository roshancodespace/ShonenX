import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';
import 'package:shonenx/features/tracking/domain/isar_tracker_link.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/engine/trackers/mangabaka/mangabaka_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_link_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';

/// Resolves the effective tracking ID for a given tracker type and media.
///
/// Resolution priority:
/// 1. Local tracker -> uses media ID directly.
/// 2. Explicit user link from local database (`links[trackerType]`).
/// 3. Multi-platform external identifier on the media (`media.externalIds.get(trackerType)`).
/// 4. Direct MAL ID property (`media.idMal`) if querying MyAnimeList.
/// 5. Explicit media origin when it matches this tracker.
String? resolveTrackingIdFromMedia({
  required TrackerType trackerType,
  required UnifiedMedia media,
  Map<TrackerType, TrackerMapping>? links,
}) {
  if (trackerType == TrackerType.local) {
    return media.storageKey;
  }

  // 1. Explicit user link from local database
  final userLinkedId = links?[trackerType]?.trackingId;
  if (userLinkedId != null && userLinkedId.isNotEmpty) {
    return userLinkedId;
  }

  // 2. Known external ID from media metadata
  final externalId = media.externalIds.get(trackerType.id);
  if (externalId != null && externalId.isNotEmpty) {
    return externalId;
  }

  // 3. Direct MAL ID legacy field
  if (trackerType == TrackerType.myanimelist &&
      media.idMal != null &&
      media.idMal!.isNotEmpty) {
    return media.idMal;
  }

  final origin = media.detailsRef;
  if (origin?.origin == MediaOrigin.tracker &&
      origin!.provider == trackerType.id) {
    return origin.id;
  }

  return null;
}

class TrackingQuery {
  final TrackerType trackerType;
  final UnifiedMedia media;

  const TrackingQuery(this.trackerType, this.media);

  String get mediaId => media.id;
  MediaType get mediaType => media.type;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackingQuery &&
          other.trackerType == trackerType &&
          other.media.id == media.id &&
          other.media.type == media.type &&
          other.media.sourceId == media.sourceId &&
          other.media.detailsRef == media.detailsRef;

  @override
  int get hashCode => Object.hash(
    trackerType,
    media.id,
    media.type,
    media.sourceId,
    media.detailsRef,
  );
}

final mediaTrackingProvider = FutureProvider.autoDispose
    .family<TrackedListItem?, TrackingQuery>(
      retry: (retryCount, error) => null,
      (ref, query) async {
        retainProviderFor(ref, const Duration(minutes: 5));
        final tracker = ref
            .read(availableTrackersProvider)
            .firstWhere((t) => t.type.id == query.trackerType.id);

        if (!tracker.supportsMediaType(query.media.type)) return null;
        if (tracker.type != TrackerType.local) {
          ref.watch(trackerProfileProvider.select((profiles) => profiles[tracker.type]?.id));
          ref.watch(authTokensProvider.select((tokens) => tokens.value?.containsKey(tracker.type)));
        }
        if (!(await tracker.isAuthenticated) || !ref.mounted) return null;

        String? trackingId;
        if (query.trackerType == TrackerType.local) {
          trackingId = query.media.storageKey;
        } else {
          final links = await ref.watch(
            trackerLinkProvider(query.media.storageKey).future,
          );
          trackingId = resolveTrackingIdFromMedia(
            trackerType: query.trackerType,
            media: query.media,
            links: links,
          );
        }

        if (trackingId == null || trackingId.isEmpty) return null;
        return tracker.fetchUserListItem(
          mediaId: trackingId,
          mediaType: query.media.type,
        );
      },
    );

Future<void> autoLinkTrackers({
  required WidgetRef ref,
  required UnifiedMedia media,
  bool Function()? isMounted,
}) async {
  final prefs = ref.read(trackingPrefsProvider);
  if (!prefs.autoLink || ref.read(securityPrefsProvider).incognitoMode) return;

  final allTrackers = ref.read(availableTrackersProvider);
  final linksNotifier = ref.read(
    trackerLinkProvider(media.storageKey).notifier,
  );
  final currentLinks = await ref.read(
    trackerLinkProvider(media.storageKey).future,
  );

  if (isMounted != null && !isMounted()) return;

  final toSave = <TrackerType, TrackerMapping>{};

  for (final tracker in allTrackers) {
    if (tracker.type == TrackerType.local ||
        !tracker.supportsMediaType(media.type))
      continue;
    if (!prefs.isTrackerEnabled(tracker.type)) continue;
    if (!(await tracker.isAuthenticated)) continue;
    if (isMounted != null && !isMounted()) return;
    if (currentLinks.containsKey(tracker.type)) continue;

    var trackingId = resolveTrackingIdFromMedia(
      trackerType: tracker.type,
      media: media,
      links: currentLinks,
    );

    if (trackingId == null && tracker is MangaBakaTracker) {
      trackingId = await tracker.resolveExternalId(media);
      if (isMounted != null && !isMounted()) return;
    }
    if (trackingId != null && trackingId.isNotEmpty) {
      toSave[tracker.type] = TrackerMapping()
        ..trackerId = tracker.type.id
        ..trackingId = trackingId
        ..trackingTitle = media.title.getPreferedTitle;
    }
  }

  if (isMounted != null && !isMounted()) return;

  if (toSave.isNotEmpty &&
      ref.read(trackingPrefsProvider).autoLink &&
      !ref.read(securityPrefsProvider).incognitoMode) {
    linksNotifier.saveLinks(toSave);
  }
}
