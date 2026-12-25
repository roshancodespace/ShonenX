
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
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
import 'package:shonenx/features/player/providers/addon_stream_resolver.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/marquee_text.dart';
import 'package:shonenx/shared/widgets/permission_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

class DownloadSheet extends ConsumerStatefulWidget {
  final UnifiedEpisode episode;
  final SourceInfo source;
  final UnifiedMedia media;

  const DownloadSheet({
    super.key,
    required this.episode,
    required this.source,
    required this.media,
  });

  static Future<void> show(
    BuildContext context,
    UnifiedEpisode episode,
    SourceInfo source,
    UnifiedMedia media,
  ) {
    final epNumStr = episode.number.toString().contains('.0')
        ? episode.number.toInt().toString()
        : episode.number.toString();
    return AppSheet.show(
      context: context,
      title: 'Download Episode $epNumStr',
      titleIcon: Icons.download_rounded,
      child: DownloadSheet(episode: episode, source: source, media: media),
    );
  }

  @override
  ConsumerState<DownloadSheet> createState() => _DownloadSheetState();
}

class _DownloadSheetState extends ConsumerState<DownloadSheet> {
  List<VideoServer>? _servers;
  String? _error;

  final Map<String, List<VideoStream>> _streamsCache = {};
  final Map<String, String> _streamErrors = {};
  final Set<String> _loadingStreams = {};

  final Map<String, String> _streamSizes = {};

  @override
  void initState() {
    super.initState();
    if (widget.media.type == MediaType.MANGA) {
      _error = 'Manga downloading is not supported yet.';
      return;
    }
    _loadServers();
  }

  bool get _isDirect =>
      AddonStreamResolver.isDirectEpisode(widget.episode, widget.source);

