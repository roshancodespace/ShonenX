import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/reader/domain/reader_document.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

export 'package:shonenx/features/reader/domain/reader_document.dart'
    show ChapterSegment;

class ReaderState {
  final ReaderMode mode;
  final AsyncValue<List<ChapterPage>> pages;
  final List<ChapterSegment> chapters;
  final int activeChapterIndex;
  final int currentPage;
  final int totalPages;
  final bool showOverlay;

  const ReaderState({
    required this.mode,
    this.pages = const AsyncValue.loading(),
    this.chapters = const [],
    this.activeChapterIndex = 0,
    this.currentPage = 0,
    this.totalPages = 0,
    this.showOverlay = false,
  });

  ChapterSegment? get activeChapter =>
      activeChapterIndex >= 0 && activeChapterIndex < chapters.length
      ? chapters[activeChapterIndex]
      : null;

  UnifiedEpisode? get activeEpisode =>
      activeChapter?.episode ??
      switch (mode) {
        ReaderModeOnline(:final episode) => episode,
        ReaderModeOffline(:final episode) => episode,
      };

  ReaderState copyWith({
    ReaderMode? mode,
    AsyncValue<List<ChapterPage>>? pages,
    List<ChapterSegment>? chapters,
    int? activeChapterIndex,
    int? currentPage,
    int? totalPages,
    bool? showOverlay,
  }) {
    return ReaderState(
      mode: mode ?? this.mode,
      pages: pages ?? this.pages,
      chapters: chapters ?? this.chapters,
      activeChapterIndex: activeChapterIndex ?? this.activeChapterIndex,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      showOverlay: showOverlay ?? this.showOverlay,
    );
  }
}

class ReaderNotifier extends Notifier<ReaderState> {
  late final ReaderMode arg;

  ReaderNotifier(this.arg);

  @override
  ReaderState build() {
    final startPage = switch (arg) {
      ReaderModeOnline(:final startPosition) ||
      ReaderModeOffline(:final startPosition) =>
        startPosition == -1 ? 0 : (startPosition > 0 ? startPosition - 1 : 0),
    };

    final buildRef = ref;
    _loadingChapterIds.clear();
    Future.microtask(() async {
      if (!buildRef.mounted) return;
      await _fetchPages(arg, buildRef);
    });

    return ReaderState(
      mode: arg,
      currentPage: startPage,
      totalPages: 0,
      showOverlay: false,
    );
  }

  static String formatChapterLabel(UnifiedEpisode ep) {
    final numStr = ep.number.toString().endsWith('.0')
        ? ep.number.toInt().toString()
        : ep.number.toString();
    return 'Ch. $numStr';
  }

  Future<void> _fetchPages(ReaderMode mode, Ref buildRef) async {
    state = state.copyWith(pages: const AsyncValue.loading());
    try {
      if (mode is ReaderModeOffline) {
        final pageList = await _loadOfflinePages(mode.filePath);
        if (!buildRef.mounted) return;
        if (pageList.isEmpty) {
          state = state.copyWith(
            pages: AsyncValue.error(
              Exception('No readable pages found in ${mode.filePath}.'),
              StackTrace.current,
            ),
          );
          return;
        }
        final startPage = mode.startPosition == -1
            ? pageList.length - 1
            : (mode.startPosition > 0 ? mode.startPosition - 1 : 0).clamp(
                0,
                pageList.length - 1,
              );
        final seg = ChapterSegment(
          episode: mode.episode,
          label: mode.chapterTitle ?? 'Offline',
          pages: pageList,
          isInitial: true,
        );
        state = state.copyWith(
          pages: AsyncValue.data(pageList),
          chapters: [seg],
          activeChapterIndex: 0,
          totalPages: pageList.length,
          currentPage: startPage,
        );
        _saveHistory(startPage, pageList.length, episode: mode.episode);
        return;
      }

      final online = mode as ReaderModeOnline;
      final source = buildRef.read(mangaSourceProvider(online.sourceInfo));
      final pageList = await source.getPages(online.episode.id);
      if (!buildRef.mounted) return;

      if (pageList.isEmpty) {
        state = state.copyWith(
          pages: AsyncValue.error(
            Exception('No pages found for this chapter.'),
            StackTrace.current,
          ),
        );
        return;
      }

      final startPage = online.startPosition == -1
          ? pageList.length - 1
          : (online.startPosition > 0 ? online.startPosition - 1 : 0).clamp(
              0,
              pageList.length - 1,
            );

      final seg = ChapterSegment(
        episode: online.episode,
        label: formatChapterLabel(online.episode),
        pages: pageList,
        isInitial: true,
      );

      state = state.copyWith(
        pages: AsyncValue.data(pageList),
        chapters: [seg],
        activeChapterIndex: 0,
        totalPages: pageList.length,
        currentPage: startPage,
      );

      _saveHistory(startPage, pageList.length, episode: online.episode);
    } catch (e, st) {
      if (!buildRef.mounted) return;
      state = state.copyWith(pages: AsyncValue.error(e, st));
    }
  }

