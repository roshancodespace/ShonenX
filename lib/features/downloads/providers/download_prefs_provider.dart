import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

enum FileNameFormat {
  titleAndEpisode,
  episodeOnly;

  String get displayName {
    switch (this) {
      case FileNameFormat.titleAndEpisode:
        return 'Title - Episode';
      case FileNameFormat.episodeOnly:
        return 'Episode Only';
    }
  }

  factory FileNameFormat.fromString(String? value) {
    return FileNameFormat.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FileNameFormat.titleAndEpisode,
    );
  }
}

enum RemuxerPreference {
  builtin,
  ffmpeg;

  String get displayName {
    switch (this) {
      case RemuxerPreference.builtin:
        return 'Built-in (Recommended)';
      case RemuxerPreference.ffmpeg:
        return 'FFmpeg (External)';
    }
  }

  factory RemuxerPreference.fromString(String? value) {
    return RemuxerPreference.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RemuxerPreference.builtin,
    );
  }
}

enum MangaDownloadFormat {
  folder,
  cbz;

  String get displayName {
    switch (this) {
      case MangaDownloadFormat.folder:
        return 'Image Folder (Pages)';
      case MangaDownloadFormat.cbz:
        return 'CBZ Archive (.cbz)';
    }
  }

  factory MangaDownloadFormat.fromString(String? value) {
    return MangaDownloadFormat.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MangaDownloadFormat.folder,
    );
  }
}

enum OfflinePlaybackMode {
  ask('Always Ask'),
  preferLocal('Prefer Downloaded'),
  preferStream('Prefer Streaming');

  final String displayName;
  const OfflinePlaybackMode(this.displayName);

  factory OfflinePlaybackMode.fromString(String? value) {
    return OfflinePlaybackMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => OfflinePlaybackMode.ask,
    );
  }
}

class DownloadPrefs {
  final String downloadPath;
  final String fileNameTemplate;
  final bool useOneDM;
  final bool wifiOnly;
  final int concurrentDownloads;
  final int concurrentSegments;
  final RemuxerPreference remuxerPreference;
  final MangaDownloadFormat mangaFormat;
  final int concurrentMangaPages;
  final OfflinePlaybackMode offlinePlaybackMode;

  const DownloadPrefs({
    required this.downloadPath,
    this.fileNameTemplate = '{number}',
    this.useOneDM = false,
    this.wifiOnly = true,
    this.concurrentDownloads = 2,
    this.concurrentSegments = 4,
    this.remuxerPreference = RemuxerPreference.builtin,
    this.mangaFormat = MangaDownloadFormat.folder,
    this.concurrentMangaPages = 4,
    this.offlinePlaybackMode = OfflinePlaybackMode.ask,
  });

  /// Returns the base directory for the given media type (e.g. Anime, Manga, Movie).
  String mediaRootPath({String? mediaType, bool isManga = false}) {
    final sub = mediaType ?? (isManga ? 'Manga' : 'Anime');
    return '$downloadPath/$sub';
  }

  /// Formats a download filename using [fileNameTemplate].
  String formatFileName({required String title, required String number}) {
    return fileNameTemplate
        .replaceAll('{title}', title)
        .replaceAll('{number}', number)
        .trim();
  }

  DownloadPrefs copyWith({
    String? downloadPath,
    String? fileNameTemplate,
    bool? useOneDM,
    bool? wifiOnly,
    int? concurrentDownloads,
    int? concurrentSegments,
    RemuxerPreference? remuxerPreference,
    MangaDownloadFormat? mangaFormat,
    int? concurrentMangaPages,
    OfflinePlaybackMode? offlinePlaybackMode,
  }) {
    return DownloadPrefs(
      downloadPath: downloadPath ?? this.downloadPath,
      fileNameTemplate: fileNameTemplate ?? this.fileNameTemplate,
      useOneDM: useOneDM ?? this.useOneDM,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      concurrentDownloads: concurrentDownloads ?? this.concurrentDownloads,
      concurrentSegments: concurrentSegments ?? this.concurrentSegments,
      remuxerPreference: remuxerPreference ?? this.remuxerPreference,
      mangaFormat: mangaFormat ?? this.mangaFormat,
      concurrentMangaPages: concurrentMangaPages ?? this.concurrentMangaPages,
      offlinePlaybackMode: offlinePlaybackMode ?? this.offlinePlaybackMode,
    );
  }

