import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/discovery/domain/media_preference.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/notifications/domain/models/airing_schedule.dart';
import 'package:shonenx/features/notifications/providers/airing_data_repository_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/database_provider.dart';

typedef AiringQuery = ({
  String title,
  String? preferenceKey,
  MediaType type,
  String? anilist,
  String? mal,
});

AiringQuery airingQueryFor(UnifiedMedia media) => (
  title: media.title.getPreferedTitle,
  preferenceKey: MediaArgs.fromMedia(media).preferenceKey,
  type: media.type,
  anilist: media.externalIds.anilist,
  mal: media.idMal,
);

final upcomingAiringProvider = FutureProvider.autoDispose
    .family<List<AiringSchedule>, AiringQuery>((ref, query) async {
      if (query.type != MediaType.ANIME) return const [];

      final keepAlive = ref.keepAlive();
      try {
        final isar = ref.read(databaseProvider);
        final key = query.preferenceKey;
        var preference = key == null
            ? null
            : await isar.mediaPreferences.getByMediaTitle(key);
        if (preference == null) {
          final legacy = await isar.mediaPreferences.getByMediaTitle(query.title);
          final id = legacy?.trackerMediaId;
          if (id != null && (
              (legacy?.preferredTracker == TrackerType.anilist.id && id == query.anilist) ||
              (legacy?.preferredTracker == TrackerType.myanimelist.id && id == query.mal))) {
            preference = legacy;
          }
        }
        if (!ref.mounted) return const [];

        final preferred = TrackerType.tryFromId(
          preference?.preferredTracker ?? '',
        );
        final tracker = switch (preferred) {
          TrackerType.anilist || TrackerType.myanimelist => preferred!,
          _ when query.anilist == null && query.mal != null =>
            TrackerType.myanimelist,
          _ => TrackerType.anilist,
        };
        final repository = ref.read(airingDataRepositoryProvider(tracker));
        String? id = preferred == tracker ? preference?.trackerMediaId : null;
        id ??= tracker == TrackerType.anilist ? query.anilist : query.mal;

        if (int.tryParse(id ?? '') == null) {
          final service = tracker.getTracker(ref);
          if (service is! RemoteTracker) return const [];
          final matches = await service.searchMedia(
            query.title,
            type: query.type,
          );
          final title = query.title.trim().toLowerCase();
          id = matches
              .where(
                (match) => [
                  match.title.english,
                  match.title.romaji,
                  match.title.native,
                ].any((name) => name?.trim().toLowerCase() == title),
              )
              .singleOrNull
              ?.id;
        }
        return id == null ? const [] : await repository.getAiringSchedule(id);
      } finally {
        keepAlive.close();
      }
    });
