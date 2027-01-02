import 'package:shonenx/features/downloads/utils/download_transfer_progress.dart';

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/core/network/network_config.dart';
import 'package:shonenx/core/network/session_manager.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/core/utils/http_x.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/core/services/one_dm_service.dart';
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/features/downloads/utils/download_url_helper.dart';
import 'package:shonenx/core/network/stream_server/stream_server.dart';
import 'package:shonenx/core/network/stream_server/hls/hls_stream.dart';

import 'package:byte_me/byte_me.dart' as bm;

export 'package:shonenx/features/downloads/domain/download_repository.dart'
    show downloadRepositoryProvider;

final downloadTasksProvider = StreamProvider.autoDispose<List<DownloadTask>>((
  ref,
) {
  return ref.watch(downloadRepositoryProvider).watchAllTasks();
});

final downloadManagerProvider =
    AsyncNotifierProvider<DownloadManagerNotifier, DownloadManagerNotifier>(
      DownloadManagerNotifier.new,
    );

class DownloadManagerNotifier extends AsyncNotifier<DownloadManagerNotifier> {
  static final _log = AppLogger.scope('DownloadManager');
  late bm.ByteMe _manager;
  final Set<String> _trackedJobs = {};
  final Map<int, int> _lastNotifiedPct = {};
  final Map<int, DateTime> _lastDbWriteTime = {};
  final Map<int, StreamSubscription> _statusSubs = {};
  final Map<int, StreamSubscription> _progressSubs = {};
  final Set<int> _cancelledMangaTasks = {};
  final List<int> _mangaQueue = [];
  final Map<int, ({SourceInfo sourceInfo, String chapterId})>
  _pendingMangaMeta = {};
  int _activeMangaDownloads = 0;

  DownloadRepository get repo => ref.read(downloadRepositoryProvider);

  @override
  Future<DownloadManagerNotifier> build() async {
    final buildRef = ref;
    final repository = repo;
    final prefs = await buildRef.read(downloadPrefsProvider.future);
    if (!buildRef.mounted) return this;

    final manager = bm.ByteMe(
      maxConcurrentDownloads: prefs.concurrentDownloads,
    );
    _manager = manager;
    buildRef.onDispose(() {
      for (final subscription in [
        ..._statusSubs.values,
        ..._progressSubs.values,
      ]) {
        unawaited(subscription.cancel());
      }
      _statusSubs.clear();
      _progressSubs.clear();
      for (final jobId in _trackedJobs) {
        manager.pause(jobId);
      }
      _trackedJobs.clear();
      _lastNotifiedPct.clear();
      _lastDbWriteTime.clear();
      _mangaQueue.clear();
      _pendingMangaMeta.clear();
      _cancelledMangaTasks.clear();
      _activeMangaDownloads = 0;
      manager.dispose();
    });

    final unfinished = await repository.getUnfinishedTasks();
    for (final t in unfinished) {
      if (!buildRef.mounted) return this;
      if (t.status == DownloadStatus.downloading) {
        t.status = DownloadStatus.pending;
        await repository.putTask(t);
      }

      if (buildRef.mounted && t.status == DownloadStatus.pending) {
        unawaited(
          _startDownload(t).catchError((Object error, StackTrace stack) {
            _log.w('Could not resume download ${t.id}', error, stack);
          }),
        );
      }
    }
    return this;
  }