  factory DownloadPrefs.fromMap(Map<String, dynamic> map, String defaultPath) {
    return DownloadPrefs(
      downloadPath: map['downloadPath'] ?? defaultPath,
      fileNameTemplate:
          map['fileNameTemplate'] as String? ??
          (map['fileNameFormat'] == 'titleAndEpisode'
              ? '{title} - {number}'
              : '{number}'),
      useOneDM: map['useOneDM'] ?? false,
      wifiOnly: map['wifiOnly'] ?? true,
      concurrentDownloads: map['concurrentDownloads'] ?? 2,
      concurrentSegments: map['concurrentSegments'] ?? 4,
      remuxerPreference: RemuxerPreference.fromString(map['remuxerPreference']),
      mangaFormat: MangaDownloadFormat.fromString(map['mangaFormat']),
      concurrentMangaPages: map['concurrentMangaPages'] ?? 4,
      offlinePlaybackMode: OfflinePlaybackMode.fromString(
        map['offlinePlaybackMode'],
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'downloadPath': downloadPath,
      'fileNameTemplate': fileNameTemplate,
      'useOneDM': useOneDM,
      'wifiOnly': wifiOnly,
      'concurrentDownloads': concurrentDownloads,
      'concurrentSegments': concurrentSegments,
      'remuxerPreference': remuxerPreference.name,
      'mangaFormat': mangaFormat.name,
      'concurrentMangaPages': concurrentMangaPages,
      'offlinePlaybackMode': offlinePlaybackMode.name,
    };
  }
}

class DownloadPrefsNotifier extends AsyncNotifier<DownloadPrefs> {
  static const _key = 'download_prefs';

  @override
  Future<DownloadPrefs> build() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final jsonStr = prefs.getString(_key);

    final defaultPath = await _resolveDefaultDownloadPath();

    if (jsonStr != null) {
      return DownloadPrefs.fromMap(jsonDecode(jsonStr), defaultPath);
    }

    return DownloadPrefs(
      downloadPath: defaultPath,
      fileNameTemplate: '{number}',
      useOneDM: false,
      wifiOnly: true,
      concurrentDownloads: 2,
      concurrentSegments: 4,
      remuxerPreference: RemuxerPreference.builtin,
    );
  }

