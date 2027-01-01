import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/media_identity.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

final downloadedDiskEpisodesProvider =
    FutureProvider.family<Set<double>, UnifiedMedia>((ref, media) async {
      final prefs = await ref.watch(downloadPrefsProvider.future);
      return DownloadMetadataStore.readDownloadedEpisodeNumbers(
        rootPath: prefs.downloadPath,
        media: media,
      );
    });

class EpisodeMetadata {
  const EpisodeMetadata({
    required this.number,
    required this.fileName,
    this.title,
    this.downloadedAt,
    this.episodeId,
    this.sourceId,
  });

  final double? number;
  final String fileName;
  final String? title;
  final DateTime? downloadedAt;
  final String? episodeId;
  final String? sourceId;
}

class FolderMetadata {
  const FolderMetadata({
    this.title,
    this.cover,
    this.banner,
    this.ids = const {},
    this.origin,
    this.episodesByFileName = const {},
  });

  final String? title;
  final String? cover;
  final String? banner;
  final Map<String, String> ids;
  final MediaRef? origin;
  final Map<String, EpisodeMetadata> episodesByFileName;
}

class DownloadMetadataStore {
  static const _fileName = '.metadata.json';

  static Future<FolderMetadata?> readFolderMetadata(Directory dir) async {
    final metaFile = File(p.join(dir.path, _fileName));
    try {
      if (!await metaFile.exists()) return null;
      final decoded = jsonDecode(await metaFile.readAsString());
      if (decoded is! Map<String, dynamic>) return null;

      final title = (decoded['title'] as String?)?.trim();
      final cover = (decoded['cover'] as String?)?.trim();
      final banner = (decoded['banner'] as String?)?.trim();

      final ids = <String, String>{};
      final rawIds = decoded['ids'];
      if (rawIds is Map) {
        for (final entry in rawIds.entries) {
          final k = entry.key.toString();
          final v = entry.value?.toString();
          if (k.isNotEmpty && v != null && v.isNotEmpty) {
            ids[k] = v;
          }
        }
      }

      final episodesByFileName = <String, EpisodeMetadata>{};
      final rawEpisodes = decoded['episodes'];
      if (rawEpisodes is Map) {
        for (final entry in rawEpisodes.entries) {
          final value = entry.value;
          if (value is! Map) continue;
          final fileName = (value['fileName'] as String?)?.trim();
          if (fileName == null || fileName.isEmpty) continue;
          final epNum = double.tryParse(entry.key.toString());
          final epTitle = (value['title'] as String?)?.trim();
          final downloadedAtRaw = value['downloadedAt'] as String?;
          final downloadedAt = downloadedAtRaw != null
              ? DateTime.tryParse(downloadedAtRaw)
              : null;
          episodesByFileName[fileName] = EpisodeMetadata(
            number: epNum,
            fileName: fileName,
            title: (epTitle != null && epTitle.isNotEmpty) ? epTitle : null,
            downloadedAt: downloadedAt,
            episodeId: value['episodeId'] as String?,
            sourceId: value['sourceId'] as String?,
          );
        }
      }

      return FolderMetadata(
        title: (title != null && title.isNotEmpty) ? title : null,
        cover: (cover != null && cover.isNotEmpty) ? cover : null,
        banner: (banner != null && banner.isNotEmpty) ? banner : null,
        ids: ids,
        origin: MediaRef.decode(decoded['origin']?.toString()),
        episodesByFileName: episodesByFileName,
      );
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  static Future<void> writeEpisodeMetadata({
    required String mediaDirPath,
    required UnifiedMedia media,
    required UnifiedEpisode episode,
    required String fileName,
    String? sourceId,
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
    existingIds.addAll(media.externalIds.toMap());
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
      'episodeId': episode.id,
      if (sourceId != null) 'sourceId': sourceId,
      if (episode.title != null && episode.title!.isNotEmpty)
        'title': episode.title,
      'downloadedAt': DateTime.now().toUtc().toIso8601String(),
    };

    data['title'] = media.title.getPreferedTitle;
    data['ids'] = existingIds;
    if (media.detailsRef != null) data['origin'] = media.detailsRef!.encode();
    if (media.cover != null) data['cover'] = media.cover;
    if (media.banner != null) data['banner'] = media.banner;
    if (episode.season != null) data['season'] = episode.season;
    data['episodes'] = episodes;

    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

    if (episode.season != null) {
      await _writeMediaHeaderMetadata(
        mediaDirPath: p.dirname(mediaDirPath),
        media: media,
      );
    }
  }

  static Future<void> _writeMediaHeaderMetadata({
    required String mediaDirPath,
    required UnifiedMedia media,
  }) async {
    final dir = Directory(mediaDirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final file = File(p.join(mediaDirPath, _fileName));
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
    existingIds.addAll(media.externalIds.toMap());
    if (media.providerId != null && media.providerId!.isNotEmpty) {
      existingIds[media.providerId!] = media.id.toString();
    } else {
      existingIds['id'] = media.id.toString();
    }

    data['title'] = media.title.getPreferedTitle;
    data['ids'] = existingIds;
    if (media.detailsRef != null) data['origin'] = media.detailsRef!.encode();
    if (media.cover != null) data['cover'] = media.cover;
    if (media.banner != null) data['banner'] = media.banner;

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
    final hasSourceIdentity =
        media.sourceId != null && media.providerId != null;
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

  static Future<({String path, String? title, String? episodeId, String? sourceId})?> findVerifiedDownloadedUnit({
    required String rootPath,
    required UnifiedMedia media,
    required double number,
    required int? season,
    required Set<String> excludedPaths,
  }) async {
    final matches = <({String path, String? title, String? episodeId, String? sourceId})>[];
    await for (final base in _findMediaDirectories(rootPath, media)) {
      final dir = season == null
          ? base
          : Directory(p.join(base.path, DownloadFolders.seasonFolderName(season)!));
      final metadata = await readFolderMetadata(dir);
      if (metadata == null) continue;
      final sameOrigin = media.detailsRef != null &&
          metadata.origin == media.detailsRef;
      if (!sameOrigin && !verifiedMediaIdsMatch(
        media.type.id,
        media.externalIds.toMap(),
        MediaExternalIds.fromMap(metadata.ids).toMap(),
      )) continue;
      for (final item in metadata.episodesByFileName.values) {
        if (item.number != number ||
            p.basename(item.fileName) != item.fileName) continue;
        final path = p.join(dir.path, item.fileName);
        if (excludedPaths.any((excluded) =>
            p.equals(p.normalize(excluded), p.normalize(path)))) continue;
        final kind = await FileSystemEntity.type(path, followLinks: false);
        if (kind == FileSystemEntityType.file ||
            (!media.type.usesAnimeSources && kind == FileSystemEntityType.directory)) {
          matches.add((path: path, title: item.title, episodeId: item.episodeId, sourceId: item.sourceId));
        }
      }
    }
    return matches.length == 1 ? matches.single : null;
  }

  static Future<Set<double>> readDownloadedEpisodeNumbers({
    required String rootPath,
    required UnifiedMedia media,
  }) async {
    final result = <double>{};
    await for (final dir in _findMediaDirectories(rootPath, media)) {
      result.addAll(await _readEpisodeNumbers(dir));
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is Directory &&
            DownloadFolders.parseSeasonFolder(p.basename(entity.path)) !=
                null) {
          result.addAll(await _readEpisodeNumbers(entity));
        }
      }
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
          for (final entry in (decoded['episodes'] as Map).entries) {
            final fileName = entry.value is Map ? entry.value['fileName'] : null;
            if (fileName is String && fileName.endsWith('.sxnovel') &&
                !await File(p.join(dir.path, p.basename(fileName))).exists()) {
              continue;
            }
            final numVal = double.tryParse(entry.key.toString());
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
          !lower.endsWith('.cbz') &&
          !lower.endsWith('.sxnovel')) {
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
    int? season,
  }) async {
    await for (final dir in _findMediaDirectories(rootPath, media)) {
      final seasonFolder = DownloadFolders.seasonFolderName(season);
      if (seasonFolder != null) {
        final seasonDir = Directory(p.join(dir.path, seasonFolder));
        if (await seasonDir.exists()) {
          final found = await _findEpisodeInDirectory(seasonDir, episodeNumber);
          if (found != null) return found;
        }
      }
      final found = await _findEpisodeInDirectory(dir, episodeNumber);
      if (found != null) return found;
      if (seasonFolder == null) {
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is Directory &&
              DownloadFolders.parseSeasonFolder(p.basename(entity.path)) !=
                  null) {
            final nested = await _findEpisodeInDirectory(entity, episodeNumber);
            if (nested != null) return nested;
          }
        }
      }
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
      if (!lower.endsWith('.mp4') && !lower.endsWith('.mkv') &&
          !lower.endsWith('.sxnovel')) continue;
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