  Future<void> _loadServers() async {
    try {
      final servers = _isDirect
          ? [VideoServer(id: 'auto', name: widget.source.name)]
          : await ref
                .read(animeSourceProvider(widget.source))
                .getServers(widget.episode.id);
      if (mounted) {
        setState(() => _servers = servers);
        if (servers.length == 1) {
          _loadStreams(servers.first);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  String _serverKey(VideoServer s) => '${s.id}_${s.name}_${s.type.name}';

  Future<void> _loadStreams(VideoServer server) async {
    final key = _serverKey(server);
    if (_streamsCache.containsKey(key) || _loadingStreams.contains(key)) return;

    setState(() {
      _loadingStreams.add(key);
      _streamErrors.remove(key);
    });

    try {
      final streams = _isDirect
          ? await ref
                .read(addonStreamResolverProvider)
                .resolveEpisodeStreams(
                  idResolver: ref.read(externalIdResolverProvider),
                  media: widget.media,
                  episode: widget.episode,
                  source: widget.source,
                )
          : await ref
                .read(animeSourceProvider(widget.source))
                .getSources(widget.episode.id, server);

      final splitStreamsList = <VideoStream>[];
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
                size: q.size,
              ),
            );
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _streamsCache[key] = splitStreamsList;
          _loadingStreams.remove(key);
        });
        _fetchStreamSizes(splitStreamsList);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _streamErrors[key] = e.toString();
          _loadingStreams.remove(key);
        });
      }
    }
  }

  Future<void> _fetchStreamSizes(List<VideoStream> streams) async {
    final httpClient = ref.read(httpClientProvider);
    for (final stream in streams) {
      if (_streamSizes.containsKey(stream.url) || stream.size != null) continue;
      try {
        final uri = Uri.parse(stream.url);
        final cleanPath = uri.path.toLowerCase();
        if (!cleanPath.endsWith('.m3u8') && !cleanPath.endsWith('.m3u')) {
          final res = await httpClient.head(
            stream.url,
            headers: stream.headers,
          );
          final len = res.headers?['content-length'];
          if (len != null) {
            final bytes = int.tryParse(len);
            if (bytes != null && bytes > 0) {
              if (mounted) {
                setState(() {
                  _streamSizes[stream.url] = _formatBytes(bytes);
                });
              }
            }
          }
        }
      } catch (_) {}
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(0)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOneDMInstalledAsync = ref.watch(isOneDMInstalledProvider);
    final isOneDMInstalled = isOneDMInstalledAsync.value ?? false;

    if (_error != null) {
      return _ErrorState(message: _error!, onRetry: _loadServers);
    }
    if (_servers == null) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
      );
    }
    if (_servers!.isEmpty) {
      return AppEmptyState(
        icon: Icons.dns_outlined,
        title: context.t.player.noServers,
        subtitle: context.t.discovery.tryAnotherSourceOrRefresh,
      );
    }

    if (_servers!.length == 1) {
      final server = _servers!.first;
      final key = _serverKey(server);
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: 2,
                right: 2,
                top: 4,
                bottom: 8,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      '${server.id.length <= 12 ? '[${server.id}] ' : ''}${server.name}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  _ServerTypeBadge(type: server.type),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildStreamsList(
              context,
              cs,
              server: server,
              streams: _streamsCache[key],
              isLoading: _loadingStreams.contains(key),
              error: _streamErrors[key],
              isOneDMInstalled: isOneDMInstalled,
              onRetry: () => _loadStreams(server),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          for (final server in _servers!)
            _ServerTile(
              server: server,
              streams: _streamsCache[_serverKey(server)],
              isLoading: _loadingStreams.contains(_serverKey(server)),
              error: _streamErrors[_serverKey(server)],
              isOneDMInstalled: isOneDMInstalled,
              streamSizes: _streamSizes,
              onExpand: () => _loadStreams(server),
              onRetry: () => _loadStreams(server),
              onDownload: (stream) => _startDownload(stream, server),
              on1DMDownload: (stream) => _start1DMDownload(stream, server),
              onExternalPlayer: (stream) => _launchExternalPlayer(stream),
              onCopyUrl: (stream) => _copyStreamUrl(stream),
            ),
        ],
      ),
    );
  }

  Widget _buildStreamsList(
    BuildContext context,
    ColorScheme cs, {
    required VideoServer server,
    required List<VideoStream>? streams,
    required bool isLoading,
    required String? error,
    required bool isOneDMInstalled,
    required VoidCallback onRetry,
  }) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2.5,
            ),
          ),
        ),
      );
    }

    if (error != null) {
      return _ErrorState(message: error, onRetry: onRetry);
    }

    if (streams == null || streams.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          context.t.discovery.noStreamsFoundForThisServer,
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
        ),
      );
    }

    return Column(
      children: streams.map((stream) {
        final size = _streamSizes[stream.url] ?? stream.size;
        final labelText = stream.displayTitleWithSize(size);

        return _StreamRowItem(
          stream: stream,
          labelText: labelText,
          isOneDMInstalled: isOneDMInstalled,
          onCopyUrl: () => _copyStreamUrl(stream),
          onExternalPlayer: () => _launchExternalPlayer(stream),
          on1DMDownload: () => _start1DMDownload(stream, server),
          onDownload: () => _startDownload(stream, server),
        );
      }).toList(),
    );
  }

  Future<List<SubtitleTrack>?> _promptSubtitles({
    VideoStream? stream,
    VideoServer? server,
  }) async {
    final serverStreams = <VideoServer, List<VideoStream>>{};

    if (server != null && stream != null) {
      final key = _serverKey(server);
      serverStreams[server] = _streamsCache[key] ?? [stream];
    }

    if (_servers == null) {
      try {
        _servers = _isDirect
            ? [VideoServer(id: 'auto', name: widget.source.name)]
            : await ref
                  .read(animeSourceProvider(widget.source))
                  .getServers(widget.episode.id);
      } catch (_) {}
    }

    if (_servers != null && _servers!.isNotEmpty) {
      final missingServers = _servers!
          .where((s) => !_streamsCache.containsKey(_serverKey(s)))
          .toList();

      if (missingServers.isNotEmpty) {
        final results = await Future.wait(
          missingServers.map((s) async {
            try {
              return _isDirect
                  ? await ref
                        .read(addonStreamResolverProvider)
                        .resolveEpisodeStreams(
                          idResolver: ref.read(externalIdResolverProvider),
                          media: widget.media,
                          episode: widget.episode,
                          source: widget.source,
                        )
                  : await ref
                        .read(animeSourceProvider(widget.source))
                        .getSources(widget.episode.id, s);
            } catch (_) {
              return <VideoStream>[];
            }
          }),
        );
        for (int i = 0; i < missingServers.length; i++) {
          _streamsCache[_serverKey(missingServers[i])] = results[i];
        }
      }

      for (final s in _servers!) {
        final streams = _streamsCache[_serverKey(s)];
        if (streams != null && streams.isNotEmpty) {
          serverStreams[s] = streams;
        }
      }
    }

    final subsList = SubtitleExtractor.extractFromServers(serverStreams);
    if (subsList.isEmpty) return [];

    if (!mounted) return [];
    return AppSheet.show<List<SubtitleTrack>>(
      context: context,
      title: context.t.discovery.selectSubtitles,
      titleIcon: Icons.subtitles_rounded,
      child: _SubtitleSelectionSheet(subtitles: subsList),
    );
  }

  Future<void> _startDownload(VideoStream stream, VideoServer server) async {
    final downloadUrl = DownloadUrlHelper.extractDownloadUrl(stream.url);
    if (downloadUrl == null || DownloadUrlHelper.isTorrent(stream.url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t.discovery.torrentsNotSupportedInternalDownloader,
            ),
          ),
        );
      }
      return;
    }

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
          rationale:
              'Used only to save downloaded video files to your chosen folder.',
        );

        if (!granted) {
          return;
        }
      }

      final batteryStatus = await Permission.ignoreBatteryOptimizations.status;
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

    final prefs = await ref.read(downloadPrefsProvider.future);
    final epNum = widget.episode.number.toString().contains('.0')
        ? widget.episode.number.toInt().toString()
        : widget.episode.number.toString();

    var fileName =
        '${prefs.formatFileName(title: widget.media.title.getPreferedTitle, number: 'Episode $epNum')}.mp4';
    fileName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

    final targetDir = DownloadFolders.mediaPath(
      prefs.downloadPath,
      widget.media,
      season: widget.episode.season,
    );

    final dir = Directory(targetDir);
    if (!await dir.exists()) {
      try {
        await dir.create(recursive: true);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create download folder: $e')),
          );
        }
        return;
      }
    }

    final mergedHeaders = DownloadUrlHelper.extractHeadersFromUrl(
      stream.url,
      stream.headers,
    );

    final sizeStr = _streamSizes[stream.url] ?? stream.size;

    // Check if user wants to download subtitles
    final selectedSubs = await _promptSubtitles(stream: stream, server: server);
    if (selectedSubs == null) {
      // User cancelled
      return;
    }

    final task = DownloadTask()
      ..url = downloadUrl
      ..mediaId = widget.media.id
      ..headersMap = mergedHeaders
      ..episodeNumber = widget.episode.number
      ..savePath = '$targetDir/$fileName'
      ..fileName = fileName
      ..requiresProxy = stream.requiresProxy
      ..totalBytes = DownloadUrlHelper.parseSizeToBytes(sizeStr)
      ..subtitles = selectedSubs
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
        .startDownload(task, media: widget.media, episode: widget.episode);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.downloads.downloadStarted)),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _start1DMDownload(
    VideoStream stream, [
    VideoServer? server,
  ]) async {
    final downloadUrl = DownloadUrlHelper.extractUrl(stream.url);
    if (downloadUrl.isEmpty) return;

    final selectedSubs = await _promptSubtitles(stream: stream, server: server);
    if (selectedSubs == null) {
      // User cancelled
      return;
    }

    final prefs = await ref.read(downloadPrefsProvider.future);
    final epNum = widget.episode.number.toString().contains('.0')
        ? widget.episode.number.toInt().toString()
        : widget.episode.number.toString();

    var fileName =
        '${prefs.formatFileName(title: widget.media.title.getPreferedTitle, number: 'Episode $epNum')}.mp4';
    fileName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

    final mergedHeaders = DownloadUrlHelper.extractHeadersFromUrl(
      stream.url,
      stream.headers,
    );

    final subtitleUrls = <String>[];
    final subtitleFileNames = <String>[];
    final usedSubNames = <String>{};

    for (final sub in selectedSubs) {
      if (sub.url.isEmpty || sub == SubtitleTrack.none) continue;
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
      subtitleUrls.add(subUrl);
      subtitleFileNames.add(subFileName);
    }

    final success = await OneDMService.instance.download(
      url: downloadUrl,
      fileName: fileName,
      headers: mergedHeaders,
      subtitleUrls: subtitleUrls,
      subtitleFileNames: subtitleFileNames,
    );

    if (mounted) {
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.discovery.sentStreamTo1dm)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.discovery.failedToLaunch1dm)),
        );
      }
    }
  }

  void _copyStreamUrl(VideoStream stream) {
    final copyUrl = DownloadUrlHelper.extractUrl(stream.url);
    Clipboard.setData(ClipboardData(text: copyUrl));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t.discovery.streamUrlCopiedToClipboard),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _launchExternalPlayer(VideoStream stream) async {
    if (Platform.isAndroid) {
      try {
        final intent = AndroidIntent(
          action: 'android.intent.action.VIEW',
          data: stream.url,
          type: 'video/*',
          arguments: {
            if (stream.headers != null)
              'android.media.intent.extra.HTTP_HEADERS': stream.headers,
            'title':
                '${widget.media.title.getPreferedTitle} - Ep ${widget.episode.number}',
          },
        );
        await intent.launch();
        if (mounted) Navigator.of(context).pop();
        return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to launch external player: $e')),
          );
        }
        return;
      }
    }

    final title =
        '${widget.media.title.getPreferedTitle} - Ep ${widget.episode.number}';
    bool launched = false;

    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      try {
        final List<String> args = [];
        if (stream.headers != null && stream.headers!.isNotEmpty) {
          final headerStr = stream.headers!.entries
              .map((e) => '${e.key}: ${e.value}')
              .join(',');
          args.add('--http-header-fields=$headerStr');
        }
        args.add('--force-media-title=$title');
        args.add(stream.url);

        await Process.start('mpv', args);
        launched = true;
      } catch (_) {}

      if (!launched) {
        try {
          final List<String> args = [];
          if (stream.headers != null &&
              stream.headers!.containsKey('Referer')) {
            args.add('--http-referrer=${stream.headers!['Referer']}');
          }
          if (stream.headers != null &&
              stream.headers!.containsKey('User-Agent')) {
            args.add('--http-user-agent=${stream.headers!['User-Agent']}');
          }
          args.add('--meta-title=$title');
          args.add(stream.url);

          await Process.start('vlc', args);
          launched = true;
        } catch (_) {}
      }
    }

    if (!launched) {
      try {
        final uri = Uri.parse(stream.url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          launched = true;
        }
      } catch (_) {}
    }

    if (mounted) {
      if (launched) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t.discovery.openingStreamInExternalPlayer),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t.discovery.couldNotLaunchExternalPlayer),
          ),
        );
      }
    }
  }
}

