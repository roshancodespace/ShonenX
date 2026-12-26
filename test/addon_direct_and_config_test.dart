import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/utils/snackbar_utils.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/episode_metadata/services/tvmaze_metadata_client.dart';
import 'package:shonenx/features/player/providers/addon_streams.dart';
import 'package:shonenx/features/player/providers/playback_selection.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

void main() {
  group('TvMazeEpisodeMetadataClient.parseEpisodesJson', () {
    test(
      'parses multi-season regular episodes, strips HTML, and skips specials',
      () {
        const jsonBody = '''
[
  {
    "season": 2,
    "number": 1,
    "name": "It's Alive!",
    "type": "regular",
    "airdate": "2007-09-30",
    "summary": "<p>Dexter deals with <b>aftermath</b> &amp; stress.</p>",
    "rating": {"average": 8.6},
    "image": {"medium": "https://img/m.jpg", "original": "https://img/o.jpg"}
  },
  {
    "season": 1,
    "number": 1,
    "name": "Dexter",
    "type": "regular",
    "airdate": "2006-10-01",
    "summary": "<p>Pilot episode.</p>",
    "rating": {"average": 8.9},
    "image": {"medium": "https://img/p.jpg"}
  },
  {
    "season": 1,
    "number": null,
    "name": "Bonus Special",
    "type": "insignificant_special"
  }
]
''';

        final episodes = TvMazeEpisodeMetadataClient.parseEpisodesJson(
          jsonBody,
        );
        expect(episodes.length, 2);

        expect(episodes[0].season, 1);
        expect(episodes[0].number, 1.0);
        expect(episodes[0].title, 'Dexter');
        expect(episodes[0].description, 'Pilot episode.');
        expect(episodes[0].thumbnailUrl, 'https://img/p.jpg');
        expect(episodes[0].airDate, '2006-10-01');
        expect(episodes[0].score, 8.9);

        expect(episodes[1].season, 2);
        expect(episodes[1].number, 1.0);
        expect(episodes[1].title, "It's Alive!");
        expect(
          episodes[1].description,
          'Dexter deals with aftermath & stress.',
        );
        expect(episodes[1].thumbnailUrl, 'https://img/o.jpg');
        expect(episodes[1].score, 8.6);
      },
    );

    test('returns empty list for non-list JSON', () {
      expect(TvMazeEpisodeMetadataClient.parseEpisodesJson('{}'), isEmpty);
    });
  });

  group('MediaArgs', () {
    test('preserves episodeCount and year from UnifiedMedia', () {
      final media = UnifiedMedia(
        id: '1405',
        type: MediaType.TV,
        title: const MediaTitle(english: 'Dexter'),
        episodes: 96,
        year: 2006,
      );

      final args = MediaArgs.fromMedia(media);
      expect(args.episodeCount, 96);
      expect(args.year, 2006);

      final roundTripped = args.toMedia();
      expect(roundTripped.episodes, 96);
      expect(roundTripped.year, 2006);
    });
  });

  group('AddonStreams.isDirectEpisode', () {
    test('detects legacy and season-aware direct episode IDs', () {
      const source = SourceInfo(
        id: 'vidsrc',
        name: 'VidSrc',
        lang: 'en',
        type: SourceType.extension,
        mediaType: MediaType.TV,
        engineId: 'nuvio',
      );

      expect(
        AddonStreams.isDirectEpisode(
          const UnifiedEpisode(id: 'direct:ep:1', number: 1),
          source,
        ),
        isTrue,
      );
      expect(
        AddonStreams.isDirectEpisode(
          const UnifiedEpisode(id: 'direct:s2e5', number: 5, season: 2),
          source,
        ),
        isTrue,
      );
      expect(
        AddonStreams.isDirectEpisode(
          const UnifiedEpisode(id: 'normal-ep-id', number: 1),
          source,
        ),
        isFalse,
      );
    });
  });

  group('SnackbarUtils', () {
    testWidgets(
      'show does not throw with NavigatorState context above Overlay',
      (tester) async {
        final navKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navKey,
            home: const Scaffold(body: SizedBox.shrink()),
          ),
        );

        expect(
          () => SnackbarUtils.show(
            navKey.currentContext!,
            'Updated addon',
            isSuccess: true,
          ),
          returnsNormally,
        );
        await tester.pumpAndSettle();
      },
    );

    testWidgets('showWithOverlay displays message after popping a route', (
      tester,
    ) async {
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (routeContext) => Scaffold(
                        body: ElevatedButton(
                          onPressed: () {
                            final overlay = Overlay.maybeOf(
                              routeContext,
                              rootOverlay: true,
                            );
                            final cs = Theme.of(routeContext).colorScheme;
                            Navigator.of(routeContext).pop();
                            SnackbarUtils.showWithOverlay(
                              overlay!,
                              cs,
                              'Updated Test Addon',
                              isSuccess: true,
                            );
                          },
                          child: const Text('Save'),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Updated Test Addon'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      SnackbarUtils.dismissCurrent();
      // Calling dismissCurrent again after entry is unmounted must not throw.
      expect(SnackbarUtils.dismissCurrent, returnsNormally);
    });
  });

  group('PlaybackSelection.resolveStream', () {
    test('skips external promo/donation links and selects playable stream', () {
      final resolver = PlaybackSelection();
      final selected = resolver.resolveStream(const [
        VideoStream(
          url: 'https://example.org/donate',
          quality: 'Promo',
          kind: fw.StreamKind.external,
        ),
        VideoStream(
          url: 'https://example.org/play/video.m3u8',
          quality: '1080p',
          kind: fw.StreamKind.hls,
        ),
      ]);
      expect(selected.url, 'https://example.org/play/video.m3u8');
    });
  });

  group('Stremio URL normalization', () {
    test('preserves percent-encoded JSON config path segments', () {
      const url =
          'https://example.org/%7B%22auth_token%22%3A%22sample%22%7D/manifest.json';
      expect(fw.normalizeAddonManifestUri(url).toString(), url);
      expect(
        fw
            .normalizeAddonManifestUri(
              'stremio://example.org/%7B%22auth_token%22%3A%22sample%22%7D/manifest.json',
            )
            .toString(),
        url,
      );
    });
  });
}