  final Set<String> _loadingChapterIds = {};

  Future<bool> loadAdjacentChapter({
    required bool next,
    required UnifiedEpisode targetEpisode,
  }) async {
    final operationRef = ref;
    final online = arg;
    if (online is! ReaderModeOnline) return false;
    if (_loadingChapterIds.contains(targetEpisode.id)) return false;
    if (state.chapters.any((c) => c.episode?.id == targetEpisode.id)) {
      return true;
    }

    _loadingChapterIds.add(targetEpisode.id);
    final placeholder = ChapterSegment(
      episode: targetEpisode,
      label: formatChapterLabel(targetEpisode),
      isLoading: true,
    );

    final updatedList = [...state.chapters];
    var newActiveIndex = state.activeChapterIndex;
    if (next) {
      updatedList.add(placeholder);
    } else {
      updatedList.insert(0, placeholder);
      newActiveIndex += 1;
    }

    state = state.copyWith(
      chapters: updatedList,
      activeChapterIndex: newActiveIndex,
    );

    try {
      final source = ref.read(mangaSourceProvider(online.sourceInfo));
      final pageList = await source.getPages(targetEpisode.id);
      if (!operationRef.mounted) return false;

      final currentChapters = [...state.chapters];
      final idx = currentChapters.indexWhere(
        (c) => c.episode?.id == targetEpisode.id,
      );
      if (idx == -1) return false;

      if (pageList.isEmpty) {
        currentChapters[idx] = currentChapters[idx].copyWith(
          isLoading: false,
          error: 'No pages found for this chapter.',
        );
        state = state.copyWith(chapters: currentChapters);
        return false;
      }

      currentChapters[idx] = currentChapters[idx].copyWith(
        pages: pageList,
        isLoading: false,
        clearError: true,
      );

      final activeTotal = idx == state.activeChapterIndex
          ? pageList.length
          : state.totalPages;

      state = state.copyWith(
        chapters: currentChapters,
        totalPages: activeTotal,
      );
      return true;
    } catch (e) {
      if (!operationRef.mounted) return false;
      final currentChapters = [...state.chapters];
      final idx = currentChapters.indexWhere(
        (c) => c.episode?.id == targetEpisode.id,
      );
      if (idx != -1) {
        currentChapters[idx] = currentChapters[idx].copyWith(
          isLoading: false,
          error: e.toString(),
        );
        state = state.copyWith(chapters: currentChapters);
      }
      return false;
    } finally {
      if (operationRef.mounted) _loadingChapterIds.remove(targetEpisode.id);
    }
  }

