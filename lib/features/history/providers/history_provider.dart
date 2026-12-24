import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/database_provider.dart';
import 'package:shonenx/features/history/data/history_repository.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';

final historyRepositoryProvider = Provider.autoDispose<HistoryRepository>((
  ref,
) {
  final isar = ref.watch(databaseProvider);
  return HistoryRepository(isar);
}, name: 'historyRepositoryProvider');

final historyProvider = StreamProvider.autoDispose
    .family<List<HistoryEntry>, ({String mediaType, int limit})>((ref, args) {
      return ref
          .watch(historyRepositoryProvider)
          .history(args.mediaType, limit: args.limit);
    }, name: 'historyProvider');

final historyPerMediaProvider = StreamProvider.autoDispose
    .family<List<HistoryEntry>, ({String mediaType, int limit})>((ref, args) {
      return ref
          .watch(historyRepositoryProvider)
          .historyPerMedia(args.mediaType, limit: args.limit);
    }, name: 'historyPerMediaProvider');

final historyForMediaProvider = StreamProvider.autoDispose
    .family<List<HistoryEntry>, String>((ref, mediaId) {
      return ref.watch(historyRepositoryProvider).historyForMedia(mediaId);
    }, name: 'historyForMediaProvider');

final currentSessionHistoryProvider = Provider.autoDispose
    .family<AsyncValue<List<HistoryEntry>>, ({String key, String mediaId})>((ref, args) {
      final startedAt = ref.watch(
        episodeTrackingForMediaProvider(args.key),
      )?.startedAt;
      final history = ref.watch(historyForMediaProvider(args.mediaId));
      if (startedAt == null) return history;
      return history.whenData(
        (entries) => entries.where((entry) => !entry.lastUpdated.isBefore(startedAt)).toList(),
      );
    });
