import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:isar_community/isar.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/engine/profile/library_profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class LocalTracker implements TrackingService {
  @override
  ProfileAdapter get profileAdapter => LibraryProfileAdapter(this);

  final Isar _isar;

  LocalTracker(this._isar);

  @override
  TrackerType get type => TrackerType.local;

  @override
  Future<bool> get isAuthenticated async => true; // Local tracker is always ready

  @override
  List<MediaType> get supportedMediaTypes => type.mediaTypes;

  @override
  bool supportsMediaType(MediaType mediaType) => true;

  @override
  Future<void> updateListItem({
    required UnifiedMedia media,
    required String trackingId,
    TrackedStatus? status,
    double? progress,
    double? score,
  }) async {
    await _isar.writeTxn(() async {
      LibraryEntry? entry = await _isar.libraryEntrys.getByProviderIdType(
        media.storageKey,
        media.type.id,
      );

      entry ??= LibraryEntry()
        ..providerId = media.storageKey
        ..format = media.format
        ..title = media.title.getPreferedTitle
        ..cover = media.cover ?? ''
        ..type = media.type.id
        ..episodes = media.episodes
        ..score = media.score
        ..sourceType = 'tracker'
        ..sourceId = 'local'
        ..updatedAt = DateTime.now();

      entry.externalIds = entry.externalIds.merge(media.externalIds);
      entry.originJson = media.detailsRef?.encode() ?? entry.originJson;

      if (progress != null) {
        entry.episodesWatched = progress.toInt();
      }

      if (status != null) {
        entry.status = status.id;
      }

      if (score != null) {
        entry.score = score;
      } else if (entry.score == null && media.score != null) {
        entry.score = media.score;
      }

      await _isar.libraryEntrys.putByProviderIdType(entry);
    });
  }

  @override
  Future<PaginatedResult<LibraryEntry>> fetchUserLibrary({
    TrackedStatus status = TrackedStatus.watching,
    MediaType mediaType = MediaType.ANIME,
    int page = 1,
  }) async {
    final entries = await _isar.libraryEntrys
        .where()
        .filter()
        .statusEqualTo(status.id)
        .typeEqualTo(mediaType.id)
        .sortByUpdatedAtDesc()
        .offset((page - 1) * 50)
        .limit(51)
        .findAll();
    return PaginatedResult(items: entries.take(50).toList(), hasNextPage: entries.length > 50);
  }

  @override
  Future<TrackedListItem?> fetchUserListItem({
    required String mediaId,
    required MediaType mediaType,
  }) async {
    final entry = await _isar.libraryEntrys.getByProviderIdType(
      mediaId,
      mediaType.id,
    );
    if (entry == null) return null;

    return TrackedListItem(
      id: entry.providerId,
      status: TrackedStatus.values.firstWhere(
        (e) => e.id == entry.status,
        orElse: () => TrackedStatus.unknown,
      ),
      progress: entry.episodesWatched.toDouble(),
      score: null,
    );
  }

  @override
  Future<void> removeEntry({
    required String trackingId,
    required MediaType mediaType,
  }) async {
    await _isar.writeTxn(() async {
      await _isar.libraryEntrys.deleteByProviderIdType(
        trackingId,
        mediaType.id,
      );
    });
  }
}