  /// Queues and starts downloading a manga chapter.
  Future<void> enqueueMangaChapter({
    required UnifiedMedia media,
    required UnifiedEpisode chapter,
    required SourceInfo sourceInfo,
  }) async {
    final operationRef = ref;
    await future;
    if (!operationRef.mounted) return;
    final repository = repo;
    final prefs = await operationRef.read(downloadPrefsProvider.future);
    final mangaTitle = DownloadFolders.sanitizeName(
      media.title.getPreferedTitle,
    );
    final chNum = chapter.number.toString().endsWith('.0')
        ? chapter.number.toInt().toString()
        : chapter.number.toString();

    final baseName = prefs.formatFileName(
      title: mangaTitle,
      number: 'Chapter $chNum',
    );
    final safeBaseName = DownloadFolders.sanitizeName(baseName);

    final targetDir = DownloadFolders.mediaPath(
      prefs.downloadPath,
      media,
      season: chapter.season,
    );
    await Directory(targetDir).create(recursive: true);

    final isCbz = prefs.mangaFormat == MangaDownloadFormat.cbz;
    final savePath = isCbz
        ? p.join(targetDir, '$safeBaseName.cbz')
        : p.join(targetDir, safeBaseName);
    final fileName = isCbz ? '$safeBaseName.cbz' : safeBaseName;

    final taskKey = 'manga://${sourceInfo.id}/${media.id}/${chapter.id}';
    if (!operationRef.mounted) return;
    final existing = await repository.getTaskByUrl(taskKey);
    if (!operationRef.mounted) return;
    final task = existing ?? DownloadTask()
      ..url = taskKey;

    task
      ..isManga = true
      ..mediaId = media.id.toString()
      ..mediaTitle = media.title.getPreferedTitle
      ..episodeNumber = chapter.number.toDouble()
      ..chapterTitle = chapter.title ?? 'Chapter $chNum'
      ..sourceId = sourceInfo.id
      ..mangaFormat = prefs.mangaFormat.name
      ..savePath = savePath
      ..fileName = fileName
      ..status = DownloadStatus.pending
      ..progress = 0.0
      ..downloadedBytes = 0
      ..totalBytes = 0
      ..errorReason = null;

    await DownloadMetadataStore.writeEpisodeMetadata(
      mediaDirPath: targetDir,
      media: media,
      episode: chapter,
      fileName: fileName,
    );
    if (!operationRef.mounted) return;
    await repository.putTask(task);
    if (!operationRef.mounted) return;
    operationRef.invalidate(downloadedDiskEpisodesProvider(media));
    _enqueueMangaTask(task, sourceInfo: sourceInfo, chapterId: chapter.id);
  }

  void _enqueueMangaTask(
    DownloadTask task, {
    SourceInfo? sourceInfo,
    String? chapterId,
  }) {
    if (sourceInfo != null && chapterId != null) {
      _pendingMangaMeta[task.id] = (
        sourceInfo: sourceInfo,
        chapterId: chapterId,
      );
    }
    if (_mangaQueue.contains(task.id)) return;
    _mangaQueue.add(task.id);
    _pumpMangaQueue();
  }

  Future<void> _pumpMangaQueue() async {
    final operationRef = ref;
    if (!operationRef.mounted) return;
    final repository = repo;
    final prefs = await operationRef.read(downloadPrefsProvider.future);
    final maxConcurrent = prefs.concurrentDownloads.clamp(1, 5);

    while (operationRef.mounted &&
        _activeMangaDownloads < maxConcurrent &&
        _mangaQueue.isNotEmpty) {
      final nextId = _mangaQueue.removeAt(0);
      final meta = _pendingMangaMeta.remove(nextId);
      final task = await repository.getTaskById(nextId);
      if (!operationRef.mounted) return;
      if (task == null ||
          task.status == DownloadStatus.paused ||
          task.status == DownloadStatus.canceled) {
        continue;
      }
      _activeMangaDownloads++;
      unawaited(
        _startMangaDownload(
          task,
          sourceInfo: meta?.sourceInfo,
          chapterId: meta?.chapterId,
        ).whenComplete(() {
          if (!operationRef.mounted) return;
          _activeMangaDownloads = (_activeMangaDownloads - 1).clamp(0, 999);
          _pumpMangaQueue();
        }),
      );
    }
  }

