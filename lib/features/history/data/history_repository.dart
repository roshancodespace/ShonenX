import 'package:isar_community/isar.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/media_identity.dart';

class HistoryRepository {
  final Isar _isar;

  HistoryRepository(this._isar);

  Future<void> saveProgress(
    HistoryEntry entry, {
    String? fallbackThumbnail,
  }) async {
    // Only save progress if significant (e.g. for anime > 5s, for manga it's fine)
    final isVideo = [
      MediaType.ANIME.id,
      MediaType.TV.id,
      MediaType.MOVIE.id,
    ].contains(entry.mediaType);
    if (isVideo && entry.progress < 5000) return;

    await _isar.writeTxn(() async {
      if (entry.thumbnailUrl?.trim().isNotEmpty != true) {
        final previous = await _isar.historyEntrys.getByMediaIdSeasonItemNumber(
          entry.mediaId,
          entry.season,
          entry.itemNumber,
        );
        final previousThumbnail =
            previous?.mediaType == entry.mediaType &&
                previous?.season == entry.season
            ? previous?.thumbnailUrl
            : null;
        entry.thumbnailUrl = previousThumbnail?.trim().isNotEmpty == true
            ? previousThumbnail
            : fallbackThumbnail;
      }
      await _isar.historyEntrys.put(entry);
    });
  }

  Future<void> deleteEntry(int id) async {
    await _isar.writeTxn(() async {
      await _isar.historyEntrys.delete(id);
    });
  }

  Future<void> deleteByMediaId(String mediaId) async {
    await _isar.writeTxn(() async {
      await _isar.historyEntrys.filter().mediaIdEqualTo(mediaId).deleteAll();
    });
  }

  Future<void> deleteByMediaIds(List<String> mediaIds) async {
    if (mediaIds.isEmpty) return;
    await _isar.writeTxn(() async {
      for (final mediaId in mediaIds) {
        await _isar.historyEntrys.filter().mediaIdEqualTo(mediaId).deleteAll();
      }
    });
  }

  Stream<List<HistoryEntry>> history(String mediaType, {int limit = 10}) {
    return _isar.historyEntrys
        .filter()
        .mediaTypeEqualTo(mediaType)
        .sortByLastUpdatedDesc()
        .limit(limit)
        .watch(fireImmediately: true);
  }

  Stream<List<HistoryEntry>> historyPerMedia(
    String mediaType, {
    int limit = 10,
  }) {
    return _isar.historyEntrys
        .filter()
        .mediaTypeEqualTo(mediaType)
        .sortByLastUpdatedDesc()
        .distinctByMediaId()
        .limit(limit * 3)
        .watch(fireImmediately: true)
        .map((entries) {
          final groups = mediaIdentityGroups(entries.map((entry) => (
            type: entry.mediaType,
            key: entry.mediaId,
            externalIds: entry.externalIds.toMap(),
          )));
          final seen = <MediaIdentityKey>{};
          return entries.where((entry) {
            final key = (entry.mediaType, entry.mediaId);
            return seen.add(groups[key] ?? key);
          }).take(limit).toList();
        });
  }

  Future<List<HistoryEntry>> allForMedia(String mediaId) =>
      _isar.historyEntrys.filter().mediaIdEqualTo(mediaId).findAll();

  Stream<List<HistoryEntry>> historyForMedia(String mediaId, {int limit = 50}) {
    return _isar.historyEntrys
        .filter()
        .mediaIdEqualTo(mediaId)
        .sortByLastUpdatedDesc()
        .limit(limit)
        .watch(fireImmediately: true);
  }
}
