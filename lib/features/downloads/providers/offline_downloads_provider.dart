import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/downloads/services/novel_download_store.dart';
import 'package:shonenx/shared/models/unified_media.dart';

enum OfflineMediaType {
  anime(MediaType.ANIME),
  manga(MediaType.MANGA),
  novel(MediaType.NOVEL);

  const OfflineMediaType(this.defaultType);

  final MediaType defaultType;
  bool get isReading => this != OfflineMediaType.anime;
}

sealed class OfflineItem {
  const OfflineItem(this.name, this.mediaType, this.entity, {this.folderType});

  final String name;
  final OfflineMediaType mediaType;
  final FileSystemEntity entity;
  final MediaType? folderType;

  String get displayTitle => name;
}

class OfflineFile extends OfflineItem {
  const OfflineFile(
    super.name,
    super.mediaType,
    super.entity,
    this.sizeBytes, {
    this.parentTitle,
    this.season,
    this.episodeNumber,
    this.episodeTitle,
    this.downloadedAt,
    super.folderType,
  });

  final int sizeBytes;
  final String? parentTitle;
  final int? season;
  final double? episodeNumber;
  final String? episodeTitle;
  final DateTime? downloadedAt;

  @override
  String get displayTitle =>
      (episodeTitle != null && episodeTitle!.isNotEmpty) ? episodeTitle! : name;

  File? get file => switch (entity) {
    final File file => file,
    _ => null,
  };
}

class OfflineFolder extends OfflineItem {
  OfflineFolder(
    super.name,
    super.mediaType,
    Directory super.entity,
    this.files, {
    this.title,
    this.cover,
    this.banner,
    this.ids = const {},
    super.folderType,
  }) : totalSizeBytes = files.fold(0, (sum, file) => sum + file.sizeBytes);

  final List<OfflineFile> files;
  final int totalSizeBytes;
  final String? title;
  final String? cover;
  final String? banner;
  final Map<String, String> ids;

  @override
  String get displayTitle => (title != null && title!.isNotEmpty) ? title! : name;
  bool get hasMetadata =>
      title != null || cover != null || banner != null || ids.isNotEmpty;
}

typedef OfflineDownloads = ({
  String rootPath,
  List<OfflineItem> items,
  List<({FileSystemEntity entity, OfflineMediaType mediaType})> legacyItems,
});

final offlineDownloadsProvider = FutureProvider.autoDispose<OfflineDownloads>((
  ref,
) async {
  final repository = ref.watch(downloadRepositoryProvider);
  final rootPath = await ref.watch(
    downloadPrefsProvider.selectAsync((prefs) => prefs.downloadPath),
  );
  final root = Directory(rootPath);
  final items = <OfflineItem>[];
  final legacyItems =
      <({FileSystemEntity entity, OfflineMediaType mediaType})>[];

  if (await root.exists()) {
    final unfinished = await repository.getUnfinishedTasks();
    final unfinishedPaths = {
      for (final task in unfinished)
        if (task.savePath.isNotEmpty) p.normalize(p.absolute(task.savePath)),
    };
    await for (final entity in _visibleEntries(root, unfinishedPaths)) {
      final type = DownloadFolders.typeForFolder(p.basename(entity.path));
      if (entity is Directory && type != null) {
        await for (final entry in _visibleEntries(entity, unfinishedPaths)) {
          items.addAll(
            await _readEntry(entry, unfinishedPaths, folderType: type),
          );
        }
        continue;
      }

      final entries = await _readEntry(entity, unfinishedPaths);
      if (entries.isEmpty) continue;
      items.addAll(entries);
      legacyItems.add((
        entity: entity,
        mediaType:
            entries.any((item) => item.mediaType == OfflineMediaType.anime)
            ? OfflineMediaType.anime
            : entries.any((item) => item.mediaType == OfflineMediaType.manga)
                ? OfflineMediaType.manga
                : OfflineMediaType.novel,
      ));
    }
  }

  items.sort((a, b) {
    if (a is OfflineFolder && b is OfflineFile) return -1;
    if (a is OfflineFile && b is OfflineFolder) return 1;
    final byName = a.displayTitle.toLowerCase().compareTo(
      b.displayTitle.toLowerCase(),
    );
    return byName != 0 ? byName : a.entity.path.compareTo(b.entity.path);
  });
  return (rootPath: rootPath, items: items, legacyItems: legacyItems);
});