  Future<void> setDownloadPath(String path) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(downloadPath: path));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setFileNameTemplate(String template) async {
    final normalized = template.trim().isEmpty ? '{number}' : template.trim();
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(fileNameTemplate: normalized));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setUseOneDM(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(useOneDM: value));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setWifiOnly(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(wifiOnly: value));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setOfflinePlaybackMode(OfflinePlaybackMode mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(offlinePlaybackMode: mode));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setConcurrentDownloads(int value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(concurrentDownloads: value));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setConcurrentSegments(int value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(concurrentSegments: value));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setRemuxerPreference(RemuxerPreference value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(remuxerPreference: value));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setMangaFormat(MangaDownloadFormat value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(state.value!.copyWith(mangaFormat: value));
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<void> setConcurrentMangaPages(int value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = AsyncData(
      state.value!.copyWith(concurrentMangaPages: value.clamp(1, 8)),
    );
    await prefs.setString(_key, jsonEncode(state.value!.toMap()));
  }

  Future<String> _resolveDefaultDownloadPath() async {
    if (Platform.isAndroid) {
      final extDir = await getExternalStorageDirectory();
      return extDir != null
          ? '${extDir.path}/ShonenX'
          : '/storage/emulated/0/ShonenX';
    }
    if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      final docsDir =
          Platform.environment['XDG_DOCUMENTS_DIR'] ??
          (home != null ? '$home/Documents' : null);
      if (docsDir != null && docsDir.isNotEmpty) {
        return '$docsDir/ShonenX/Downloads';
      }
    }
    final docDir = await getApplicationDocumentsDirectory();
    return '${docDir.path}/ShonenX/Downloads';
  }

  Future<String> getDefaultDownloadPath() async {
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Download/ShonenX';
    }
    return _resolveDefaultDownloadPath();
  }

  Future<int> resetAndMigrateStorage({required bool moveFiles}) async {
    final newPath = await getDefaultDownloadPath();
    return migrateStorageToPath(newPath, moveFiles: moveFiles);
  }

  Future<int> migrateStorageToPath(
    String newPath, {
    required bool moveFiles,
  }) async {
    final oldPath = state.value?.downloadPath;
    int movedCount = 0;

    if (moveFiles && oldPath != null && oldPath != newPath) {
      try {
        final oldDir = Directory(oldPath);
        if (await oldDir.exists()) {
          final newDir = Directory(newPath);
          if (!await newDir.exists()) {
            await newDir.create(recursive: true);
          }

          final entities = await oldDir.list(recursive: true).toList();
          for (final entity in entities) {
            if (entity is File &&
                (entity.path.endsWith('.mp4') || entity.path.endsWith('.ts'))) {
              final relPath = entity.path.substring(oldPath.length);
              final targetFilePath = '$newPath$relPath';
              final lastSlash = targetFilePath.lastIndexOf('/');
              if (lastSlash != -1) {
                final targetFileDir = Directory(
                  targetFilePath.substring(0, lastSlash),
                );
                if (!await targetFileDir.exists()) {
                  await targetFileDir.create(recursive: true);
                }
              }
              try {
                await entity.rename(targetFilePath);
                movedCount++;
              } catch (_) {
                try {
                  await entity.copy(targetFilePath);
                  await entity.delete();
                  movedCount++;
                } catch (_) {}
              }
            }
          }
        }
      } catch (_) {
        // Ignore file listing or permission errors to ensure path is always updated below
      }
    }

    await setDownloadPath(newPath);
    return movedCount;
  }

  Future<List<File>> getMigratableFiles() async {
    final oldPath = state.value?.downloadPath;
    if (oldPath == null) return [];
    final oldDir = Directory(oldPath);
    if (!await oldDir.exists()) return [];

    final files = <File>[];
    try {
      final entities = await oldDir.list(recursive: true).toList();
      for (final entity in entities) {
        if (entity is File) {
          final pathLower = entity.path.toLowerCase();
          if (pathLower.contains('/node_modules/') ||
              pathLower.contains('/.pnpm/') ||
              pathLower.contains('/.git/') ||
              pathLower.contains('/.local/') ||
              pathLower.contains('/.cache/') ||
              pathLower.contains('/.pub-cache/') ||
              pathLower.contains('/.zsh-cache')) {
            continue;
          }
          if (pathLower.endsWith('.mp4') ||
              pathLower.endsWith('.mkv') ||
              pathLower.endsWith('.cbz') ||
              pathLower.endsWith('.jpg') ||
              pathLower.endsWith('.jpeg') ||
              pathLower.endsWith('.png') ||
              pathLower.endsWith('.webp')) {
            files.add(entity);
          }
        }
      }
    } catch (_) {}
    return files;
  }

  Future<int> migrateSelectedFiles(
    String newPath,
    List<File> filesToMove,
  ) async {
    final oldPath = state.value?.downloadPath ?? '';
    int movedCount = 0;

    final newDir = Directory(newPath);
    if (!await newDir.exists()) {
      await newDir.create(recursive: true);
    }

    for (final entity in filesToMove) {
      if (await entity.exists()) {
        String relPath = '';
        if (oldPath.isNotEmpty && entity.path.startsWith(oldPath)) {
          relPath = entity.path.substring(oldPath.length);
        } else {
          relPath = '/${entity.uri.pathSegments.last}';
        }
        if (!relPath.startsWith('/')) relPath = '/$relPath';

        final targetFilePath = '$newPath$relPath';
        final lastSlash = targetFilePath.lastIndexOf('/');
        if (lastSlash != -1) {
          final targetFileDir = Directory(
            targetFilePath.substring(0, lastSlash),
          );
          if (!await targetFileDir.exists()) {
            await targetFileDir.create(recursive: true);
          }
        }
        try {
          await entity.rename(targetFilePath);
          movedCount++;
        } catch (_) {
          try {
            await entity.copy(targetFilePath);
            await entity.delete();
            movedCount++;
          } catch (_) {}
        }
      }
    }

    await setDownloadPath(newPath);
    return movedCount;
  }
}

final downloadPrefsProvider =
    AsyncNotifierProvider.autoDispose<DownloadPrefsNotifier, DownloadPrefs>(
      DownloadPrefsNotifier.new,
    );