class _StreamRowItem extends StatelessWidget {
  final VideoStream stream;
  final String labelText;
  final bool isOneDMInstalled;
  final VoidCallback onCopyUrl;
  final VoidCallback onExternalPlayer;
  final VoidCallback on1DMDownload;
  final VoidCallback onDownload;

  const _StreamRowItem({
    required this.stream,
    required this.labelText,
    required this.isOneDMInstalled,
    required this.onCopyUrl,
    required this.onExternalPlayer,
    required this.on1DMDownload,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: ShapeDecoration(
                  color: cs.secondaryContainer,
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.video_library_rounded,
                      size: 14,
                      color: cs.onSecondaryContainer,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: MarqueeText(
                        text: labelText,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconButton(
                size: 32,
                tooltip: context.t.discovery.copyStreamLink,
                foregroundColor: cs.onSurfaceVariant,
                icon: const Icon(Icons.copy_rounded),
                onPressed: onCopyUrl,
              ),
              AppIconButton(
                size: 32,
                tooltip: context.t.discovery.playInExternalPlayer,
                foregroundColor: cs.onSurfaceVariant,
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: onExternalPlayer,
              ),
              if (isOneDMInstalled && Platform.isAndroid)
                AppIconButton(
                  size: 32,
                  tooltip: context.t.discovery.downloadVia1dm,
                  foregroundColor: cs.primary,
                  icon: const Icon(Icons.cloud_download_outlined),
                  onPressed: on1DMDownload,
                ),
              const SizedBox(width: 4),
              AppIconButton(
                size: 34,
                radius: 17,
                tooltip: context.t.common.download,
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                icon: const Icon(Icons.download_rounded),
                onPressed: onDownload,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServerTile extends StatelessWidget {
  const _ServerTile({
    required this.server,
    required this.streams,
    required this.isLoading,
    required this.error,
    required this.isOneDMInstalled,
    required this.streamSizes,
    required this.onExpand,
    required this.onRetry,
    required this.onDownload,
    required this.on1DMDownload,
    required this.onExternalPlayer,
    required this.onCopyUrl,
  });

  final VideoServer server;
  final List<VideoStream>? streams;
  final bool isLoading;
  final String? error;
  final bool isOneDMInstalled;
  final Map<String, String> streamSizes;
  final VoidCallback onExpand;
  final VoidCallback onRetry;
  final void Function(VideoStream) onDownload;
  final void Function(VideoStream) on1DMDownload;
  final void Function(VideoStream) onExternalPlayer;
  final void Function(VideoStream) onCopyUrl;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final subtitle = streams != null
        ? '${streams!.length} streams'
        : 'Tap to load streams';

    return AppExpandable(
      color: cs.surfaceContainerLow,
      headerPadding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      bodyPadding: const EdgeInsets.fromLTRB(10, 0, 10, 14),
      onExpansionChanged: (expanded) {
        if (expanded) onExpand();
      },
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: cs.secondaryContainer,
        child: Icon(
          Icons.play_circle_outline_rounded,
          size: 20,
          color: cs.onSecondaryContainer,
        ),
      ),
      title: '${server.id.length <= 12 ? '[${server.id}] ' : ''}${server.name}',
      subtitle: subtitle,
      trailing: _ServerTypeBadge(type: server.type),
      bodyBuilder: (context) => _buildContent(context, cs),
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme cs) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
            ),
          ),
        ),
      );
    }

