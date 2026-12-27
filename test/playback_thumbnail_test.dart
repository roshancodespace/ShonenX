import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/history/data/history_repository.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/providers/progress_tracker.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class _PipEngine extends Fake implements VideoEngine {
  int captures = 0;
  Uint8List? frame;

  @override
  bool get isInAppPip => true;

  @override
  Duration get currentPosition => const Duration(seconds: 25);

  @override
  Duration get currentDuration => const Duration(minutes: 4);

  @override
  Future<Uint8List?> captureFrame() async {
    captures++;
    return frame;
  }
}

class _History extends Fake implements HistoryRepository {
  final entries = <HistoryEntry>[];
  String? artworkFallback;

  @override
  Future<void> saveProgress(
    HistoryEntry entry, {
    String? fallbackThumbnail,
  }) async {
    entries.add(entry);
    artworkFallback = fallbackThumbnail;
  }
}

class _SecurityPrefs extends SecurityPrefsNotifier {
  @override
  SecurityPrefs build() => const SecurityPrefs();
}

class _Sync extends Fake implements SyncEngine {
  @override
  Future<void> processPlayback({
    required UnifiedMedia media,
    required double episodeNumber,
    int? season,
    required Duration position,
    required Duration duration,
    List<UnifiedEpisode> episodes = const [],
  }) async {}
}

void main() {
  testWidgets(
    'PiP saves a video frame and falls back after an episode change',
    (tester) async {
      await tester.runAsync(() async {
        final engine = _PipEngine();
        final history = _History();
        final container = ProviderContainer(
          overrides: [
            securityPrefsProvider.overrideWith(_SecurityPrefs.new),
            historyRepositoryProvider.overrideWithValue(history),
            syncEngineProvider.overrideWithValue(_Sync()),
          ],
        );
        final provider = Provider((ref) => ProgressTracker(ref));
        final tracker = container.read(provider);
        addTearDown(container.dispose);
        addTearDown(tracker.cancel);

        var episode = const UnifiedEpisode(id: 'one', number: 1);
        tracker.start(
          () => ProgressContext(
            engine: engine,
            media: UnifiedMedia(
              id: 'anime',
              type: MediaType.ANIME,
              title: const MediaTitle(english: 'Anime'),
            ),
            activeEpisode: episode,
            sourceInfo: const SourceInfo(
              id: 'test',
              name: 'Test',
              type: SourceType.inbuilt,
              mediaType: MediaType.ANIME,
            ),
          ),
        );

        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawColor(const ui.Color(0xFFFF0000), ui.BlendMode.src);
        canvas.drawRect(
          const ui.Rect.fromLTWH(0, 0, 30, 30),
          ui.Paint()..color = const ui.Color(0xFF0000FF),
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(60, 30);
        picture.dispose();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        engine.frame = png!.buffer.asUint8List();

        await tracker.flushProgress(skipCapture: false);
        final savedThumbnail = history.entries.single.thumbnailUrl;
        expect(base64Decode(savedThumbnail!), isNotEmpty);

        await tracker.flushProgress();
        expect(history.entries.last.thumbnailUrl, savedThumbnail);
        expect(engine.captures, 1);

        tracker.resetThumbnail();
        episode = const UnifiedEpisode(
          id: 'two',
          number: 2,
          thumbnailUrl: 'https://example.com/episode-two.png',
        );
        engine.frame = null;

        await tracker.flushProgress(skipCapture: false);
        expect(history.entries.last.thumbnailUrl, isNull);
        expect(history.artworkFallback, episode.thumbnailUrl);
      });
    },
  );
}
