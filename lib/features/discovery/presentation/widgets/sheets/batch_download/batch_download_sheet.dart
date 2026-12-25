
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/services/one_dm_service.dart';
import 'package:shonenx/core/utils/device_info.dart';
import 'package:shonenx/core/utils/http_x.dart';
import 'package:shonenx/core/utils/subtitle_extractor.dart';
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/utils/download_url_helper.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/player/providers/addon_stream_resolver.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/permission_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

import 'steps/choose_preference_step.dart';
import 'steps/failed_recovery_step.dart';
import 'steps/queueing_step.dart';
import 'steps/select_episodes_step.dart';

enum BatchStep {
  selectEpisodes,
  choosePreference,
  queueing,
  preferenceFallbackPrompt,
  failedRecovery,
}

class BatchDownloadSheet extends ConsumerStatefulWidget {
  final List<UnifiedEpisode> episodes;
  final double watchedProgress;
  final SourceInfo source;
  final UnifiedMedia media;
  final bool forceOneDM;
  final Set<double>? watchedEpisodeNumbers;

  const BatchDownloadSheet({
    super.key,
    required this.episodes,
    required this.watchedProgress,
    required this.source,
    required this.media,
    this.forceOneDM = false,
    this.watchedEpisodeNumbers,
  });

  static Future<void> show(
    BuildContext context,
    List<UnifiedEpisode> episodes,
    double watchedProgress,
    SourceInfo source,
    UnifiedMedia media, {
    bool forceOneDM = false,
    Set<double>? watchedEpisodeNumbers,
  }) {
    return AppSheet.show(
      context: context,
      title: context.t.downloads.batchDownload,
      child: BatchDownloadSheet(
        episodes: episodes,
        watchedProgress: watchedProgress,
        source: source,
        media: media,
        forceOneDM: forceOneDM,
        watchedEpisodeNumbers: watchedEpisodeNumbers,
      ),
    );
  }

  @override
  ConsumerState<BatchDownloadSheet> createState() => BatchDownloadSheetState();
}

class BatchDownloadSheetState extends ConsumerState<BatchDownloadSheet> {
  late Set<UnifiedEpisode> selectedEpisodes;
  BatchStep currentStep = BatchStep.selectEpisodes;

  List<UnifiedEpisode> get sortedSelected =>
      selectedEpisodes.toList()..sort((a, b) => a.number.compareTo(b.number));

  UnifiedEpisode? referenceEpisode;
  List<VideoServer>? availableServers;
  String? serversError;
  VideoServer? selectedServer;
  List<VideoStream>? availableStreams;
  bool loadingStreams = false;
  String? streamsError;
  VideoStream? selectedStream;

  List<SubtitleTrack> availableSubtitles = [];
  bool loadingSubtitles = false;
  final Map<String, List<VideoStream>> referenceStreamsCache = {};

  Set<String> selectedSubtitleLabels = {};

  int currentIndex = 0;
  int successCount = 0;
  String currentQueueStatus = '';

  final List<UnifiedEpisode> failedEpisodes = [];
  final Map<UnifiedEpisode, String> failureReasons = {};

  bool isQueueingCancelled = false;
  final List<int> queuedTaskIds = [];

  late final Set<double> watchedEpisodeNumbers;
  late final double effectiveWatchedProgress;

  bool isEpisodeWatched(UnifiedEpisode ep) {
    return watchedEpisodeNumbers.contains(ep.number) ||
        (effectiveWatchedProgress > 0 && ep.number <= effectiveWatchedProgress);
  }

  void _initWatchedInfo() {
    final watchHistoryEntries =
        ref.read(historyForMediaProvider(widget.media.storageKey)).value ?? [];
    final syncThreshold = ref.read(trackingPrefsProvider).syncThreshold;
    final historyWatched = watchHistoryEntries
        .where((e) => e.total > 0 && e.progress >= e.total * syncThreshold)
        .map((e) => e.itemNumber)
        .toSet();

    watchedEpisodeNumbers = {
      ...?widget.watchedEpisodeNumbers,
      ...historyWatched,
    };

    final primaryTracker = ref.read(primaryTrackerProvider);
    final trackingState = ref.read(
      mediaTrackingProvider(TrackingQuery(primaryTracker.type, widget.media)),
    );
    final trackedProgress = trackingState.value?.progress.toDouble() ?? 0.0;

    final maxHistoryEp = watchedEpisodeNumbers.fold<double>(
      0.0,
      (max, epNum) => epNum > max ? epNum : max,
    );

    effectiveWatchedProgress = [
      widget.watchedProgress,
      trackedProgress,
      maxHistoryEp,
    ].reduce((a, b) => a > b ? a : b);
  }

