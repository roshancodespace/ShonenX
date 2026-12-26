import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/details_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';

class _Metadata extends Fake implements RemoteTracker {
  _Metadata(this.provider);

  final String provider;
  final calls = <String>[];

  @override
  Future<UnifiedMedia> getDetails(String providerId, MediaType type) async {
    calls.add(providerId);
    return UnifiedMedia(
      id: providerId,
      type: type,
      origin: MediaRef.tracker(provider, providerId),
    );
  }
}

void main() {
  const mal = MediaRef.tracker('myanimelist', '42');
  const ani = MediaRef.tracker('anilist', '42');
  const extension = MediaRef.extension(
    'manga-source',
    'url|Title',
    engineId: 'aniyomi',
  );

  test('same numeric ID on different trackers has different identity', () {
    final a = UnifiedMedia(id: '42', type: MediaType.ANIME, origin: ani);
    final b = UnifiedMedia(id: '42', type: MediaType.ANIME, origin: mal);
    expect(a.storageKey, isNot(b.storageKey));
    expect(a, isNot(b));
    expect(MediaArgs.fromMedia(a), isNot(MediaArgs.fromMedia(b)));
    expect(MediaRef.decode(extension.encode()), extension);
    expect(
      extension.storageKey(MediaType.MANGA),
      isNot(
        const MediaRef.extension(
          'manga-source',
          'url|Title',
          engineId: 'kotatsu',
        ).storageKey(MediaType.MANGA),
      ),
    );
  });

  test(
    'remote library keeps the native tracker, even without external IDs',
    () {
      final entry = LibraryEntry()
        ..providerId = '42'
        ..type = 'anime'
        ..title = 'Title'
        ..cover = 'cover'
        ..sourceType = 'tracker'
        ..sourceId = 'mal';
      expect(entry.toUnifiedMedia().detailsRef, mal);
    },
  );

  test(
    'local library and history backup preserve origin independently of playback',
    () {
      final media = UnifiedMedia(
        id: '42',
        type: MediaType.ANIME,
        origin: mal,
        externalIds: const MediaExternalIds(anilist: '42', mal: '42'),
      );
      final library = LibraryEntry()
        ..providerId = media.storageKey
        ..type = 'anime'
        ..title = 'Title'
        ..cover = 'cover'
        ..originJson = mal.encode();
      final saved = LibraryEntry.fromBackupMap(library.toBackupMap());
      expect(saved.toUnifiedMedia().id, '42');
      expect(saved.toUnifiedMedia().detailsRef, mal);
      expect(saved.toUnifiedMedia().storageKey, media.storageKey);

      final history = HistoryEntry()
        ..mediaId = media.storageKey
        ..mediaType = 'anime'
        ..mediaTitle = 'Title'
        ..sourceId = 'different-playback-source'
        ..providerId = 'playback-url'
        ..originJson = mal.encode()
        ..externalIds = media.externalIds;
      final savedHistory = HistoryEntry.fromBackupMap(history.toBackupMap());
      final restored = savedHistory.toUnifiedMedia();
      expect(restored.detailsRef, mal);
      expect(restored.sourceId, isNull);
      expect(savedHistory.sourceId, 'different-playback-source');
      expect(restored.storageKey, media.storageKey);
      expect(MediaArgs.fromMedia(restored).sourceId, isNull);
    },
  );

  test('legacy ambiguous records remain snapshots rather than guessing', () {
    final entry = HistoryEntry()
      ..mediaId = '42'
      ..mediaType = 'anime'
      ..mediaTitle = 'Cached title'
      ..sourceId = 'playback-source'
      ..externalIds = const MediaExternalIds(anilist: '42', mal: '42');
    expect(entry.origin, isNull);
    expect(entry.toUnifiedMedia().title.getPreferedTitle, 'Cached title');
    entry.externalIds = const MediaExternalIds(mal: '42');
    expect(entry.origin, mal);
  });

  test(
    'details request uses the original tracker, not discovery preference',
    () async {
      final tracker = _Metadata('myanimelist');
      final container = ProviderContainer(
        overrides: [
          discoverySourcesProvider.overrideWith(
            (ref) => throw StateError('Discovery must not be read'),
          ),
          originTrackerProvider(mal).overrideWith((ref) => tracker),
        ],
      );
      addTearDown(container.dispose);
      final result = await container.read(
        detailsProvider((origin: mal, type: MediaType.ANIME)).future,
      );
      expect(result?.detailsRef, mal);
      expect(tracker.calls, ['42']);
    },
  );

  test(
    'missing or ambiguous extensions do not fall back to discovery',
    () async {
      final container = ProviderContainer(
        overrides: [
          discoverySourcesProvider.overrideWith(
            (ref) => throw StateError('Discovery must not be read'),
          ),
          availableMangaSourcesProvider.overrideWith(
            (ref) async => <SourceInfo>[],
          ),
        ],
      );
      addTearDown(container.dispose);
      final snapshot = UnifiedMedia(
        id: extension.id,
        type: MediaType.MANGA,
        origin: extension,
        title: const MediaTitle(english: 'Cached title'),
      );
      final result = await container.read(
        detailsProvider((origin: extension, type: MediaType.MANGA)).future,
      );
      expect(result, isNull);
      expect(snapshot.merge(result).title.getPreferedTitle, 'Cached title');
    },
  );
}
