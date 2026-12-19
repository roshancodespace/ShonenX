import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/continue_history_resolver.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';

void main() {
  test('Resolves local video and manga progress without an online source', () async {
    final dir = await Directory.systemTemp.createTemp('offline-history');
    addTearDown(() => dir.delete(recursive: true));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final video = await File('${dir.path}/episode.mp4').create();
    final chapter = await Directory('${dir.path}/chapter').create();
    final resolver = container.read(continueHistoryResolverProvider);

    final watch = await resolver.resolve(
      HistoryEntry()
        ..mediaType = 'anime'
        ..mediaId = 'anime'
        ..mediaTitle = 'Anime'
        ..itemId = video.path
        ..progress = 12500
        ..total = 60000,
    ) as PlayerModeOffline;
    expect(watch.filePath, video.path);
    expect(watch.startPosition, const Duration(milliseconds: 12500));

    final read = await resolver.resolve(
      HistoryEntry()
        ..mediaType = 'manga'
        ..mediaId = 'manga'
        ..mediaTitle = 'Manga'
        ..itemId = chapter.path
        ..progress = 7
        ..total = 20,
    ) as ReaderModeOffline;
    expect(read.filePath, chapter.path);
    expect(read.startPosition, 7);
  });
}
