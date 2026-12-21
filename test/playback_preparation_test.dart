import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:shonenx/features/player/domain/playback_preparation.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/source_engine/addon_service.dart';

void main() {
  test('missing addon is distinguishable from source and timeout failures', () {
    final missing = PlaybackFailure.from(
      const AddonNotInstalledException('missing'),
      PlaybackPhase.startingTorrent,
    );
    expect(missing.kind, PlaybackFailureKind.missingAddon);
    expect(
      PlaybackFailure.from(TimeoutException(''), PlaybackPhase.findingStreams).kind,
      PlaybackFailureKind.timeout,
    );
    expect(
      PlaybackFailure.from(
        const TorrentPreparationException(TorrentFailureKind.metadataTimeout),
        PlaybackPhase.findingTorrentFiles,
      ).kind,
      PlaybackFailureKind.torrentUnavailable,
    );
  });

  test('clearing an error clears its typed recovery state', () {
    const failure = PlaybackFailure(PlaybackFailureKind.missingAddon);
    const state = PlayerState(error: 'missing', failure: failure);
    final retry = state.copyWith(
      clearError: true,
      phase: PlaybackPhase.startingTorrent,
    );
    expect(retry.failure, isNull);
    expect(retry.error, isNull);
    expect(retry.phase, PlaybackPhase.startingTorrent);
  });

  test('wrapped torrent URLs are recognized', () {
    expect(
      AddonService().isTorrentUrl(
        'http://127.0.0.1:1234/m3u8?url=magnet%3A%3Fxt%3Durn%3Abtih%3Aabc',
      ),
      isTrue,
    );
    expect(AddonService().isTorrentUrl('https://example.org/video.mp4'), isFalse);
  });
}