  static bool _isImagePath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }

  static int naturalCompare(String a, String b) {
    // Compare digit-runs numerically and the rest alphabetically so "page2"
    // sorts before "page10".
    int segmentA = 0, segmentB = 0;
    while (segmentA < a.length && segmentB < b.length) {
      final aChar = a.codeUnitAt(segmentA);
      final bChar = b.codeUnitAt(segmentB);
      if (aChar < 48 || aChar > 57 || bChar < 48 || bChar > 57) {
        if (aChar != bChar) {
          return aChar - bChar;
        }
        segmentA++;
        segmentB++;
      } else {
        // Read the full digit run from each string.
        int aNum = 0;
        while (segmentA < a.length &&
            a.codeUnitAt(segmentA) >= 48 &&
            a.codeUnitAt(segmentA) <= 57) {
          aNum = aNum * 10 + (a.codeUnitAt(segmentA) - 48);
          segmentA++;
        }
        int bNum = 0;
        while (segmentB < b.length &&
            b.codeUnitAt(segmentB) >= 48 &&
            b.codeUnitAt(segmentB) <= 57) {
          bNum = bNum * 10 + (b.codeUnitAt(segmentB) - 48);
          segmentB++;
        }
        if (aNum != bNum) {
          return aNum - bNum;
        }
      }
    }
    // One string is a prefix of the other (or they're equal); length wins.
    return a.length - b.length;
  }

  static Future<List<ChapterPage>> _loadOfflinePages(String path) async {
    final type = FileSystemEntity.typeSync(path);
    if (type == FileSystemEntityType.directory) {
      final files =
          Directory(path)
              .listSync()
              .whereType<File>()
              .where((f) => _isImagePath(f.path))
              .toList()
            ..sort((a, b) => naturalCompare(p.basename(a.path), p.basename(b.path)));
      return files.map((f) => ChapterPage(url: f.path)).toList();
    }

    if (type == FileSystemEntityType.file &&
        path.toLowerCase().endsWith('.cbz')) {
      final entries = await Isolate.run(() {
        final bytes = File(path).readAsBytesSync();
        final archive = ZipDecoder().decodeBytes(bytes);
        final imageFiles =
            archive.where((e) => e.isFile && _isImagePath(e.name)).toList()
              ..sort((a, b) => naturalCompare(a.name, b.name));
        return imageFiles
            .map((e) => (name: e.name, data: Uint8List.fromList(e.content)))
            .toList();
      });
      return entries
          .map((e) => ChapterPage(url: e.name, bytes: e.data))
          .toList();
    }

    return const [];
  }

  void setPage(int page) {
    if (page < 0 || (state.totalPages > 0 && page >= state.totalPages)) return;
    if (state.currentPage == page) return;

    state = state.copyWith(currentPage: page);
    _saveHistory(page, state.totalPages, episode: state.activeEpisode);
  }

  void setChapterAndPage(int chapterIndex, int page) {
    if (chapterIndex < 0 || chapterIndex >= state.chapters.length) return;
    final chapter = state.chapters[chapterIndex];
    final total = chapter.pages.length;
    final clampedPage = total > 0 ? page.clamp(0, total - 1) : 0;

    if (state.activeChapterIndex == chapterIndex &&
        state.currentPage == clampedPage) {
      return;
    }

    state = state.copyWith(
      activeChapterIndex: chapterIndex,
      currentPage: clampedPage,
      totalPages: total,
      pages: chapter.pages.isNotEmpty
          ? AsyncValue.data(chapter.pages)
          : state.pages,
    );
    _saveHistory(clampedPage, total, episode: chapter.episode);
  }

  void toggleOverlay() {
    state = state.copyWith(showOverlay: !state.showOverlay);
  }

  void setOverlay(bool show) {
    state = state.copyWith(showOverlay: show);
  }

  void retry() {
    _fetchPages(arg, ref);
  }

  void _saveHistory(int pageIndex, int total, {UnifiedEpisode? episode}) {
    final mode = arg;
    final UnifiedMedia? media;
    final UnifiedEpisode? ep;
    final String? sourceId;
    final String? sourceName;

    switch (mode) {
      case ReaderModeOnline():
        media = mode.media;
        ep = episode ?? mode.episode;
        sourceId = mode.sourceInfo.id;
        sourceName = mode.sourceInfo.name;
      case ReaderModeOffline():
        media = mode.media;
        ep = episode ?? mode.episode;
        sourceId = mode.sourceId;
        sourceName = null;
    }

    if (media == null || ep == null) return;
    if (total == 0) return;
    if (ref.read(securityPrefsProvider).incognitoMode) return;
    final savedPageNumber = pageIndex + 1;

    final entry = HistoryEntry()
      ..mediaType = media.type.id
      ..itemNumber = ep.number
      ..mediaId = media.storageKey
      ..mediaIdMal = media.idMal
      ..originJson = media.detailsRef?.encode()
      ..externalIds = media.externalIds
      ..mediaTitle = media.title.getPreferedTitle
      ..cover = media.cover
      ..banner = media.banner
      ..progress = savedPageNumber
      ..total = total
      ..sourceId = sourceId
      ..sourceName = sourceName
      ..providerId = media.providerId != media.id ? media.providerId : null
      ..season = ep.season
      ..scanlator = ep.scanlator
      ..itemId = ep.id
      ..lastUpdated = DateTime.now();

    ref.read(historyRepositoryProvider).saveProgress(entry);
    ref
        .read(syncEngineProvider)
        .processReading(
          media: media,
          chapterNumber: ep.number,
          positionPage: savedPageNumber,
          totalPages: total,
        );
  }
}

final readerProvider = NotifierProvider.autoDispose
    .family<ReaderNotifier, ReaderState, ReaderMode>(
      ReaderNotifier.new,
      name: 'readerProvider',
    );
