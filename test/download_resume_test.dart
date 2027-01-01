import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';

void main() {
  test('download resume requires verified identity, season and finished file', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final media = UnifiedMedia(
      id: '1',
      type: MediaType.TV,
      origin: const MediaRef.tracker('trakt', '1'),
      externalIds: const MediaExternalIds(tmdb: '1'),
      title: const MediaTitle(english: 'Example'),
    );
    final dir = DownloadFolders.mediaPath(root.path, media, season: 2);
    await DownloadMetadataStore.writeEpisodeMetadata(
      mediaDirPath: dir,
      media: media,
      episode: UnifiedEpisode(id: 'ep2', number: 1, season: 2),
      fileName: 'episode.mp4',
    );
    final file = await File(p.join(dir, 'episode.mp4')).writeAsString('test');
    Future<String?> find(int season, Set<String> excluded) async =>
        (await DownloadMetadataStore.findVerifiedDownloadedUnit(
          rootPath: root.path,
          media: media,
          number: 1,
          season: season,
          excludedPaths: excluded,
        ))?.path;
    expect(await find(1, {}), isNull);
    expect(await find(2, {file.path}), isNull);
    expect(await find(2, {}), file.path);
    await file.delete();
    expect(await find(2, {}), isNull);
  });
}
