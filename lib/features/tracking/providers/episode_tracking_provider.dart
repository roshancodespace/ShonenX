import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

String trackingEpisodeKey(double number, int? season) =>
    '${season ?? ''}:$number';

String trackingMediaKey(UnifiedMedia media) =>
    '${media.type.id}:${media.storageKey}';

class EpisodeTracking {
  final Set<String> completed;
  final List<Set<String>> previousSessions;
  final DateTime? startedAt;

  const EpisodeTracking({
    this.completed = const {},
    this.previousSessions = const [],
    this.startedAt,
  });

  bool contains(UnifiedEpisode episode) =>
      completed.contains(trackingEpisodeKey(episode.number, episode.season));

  int get session => previousSessions.length + 1;

  int get totalCompleted => previousSessions.fold(
    completed.length,
    (count, items) => count + items.length,
  );

  Map<String, dynamic> toMap() => {
    'completed': completed.toList(),
    'startedAt': startedAt?.toIso8601String(),
    'previousSessions': previousSessions.map((items) => items.toList()).toList(),
  };

  factory EpisodeTracking.fromMap(Map<String, dynamic> map) => EpisodeTracking(
    completed: Set<String>.from(map['completed'] as List? ?? const []),
    startedAt: DateTime.tryParse(map['startedAt'] as String? ?? ''),
    previousSessions: (map['previousSessions'] as List? ?? const [])
        .map((items) => Set<String>.from(items as List))
        .toList(),
  );
}

class EpisodeTrackingNotifier extends Notifier<Map<String, EpisodeTracking>> {
  static const storageKey = 'episode_tracking';

  @override
  Map<String, EpisodeTracking> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(storageKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          key,
          EpisodeTracking.fromMap(Map<String, dynamic>.from(value as Map)),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> save(String key, EpisodeTracking progress) async {
    state = {...state, key: progress};
    await ref.read(sharedPreferencesProvider).setString(
      storageKey,
      jsonEncode(state.map((key, value) => MapEntry(key, value.toMap()))),
    );
  }
}

final episodeTrackingProvider =
    NotifierProvider<EpisodeTrackingNotifier, Map<String, EpisodeTracking>>(
      EpisodeTrackingNotifier.new,
    );

final episodeTrackingForMediaProvider =
    Provider.family<EpisodeTracking?, String>(
      (ref, key) => ref.watch(episodeTrackingProvider.select((s) => s[key])),
    );

double contiguousTrackingProgress(Set<String> completed, double baseline) {
  var progress = baseline.floorToDouble();
  while (completed.contains(trackingEpisodeKey(progress + 1, null)) ||
      completed.contains(trackingEpisodeKey(progress + 1, 1))) {
    progress++;
  }
  return progress < baseline ? baseline : progress;
}
