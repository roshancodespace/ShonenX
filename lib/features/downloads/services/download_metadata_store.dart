import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

final downloadedDiskEpisodesProvider =
    FutureProvider.family<Set<double>, UnifiedMedia>((ref, media) async {
      final prefs = await ref.watch(downloadPrefsProvider.future);
      return DownloadMetadataStore.readDownloadedEpisodeNumbers(
        rootPath: prefs.downloadPath,
        media: media,
      );
    });

class DownloadMetadataStore {
  static const _fileName = '.metadata.json';

  static Future<void> writeEpisodeMetadata({
    required String mediaDirPath,
    required UnifiedMedia media,
    required UnifiedEpisode episode,
    required String fileName,
  }) async {
    final dir = Directory(mediaDirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final file = File('$mediaDirPath/$_fileName');
    Map<String, dynamic> data = {};
    if (await file.exists()) {
      try {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {}
    }

    final existingIds = (data['ids'] is Map)
        ? Map<String, dynamic>.from(data['ids'] as Map)
        : <String, dynamic>{};
    if (media.providerId != null && media.providerId!.isNotEmpty) {
      existingIds[media.providerId!] = media.id.toString();
    } else {
      existingIds['id'] = media.id.toString();
    }

    final episodes = (data['episodes'] is Map)
        ? Map<String, dynamic>.from(data['episodes'] as Map)
        : <String, dynamic>{};

    final epKey = episode.number % 1 == 0
        ? episode.number.toInt().toString()
        : episode.number.toString();

    episodes[epKey] = {
      'fileName': fileName,
      if (episode.title != null && episode.title!.isNotEmpty)
        'title': episode.title,
      'downloadedAt': DateTime.now().toUtc().toIso8601String(),
    };

    data['title'] = media.title.getPreferedTitle;
    data['ids'] = existingIds;
    if (media.cover != null) data['cover'] = media.cover;
    if (media.banner != null) data['banner'] = media.banner;
    data['episodes'] = episodes;

    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
  }

  static Stream<Directory> _findMediaDirectories(
    String rootPath,
    UnifiedMedia media,
  ) async* {
    final candidates =
        {
              media.title.getPreferedTitle,
              if (media.title.english != null) media.title.english!,
              if (media.title.romaji != null) media.title.romaji!,
              if (media.title.native != null) media.title.native!,
            }
            .where((t) => t.isNotEmpty)
            .map((t) => DownloadFolders.sanitizeName(t).toLowerCase())
            .toSet();

    // Older downloads used Anime for all video and Manga for all chapters.
    final legacyType = media.type.usesAnimeSources
        ? MediaType.ANIME
        : MediaType.MANGA;
    final standardTypes = {media.type, legacyType};
    final hasSourceIdentity = media.sourceId != null && media.providerId != null;
    final types = {
      ...standardTypes,
      if (hasSourceIdentity)
        ...MediaType.values.where(
          (type) => type.contentCategory == media.type.contentCategory,
        ),
    };
    for (final type in types) {
      final typeDir = Directory(DownloadFolders.typePath(rootPath, type));
      if (!await typeDir.exists()) continue;
      await for (final entity in typeDir.list(followLinks: false)) {
        if (entity is Directory &&
            candidates.contains(p.basename(entity.path).toLowerCase()) &&
            (standardTypes.contains(type) ||
                await _matchesSourceTitle(entity, media))) {
          yield entity;
          break;
        }
      }
    }
  }

  static Future<bool> _matchesSourceTitle(
    Directory dir,
    UnifiedMedia media,
  ) async {
    final metadata = File(p.join(dir.path, _fileName));
    try {
      if (!await metadata.exists()) return false;
      final data = jsonDecode(await metadata.readAsString());
      if (data is! Map) return false;
      final ids = data['ids'];
      return ids is Map && ids[media.providerId] == media.id;
    } on FileSystemException {
      return false;
    } on FormatException {
      return false;
    }
  }

  static Future<Set<double>> readDownloadedEpisodeNumbers({
    required String rootPath,
    required UnifiedMedia media,
  }) async {
    final result = <double>{};
    await for (final dir in _findMediaDirectories(rootPath, media)) {
      result.addAll(await _readEpisodeNumbers(dir));
    }
    return result;
  }

  static Future<Set<double>> _readEpisodeNumbers(Directory dir) async {
    final result = <double>{};
    final metaFile = File('${dir.path}/$_fileName');
    if (await metaFile.exists()) {
      try {
        final decoded = jsonDecode(await metaFile.readAsString());
        if (decoded is Map<String, dynamic> && decoded['episodes'] is Map) {
          for (final key in (decoded['episodes'] as Map).keys) {
            final numVal = double.tryParse(key.toString());
            if (numVal != null) result.add(numVal);
          }
        }
      } catch (_) {}
    }

    // Fallback: scan media files directly in the folder
    final numRegex = RegExp(r'(\d+(?:\.\d+)?)');
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final lower = entity.path.toLowerCase();
      if (!lower.endsWith('.mp4') &&
          !lower.endsWith('.mkv') &&
          !lower.endsWith('.cbz')) {
        continue;
      }
      final base = entity.path.split('/').last;
      final stem = base.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final match = numRegex.allMatches(stem).lastOrNull;
      if (match != null) {
        final parsed = double.tryParse(match.group(1)!);
        if (parsed != null) result.add(parsed);
      }
    }

    return result;
  }

  static Future<String?> findLocalEpisodeFile({
    required String rootPath,
    required UnifiedMedia media,
    required double episodeNumber,
  }) async {
    await for (final dir in _findMediaDirectories(rootPath, media)) {
      final found = await _findEpisodeInDirectory(dir, episodeNumber);
      if (found != null) return found;
    }
    return null;
  }

  static Future<String?> _findEpisodeInDirectory(
    Directory dir,
    double episodeNumber,
  ) async {
    final metaFile = File('${dir.path}/$_fileName');
    if (await metaFile.exists()) {
      try {
        final decoded = jsonDecode(await metaFile.readAsString());
        if (decoded is Map<String, dynamic> && decoded['episodes'] is Map) {
          for (final entry in (decoded['episodes'] as Map).entries) {
            final numVal = double.tryParse(entry.key.toString());
            if (numVal != null &&
                (numVal - episodeNumber).abs() < 0.01 &&
                entry.value is Map) {
              final fileName = entry.value['fileName'] as String?;
              if (fileName != null) {
                final candidate = File('${dir.path}/$fileName');
                if (await candidate.exists()) return candidate.path;
              }
            }
          }
        }
      } catch (_) {}
    }

    final numRegex = RegExp(r'(\d+(?:\.\d+)?)');
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final lower = entity.path.toLowerCase();
      if (!lower.endsWith('.mp4') && !lower.endsWith('.mkv')) continue;
      final base = entity.path.split('/').last;
      final stem = base.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final match = numRegex.allMatches(stem).lastOrNull;
      if (match != null) {
        final parsed = double.tryParse(match.group(1)!);
        if (parsed != null && (parsed - episodeNumber).abs() < 0.01) {
          return entity.path;
        }
      }
    }
    return null;
  }
}
