import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

const _source = SourceInfo(
  id: 'retry-source',
  name: 'Test source',
  type: SourceType.extension,
  mediaType: MediaType.ANIME,
  baseUrl: 'https://example.org',
);

class _PreferenceNotifier extends MediaPreferenceNotifier {
  _PreferenceNotifier(super.args);

  @override
  Future<MediaPreferenceState> build() async =>
      MediaPreferenceState(sourceInfo: _source);
}

class _RetrySource extends Fake implements AnimeSource {
  int calls = 0;

  @override
  Future<List<UnifiedMedia>> search(
    String query,
    MediaType type, {
    int page = 1,
    bool isAdult = false,
    List<String> sort = const ['SEARCH_MATCH'],
    List<String> genres = const [],
    List<String> tags = const [],
    bool forceRefresh = false,
  }) async {
    if (++calls == 1) {
      throw const SourceRequestFailure(
        SourceRequestFailureKind.verificationRequired,
      );
    }
    return const [];
  }
}

void main() {
  test('reopening media does not reuse a failed source match', () async {
    const args = MediaArgs(mediaTitle: 'Example', type: MediaType.ANIME);
    final source = _RetrySource();
    final container = ProviderContainer.test(
      overrides: [
        mediaPreferenceProvider(args).overrideWith(
          () => _PreferenceNotifier(args),
        ),
        animeSourceProvider(_source).overrideWithValue(source),
      ],
    );
    final provider = matchedMediaProvider(args);
    final first = container.listen(provider, (_, _) {});
    await expectLater(
      container.read(provider.future),
      throwsA(isA<SourceRequestFailure>()),
    );
    first.close();
    await container.pump();

    final second = container.listen(provider, (_, _) {});
    addTearDown(second.close);
    expect((await container.read(provider.future)).matchedMedia, isNull);
    expect(source.calls, 2);
  });
}
