import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/providers/source_settings_provider.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';

const _source = SourceInfo(
  id: 'episode-test',
  name: 'Test source',
  type: SourceType.extension,
  mediaType: MediaType.ANIME,
);

class _Settings extends SourceSettingsNotifier {
  _Settings(super.sourceId);

  @override
  Map<String, dynamic> build() => {};
}

class _DelayedSource extends Fake implements AnimeSource {
  final requests = <Completer<List<UnifiedEpisode>>>[];
  final firstStarted = Completer<void>();
  final secondStarted = Completer<void>();

  @override
  Future<List<UnifiedEpisode>> getEpisodes(
    String animeId, {
    bool forceRefresh = false,
  }) {
    final request = Completer<List<UnifiedEpisode>>();
    requests.add(request);
    if (requests.length == 1) firstStarted.complete();
    if (requests.length == 2) secondStarted.complete();
    return request.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('superseded episode fetch does not replace refreshed episodes', () async {
    final source = _DelayedSource();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        availableVideoSourcesProvider.overrideWith((ref) async => [_source]),
        sourceSettingsProvider(_source.key).overrideWith(
          () => _Settings(_source.key),
        ),
        animeSourceProvider(_source).overrideWithValue(source),
      ],
    );
    final provider = sourceEpisodesProvider((
      providerId: 'anime',
      sourceKey: _source.key,
      type: MediaType.ANIME,
    ));
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);

    await source.firstStarted.future.timeout(const Duration(seconds: 5));
    expect(source.requests, hasLength(1));
    container.read(provider.notifier).forceRefreshFetch();
    container.read(provider);
    await source.secondStarted.future.timeout(const Duration(seconds: 5));
    expect(source.requests, hasLength(2));

    source.requests[1].complete([const UnifiedEpisode(id: 'new', number: 2)]);
    expect((await container.read(provider.future)).episodes.single.id, 'new');

    source.requests[0].complete([const UnifiedEpisode(id: 'old', number: 1)]);
    await Future<void>.delayed(Duration.zero);
    await container.pump();
    expect(container.read(provider).requireValue.episodes.single.id, 'new');
  });
}