  Future<void> _startMangaDownload(
    DownloadTask task, {
    SourceInfo? sourceInfo,
    String? chapterId,
  }) async {
    final operationRef = ref;
    final repository = repo;
    final prefs = await operationRef.read(downloadPrefsProvider.future);
    if (!operationRef.mounted) return;
    final notif = NotificationService.instance;
    final dbTaskId = task.id;
    _cancelledMangaTasks.remove(dbTaskId);
    bool isStopped() =>
        !operationRef.mounted || _cancelledMangaTasks.contains(dbTaskId);

    try {
      task.status = DownloadStatus.downloading;
      task.errorReason = null;
      await repository.putTask(task);
      if (isStopped()) return;

      var pageUrls = List<String>.from(task.pageUrls);
      final headers = Map<String, String>.from(task.headersMap);

      if (pageUrls.isEmpty) {
        final effectiveSource =
            sourceInfo ??
            SourceInfo(
              id: task.sourceId,
              name: task.sourceId,
              type: SourceType.extension,
              mediaType: MediaType.MANGA,
            );
        final prefix = 'manga://${task.sourceId}/${task.mediaId}/';
        final effectiveChapterId =
            chapterId ??
            (task.url.startsWith(prefix)
                ? task.url.substring(prefix.length)
                : task.url.split('/').last);
        final pages = await operationRef
            .read(mangaSourceProvider(effectiveSource))
            .getPages(effectiveChapterId);
        if (isStopped()) return;
        if (pages.isEmpty) {
          throw Exception('No pages found for chapter.');
        }
        pageUrls = pages.map((e) => e.url).toList();
        for (final page in pages) {
          if (page.headers != null) {
            headers.addAll(page.headers!);
          }
        }
        task.pageUrls = pageUrls;
        task.headersMap = headers;
        await repository.putTask(task);
      }

      final isCbz = task.mangaFormat == MangaDownloadFormat.cbz.name;
      final workDir = Directory(isCbz ? '${task.savePath}.tmp' : task.savePath);
      if (!await workDir.exists()) {
        await workDir.create(recursive: true);
      }

      final totalPages = pageUrls.length;
      int completedPages = 0;
      int totalBytes = 0;
      final concurrency = prefs.concurrentMangaPages.clamp(1, 8);
      int nextIndex = 0;
      final sw = Stopwatch()..start();
      DateTime lastDbWrite = DateTime.fromMillisecondsSinceEpoch(0);
      Future<void> dbChain = Future.value();

      Future<void> persistProgress(bool force) {
        final now = DateTime.now();
        if (!force && now.difference(lastDbWrite).inMilliseconds < 400) {
          return Future.value();
        }
        lastDbWrite = now;
        final snapCompleted = completedPages;
        final snapBytes = totalBytes;
        final pct = snapCompleted / totalPages;
        final elapsedSec = sw.elapsedMilliseconds / 1000.0;
        final speedBps = elapsedSec > 0 ? snapBytes / elapsedSec : 0.0;
        final pctInt = (pct * 100).toInt();

        dbChain = dbChain.then((_) async {
          if (isStopped()) return;
          final current = await repository.getTaskById(dbTaskId);
          if (current == null || isStopped()) {
            return;
          }
          current.downloadedBytes = snapBytes;
          current.progress = pct.clamp(0.0, 0.99).toDouble();
          current.speed =
              '${(speedBps / 1024).toStringAsFixed(0)} KB/s ($snapCompleted/$totalPages)';
          current.updatedAt = DateTime.now();
          await repository.putTask(current);
          if (isStopped()) return;

          if (pctInt > (_lastNotifiedPct[dbTaskId] ?? -1)) {
            _lastNotifiedPct[dbTaskId] = pctInt;
            await notif.showDownloadProgress(
              id: dbTaskId,
              title: task.fileName,
              progress: pct.clamp(0.0, 0.99).toDouble(),
            );
          }
        });
        return dbChain;
      }

      Future<HttpResponse> fetchWithRetry(
        String url,
        Map<String, String> reqHeaders,
      ) async {
        Object? lastErr;
        if (isStopped()) throw Exception('Cancelled');
        final client = operationRef.read(httpClientProvider);
        for (int attempt = 0; attempt < 3; attempt++) {
          if (isStopped()) {
            throw Exception('Cancelled');
          }
          try {
            final resp = await client.get(
              url,
              headers: reqHeaders,
              cacheDuration: Duration.zero,
              suppressLogs: true,
            );
            if (resp.statusCode >= 200 && resp.statusCode < 300) {
              return resp;
            }
            lastErr = Exception('HTTP ${resp.statusCode}');
          } catch (e) {
            lastErr = e;
          }
          if (attempt < 2) {
            await Future.delayed(Duration(milliseconds: 500 * (1 << attempt)));
          }
        }
        throw lastErr ?? Exception('Failed to download page');
      }

      Future<void> worker() async {
        while (true) {
          if (isStopped()) return;
          final idx = nextIndex++;
          if (idx >= totalPages) return;

          final rawUrl = pageUrls[idx];
          final cleanUrl = rawUrl.split('#').first;
          final ext = _guessImageExtension(cleanUrl);
          final pageName = '${(idx + 1).toString().padLeft(3, '0')}$ext';
          final pageFile = File(p.join(workDir.path, pageName));

          if (await pageFile.exists() && await pageFile.length() > 0) {
            totalBytes += await pageFile.length();
          } else {
            final reqHeaders = await _buildPageHeaders(cleanUrl, headers);
            final resp = await fetchWithRetry(cleanUrl, reqHeaders);
            if (isStopped()) return;
            await pageFile.writeAsBytes(resp.bodyBytes, flush: true);
            totalBytes += resp.bodyBytes.length;
          }

          completedPages++;
          await persistProgress(completedPages == totalPages);
        }
      }

      await Future.wait(List.generate(concurrency, (_) => worker()));
      await dbChain;

      if (!operationRef.mounted) return;
      if (_cancelledMangaTasks.contains(dbTaskId)) {
        await notif.cancelDownloadNotification(dbTaskId);
        return;
      }

      if (isCbz) {
        final workPath = workDir.path;
        final outPath = task.savePath;
        await _packCbzInIsolate(workPath, outPath);
        if (await workDir.exists()) {
          await workDir.delete(recursive: true);
        }
      }

      if (isStopped()) return;
      // Mark task as completed instead of deleting to preserve history
      final completedTask = await repository.getTaskById(dbTaskId);
      if (completedTask != null) {
        completedTask.status = DownloadStatus.completed;
        completedTask.progress = 1.0;
        completedTask.errorReason = null;
        // Ensure byte counts reflect final state
        completedTask.downloadedBytes = completedTask.totalBytes;
        await repository.putTask(completedTask);
      }
      if (!operationRef.mounted) return;
      operationRef.invalidate(offlineDownloadsProvider);
      _lastNotifiedPct.remove(dbTaskId);
      await notif.showDownloadComplete(
        id: dbTaskId,
        title: task.fileName,
        filePath: task.savePath,
      );
    } catch (e) {
      if (isStopped()) return;
      final current = await repository.getTaskById(dbTaskId);
      if (isStopped()) return;
      if (current != null) {
        current.status = DownloadStatus.failed;
        current.errorReason = e.toString();
        await repository.putTask(current);
      }
      if (!isStopped()) {
        await notif.showDownloadFailed(id: dbTaskId, title: task.fileName);
      }
    }
  }