  @override
  void initState() {
    super.initState();
    _initWatchedInfo();
    final sortedEpisodes = widget.episodes.toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    final unwatched = sortedEpisodes
        .where((e) => !isEpisodeWatched(e))
        .toList();
    if (unwatched.isNotEmpty && unwatched.length <= 12) {
      selectedEpisodes = unwatched.toSet();
    } else if (unwatched.isNotEmpty) {
      selectedEpisodes = unwatched.take(5).toSet();
    } else {
      selectedEpisodes = sortedEpisodes.take(5).toSet();
    }
  }

  void updateState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void goToChoosePreference() {
    if (selectedEpisodes.isEmpty) return;
    if (!widget.media.type.usesAnimeSources) {
      _startMangaBatchQueueing();
      return;
    }
    final firstEp = sortedSelected.first;
    setState(() {
      referenceEpisode = firstEp;
      currentStep = BatchStep.choosePreference;
      availableServers = null;
      serversError = null;
      selectedServer = null;
      availableStreams = null;
      selectedStream = null;
      availableSubtitles = [];
      loadingSubtitles = false;
      selectedSubtitleLabels.clear();
      referenceStreamsCache.clear();
    });
    fetchServersForReference(firstEp);
  }

  Future<void> _startMangaBatchQueueing() async {
    final sorted = sortedSelected;
    final total = sorted.length;
    setState(() {
      currentStep = BatchStep.queueing;
      currentIndex = 0;
      successCount = 0;
      failedEpisodes.clear();
      failureReasons.clear();
      isQueueingCancelled = false;
      queuedTaskIds.clear();
      currentQueueStatus = 'Queueing $total chapters...';
    });

    final notifier = ref.read(downloadManagerProvider.notifier);
    for (int i = 0; i < total; i++) {
      if (!mounted || isQueueingCancelled) break;
      final ep = sorted[i];
      final chNum = ep.number.toString().endsWith('.0')
          ? ep.number.toInt().toString()
          : ep.number.toString();
      setState(() {
        currentIndex = i;
        currentQueueStatus = 'Queueing Chapter $chNum (${i + 1}/$total)...';
      });
      try {
        await notifier.enqueueMangaChapter(
          media: widget.media,
          chapter: ep,
          sourceInfo: widget.source,
        );
        successCount++;
      } catch (e) {
        failedEpisodes.add(ep);
        failureReasons[ep] = e.toString();
      }
    }

    if (mounted && !isQueueingCancelled) {
      if (failedEpisodes.isNotEmpty) {
        setState(() {
          currentIndex = total;
          currentStep = BatchStep.failedRecovery;
        });
      } else {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully queued $successCount of $total chapters for download!',
            ),
          ),
        );
      }
    }
  }

  Future<void> fetchServersForReference(UnifiedEpisode initialEp) async {
    try {
      final sourceImpl = ref.read(animeSourceProvider(widget.source));
      List<VideoServer>? foundServers;
      UnifiedEpisode? workingEp;

      for (final ep in sortedSelected) {
        try {
          final servers = AddonStreamResolver.isDirectEpisode(ep, widget.source)
              ? [VideoServer(id: 'auto', name: widget.source.name)]
              : await sourceImpl.getServers(ep.id);
          if (servers.isNotEmpty) {
            foundServers = servers;
            workingEp = ep;
            break;
          }
        } catch (_) {
          continue;
        }
      }

      if (mounted) {
        if (foundServers != null &&
            foundServers.isNotEmpty &&
            workingEp != null) {
          setState(() {
            referenceEpisode = workingEp;
            availableServers = foundServers;
            selectedServer = foundServers!.first;
          });
          fetchStreamsForReference(workingEp, foundServers.first);
        } else {
          setState(() {
            serversError =
                'Could not load servers for any of the selected episodes.';
            availableServers = [];
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => serversError = e.toString());
    }
  }

  Future<void> fetchStreamsForReference(
    UnifiedEpisode ep,
    VideoServer server,
  ) async {
    setState(() {
      loadingStreams = true;
      loadingSubtitles = true;
      streamsError = null;
      availableStreams = null;
      selectedStream = null;
      selectedServer = server;
    });
    try {
      final sourceImpl = ref.read(animeSourceProvider(widget.source));
      final isDirect = AddonStreamResolver.isDirectEpisode(ep, widget.source);
      final serverKey = '${server.id}_${server.name}_${server.type.name}';

      List<VideoStream> splitStreamsList;
      if (referenceStreamsCache.containsKey(serverKey)) {
        splitStreamsList = referenceStreamsCache[serverKey]!;
      } else {
        final streams = isDirect
            ? await ref
                  .read(addonStreamResolverProvider)
                  .resolveEpisodeStreams(
                    idResolver: ref.read(externalIdResolverProvider),
                    media: widget.media,
                    episode: ep,
                    source: widget.source,
                  )
            : await sourceImpl.getSources(ep.id, server);
        splitStreamsList = <VideoStream>[];
        final httpClient = ref.read(httpClientProvider);

        for (final stream in streams) {
          splitStreamsList.add(stream);
          try {
            final parsedQualities = await httpClient.splitM3U8(
              stream.url,
              headers: stream.headers,
            );
            for (final q in parsedQualities) {
              splitStreamsList.add(
                VideoStream(
                  url: q.url,
                  headers: stream.headers,
                  quality: q.quality,
                  subtitles: stream.subtitles,
                ),
              );
            }
          } catch (_) {}
        }
        referenceStreamsCache[serverKey] = splitStreamsList;
      }

      if (mounted) {
        setState(() {
          availableStreams = splitStreamsList;
          loadingStreams = false;
          if (splitStreamsList.isNotEmpty) {
            selectedStream = splitStreamsList.first;
          }
        });
      }

      final serverStreams = <VideoServer, List<VideoStream>>{
        server: splitStreamsList,
      };

      final otherServers = isDirect
          ? const <VideoServer>[]
          : (availableServers ?? [])
                .where((s) => s.id != server.id || s.type != server.type)
                .toList();

      if (otherServers.isNotEmpty) {
        final streamsList = await Future.wait(
          otherServers.map((s) async {
            final key = '${s.id}_${s.name}_${s.type.name}';
            if (referenceStreamsCache.containsKey(key)) {
              return referenceStreamsCache[key]!;
            }
            try {
              final sStreams = await sourceImpl.getSources(ep.id, s);
              referenceStreamsCache[key] = sStreams;
              return sStreams;
            } catch (_) {
              return <VideoStream>[];
            }
          }),
        );
        for (int i = 0; i < otherServers.length; i++) {
          serverStreams[otherServers[i]] = streamsList[i];
        }
      }

      final extractedSubs = SubtitleExtractor.extractFromServers(serverStreams);

      if (mounted) {
        setState(() {
          availableSubtitles = extractedSubs;
          loadingSubtitles = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          streamsError = e.toString();
          loadingStreams = false;
          loadingSubtitles = false;
        });
      }
    }
  }

  Future<void> startQueueLoop({
    bool fromIndexZero = true,
    bool? overrideOneDM,
  }) async {
    if (selectedServer == null || selectedStream == null) return;

    if (fromIndexZero) {
      if (Platform.isAndroid) {
        final permission = await DeviceInfo.isAndroid10OrBelow()
            ? Permission.storage
            : Permission.manageExternalStorage;
        final status = await permission.status;
        if (!status.isGranted) {
          if (!mounted) return;
          final granted = await PermissionSheet.show(
            context,
            permission: permission,
            title: context.t.discovery.storagePermission,
            description: context.t.discovery.downloadEpisodesShonenxNeedsAccess,
            rationale: 'Used only to save downloaded video files to your chosen folder.',
          );
          if (!granted) return;
        }

        final batteryStatus =
            await Permission.ignoreBatteryOptimizations.status;
        if (!batteryStatus.isGranted) {
          if (!mounted) return;
          await PermissionSheet.show(
            context,
            permission: Permission.ignoreBatteryOptimizations,
            title: context.t.discovery.backgroundDownloadPermission,
            description:
                context.t.discovery.keepDownloadsRunningShonenxBackground,
            rationale: 'Android restricts background network and processor tasks to save battery. Disabling optimization ensures downloads are not paused when switching apps.',
          );
        }
      }
      currentIndex = 0;
      successCount = 0;
      failedEpisodes.clear();
      failureReasons.clear();
      isQueueingCancelled = false;
      queuedTaskIds.clear();
    }

    if (!mounted) return;
    setState(() {
      currentStep = BatchStep.queueing;
    });

    final sorted = sortedSelected;
    final total = sorted.length;
    final prefs = await ref.read(downloadPrefsProvider.future);
    if (!mounted || isQueueingCancelled) return;
    final sourceImpl = ref.read(animeSourceProvider(widget.source));
    final httpClient = ref.read(httpClientProvider);

    final prefServerName = selectedServer?.name;
    final prefServerType = selectedServer?.type;
    final prefQuality = selectedStream?.quality;

    final List<String> oneDmUrls = [];
    final List<String> oneDmFileNames = [];
    Map<String, String>? oneDmHeaders;

    final use1DM = overrideOneDM ?? (widget.forceOneDM || prefs.useOneDM);

    while (currentIndex < total) {
      if (!mounted || currentStep != BatchStep.queueing) break;
      if (isQueueingCancelled) break;

      final ep = sorted[currentIndex];
      final epNumStr = ep.number.toString().contains('.0')
          ? ep.number.toInt().toString()
          : ep.number.toString();

      setState(() {
        currentQueueStatus =
            'Resolving Episode $epNumStr (${currentIndex + 1}/$total)...';
      });

      try {
        final isDirect = AddonStreamResolver.isDirectEpisode(ep, widget.source);
        final servers = isDirect
            ? [VideoServer(id: 'auto', name: widget.source.name)]
            : await sourceImpl.getServers(ep.id);
        if (servers.isEmpty) {
          failedEpisodes.add(ep);
          failureReasons[ep] = 'No servers returned';
          currentIndex++;
          continue;
        }

        VideoServer? matchedServer = isDirect
            ? servers.first
            : (servers
                      .where(
                        (s) =>
                            s.name == prefServerName &&
                            s.type == prefServerType,
                      )
                      .firstOrNull ??
                  servers.where((s) => s.name == prefServerName).firstOrNull ??
                  servers.where((s) => s.type == prefServerType).firstOrNull);

        if (matchedServer == null) {
          failedEpisodes.add(ep);
          failureReasons[ep] =
              'Server "$prefServerName" ($prefServerType) not found';
          currentIndex++;
          continue;
        }

        final streams = isDirect
            ? await ref
                  .read(addonStreamResolverProvider)
                  .resolveEpisodeStreams(
                    idResolver: ref.read(externalIdResolverProvider),
                    media: widget.media,
                    episode: ep,
                    source: widget.source,
                  )
            : await sourceImpl.getSources(ep.id, matchedServer);
        if (streams.isEmpty) {
          failedEpisodes.add(ep);
          failureReasons[ep] = 'No video streams returned';
          currentIndex++;
          continue;
        }

        final splitStreamsList = <VideoStream>[];
        for (final stream in streams) {
          splitStreamsList.add(stream);
          try {
            final parsedQualities = await httpClient.splitM3U8(
              stream.url,
              headers: stream.headers,
            );
            for (final q in parsedQualities) {
              splitStreamsList.add(
                VideoStream(
                  url: q.url,
                  headers: stream.headers,
                  quality: q.quality,
                  subtitles: stream.subtitles,
                ),
              );
            }
          } catch (_) {}
        }

        VideoStream? matchedStream =
            splitStreamsList
                .where((s) => s.quality == prefQuality)
                .firstOrNull ??
            splitStreamsList
                .where((s) => s.quality.contains(prefQuality ?? ''))
                .firstOrNull ??
            splitStreamsList.firstOrNull;

        if (matchedStream == null) {
          failedEpisodes.add(ep);
          failureReasons[ep] = 'Stream quality "$prefQuality" not found';
          currentIndex++;
          continue;
        }

        var fileName =
            '${prefs.formatFileName(title: widget.media.title.getPreferedTitle, number: 'Episode $epNumStr')}.mp4';
        fileName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

        final targetDir = DownloadFolders.mediaPath(
          prefs.downloadPath,
          widget.media,
          season: ep.season,
        );

        final dir = Directory(targetDir);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }

        final extractedUrl = DownloadUrlHelper.extractUrl(matchedStream.url);
        final mergedHeaders = DownloadUrlHelper.extractHeadersFromUrl(
          matchedStream.url,
          matchedStream.headers,
        );

        final epServerStreams = <VideoServer, List<VideoStream>>{
          matchedServer: splitStreamsList,
        };
        var epSubtitles = SubtitleExtractor.extractFromServers(epServerStreams);

        if (selectedSubtitleLabels.isNotEmpty && servers.length > 1) {
          final hasAllSubs = selectedSubtitleLabels.every(
            (sel) => epSubtitles.any((sub) => _matchesSubtitle(sub, {sel})),
          );
          if (!hasAllSubs) {
            final otherServers = servers
                .where((s) => s.id != matchedServer.id)
                .toList();
            final streamsList = await Future.wait(
              otherServers.map((s) async {
                try {
                  return await sourceImpl.getSources(ep.id, s);
                } catch (_) {
                  return <VideoStream>[];
                }
              }),
            );
            for (int i = 0; i < otherServers.length; i++) {
              epServerStreams[otherServers[i]] = streamsList[i];
            }
            epSubtitles = SubtitleExtractor.extractFromServers(epServerStreams);
          }
        }

        final matchedSubs = _resolveMatchedSubtitles(
          epSubtitles,
          selectedSubtitleLabels,
          prefServerName: prefServerName,
        );

        if (!mounted || isQueueingCancelled) return;
        if (use1DM) {
          oneDmUrls.add(extractedUrl);
          oneDmFileNames.add(fileName);
          oneDmHeaders ??= mergedHeaders;

          final usedSubNames = <String>{};
          for (final sub in matchedSubs) {
            final subUrl = DownloadUrlHelper.extractUrl(sub.url);
            var subFileName = DownloadUrlHelper.formatSubtitleFileName(
              videoFileName: fileName,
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
            oneDmUrls.add(subUrl);
            oneDmFileNames.add(subFileName);
          }
        } else {
          final downloadUrl = DownloadUrlHelper.extractDownloadUrl(
            matchedStream.url,
          );
          if (downloadUrl == null ||
              DownloadUrlHelper.isTorrent(matchedStream.url)) {
            failedEpisodes.add(ep);
            failureReasons[ep] = 'Torrents require 1DM downloader';
            currentIndex++;
            continue;
          }

          final task = DownloadTask()
            ..url = downloadUrl
            ..mediaId = widget.media.id
            ..headersMap = mergedHeaders
            ..episodeNumber = ep.number
            ..savePath = '$targetDir/$fileName'
            ..fileName = fileName
            ..requiresProxy = matchedStream.requiresProxy
            ..totalBytes = DownloadUrlHelper.parseSizeToBytes(
              matchedStream.size,
            )
            ..subtitles = matchedSubs
                .map(
                  (s) => DownloadSubtitle.create(
                    url: s.url,
                    language: s.language,
                    label: s.label ?? s.language,
                  ),
                )
                .toList();

          await ref
              .read(downloadManagerProvider.notifier)
              .startDownload(task, media: widget.media, episode: ep);
          queuedTaskIds.add(task.id);
        }
        successCount++;
        currentIndex++;
      } catch (e) {
        failedEpisodes.add(ep);
        failureReasons[ep] = e.toString().replaceAll('Exception: ', '');
        currentIndex++;
      }
    }

    if (!mounted || isQueueingCancelled) return;

    if (use1DM && oneDmUrls.isNotEmpty) {
      await OneDMService.instance.downloadBatch(
        urls: oneDmUrls,
        fileNames: oneDmFileNames,
        headers: oneDmHeaders,
      );
    }

    if (mounted && currentIndex >= total) {
      if (failedEpisodes.isNotEmpty) {
        setState(() {
          currentStep = BatchStep.failedRecovery;
        });
      } else {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully queued $successCount of $total episodes for download!',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isQueueing = currentStep == BatchStep.queueing;
    return PopScope(
      canPop: !isQueueing,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (isQueueing) {
          showCancelDialog(context);
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildCurrentStep(),
      ),
    );
  }

  void showCancelDialog(BuildContext context) {
    AppDialog.show(
      context: context,
      title: context.t.discovery.cancelBatchDownload,
      child: Text(context.t.discovery.doWantStopQueueingRemaining),
      actions: [
        AppButton(
          label: context.t.common.continueAction,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: context.t.discovery.stopOnly,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () {
            isQueueingCancelled = true;
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
        AppButton(
          label: context.t.discovery.stopCancelDownloads,
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.small,
          onPressed: () {
            isQueueingCancelled = true;
            for (final id in queuedTaskIds) {
              ref.read(downloadManagerProvider.notifier).cancelDownload(id);
            }
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  bool _matchesSubtitle(SubtitleTrack sub, Set<String> selected) {
    if (selected.isEmpty) return false;
    final subDisplay = SubtitleExtractor.formatDisplayTitle(sub)
        .toLowerCase()
        .trim();

    for (final sel in selected) {
      if (sel.toLowerCase().trim() == subDisplay) return true;

      final templateSub = availableSubtitles
          .where((t) => SubtitleExtractor.formatDisplayTitle(t) == sel)
          .firstOrNull;
      final targetLang = templateSub?.language ?? sel;

      if (SubtitleExtractor.matchesLanguage(sub.language, targetLang)) {
        return true;
      }
    }
    return false;
  }

  List<SubtitleTrack> _resolveMatchedSubtitles(
    List<SubtitleTrack> candidates,
    Set<String> selectedLabels, {
    String? prefServerName,
  }) {
    if (selectedLabels.isEmpty || candidates.isEmpty) return [];

    final matched = <SubtitleTrack>[];
    final usedUrls = <String>{};

    for (final sel in selectedLabels) {
      final templateSub = availableSubtitles
          .where((t) => SubtitleExtractor.formatDisplayTitle(t) == sel)
          .firstOrNull;
      final targetLang = templateSub?.language ?? sel;
      final targetLabel = (templateSub?.label ?? '').toLowerCase().trim();

      // Find candidates that match this target's language or exact display title
      final langMatches = candidates.where((c) {
        if (usedUrls.contains(c.url) || c.url.isEmpty) return false;
        final cDisplay = SubtitleExtractor.formatDisplayTitle(c)
            .toLowerCase()
            .trim();
        if (cDisplay == sel.toLowerCase().trim()) return true;
        return SubtitleExtractor.matchesLanguage(c.language, targetLang);
      }).toList();

      if (langMatches.isEmpty) continue;

      // Score candidates to select the single best matching track for this template
      SubtitleTrack? best;
      int bestScore = -1;

      for (final candidate in langMatches) {
        int score = 10; // base score for language match
        final cDisplay = SubtitleExtractor.formatDisplayTitle(candidate)
            .toLowerCase()
            .trim();
        if (cDisplay == sel.toLowerCase().trim()) {
          score += 100; // exact display title match
        }
        if (prefServerName != null &&
            (candidate.label ?? '').toLowerCase().contains(
              prefServerName.toLowerCase(),
            )) {
          score += 30; // matches user's preferred server
        }
        if (targetLabel.isNotEmpty &&
            (candidate.label ?? '').toLowerCase().trim() == targetLabel) {
          score += 20; // matches template track label
        }

        if (score > bestScore) {
          bestScore = score;
          best = candidate;
        }
      }

      if (best != null) {
        usedUrls.add(best.url);
        matched.add(best);
      }
    }

    return matched;
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case BatchStep.selectEpisodes:
        return SelectEpisodesStep(state: this);
      case BatchStep.choosePreference:
      case BatchStep.preferenceFallbackPrompt:
        return ChoosePreferenceStep(state: this);
      case BatchStep.queueing:
        return QueueingStep(state: this);
      case BatchStep.failedRecovery:
        return FailedRecoveryStep(state: this);
    }
  }
}
