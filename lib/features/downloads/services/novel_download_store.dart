import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class NovelDownloadStore {
  static const extension = '.sxnovel';
  static final _writes = <String, Future<void>>{};

  static bool isNovelFile(String path) =>
      p.extension(path).toLowerCase() == extension;

  static Future<File> save({
    required String rootPath,
    required UnifiedMedia media,
    required UnifiedEpisode episode,
    required String sourceId,
    required List<String> paragraphs,
  }) async {
    if (media.type != MediaType.NOVEL || paragraphs.isEmpty ||
        paragraphs.every((paragraph) => paragraph.trim().isEmpty)) {
      throw ArgumentError('No readable novel chapter to save.');
    }
    final directory = Directory(DownloadFolders.mediaPath(
      rootPath, media, season: episode.season,
    ));
    final previous = _writes[directory.path];
    final done = Completer<void>();
    _writes[directory.path] = done.future;
    try {
      await previous;
      await directory.create(recursive: true);
    final number = episode.number % 1 == 0
        ? episode.number.toInt().toString()
        : episode.number.toString();
    final file = File(p.join(directory.path, 'Chapter $number$extension'));
    if (await file.exists()) {
      final metadata = await DownloadMetadataStore.readFolderMetadata(directory);
      if (metadata?.episodesByFileName.containsKey(p.basename(file.path)) == true) {
        return file;
      }
    } else {
      final temporary = await directory.createTemp('.novel-');
      try {
        final output = File(p.join(temporary.path, p.basename(file.path)));
        await output.writeAsString(jsonEncode(paragraphs), flush: true);
        await output.rename(file.path);
      } finally {
        await temporary.delete(recursive: true);
      }
    }
    await DownloadMetadataStore.writeEpisodeMetadata(
      mediaDirPath: directory.path,
      media: media,
      episode: episode,
      fileName: p.basename(file.path),
      sourceId: sourceId,
    );
      return file;
    } finally {
      done.complete();
      if (identical(_writes[directory.path], done.future)) {
        _writes.remove(directory.path);
      }
    }
  }

  static Future<List<String>> read(String path) async {
    if (!isNovelFile(path)) throw const FormatException('Not a novel chapter.');
    final decoded = jsonDecode(await File(path).readAsString());
    if (decoded is! List ||
        decoded.isEmpty ||
        decoded.any((paragraph) => paragraph is! String) ||
        decoded.every((paragraph) => (paragraph as String).trim().isEmpty)) {
      throw const FormatException('Invalid novel chapter.');
    }
    return List<String>.from(decoded);
  }
}