    if (error != null) {
      return _ErrorState(message: error!, onRetry: onRetry);
    }

    if (streams == null || streams!.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          context.t.discovery.noStreamsFound,
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
        ),
      );
    }

    return Column(
      children: streams!.map((stream) {
        final size = streamSizes[stream.url] ?? stream.size;
        final labelText = stream.displayTitleWithSize(size);

        return _StreamRowItem(
          stream: stream,
          labelText: labelText,
          isOneDMInstalled: isOneDMInstalled,
          onCopyUrl: () => onCopyUrl(stream),
          onExternalPlayer: () => onExternalPlayer(stream),
          on1DMDownload: () => on1DMDownload(stream),
          onDownload: () => onDownload(stream),
        );
      }).toList(),
    );
  }
}

class _ServerTypeBadge extends StatelessWidget {
  final ServerType type;
  const _ServerTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDub = type == ServerType.dub;
    final isSub = type == ServerType.sub;

    final bgColor = isDub
        ? cs.primaryContainer.withValues(alpha: 0.5)
        : isSub
        ? cs.secondaryContainer.withValues(alpha: 0.5)
        : cs.surfaceContainerHighest;

    final textColor = isDub
        ? cs.onPrimaryContainer
        : isSub
        ? cs.onSecondaryContainer
        : cs.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type.displayName,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: textColor,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, color: cs.error, size: 28),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.error, fontSize: 12),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: context.t.common.retry,
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _SubtitleSelectionSheet extends StatefulWidget {
  final List<SubtitleTrack> subtitles;

  const _SubtitleSelectionSheet({required this.subtitles});

  @override
  State<_SubtitleSelectionSheet> createState() =>
      _SubtitleSelectionSheetState();
}