  static Future<Map<String, String>> _buildPageHeaders(
    String cleanUrl,
    Map<String, String> baseHeaders,
  ) async {
    final sessionManager = SessionManager();
    final cookies = await sessionManager.getCookies(cleanUrl);
    final userAgent =
        await sessionManager.getUserAgent(cleanUrl) ??
        NetworkConfig.globalUserAgent;
    return {
      'User-Agent': userAgent,
      if (cookies.isNotEmpty) 'Cookie': cookies,
      ...NetworkConfig.globalHeaders,
      ...baseHeaders,
    };
  }

  static String _guessImageExtension(String url) {
    final lower = url.toLowerCase().split('?').first;
    if (lower.endsWith('.png')) return '.png';
    if (lower.endsWith('.webp')) return '.webp';
    if (lower.endsWith('.gif')) return '.gif';
    return '.jpg';
  }

  static Future<void> _packCbzInIsolate(
    String sourceDirPath,
    String cbzOutputPath,
  ) => Isolate.run(() => _packCbzSync(sourceDirPath, cbzOutputPath));

  static void _packCbzSync(String sourceDirPath, String cbzOutputPath) {
    final dir = Directory(sourceDirPath);
    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));
    final archive = Archive();
    for (final file in files) {
      final bytes = file.readAsBytesSync();
      archive.addFile(ArchiveFile(p.basename(file.path), bytes.length, bytes));
    }
    final zipBytes = ZipEncoder().encode(archive);
    File(cbzOutputPath).writeAsBytesSync(zipBytes, flush: true);
  }

  Future<void> startDownload(
    DownloadTask task, {
    UnifiedMedia? media,
    UnifiedEpisode? episode,
  }) async {
    final operationRef = ref;
    await future;
    if (!operationRef.mounted) return;
    await _startDownload(task, media: media, episode: episode);
  }

  Future<void> _startDownload(
    DownloadTask task, {
    UnifiedMedia? media,
    UnifiedEpisode? episode,
  }) async {
    final operationRef = ref;
    final repository = repo;
    if (media != null && episode != null) {
      await DownloadMetadataStore.writeEpisodeMetadata(
        mediaDirPath: p.dirname(task.savePath),
        media: media,
        episode: episode,
        fileName: task.fileName,
      );
      if (!operationRef.mounted) return;
      operationRef.invalidate(downloadedDiskEpisodesProvider(media));
    }
    if (task.isManga) {
      task.status = DownloadStatus.pending;
      task.errorReason = null;
      await repository.putTask(task);
      if (!operationRef.mounted) return;
      _enqueueMangaTask(task);
      return;
    }
    final prefs = await operationRef.read(downloadPrefsProvider.future);
    if (!operationRef.mounted) return;

    // Unwrap local server/bridge URL to target URL
    final unwrapUrl = DownloadUrlHelper.extractUrl(task.url);
    task.headersMap = DownloadUrlHelper.extractHeadersFromUrl(
      task.url,
      task.headersMap,
    );
    task.url = unwrapUrl;

    if (task.requiresProxy) {
      final server = operationRef.read(streamServerProvider);
      final hlsUrl = await server.register(
        HlsStream(
          id: task.id.toString(),
          upstreamUrl: task.url,
          headers: task.headersMap,
        ),
      );
      if (!operationRef.mounted) return;
      task.url = hlsUrl;
    }

    if (prefs.useOneDM) {
      final subtitleUrls = <String>[];
      final subtitleFileNames = <String>[];
      final usedSubNames = <String>{};

      for (final sub in task.subtitles) {
        if (sub.url.isEmpty) continue;
        final subUrl = DownloadUrlHelper.extractUrl(sub.url);
        var subFileName = DownloadUrlHelper.formatSubtitleFileName(
          videoFileName: task.fileName,
          language: sub.language,
          label: sub.label,
          subtitleUrl: sub.url,
        );

        if (usedSubNames.contains(subFileName)) {
          final lastDot = subFileName.lastIndexOf('.');
          if (lastDot != -1) {
            final namePart = subFileName.substring(0, lastDot);
            final extPart = subFileName.substring(lastDot);
            var counter = 2;
            while (usedSubNames.contains('$namePart-$counter$extPart')) {
              counter++;
            }
            subFileName = '$namePart-$counter$extPart';
          }
        }

        usedSubNames.add(subFileName);
        subtitleUrls.add(subUrl);
        subtitleFileNames.add(subFileName);
      }

      final success = await OneDMService.instance.download(
        url: task.url,
        fileName: task.fileName,
        headers: Map.fromEntries(
          task.headers.map((header) => header.toMapEntry()),
        ),
        subtitleUrls: subtitleUrls,
        subtitleFileNames: subtitleFileNames,
      );
      if (success || !operationRef.mounted) return;
    }

    if (DownloadUrlHelper.isTorrent(task.url)) {
      throw Exception(
        'Torrent streams cannot be downloaded by the internal download service. Please use 1DM.',
      );
    }

    final isHLS =
        task.isM3u8 ||
        await operationRef
            .read(httpClientProvider)
            .isHLS(task.url, headers: task.headersMap);
    if (!operationRef.mounted) return;

    if (isHLS && !task.isM3u8) {
      task.isM3u8 = true;
    }

    task.status = DownloadStatus.pending;
    task.errorReason = null;
    task.createdAt = DateTime.now();
    task.updatedAt = DateTime.now();
    await repository.putTask(task);
    if (!operationRef.mounted) return;

    final jobId = task.id.toString();
    if (_trackedJobs.contains(jobId)) {
      _manager.resume(jobId);
      return;
    }
    _trackedJobs.add(jobId);

    bm.DownloadTask job;
    if (isHLS) {
      final isBuiltin = prefs.remuxerPreference == RemuxerPreference.builtin;

      final subTracks = task.subtitles
          .map(
            (s) => bm.SubtitleTrack(
              url: s.url,
              language: s.language,
              title: s.label,
              headers: task.headersMap,
            ),
          )
          .toList();

      job = _manager.downloadHls(
        id: jobId,
        url: Uri.parse(task.url),
        savePath: task.savePath,
        maxConcurrentSegments: prefs.concurrentSegments,
        headers: task.headersMap,
        remuxer: isBuiltin
            ? bm.MkvRemuxer(subtitles: subTracks)
            : bm.FfmpegRemuxer(subtitles: subTracks),
        // A persisted estimate is not the size of the complete HLS stream.
      );
    } else {
      job = _manager.download(
        id: jobId,
        url: Uri.parse(task.url),
        savePath: task.savePath,
        headers: task.headersMap,
      );
    }

    _listenToJob(task.id, job);
  }

  void _listenToJob(int dbTaskId, bm.DownloadTask job) {
    final operationRef = ref;
    final repository = repo;
    final notif = NotificationService.instance;

    _progressSubs[dbTaskId]?.cancel();
    _statusSubs[dbTaskId]?.cancel();

    // Keep progress and status writes ordered so completion can remove the row
    // without a pending progress write putting it back.
    var writes = Future<void>.value();
    var terminalQueued = false;
    void enqueueWrite(Future<void> Function() write) {
      writes = writes.then((_) => write()).catchError((
        Object error,
        StackTrace stack,
      ) {
        _log.w('Could not update download $dbTaskId', error, stack);
      });
    }

    Future<void> handleProgress(
      bm.DownloadProgress progress,
      DateTime now,
    ) async {
      if (!operationRef.mounted) return;
      final task = await repository.getTaskById(dbTaskId);
      if (task == null || !operationRef.mounted) return;

      if (task.status == DownloadStatus.pending) {
        task.status = DownloadStatus.downloading;
        task.errorReason = null;
      }

      task.downloadedBytes = progress.receivedBytes;
      // HLS totals are estimates and can temporarily equal bytes received.
      // Only display a percentage when a meaningful estimate is available.
      final display = activeTransferProgress(
        receivedBytes: progress.receivedBytes,
        totalBytes: progress.totalBytes,
        estimated: task.isM3u8,
      );
      task.totalBytes = display.totalBytes;
      task.progress = display.fraction;
      task.speed = progress.formattedSpeed;
      task.updatedAt = now;
      await repository.putTask(task);
      if (!operationRef.mounted) return;

      final pct = task.totalBytes > 0 ? (task.progress * 100).toInt() : -1;
      final lastNotified = _lastNotifiedPct[dbTaskId];

      // Update notification if the percentage changed
      if (pct != lastNotified) {
        _lastNotifiedPct[dbTaskId] = pct;
        final title = task.fileName.isNotEmpty
            ? task.fileName
            : 'Episode ${task.episodeNumber}';
        await notif.showDownloadProgress(
          id: dbTaskId,
          title: title,
          progress: pct < 0 ? -1.0 : task.progress,
        );
      }
    }

    _progressSubs[dbTaskId] = job.progressStream.listen((progress) {
      if (terminalQueued || !operationRef.mounted) return;
      final now = DateTime.now();
      final lastWrite = _lastDbWriteTime[dbTaskId];
      if (progress.percent < 1.0 &&
          lastWrite != null &&
          now.difference(lastWrite).inMilliseconds < 1000) {
        return;
      }
      _lastDbWriteTime[dbTaskId] = now;
      enqueueWrite(() => handleProgress(progress, now));
    });

    Future<void> handleStatus(bm.DownloadStatus status) async {
      if (!operationRef.mounted) return;
      final task = await repository.getTaskById(dbTaskId);
      if (task == null || !operationRef.mounted) return;

      final title = task.fileName.isNotEmpty
          ? task.fileName
          : 'Episode ${task.episodeNumber}';

      switch (status) {
        case bm.DownloadStatus.queued:
          task.status = DownloadStatus.pending;
          task.errorReason = null;
          break;
        case bm.DownloadStatus.downloading:
          task.status = DownloadStatus.downloading;
          task.errorReason = null;
          break;
        case bm.DownloadStatus.paused:
          task.status = DownloadStatus.paused;
          await notif.cancelDownloadNotification(dbTaskId);
          break;
        case bm.DownloadStatus.completed:
          final output = File(task.savePath);
          final size = await output.exists() ? await output.length() : 0;
          final expected = job.progress.totalBytes;
          if (!hasCompleteDownloadFile(
            fileSize: size,
            expectedBytes: expected,
            estimated: task.isM3u8,
          )) {
            task.status = DownloadStatus.failed;
            task.errorReason = 'Download ended before the file was complete.';
            await repository.putTask(task);
            if (!operationRef.mounted) return;
            _cleanupJob(dbTaskId, job.id);
            await notif.showDownloadFailed(id: dbTaskId, title: title);
            return;
          }
          // Mark task as completed instead of deleting to preserve history
          final completedTask = await repository.getTaskById(dbTaskId);
          if (completedTask != null) {
            completedTask.status = DownloadStatus.completed;
            completedTask.progress = 1.0;
            completedTask.errorReason = null;
            completedTask.downloadedBytes = completedTask.totalBytes;
            await repository.putTask(completedTask);
          }
          if (!operationRef.mounted) return;
          operationRef.invalidate(offlineDownloadsProvider);
          _cleanupJob(dbTaskId, job.id);
          await notif.showDownloadComplete(
            id: dbTaskId,
            title: title,
            filePath: task.savePath,
          );
          return;
        case bm.DownloadStatus.failed:
          task.status = DownloadStatus.failed;
          task.errorReason = job.error ?? 'Download failed. Tap to retry.';
          await notif.showDownloadFailed(id: dbTaskId, title: title);
          break;
        case bm.DownloadStatus.cancelled:
          task.status = DownloadStatus.canceled;
          await notif.cancelDownloadNotification(dbTaskId);
          break;
      }

      if (!operationRef.mounted) return;
      task.updatedAt = DateTime.now();
      await repository.putTask(task);
      if (!operationRef.mounted) return;

      if (status == bm.DownloadStatus.failed ||
          status == bm.DownloadStatus.cancelled) {
        _cleanupJob(dbTaskId, job.id);
      }
    }

    void enqueueStatus(bm.DownloadStatus status) {
      if (terminalQueued) return;
      terminalQueued =
          status == bm.DownloadStatus.completed ||
          status == bm.DownloadStatus.failed ||
          status == bm.DownloadStatus.cancelled;
      enqueueWrite(() => handleStatus(status));
    }

    _statusSubs[dbTaskId] = job.statusStream.listen(enqueueStatus);
    // ByteMe may reuse a handle whose terminal status belongs to a prior run.
    // Its next actual status event is authoritative for this queued attempt.
    if (job.status == bm.DownloadStatus.downloading) enqueueStatus(job.status);
  }

  void _cleanupJob(int dbTaskId, String jobId) {
    _trackedJobs.remove(jobId);
    _lastNotifiedPct.remove(dbTaskId);
    _lastDbWriteTime.remove(dbTaskId);
    _statusSubs.remove(dbTaskId)?.cancel();
    _progressSubs.remove(dbTaskId)?.cancel();
  }

  Future<void> pauseDownload(int taskId) async {
    final operationRef = ref;
    await future;
    if (!operationRef.mounted) return;
    final repository = repo;
    final task = await repository.getTaskById(taskId);
    if (!operationRef.mounted) return;
    if (task != null && task.isManga) {
      _cancelledMangaTasks.add(taskId);
      task.status = DownloadStatus.paused;
      await repository.putTask(task);
      await NotificationService.instance.cancelDownloadNotification(taskId);
      return;
    }
    _manager.pause(taskId.toString());
  }

  Future<void> cancelDownload(int taskId) async {
    final operationRef = ref;
    await future;
    if (!operationRef.mounted) return;
    final repository = repo;
    final task = await repository.getTaskById(taskId);
    if (!operationRef.mounted) return;
    if (task != null && task.isManga) {
      _cancelledMangaTasks.add(taskId);
      _mangaQueue.remove(taskId);
      _pendingMangaMeta.remove(taskId);
      await NotificationService.instance.cancelDownloadNotification(taskId);
    } else {
      _manager.cancel(taskId.toString());
    }
    if (operationRef.mounted) await repository.deleteTask(taskId);
  }

  Future<void> clearUnfinishedDownloads() async {
    final operationRef = ref;
    await future;
    if (!operationRef.mounted) return;
    final repository = repo;
    final unfinished = await repository.getUnfinishedTasks();
    for (final task in unfinished) {
      if (!operationRef.mounted) return;
      if (task.isManga) {
        _cancelledMangaTasks.add(task.id);
        _mangaQueue.remove(task.id);
        _pendingMangaMeta.remove(task.id);
        await NotificationService.instance.cancelDownloadNotification(task.id);
        if (task.savePath.isNotEmpty) {
          final tmpDir = Directory('${task.savePath}.tmp');
          if (await tmpDir.exists()) {
            try {
              await tmpDir.delete(recursive: true);
            } catch (_) {}
          }
        }
      } else {
        try {
          _manager.cancel(task.id.toString());
        } catch (_) {}
      }
    }
    if (operationRef.mounted) {
      await repository.deleteTasks(unfinished.map((t) => t.id).toList());
    }
  }

  Future<void> clearCompletedDownloads() async {
    final operationRef = ref;
    final repository = repo;
    final completed = await repository.getCompletedTasks();
    if (operationRef.mounted) {
      await repository.deleteTasks(completed.map((t) => t.id).toList());
    }
  }

  Future<void> pauseAllDownloads() async {
    final operationRef = ref;
    final unfinished = await repo.getUnfinishedTasks();
    for (final task in unfinished) {
      if (!operationRef.mounted) return;
      if (task.status == DownloadStatus.downloading ||
          task.status == DownloadStatus.pending) {
        await pauseDownload(task.id);
      }
    }
  }
}
