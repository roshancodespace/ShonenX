import 'package:isar_community/isar.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/isar_tracker_link.dart';
import 'package:shonenx/shared/models/unified_media.dart';

/// Preserve legacy records whose origin can be recovered without guessing.
Future<void> migrateMediaOrigins(Isar isar) async {
  await isar.writeTxn(() async {
    final targets = <String, Set<String>>{};
    final unknown = <String>{};
    final historyOrigins = <(String, String, String), Set<MediaRef>>{};

    for (final entry in await isar.historyEntrys.where().findAll()) {
      final origin = entry.origin;
      if (origin == null) {
        unknown.add(entry.mediaId);
        continue;
      }
      final key = entry.toUnifiedMedia().storageKey;
      (historyOrigins[(origin.id, entry.mediaType, entry.mediaTitle)] ??= {})
          .add(origin);
      (targets[origin.id] ??= {}).add(key);
      if (entry.mediaId == key) continue;
      final existing = await isar.historyEntrys.getByMediaIdItemNumberSeason(
        key,
        entry.itemNumber,
        entry.season,
      );
      // Don't replace an existing record while migrating.
      if (existing != null) continue;
      entry
        ..mediaId = key
        ..originJson = origin.encode();
      await isar.historyEntrys.put(entry);
    }

    for (final entry in await isar.libraryEntrys.where().findAll()) {
      final matching =
          historyOrigins[(entry.providerId, entry.type ?? '', entry.title)];
      final origin =
          entry.origin ?? (matching?.length == 1 ? matching!.single : null);
      if (origin == null) {
        unknown.add(entry.providerId);
        continue;
      }
      final key = origin.storageKey(entry.toUnifiedMedia().type);
      (targets[origin.id] ??= {}).add(key);
      if (entry.providerId == key) continue;
      final existing = await isar.libraryEntrys.getByProviderIdType(
        key,
        entry.type,
      );
      if (existing != null) continue;
      entry
        ..providerId = key
        ..originJson = origin.encode();
      await isar.libraryEntrys.put(entry);
    }

    for (final entry in await isar.isarTrackerLinks.where().findAll()) {
      final keys = targets[entry.primaryMediaId];
      if (keys == null ||
          keys.length != 1 ||
          unknown.contains(entry.primaryMediaId)) {
        continue;
      }
      final key = keys.single;
      if (await isar.isarTrackerLinks.getByPrimaryMediaId(key) != null) {
        continue;
      }
      entry.primaryMediaId = key;
      await isar.isarTrackerLinks.put(entry);
    }
  });
}
