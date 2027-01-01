import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

final mediaQueueProvider =
    NotifierProvider<MediaQueue, List<HistoryEntry>>(MediaQueue.new);

class MediaQueue extends Notifier<List<HistoryEntry>> {
  static const storageKey = 'media_up_next';

  @override
  List<HistoryEntry> build() {
    final stored = ref.watch(sharedPreferencesProvider).getStringList(storageKey) ?? [];
    final entries = <HistoryEntry>[];
    for (final value in stored) {
      try {
        final entry = HistoryEntry.fromBackupMap(
          Map<String, dynamic>.from(jsonDecode(value) as Map),
        );
        if (entry.itemId != null && entry.sourceId != null) entries.add(entry);
      } catch (_) {}
    }
    return entries;
  }

  bool get _private => ref.read(securityPrefsProvider).incognitoMode;

  Future<bool> add(
    UnifiedMedia media,
    UnifiedEpisode episode,
    SourceInfo source,
    String providerId,
  ) async {
    if (_private) return false;
    final entry = HistoryEntry()
      ..mediaId = media.storageKey
      ..mediaType = media.type.id
      ..mediaTitle = media.title.getPreferedTitle
      ..cover = media.cover
      ..externalIds = media.externalIds
      ..originJson = media.detailsRef?.encode()
      ..totalItems = media.episodes ?? media.chapters
      ..itemId = episode.id
      ..itemNumber = episode.number
      ..itemTitle = episode.title
      ..season = episode.season
      ..scanlator = episode.scanlator
      ..sourceId = source.key
      ..sourceName = source.name
      ..providerId = providerId;
    if (state.any((item) =>
        item.mediaId == entry.mediaId &&
        item.sourceId == entry.sourceId &&
        item.itemId == entry.itemId &&
        item.season == entry.season &&
        item.scanlator == entry.scanlator)) {
      return false;
    }
    await _save([...state, entry]);
    return true;
  }

  Future<void> remove(HistoryEntry entry) async {
    if (_private) return;
    await _save(state.where((item) => item != entry).toList());
  }

  Future<void> move(int from, int to) async {
    if (_private || from == to) return;
    final next = [...state];
    final entry = next.removeAt(from);
    next.insert(to, entry);
    await _save(next);
  }

  Future<void> _save(List<HistoryEntry> entries) async {
    state = entries;
    await ref.read(sharedPreferencesProvider).setStringList(
      storageKey,
      entries.map((entry) => jsonEncode(entry.toBackupMap())).toList(),
    );
  }
}
