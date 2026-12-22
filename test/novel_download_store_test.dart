import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/downloads/services/novel_download_store.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/reader/novel/novel_reader_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';

void main() {
  test('novel downloads round trip as offline paragraphs and preserve metadata', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final media = UnifiedMedia(
      id: 'novel-1',
      type: MediaType.NOVEL,
      title: MediaTitle(english: 'A Novel'),
    );
    final episode = UnifiedEpisode(id: 'chapter-2', number: 2, title: 'Chapter two');
    final paragraphs = ['One line\nAnother line.', 'Second paragraph.'];
    final file = await NovelDownloadStore.save(
      rootPath: root.path,
      media: media,
      episode: episode,
      sourceId: 'test-source',
      paragraphs: paragraphs,
    );
    expect(NovelDownloadStore.isNovelFile(file.path), isTrue);
    final container = ProviderContainer.test();
    final provider = novelChapterProvider(ReaderModeOffline(filePath: file.path));
    expect(await container.read(provider.future), paragraphs);
    final metadata = await DownloadMetadataStore.readFolderMetadata(file.parent);
    expect(metadata!.episodesByFileName.values.single.episodeId, episode.id);
    expect(metadata.episodesByFileName.values.single.sourceId, 'test-source');
    expect(await DownloadMetadataStore.findLocalEpisodeFile(
      rootPath: root.path, media: media, episodeNumber: 2,
    ), file.path);
    await file.delete();
    expect(await DownloadMetadataStore.readDownloadedEpisodeNumbers(
      rootPath: root.path, media: media,
    ), isEmpty);
  });

  test('malformed novel files fail rather than appearing as empty chapters', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final file = File('${root.path}/broken.sxnovel');
    await file.writeAsString('{"bad":true}');
    await expectLater(NovelDownloadStore.read(file.path), throwsFormatException);
  });
}