const _videoExtensions = {'.mp4', '.mkv', '.ts'};
const _imageExtensions = {'.jpg', '.jpeg', '.png', '.webp', '.gif'};

String _extension(FileSystemEntity entity) =>
    p.extension(entity.path).toLowerCase();

Stream<FileSystemEntity> _visibleEntries(
  Directory directory,
  Set<String> unfinishedPaths,
) => directory.list(followLinks: false).where((entry) {
  final name = p.basename(entry.path).toLowerCase();
  return entry is! Link &&
      !name.startsWith('.') &&
      !name.endsWith('.tmp') &&
      !name.endsWith('.temp.ts') &&
      !unfinishedPaths.contains(p.normalize(p.absolute(entry.path)));
});

Future<List<OfflineItem>> _readEntry(
  FileSystemEntity entity,
  Set<String> unfinishedPaths, {
  MediaType? folderType,
}) async {
  try {
    if (entity is File) {
      final item = await _readFile(entity, folderType: folderType);
      return [if (item != null) item];
    }
    if (entity is! Directory) return [];

    final children = await _visibleEntries(entity, unfinishedPaths).toList();
    final name = p.basename(entity.path);
    final images = children.whereType<File>().where(
      (file) => _imageExtensions.contains(_extension(file)),
    );
    if (images.isNotEmpty) {
      return [await _readChapter(entity, images, folderType: folderType)];
    }

    var folderMeta = await DownloadMetadataStore.readFolderMetadata(entity);
    var folderDisplayName = folderMeta?.title ?? name;
    final episodesByFileName = folderMeta?.episodesByFileName ?? const {};

    final anime = <OfflineFile>[];
    final manga = <OfflineFile>[];
    final novel = <OfflineFile>[];
    final groups = {
      OfflineMediaType.anime: anime,
      OfflineMediaType.manga: manga,
      OfflineMediaType.novel: novel,
    };

    Future<OfflineFile?> readChildEntity(
      FileSystemEntity target, {
      required Map<String, EpisodeMetadata> metaMap,
      int? season,
    }) async {
      final epMeta = metaMap[p.basename(target.path)];
      if (target is Directory) {
        final pages = await _visibleEntries(target, unfinishedPaths)
            .where(
              (entry) =>
                  entry is File && _imageExtensions.contains(_extension(entry)),
            )
            .cast<File>()
            .toList();
        return pages.isEmpty
            ? null
            : await _readChapter(
                target,
                pages,
                parentTitle: folderDisplayName,
                folderType: folderType,
                season: season,
                episodeNumber: epMeta?.number,
                episodeTitle: epMeta?.title,
                downloadedAt: epMeta?.downloadedAt,
              );
      }
      if (target is File) {
        return await _readFile(
          target,
          parentTitle: folderDisplayName,
          folderType: folderType,
          season: season,
          episodeNumber: epMeta?.number,
          episodeTitle: epMeta?.title,
          downloadedAt: epMeta?.downloadedAt,
        );
      }
      return null;
    }

    for (final child in children) {
      try {
        if (child is Directory) {
          final seasonNum = DownloadFolders.parseSeasonFolder(
            p.basename(child.path),
          );
          if (seasonNum != null) {
            final seasonMeta = await DownloadMetadataStore.readFolderMetadata(
              child,
            );
            if (folderMeta == null && seasonMeta != null) {
              folderMeta = seasonMeta;
              folderDisplayName = seasonMeta.title ?? name;
            }
            final seasonEpisodes =
                seasonMeta?.episodesByFileName ?? const <String, EpisodeMetadata>{};
            await for (final grandChild in _visibleEntries(
              child,
              unfinishedPaths,
            )) {
              try {
                final item = await readChildEntity(
                  grandChild,
                  metaMap: seasonEpisodes,
                  season: seasonNum,
                );
                if (item == null) continue;
                groups[item.mediaType]!.add(
                  item,
                );
              } on PathNotFoundException {
                continue;
              }
            }
            continue;
          }
        }
        final item = await readChildEntity(child, metaMap: episodesByFileName);
        if (item == null) continue;
        groups[item.mediaType]!.add(item);
      } on PathNotFoundException {
        continue;
      }
    }

int naturalCompare(String a, String b) {
  final reg = RegExp(r'(\d+|\D+)');
  final aParts = reg.allMatches(a).map((m) => m.group(0)!).toList();
  final bParts = reg.allMatches(b).map((m) => m.group(0)!).toList();
  final len = aParts.length < bParts.length ? aParts.length : bParts.length;
  for (var i = 0; i < len; i++) {
    final ap = aParts[i];
    final bp = bParts[i];
    final an = int.tryParse(ap);
    final bn = int.tryParse(bp);
    final cmp = (an != null && bn != null) ? an.compareTo(bn) : ap.compareTo(bp);
    if (cmp != 0) return cmp;
  }
  return aParts.length.compareTo(bParts.length);
}

    for (final files in groups.values) {
      files.sort((a, b) {
        final aSeason = a.season ?? -1;
        final bSeason = b.season ?? -1;
        if (aSeason != bSeason) return aSeason.compareTo(bSeason);
        final aNum = a.episodeNumber;
        final bNum = b.episodeNumber;
        if (aNum != null && bNum != null && aNum != bNum) {
          return aNum.compareTo(bNum);
        }
        return naturalCompare(a.name, b.name);
      });
    }
    return [
      for (final entry in groups.entries)
        if (entry.value.isNotEmpty)
          OfflineFolder(
            name,
            entry.key,
            entity,
            entry.value,
            title: folderMeta?.title,
            cover: folderMeta?.cover,
            banner: folderMeta?.banner,
            ids: folderMeta?.ids ?? const {},
            folderType: folderType,
          ),
    ];
  } on PathNotFoundException {
    return [];
  }
}

