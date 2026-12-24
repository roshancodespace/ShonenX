import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class TrackingUpdate {
  final UnifiedMedia media;
  final TrackerType tracker;
  final String accountId;
  final String trackingId;
  final double progress;
  final int? season;
  final bool exact;
  final bool explicit;

  const TrackingUpdate({
    required this.media,
    required this.tracker,
    required this.accountId,
    required this.trackingId,
    required this.progress,
    this.season,
    this.exact = false,
    this.explicit = false,
  });

  String get key => jsonEncode([
    trackingMediaKey(media),
    tracker.id,
    accountId,
    trackingId,
    explicit,
    if (exact) season,
    if (exact) progress,
  ]);

  Map<String, dynamic> toMap() => {
    'media': {
      'id': media.id,
      'type': media.type.name,
      'title': media.title.getPreferedTitle,
      'origin': media.detailsRef?.encode(),
      'externalIds': media.externalIds.toMap(),
      'episodes': media.episodes,
      'chapters': media.chapters,
    },
    'tracker': tracker.id,
    'accountId': accountId,
    'trackingId': trackingId,
    'progress': progress,
    'season': season,
    'exact': exact,
    'explicit': explicit,
  };

  factory TrackingUpdate.fromMap(Map<String, dynamic> map) {
    final media = Map<String, dynamic>.from(map['media'] as Map);
    return TrackingUpdate(
      media: UnifiedMedia(
        id: media['id'] as String,
        type: MediaType.values.byName(media['type'] as String),
        title: MediaTitle(english: media['title'] as String),
        origin: MediaRef.decode(media['origin'] as String?),
        externalIds: MediaExternalIds.fromMap(
          Map<String, dynamic>.from(media['externalIds'] as Map),
        ),
        episodes: media['episodes'] as int?,
        chapters: media['chapters'] as int?,
      ),
      tracker: TrackerType.fromId(map['tracker'] as String),
      accountId: map['accountId'] as String,
      trackingId: map['trackingId'] as String,
      progress: (map['progress'] as num).toDouble(),
      season: map['season'] as int?,
      exact: map['exact'] == true,
      explicit: map['explicit'] == true,
    );
  }
}

class TrackingQueueNotifier extends Notifier<Map<String, TrackingUpdate>> {
  static const _storageKey = 'tracking_sync_queue';

  @override
  Map<String, TrackingUpdate> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_storageKey);
    if (raw == null) return {};
    try {
      final updates = (jsonDecode(raw) as List)
          .map((value) => TrackingUpdate.fromMap(
                Map<String, dynamic>.from(value as Map),
              ));
      return {for (final update in updates) update.key: update};
    } catch (_) {
      return {};
    }
  }

  Future<void> enqueue(Iterable<TrackingUpdate> updates) async {
    final next = {...state};
    for (final update in updates) {
      final previous = next[update.key];
      if (previous == null || previous.progress <= update.progress) {
        next[update.key] = update;
      }
    }
    await _save(next);
  }

  Future<void> remove(TrackingUpdate update) async {
    if (state[update.key] != update) return;
    await _save({...state}..remove(update.key));
  }

  Future<void> _save(Map<String, TrackingUpdate> next) async {
    state = next;
    await ref.read(sharedPreferencesProvider).setString(
      _storageKey,
      jsonEncode(next.values.map((item) => item.toMap()).toList()),
    );
  }
}

final trackingQueueProvider =
    NotifierProvider<TrackingQueueNotifier, Map<String, TrackingUpdate>>(
      TrackingQueueNotifier.new,
    );