class _SubtitleSelectionSheetState extends State<_SubtitleSelectionSheet> {
  final Set<SubtitleTrack> _selected = {};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allSelected =
        widget.subtitles.isNotEmpty &&
        _selected.length == widget.subtitles.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.subtitles.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_selected.length} of ${widget.subtitles.length} selected',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                AppButton(
                  label: allSelected ? 'Deselect All' : 'Select All',
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: () {
                    setState(() {
                      if (allSelected) {
                        _selected.clear();
                      } else {
                        _selected.addAll(widget.subtitles);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: SelectionCardGroup(
              children: [
                for (final sub in widget.subtitles)
                  SelectionCardTile(
                    title: SubtitleExtractor.formatDisplayTitle(sub),
                    isSelected: _selected.contains(sub),
                    onTap: () {
                      setState(() {
                        if (_selected.contains(sub)) {
                          _selected.remove(sub);
                        } else {
                          _selected.add(sub);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppButton(
              label: context.t.common.cancel,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: () => Navigator.of(context).pop(null),
            ),
            const SizedBox(width: 8),
            AppButton(
              label: context.t.common.download,
              size: AppButtonSize.small,
              onPressed: () => Navigator.of(context).pop(_selected.toList()),
            ),
          ],
        ),
      ],
    );
  }
}
