import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_list_panel.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/features/episode_metadata/providers/episode_metadata_providers.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

const _first = SourceInfo(
  id: 'first',
  name: 'First source',
  type: SourceType.extension,
  mediaType: MediaType.TV,
);

const _second = SourceInfo(
  id: 'second',
  name: 'Second source',
  type: SourceType.extension,
  mediaType: MediaType.TV,
);

class _Preference extends MediaPreferenceNotifier {
  _Preference(super.args);

  @override
  Future<MediaPreferenceState> build() async =>
      MediaPreferenceState(sourceInfo: _first);

  @override
  Future<void> updateSource(SourceInfo sourceInfo) async {
    state = AsyncData(MediaPreferenceState(sourceInfo: sourceInfo));
  }
}

class _Match extends MediaMatchNotifier {
  _Match(super.args, this.secondMatch);

  final Completer<MatchedMediaState> secondMatch;

  @override
  Future<MatchedMediaState> build() async {
    final prefs = await ref.watch(mediaPreferenceProvider(args).future);
    if (prefs.sourceInfo == _second) return secondMatch.future;
    return const MatchedMediaState(sourceInfo: _first);
  }
}

class _Episodes extends EpisodesListNotifier {
  _Episodes(super.arg);

  @override
  Future<EpisodesListState> build() async {
    final match = await ref.watch(matchedMediaProvider(arg).future);
    return EpisodesListState(source: match.sourceInfo, episodes: const []);
  }
}

class _Tracker extends Fake implements TrackingService {
  @override
  TrackerType get type => TrackerType.local;
}

void main() {
  testWidgets('episode panel uses the selected source during rematching', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final media = UnifiedMedia(
      id: 'test',
      type: MediaType.TV,
      title: MediaTitle(english: 'Test show'),
    );
    final args = MediaArgs.fromMedia(media);
    final secondMatch = Completer<MatchedMediaState>();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        mediaPreferenceProvider(args).overrideWith(() => _Preference(args)),
        matchedMediaProvider(args).overrideWith(() => _Match(args, secondMatch)),
        episodesListProvider(args).overrideWith(() => _Episodes(args)),
        primaryTrackerProvider.overrideWithValue(_Tracker()),
        mediaTrackingProvider.overrideWith((ref, query) async => null),
        historyForMediaProvider.overrideWith((ref, id) => Stream.value([])),
        episodeMetadataProgressProvider.overrideWith(
          (ref) => const Stream.empty(),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Scaffold(
            body: EpisodeListPanel(media: media, onEpisodeTap: (_, _) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No match found on First source'), findsOneWidget);

    await container
        .read(mediaPreferenceProvider(args).notifier)
        .updateSource(_second);
    await tester.pump();
    expect(find.text('Searching match on Second source...'), findsOneWidget);
    expect(find.textContaining('First source'), findsNothing);

    secondMatch.complete(const MatchedMediaState(sourceInfo: _second));
    await tester.pumpAndSettle();
    expect(find.text('No match found on Second source'), findsOneWidget);
    expect(find.textContaining('First source'), findsNothing);
  });
}
