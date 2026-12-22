import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class _Tracker extends Fake implements TrackingService {
  _Tracker(this.type, this.supportedMediaTypes);

  @override
  final TrackerType type;

  @override
  final List<MediaType> supportedMediaTypes;

  final requests = <MediaType>[];
  bool authenticated = true;
  Future<List<LibraryEntry>> Function()? response;

  @override
  bool supportsMediaType(MediaType mediaType) =>
      supportedMediaTypes.contains(mediaType);

  @override
  Future<bool> get isAuthenticated async => authenticated;

  @override
  Future<List<LibraryEntry>> fetchUserLibrary({
    TrackedStatus status = TrackedStatus.watching,
    MediaType mediaType = MediaType.ANIME,
    int page = 1,
  }) async {
    requests.add(mediaType);
    return response == null ? [] : await response!();
  }
}

class _Selection extends Notifier<TrackingService> {
  _Selection(this.initial);
  final TrackingService initial;

  @override
  TrackingService build() => initial;

  void select(TrackingService tracker) => state = tracker;
}

void main() {
  final manga = _Tracker(TrackerType.mangabaka, [MediaType.MANGA]);
  final animeAndManga = _Tracker(
    TrackerType.anilist,
    [MediaType.ANIME, MediaType.MANGA],
  );
  final video = _Tracker(
    TrackerType.trakt,
    [MediaType.ANIME, MediaType.TV, MediaType.MOVIE],
  );
  final selection = NotifierProvider<_Selection, TrackingService>(
    () => _Selection(manga),
  );

  late SharedPreferences storage;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await SharedPreferences.getInstance();
  });

  ProviderContainer container() => ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(storage),
      primaryTrackerProvider.overrideWith((ref) => ref.watch(selection)),
    ],
  );

  test('initial selection and switches follow tracker capabilities', () async {
    final c = container();
    addTearDown(c.dispose);
    final sub = c.listen(libraryViewStateProvider, (_, _) {});
    final notifier = c.read(libraryViewStateProvider.notifier);
    final selected = c.read(selection.notifier);
    expect(sub.read().mediaType, MediaType.MANGA);
    expect(c.read(libraryCloudParamsProvider)?.mediaType, MediaType.MANGA);

    notifier.setStatus(TrackedStatus.completed);
    notifier.setSearchQuery('test');
    selected.select(animeAndManga);
    await c.pump();
    expect(sub.read().mediaType, MediaType.MANGA);
    expect(sub.read().status, TrackedStatus.completed);
    expect(sub.read().searchQuery, 'test');

    selected.select(video);
    await c.pump();
    expect(sub.read().mediaType, MediaType.ANIME);
    notifier.setMediaType(MediaType.MANGA);
    expect(sub.read().mediaType, MediaType.ANIME);
    notifier.setMode(LibraryMode.local);
    notifier.setMediaType(MediaType.MANGA);
    expect(sub.read().mediaType, MediaType.MANGA);
    expect(c.read(libraryCloudParamsProvider), isNull);
    notifier.setMode(LibraryMode.cloud);
    expect(sub.read().mediaType, MediaType.ANIME);
  });

  test('MangaBaka fetches manga and failures stop loading until retry', () async {
    final c = container();
    addTearDown(c.dispose);
    manga.requests.clear();
    manga.response = () async => throw const FormatException('bad response');
    addTearDown(() => manga.response = null);
    final view = c.listen(libraryViewStateProvider, (_, _) {});
    expect(view.read().mediaType, MediaType.MANGA);
    final params = c.read(libraryCloudParamsProvider)!;
    final provider = cloudLibraryProvider(params);
    final sub = c.listen(provider, (_, _) {});

    await expectLater(c.read(provider.future), throwsFormatException);
    expect(sub.read().hasError, true);
    expect(sub.read().isLoading, false);
    expect(manga.requests, [MediaType.MANGA]);

    manga.response = () async => [];
    await c.read(provider.notifier).refresh();
    expect(sub.read().value, isEmpty);
    expect(manga.requests, [MediaType.MANGA, MediaType.MANGA]);
  });

  test('disabled tracker media falls back to a local enabled type', () async {
    final c = container();
    addTearDown(c.dispose);
    final sub = c.listen(libraryViewStateProvider, (_, _) {});
    await c.read(contentPrefsProvider.notifier).setEnabledMediaTypes({MediaType.NOVEL});
    await c.pump();
    expect(sub.read().mode, LibraryMode.local);
    expect(sub.read().mediaType, MediaType.NOVEL);
    expect(c.read(libraryCloudParamsProvider), isNull);
  });

  test('unsupported media does not make a network request', () async {
    final c = container();
    addTearDown(c.dispose);
    manga.requests.clear();
    final provider = cloudLibraryProvider((
      status: TrackedStatus.watching,
      trackerType: null,
      mediaType: MediaType.ANIME,
    ));
    c.listen(provider, (_, _) {});
    expect(await c.read(provider.future), isEmpty);
    expect(manga.requests, isEmpty);
  });

  test('a pending old tracker response cannot replace new tracker data', () async {
    final c = container();
    addTearDown(c.dispose);
    final pending = Completer<List<LibraryEntry>>();
    manga.response = () => pending.future;
    addTearDown(() => manga.response = null);
    final provider = cloudLibraryProvider((
      status: TrackedStatus.watching,
      trackerType: null,
      mediaType: MediaType.MANGA,
    ));
    final sub = c.listen(provider, (_, _) {});
    await c.pump();
    c.read(selection.notifier).select(animeAndManga);
    await c.pump();
    expect(await c.read(provider.future), isEmpty);
    pending.complete([
      LibraryEntry()
        ..providerId = 'old'
        ..title = 'Old tracker'
        ..cover = '',
    ]);
    await c.pump();
    expect(sub.read().value, isEmpty);
  });
}