Future<OfflineFile?> _readFile(
  File file, {
  String? parentTitle,
  MediaType? folderType,
  int? season,
  double? episodeNumber,
  String? episodeTitle,
  DateTime? downloadedAt,
}) async {
  final extension = _extension(file);
  final mediaType = switch (extension) {
    '.cbz' => OfflineMediaType.manga,
    NovelDownloadStore.extension => OfflineMediaType.novel,
    _ when _videoExtensions.contains(extension) => OfflineMediaType.anime,
    _ => null,
  };
  if (mediaType == null) return null;

  return OfflineFile(
    p.basenameWithoutExtension(file.path),
    mediaType,
    file,
    await file.length(),
    parentTitle: parentTitle,
    season: season,
    episodeNumber: episodeNumber,
    episodeTitle: episodeTitle,
    downloadedAt: downloadedAt,
    folderType: folderType,
  );
}

Future<OfflineFile> _readChapter(
  Directory directory,
  Iterable<File> images, {
  String? parentTitle,
  MediaType? folderType,
  int? season,
  double? episodeNumber,
  String? episodeTitle,
  DateTime? downloadedAt,
}) async {
  var size = 0;
  for (final file in images) {
    size += await file.length();
  }
  return OfflineFile(
    p.basename(directory.path),
    OfflineMediaType.manga,
    directory,
    size,
    parentTitle: parentTitle,
    season: season,
    episodeNumber: episodeNumber,
    episodeTitle: episodeTitle,
    downloadedAt: downloadedAt,
    folderType: folderType,
  );
}
