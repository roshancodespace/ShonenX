import 'package:shonenx/shared/providers/security_prefs_provider.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:shonenx/features/insights/activity_recorder.dart';
import 'package:shonenx/features/insights/insights_repository.dart';
import 'package:shonenx/features/insights/playback_activity.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/features/player/domain/playback_preparation.dart';
import 'package:shonenx/features/player/domain/playback_recovery.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/source_engine/addon_service.dart';

import 'package:collection/collection.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/player/providers/addon_streams.dart';
import 'package:shonenx/features/player/providers/episode_playback_sources.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/features/player/providers/addon_subtitles.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/player/data/aniskip_resolver.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/providers/aniskip_prefs_provider.dart';
import 'package:shonenx/features/player/providers/aniskip_provider.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/player/providers/player_playback_lifecycle.dart';
import 'package:shonenx/features/player/providers/progress_tracker.dart';
import 'package:shonenx/features/player/providers/playback_selection.dart';
import 'package:shonenx/features/player/providers/subtitle_prefs_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_prefs_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_provider.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/engine/media_kit/media_kit_engine.dart';
import 'package:shonenx/features/player/engine/media_kit/mpv_engine_service.dart';
import 'package:shonenx/features/player/engine/better_player/better_player_engine.dart';
import 'package:shonenx/features/player/providers/media_kit_prefs_provider.dart';
import 'package:shonenx/features/player/providers/mpv_engine_provider.dart';
import 'package:shonenx/features/player/providers/better_player_prefs_provider.dart';
import 'package:shonenx/features/player/utils/episode_navigation.dart';
import 'package:shonenx/features/player/utils/screenshot_helper.dart';
import 'package:shonenx/features/reader/providers/preferred_scanlator_provider.dart';
import 'package:shonenx/core/network/stream_server/stream_server.dart';
import 'package:shonenx/core/network/stream_server/hls/hls_stream.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

class PlayerState {
  final List<VideoServer> servers;
  final List<VideoStream> streams;
  final List<SubtitleTrack> subtitles;
  final List<VideoStream> qualities;
  final VideoServer? activeServer;
  final VideoStream? activeStream;
  final VideoStream? activeQuality;
  final SubtitleTrack? activeSubtitle;
  final UnifiedEpisode? activeEpisode;
  final double playbackSpeed;
  final bool isLoading;
  final String? error;
  final PlaybackPhase phase;
  final PlaybackFailure? failure;
  final int? malId;
  final bool isUsingLocalFile;
  final String? availableLocalPath;

  const PlayerState({
    this.servers = const [],
    this.streams = const [],
    this.subtitles = const [],
    this.qualities = const [],
    this.activeServer,
    this.activeEpisode,
    this.activeSubtitle,
    this.activeStream,
    this.activeQuality,
    this.playbackSpeed = 1.0,
    this.isLoading = true,
    this.error,
    this.phase = PlaybackPhase.findingServers,
    this.failure,
    this.malId,
    this.isUsingLocalFile = false,
    this.availableLocalPath,
  });

  PlayerState copyWith({
    List<VideoServer>? servers,
    List<VideoStream>? streams,
    List<SubtitleTrack>? subtitles,
    List<VideoStream>? qualities,
    VideoServer? activeServer,
    bool clearActiveServer = false,
    VideoStream? activeStream,
    bool clearActiveStream = false,
    VideoStream? activeQuality,
    bool clearActiveQuality = false,
    SubtitleTrack? activeSubtitle,
    bool clearActiveSubtitle = false,
    UnifiedEpisode? activeEpisode,
    double? playbackSpeed,
    bool? isLoading,
    String? error,
    PlaybackPhase? phase,
    PlaybackFailure? failure,
    bool clearError = false,
    int? malId,
    bool? isUsingLocalFile,
    String? availableLocalPath,
    bool clearAvailableLocalPath = false,
  }) {
    return PlayerState(
      servers: servers ?? this.servers,
      streams: streams ?? this.streams,
      subtitles: subtitles ?? this.subtitles,
      qualities: qualities ?? this.qualities,
      activeServer: clearActiveServer
          ? null
          : (activeServer ?? this.activeServer),
      activeStream: clearActiveStream
          ? null
          : (activeStream ?? this.activeStream),
      activeQuality: clearActiveQuality
          ? null
          : (activeQuality ?? this.activeQuality),
      activeSubtitle: clearActiveSubtitle
          ? null
          : (activeSubtitle ?? this.activeSubtitle),
      activeEpisode: activeEpisode ?? this.activeEpisode,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      phase: phase ?? this.phase,
      failure: clearError ? null : (failure ?? this.failure),
      malId: malId ?? this.malId,
      isUsingLocalFile: isUsingLocalFile ?? this.isUsingLocalFile,
      availableLocalPath: clearAvailableLocalPath
          ? null
          : (availableLocalPath ?? this.availableLocalPath),
    );
  }
}

class PlayerController extends Notifier<PlayerState> {
  UnifiedMedia? _media;
  UnifiedMedia? get media => _media;
  int? get malId => state.malId;
  AnimeSource? _source;
  List<UnifiedEpisode>? _offlineEpisodes;
  List<UnifiedEpisode>? get offlineEpisodes => _offlineEpisodes;
  Map<String, String> _offlineFilePaths = const {};
  bool get canSwitchToOnline => _source != null;
  late ScreenshotController _screenshotController;

  late final PlaybackSelection _resolver;
  late final ProgressTracker _progressTracker;
  late final PlaybackActivity _activity;
  ActivityItem? _activityItem;

  late VideoEngine _engine;
  late PlayerPlaybackLifecycle _playbackLifecycle;
  VideoEngine get engine => _engine;

  final Set<SkipType> _alreadyAutoSkipped = {};

  List<AniSkipStamp> _currentSkips = [];

  bool _isSkipping = false;

  bool _endingSkipCooldown = false;
  Timer? _endingSkipCooldownTimer;

  bool _isDisposed = false;
  int _lastProgressSecond = -1;
  ProviderSubscription<AsyncValue<EpisodesListState>>? _episodesSub;

  int _playbackRequest = 0;
  final torrentStats = ValueNotifier<fw.TorrentStats?>(null);
  Timer? _torrentPoll;
  final _recovery = PlaybackRecovery();
  Timer? _engineErrorTimer;
  int? _engineErrorRequest;

  void _observeEngineError() {
    if (_engine.statusNotifier.value != PlayerStatus.error ||
        state.isLoading ||
        state.error != null ||
        state.activeStream == null) {
      _engineErrorTimer?.cancel();
      _engineErrorTimer = null;
      _engineErrorRequest = null;
      return;
    }
    final request = _playbackRequest;
    if (_engineErrorRequest == request) return;
    _engineErrorTimer?.cancel();
    _engineErrorRequest = request;
    final position = _engine.currentPosition;
    _engineErrorTimer = Timer(const Duration(seconds: 1), () {
      _engineErrorRequest = null;
      _engineErrorTimer = null;
      if (!_isCurrent(request) ||
          state.isLoading ||
          state.error != null ||
          _engine.statusNotifier.value != PlayerStatus.error ||
          _engine.currentPosition > position)
        return;
      _retryPosition = _engine.currentPosition;
      _fail(const PlaybackFailure(PlaybackFailureKind.unknown));
    });
  }

  void _completePreparation(int request) {
    if (!_isCurrent(request)) return;
    state = state.copyWith(isLoading: false);
    _observeEngineError();
  }

  Duration? _retryPosition;
  int? _torrentPollingRequest;

  void _stopTorrentPolling() {
    _torrentPoll?.cancel();
    _torrentPoll = null;
    _torrentPollingRequest = null;
    torrentStats.value = null;
  }

  void _pollTorrent(AddonService service, int request) {
    if (_torrentPollingRequest == request) return;
    _stopTorrentPolling();
    _torrentPollingRequest = request;
    Future<void> poll() async {
      if (!_isCurrent(request) || _torrentPollingRequest != request) return;
      try {
        final stats = await service.torrentStats();
        if (_isCurrent(request) && _torrentPollingRequest == request) {
          torrentStats.value = stats;
        }
      } catch (_) {
        if (_isCurrent(request) && _torrentPollingRequest == request) {
          torrentStats.value = null;
        }
      }
      if (_isCurrent(request) && _torrentPollingRequest == request) {
        _torrentPoll = Timer(const Duration(seconds: 2), poll);
      }
    }

    unawaited(poll());
  }

  void _fail(Object error, [StackTrace? stack]) {
    AppLogger.scope('PlayerController')
        .e('Playback failed during ${state.phase.name}', error, stack);
    final failure = PlaybackFailure.from(error, state.phase);
    state = state.copyWith(
      isLoading: false,
      error: failure.toString(),
      failure: failure,
    );
    _torrentPoll?.cancel();
    _torrentPoll = null;
    _torrentPollingRequest = null;
    if (state.activeStream != null) {
      final service = ref.read(addonServiceProvider);
      if (service.isTorrentUrl(state.activeStream!.url)) {
        unawaited(service.stopTorrentStream());
      }
    }
    final request = _playbackRequest;
    if (_activeMode is PlayerModeOnline &&
        !state.isUsingLocalFile &&
        state.activeEpisode != null &&
        const {
          PlaybackFailureKind.timeout,
          PlaybackFailureKind.unknown,
          PlaybackFailureKind.network,
          PlaybackFailureKind.expiredStream,
          PlaybackFailureKind.decoding,
          PlaybackFailureKind.noStreams,
        }.contains(failure.kind)) {
      final step = _recovery.next(
        current: state.activeStream,
        server: state.activeServer,
        streams: state.streams,
        servers: state.servers,
        refresh:
            failure.kind == PlaybackFailureKind.expiredStream &&
            state.activeServer?.id != 'auto',
        retry: failure.kind != PlaybackFailureKind.decoding,
      );
      if (step != null) {
        unawaited(
          Future<void>.microtask(() async {
            if (!_isCurrent(request) || state.error == null) return;
            await _recover(step);
          }),
        );
      }
    }
  }

  Future<void> _recover(RecoveryStep step) async {
    final episode = state.activeEpisode;
    if (episode == null) return;
    final position = _retryPosition;
    AppLogger.scope('PlayerController')
        .i('Playback recovery: ${step.action.name}');
    switch (step.action) {
      case RecoveryAction.retry:
        await retryPlayback(automatic: true);
      case RecoveryAction.stream:
        await changeStream(step.stream!, automatic: true, startAt: position);
      case RecoveryAction.server:
      case RecoveryAction.refresh:
        await _loadData(
          episode,
          server: step.server,
          startPosition: position,
          force: step.action == RecoveryAction.refresh,
          recovering: true,
        );
    }
  }

  void _phase(PlaybackPhase phase) {
    state = state.copyWith(phase: phase);
  }

  Future<void> retryPlayback({bool automatic = false}) async {
    final episode = state.activeEpisode;
    if (episode == null || state.isLoading) return;
    if (!automatic) _recovery.reset();
    final mode = _activeMode;
    if (_source == null && mode is PlayerModeOnline) {
      try {
        _source = ref.read(animeSourceProvider(mode.sourceInfo));
      } catch (error) {
        _fail(error);
        return;
      }
    }
    final quality = state.activeQuality;
    if (quality == null || state.isUsingLocalFile) {
      await _loadData(
        episode,
        server: state.activeServer,
        force: true,
        startPosition: _retryPosition,
        localFilePath: state.isUsingLocalFile ? state.availableLocalPath : null,
        recovering: automatic,
      );
      return;
    }
    final autoPlay = _shouldAutoPlay;
    final request = ++_playbackRequest;
    _stopTorrentPolling();
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      phase: PlaybackPhase.openingPlayer,
    );
    try {
      await _initVideoPlayer(
        quality,
        request: request,
        episode: episode,
        startAt: _retryPosition,
        autoPlay: autoPlay,
      );
      _completePreparation(request);
    } catch (error, stack) {
      if (_isCurrent(request)) _fail(error, stack);
    }
  }

  Future<void> cancelPreparation() async {
    if (!state.isLoading) return;
    final request = ++_playbackRequest;
    ++_episodeRequest;
    _stopTorrentPolling();
    _fail(const PlaybackFailure(PlaybackFailureKind.cancelled));
    await _queueEngineOperation(() async {
      if (_isCurrent(request)) await _engine.pause();
    }).catchError((Object _) {});
  }

  Future<bool> isTorrentAddonInstalled() =>
      ref.read(addonServiceProvider).isAddonInstalled('torrserver');

  bool _openingAutoPlay = true;

  bool get _shouldAutoPlay => state.isLoading || state.error != null
      ? _openingAutoPlay
      : _engine.playbackNotifier.value.playWhenReady;
  int _episodeRequest = 0;
  int _subtitleSelection = 0;
  Future<void> _engineOperation = Future.value();
  AniSkipArgs? _skipRequest;
  ProviderSubscription<AsyncValue<List<AniSkipStamp>>>? _skipSubscription;
  StreamSubscription<AddonStreamBatch>? _addonStreamSub;
  fw.CancellationToken? _addonStreamToken;
  void Function()? _releaseHlsStream;
  PlayerMode? _activeMode;

  bool _isCurrent(int request) => !_isDisposed && request == _playbackRequest;

  bool _isCurrentEpisode(int request) =>
      !_isDisposed && request == _episodeRequest;

  @override
  PlayerState build() {
    _isDisposed = false;

    final prefs = ref.read(playerPrefsProvider);
    _resolver = PlaybackSelection(
      preferredQuality: prefs.defaultQuality,
      preferredSubtitleLang: prefs.defaultSubtitleLang,
      preferredAudioLang: prefs.defaultAudioLang,
      preferredServerType: prefs.defaultServerType == ServerType.unknown
          ? null
          : prefs.defaultServerType,
    );
    _progressTracker = ProgressTracker(ref);

    _progressTracker.start(
      () => ProgressContext(
        media: _media,
        activeEpisode: state.isLoading ? null : state.activeEpisode,
        episodes: _activeMode is PlayerModeOnline
            ? _getEpisodesList() ?? const []
            : const [],
        sourceInfo: switch (_activeMode) {
          PlayerModeOnline(:final sourceInfo) => sourceInfo,
          _ => null,
        },
        engine: _engine,
        canCapture: !state.isLoading && _playbackLifecycle.canCaptureFrame,
      ),
    );

    // The engine belongs to the playback session, including in-app PiP.
    final mpvPath = ref.read(mpvEngineProvider).libraryPath;
    final canUseMediaKit =
        !Platform.isAndroid ||
        mpvPath != null ||
        MpvEngineService.instance.isBundledAvailable();
    final playerType = prefs.playerType == PlayerType.mediakit && canUseMediaKit
        ? PlayerType.mediakit
        : (Platform.isAndroid ? PlayerType.betterPlayer : PlayerType.mediakit);
    if (playerType == PlayerType.mediakit) {
      final prefs = ref.read(mediaKitPrefsProvider);
      _engine = MediaKitEngine(prefs, libmpvPath: mpvPath);
      ref.listen(mediaKitPrefsProvider, (_, next) {
        unawaited(
          _queueEngineOperation(
            () => (_engine as MediaKitEngine).updatePrefs(next),
          ).catchError((Object _) {}),
        );
      });
    } else {
      final prefs = ref.read(betterPlayerPrefsProvider);
      _engine = BetterPlayerEngine(prefs);
      ref.listen(betterPlayerPrefsProvider, (_, next) {
        unawaited(
          _queueEngineOperation(
            () => (_engine as BetterPlayerEngine).updatePrefs(next),
          ).catchError((Object _) {}),
        );
      });
    }

    _activity = PlaybackActivity(
      repository: ref.read(insightsRepositoryProvider),
      engine: _engine,
      item: () => _isDisposed || state.isLoading || state.error != null
          ? null
          : _activityItem,
      speed: () => state.playbackSpeed,
    );

    _playbackLifecycle = PlayerPlaybackLifecycle(
      engine: _engine,
      prefs: prefs,
      flushProgress: () => _progressTracker.flushProgress(skipCapture: true),
    );
    ref.listen(playerPrefsProvider, (_, next) {
      _playbackLifecycle.updatePrefs(next);
    });

    final addonService = ref.read(addonServiceProvider);

    ref.onDispose(() {
      _isDisposed = true;
      _engineErrorTimer?.cancel();
      _stopTorrentPolling();
      torrentStats.dispose();
      _episodesSub?.close();
      _episodesSub = null;
      _skipSubscription?.close();
      unawaited(_addonStreamSub?.cancel());
      _addonStreamSub = null;
      unawaited(_addonStreamToken?.cancel());
      _addonStreamToken = null;
      _playbackLifecycle.dispose();
      _endingSkipCooldownTimer?.cancel();
      _activity.dispose();
      _progressTracker.cancel();
      unawaited(_engine.dispose());
      unawaited(addonService.stopTorrentStream());
      _releaseHlsStream?.call();
      _releaseHlsStream = null;
    });

    ref.listen(subtitlePrefsProvider, (prev, current) {
      if (prev?.useCustomSubtitle != current.useCustomSubtitle) {
        _applyNativeSubtitle(state.activeSubtitle);
      }
    });

    _engine.audioTracksNotifier.addListener(() {
      if (_isDisposed) return;
      final tracks = _engine.audioTracksNotifier.value;
      if (tracks.isEmpty) return;
      final currentStream = state.activeQuality ?? state.activeStream;
      final hasExternalAudio = currentStream?.externalAudio.isNotEmpty ?? false;
      final match = _resolver.resolveAudioTrack(tracks);
      if (PlaybackSelection.shouldAutoSelectAudioTrack(
        hasExternalAudio: hasExternalAudio,
        activeTrack: _engine.activeAudioNotifier.value,
        matchedTrack: match,
      )) {
        _engine.setAudioTrack(match!);
      }
    });

    _engine.statusNotifier.addListener(() {
      if (_isDisposed) return;
      _observeEngineError();
      _updateDiscordRpc();
    });

    _engine.positionNotifier.addListener(() {
      if (_isDisposed) return;
      _onPlaybackProgress(
        _engine.positionNotifier.value,
        _engine.durationNotifier.value,
      );
    });

    _engine.durationNotifier.addListener(() {
      if (_isDisposed) return;
      final durationSec = _engine.durationNotifier.value.inSeconds;
      if (durationSec >= 50) {
        _fetchSkipsIfNeeded(durationSec: durationSec);
      }
    });

    _engine.subtitleTracksNotifier.addListener(() {
      if (_isDisposed) return;
      final nativeTracks = _engine.subtitleTracksNotifier.value;
      if (nativeTracks.isEmpty) return;

      final currentSubs = List<SubtitleTrack>.from(state.subtitles);
      bool changed = false;

      for (final nt in nativeTracks) {
        if (!currentSubs.any((s) => s.url == nt.url)) {
          currentSubs.add(nt);
          changed = true;
        }
      }

      if (changed) {
        state = state.copyWith(subtitles: currentSubs);

        if (state.activeSubtitle == SubtitleTrack.none ||
            state.activeSubtitle == null) {
          final newActive = _resolver.resolveSubtitle(currentSubs);
          if (newActive != SubtitleTrack.none) {
            changeSubtitle(newActive, remember: false);
          }
        }
      }
    });

    return const PlayerState();
  }

  void triggerEndingSkipCooldown() {
    _endingSkipCooldown = true;
    _endingSkipCooldownTimer?.cancel();
    _endingSkipCooldownTimer = Timer(const Duration(seconds: 3), () {
      _endingSkipCooldown = false;
    });
  }

  void _onPlaybackProgress(Duration position, Duration duration) {
    if (state.isLoading || state.error != null || state.activeEpisode == null)
      return;
    if (duration.inSeconds < 30 || position.inSeconds <= 0) return;

    final seconds = position.inSeconds;
    if (seconds == _lastProgressSecond) return;
    _lastProgressSecond = seconds;

    if (_currentSkips.isNotEmpty) {
      final prefs = ref.read(aniskipPrefsProvider);
      for (final skip in _currentSkips) {
        if (prefs.mode(skip.type) != SkipMode.auto) continue;

        final isInside = seconds >= skip.startTime && seconds < skip.endTime;
        if (isInside && _alreadyAutoSkipped.add(skip.type)) {
          _engine.seekTo(Duration(seconds: skip.endTime.ceil()));

          if (skip.type == SkipType.ending ||
              skip.type == SkipType.mixedEnding) {
            triggerEndingSkipCooldown();
          }
        }
      }
    }

    final playerPrefs = ref
        .read(playerPrefsProvider)
        .effectiveFor(_media?.type);
    if (playerPrefs.autoNext &&
        duration.inSeconds >= 60 &&
        position.inSeconds > 30 &&
        !state.isLoading &&
        !_isSkipping &&
        !_endingSkipCooldown) {
      final remaining = duration.inSeconds - position.inSeconds;
      if ((remaining <= 0 || position.inSeconds >= duration.inSeconds) &&
          hasNextEpisode) {
        skipEpisode();
      }
    }
  }

  String? get _mediaPreferenceKey {
    final media = _media;
    if (media == null ||
        media.detailsRef == null ||
        ref.read(securityPrefsProvider).incognitoMode ||
        !ref.read(playerPrefsProvider).rememberPerMedia)
      return null;
    return 'playback_preferences:${media.storageKey}';
  }

  Map<String, dynamic> _readMediaPreferences(String key) {
    final storage = ref.read(sharedPreferencesProvider);
    try {
      return jsonDecode(storage.getString(key) ?? '{}') as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  bool _rememberMediaPreference(String field, Object value) {
    final key = _mediaPreferenceKey;
    if (key == null) return false;
    final preferences = _readMediaPreferences(key)..[field] = value;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(key, jsonEncode(preferences)),
    );
    return true;
  }

  double _restoreMediaPreferences() {
    final defaults = ref.read(playerPrefsProvider).effectiveFor(_media?.type);
    final key = _mediaPreferenceKey;
    final saved = key == null
        ? <String, dynamic>{}
        : _readMediaPreferences(key);
    _resolver.preferredQuality =
        (saved['quality'] is String ? saved['quality'] as String : null) ??
        defaults.defaultQuality;
    _resolver.preferredAudioLang =
        (saved['audio'] is String ? saved['audio'] as String : null) ??
        defaults.defaultAudioLang;
    _resolver.preferredSubtitleLang =
        (saved['subtitle'] is String ? saved['subtitle'] as String : null) ??
        defaults.defaultSubtitleLang;
    _resolver.preferredServerId = null;
    final serverType =
        ServerType.values
            .where((type) => type.name == saved['serverType'])
            .firstOrNull ??
        defaults.defaultServerType;
    _resolver.preferredServerType = serverType == ServerType.unknown
        ? null
        : serverType;
    final speed = saved['speed'];
    return speed is num && speed.isFinite
        ? speed.toDouble().clamp(0.25, 2.0)
        : 1;
  }

  Future<void> initialize(
    PlayerMode mode, {
    required ScreenshotController screenshotController,
  }) async {
    _engine.hideInAppPip();
    _screenshotController = screenshotController;
    _progressTracker.setScreenshotController(screenshotController);
    if (_activeMode == mode && state.activeEpisode != null) return;

    _activeMode = mode;
    _episodesSub?.close();
    _episodesSub = null;
    _source = null;
    _offlineEpisodes = null;
    _offlineFilePaths = const {};

    final (episode, startPosition, localFilePath) = switch (mode) {
      PlayerModeOnline() => (
        mode.episode,
        mode.startPosition,
        mode.localFilePath,
      ),
      PlayerModeOffline() => (
        mode.episode ??
            UnifiedEpisode(
              id: mode.filePath,
              number: 1,
              title: mode.title ?? 'Local Media',
            ),
        mode.startPosition,
        mode.filePath,
      ),
    };
    _activity.finish();
    _activityItem = null;
    _media = switch (mode) {
      PlayerModeOnline() => mode.media,
      PlayerModeOffline() => mode.media,
    };
    Object? sourceError;
    if (mode is PlayerModeOnline) {
      try {
        _source = ref.read(animeSourceProvider(mode.sourceInfo));
      } catch (error) {
        sourceError = error;
      }
      _episodesSub = ref.listen(
        episodesListProvider(MediaArgs.fromMedia(mode.media)),
        (_, _) {},
      );
    } else if (mode is PlayerModeOffline) {
      _offlineEpisodes = mode.episodes ?? [episode];
      _offlineFilePaths = {
        ...?mode.episodeFilePaths,
        episode.id: mode.filePath,
      };
    }

    final immediateMalId = mode is PlayerModeOnline
        ? int.tryParse(mode.media.externalIds.mal ?? '') ??
              int.tryParse(mode.media.idMal ?? '')
        : null;
    state = PlayerState(
      malId: immediateMalId,
      playbackSpeed: _restoreMediaPreferences(),
    );
    if (mode is PlayerModeOnline && immediateMalId == null) {
      unawaited(_resolveMalId(mode.media));
    }
    await _loadData(
      episode,
      startPosition: startPosition,
      localFilePath: localFilePath,
      sourceError: sourceError,
    );
  }

  Future<void> _resolveMalId(UnifiedMedia media) async {
    final mode = _activeMode;
    try {
      final id = await ref
          .read(aniSkipResolverProvider)
          .resolveMalId(media: media);
      if (!_isDisposed && _activeMode == mode && id != null) {
        state = state.copyWith(malId: id);
        _fetchSkipsIfNeeded();
      }
    } catch (_) {}
  }

  void _fetchSkipsIfNeeded({int? durationSec}) {
    if (state.isLoading) return;
    final duration = durationSec ?? _engine.durationNotifier.value.inSeconds;
    final malId = state.malId;
    final ep = state.activeEpisode;
    if (malId == null || ep == null || duration < 50 || ep.number % 1 != 0) {
      return;
    }

    final args = AniSkipArgs(
      malId: malId,
      episodeNumber: ep.number.toInt(),
      episodeLength: duration,
    );

    if (_skipRequest == args) return;
    _skipRequest = args;
    _skipSubscription?.close();
    _skipSubscription = ref.listen(
      aniSkipProvider(args),
      (_, next) => _currentSkips = next.value ?? const [],
      fireImmediately: true,
    );
  }

  String? _resolveLocalPath(UnifiedEpisode episode) {
    final mapped = _offlineFilePaths[episode.id];
    if (mapped != null && File(mapped).existsSync()) return mapped;

    final tasks = ref.read(downloadTasksProvider).value;
    if (tasks == null || _media == null) return null;

    final mediaId = _media!.id.toString();
    for (final t in tasks) {
      if (t.isManga || t.status != DownloadStatus.completed) continue;
      if (t.mediaId == mediaId &&
          (t.episodeNumber - episode.number).abs() < 0.01 &&
          File(t.savePath).existsSync()) {
        return t.savePath;
      }
    }
    return null;
  }

  Future<void> switchPlaybackSource({required bool useLocal}) async {
    final ep = state.activeEpisode;
    if (ep == null) return;
    final pos = _engine.currentPosition;
    final targetLocal = useLocal
        ? (state.availableLocalPath ?? _resolveLocalPath(ep))
        : null;
    if (useLocal && targetLocal == null) return;
    if (!useLocal && _source == null) return;
    await _loadData(
      ep,
      startPosition: pos,
      localFilePath: targetLocal,
      force: !useLocal,
    );
  }

  Future<void> _loadData(
    UnifiedEpisode episode, {
    VideoServer? server,
    Duration? startPosition,
    bool force = false,
    String? localFilePath,
    Object? sourceError,
    bool recovering = false,
  }) async {
    if (!recovering) _recovery.reset();
    final request = ++_playbackRequest;
    final previousStream = state.activeStream;
    if (previousStream != null) {
      final addons = ref.read(addonServiceProvider);
      if (addons.isTorrentUrl(previousStream.url)) {
        unawaited(addons.stopTorrentStream());
      }
    }
    _stopTorrentPolling();
    unawaited(_addonStreamSub?.cancel());
    _addonStreamSub = null;
    unawaited(_addonStreamToken?.cancel());
    _addonStreamToken = null;
    _retryPosition = startPosition;
    final episodeRequest = ++_episodeRequest;
    final source = _source;
    final sources = source == null
        ? null
        : EpisodePlaybackSources(source, episode.id);
    final detectedLocal = _resolveLocalPath(episode);
    final localPath = localFilePath != null && File(localFilePath).existsSync()
        ? localFilePath
        : source == null
        ? detectedLocal
        : null;
    final media = _media;
    final mode = _activeMode;
    _activityItem = media != null
        ? ActivityItem.media(media, episode)
        : mode is PlayerModeOffline
        ? ActivityItem.local(
            path: mode.episodeFilePaths?[episode.id] ?? mode.filePath,
            mediaType: 'video',
            title: mode.title ?? episode.title ?? 'Local video',
            episode: episode,
          )
        : null;
    final isNewEpisode = state.activeEpisode?.id != episode.id;
    final autoPlay = _openingAutoPlay = isNewEpisode || _shouldAutoPlay;
    final knownServers = !isNewEpisode && !force
        ? state.servers
        : const <VideoServer>[];

    if (isNewEpisode) {
      _activity.finish();
      _alreadyAutoSkipped.clear();
      _currentSkips = [];
      _skipRequest = null;
      _skipSubscription?.close();
      _skipSubscription = null;
      _lastProgressSecond = -1;
      _endingSkipCooldown = false;
      _endingSkipCooldownTimer?.cancel();
      _progressTracker.resetThumbnail();
      unawaited(_engine.pause());
      ref.read(runtimeSubtitleTranslationProvider.notifier).resetForNewStream();
    }

    state = state.copyWith(
      isLoading: true,
      phase: PlaybackPhase.findingServers,
      clearError: true,
      activeEpisode: episode,
      isUsingLocalFile: localPath != null,
      availableLocalPath: localPath ?? detectedLocal,
      clearAvailableLocalPath: (localPath ?? detectedLocal) == null,
      servers: knownServers,
      clearActiveServer: true,
      streams: const [],
      clearActiveStream: true,
      qualities: const [],
      clearActiveQuality: true,
      subtitles: const [SubtitleTrack.none],
      activeSubtitle: SubtitleTrack.none,
    );

    try {
      if (localPath != null) {
        final stream = VideoStream(url: localPath, quality: 'Offline · Local');
        // Local playback starts independently of the extension.
        await _openEpisodeStream(
          request,
          episode,
          stream,
          startPosition: startPosition,
          autoPlay: autoPlay,
        );
        if (_isCurrent(request) && sources != null) {
          unawaited(_loadLocalPlaybackMetadata(episodeRequest, sources));
        }
        return;
      }

      final mode = _activeMode;
      final service = ShonenXExtensionService.instance;
      if (mode is PlayerModeOnline &&
          _media != null &&
          (episode.id.startsWith('direct:') ||
              service?.isDirectByIdNoMetadata(
                    id: mode.sourceInfo.id,
                    name: mode.sourceInfo.name,
                    engineId: mode.sourceInfo.engineId,
                  ) ==
                  true)) {
        await _loadDirectAddonStreams(
          request,
          episodeRequest,
          episode,
          startPosition: startPosition,
          autoPlay: autoPlay,
        );
        return;
      }

      if (sources == null) {
        throw sourceError ??
            const PlaybackFailure(PlaybackFailureKind.offlineFile);
      }
      final servers = knownServers.isEmpty
          ? await sources.getServers()
          : knownServers;
      if (!_isCurrent(request)) return;
      if (servers.isEmpty)
        throw const PlaybackFailure(PlaybackFailureKind.noServers);

      final selected = _resolver.resolveServer(servers, explicit: server);
      state = state.copyWith(servers: servers, activeServer: selected);
      _phase(PlaybackPhase.findingStreams);
      final loaded = await sources.getStreams(selected);
      if (!_isCurrent(request)) return;
      final streams = recovering
          ? loaded.where(PlaybackRecovery.isHttp).toList()
          : loaded;
      if (streams.isEmpty)
        throw const PlaybackFailure(PlaybackFailureKind.noStreams);

      final stream = _resolver.resolveStream(streams);
      final tracks = sources.subtitlesFrom({selected: streams});
      final subtitle = _resolver.resolveSubtitle(tracks);
      final qualities = _resolver.resolveQualities(
        streams,
        stream,
        ref.read(httpClientProvider),
      );
      final wantsFixedQuality =
          _resolver.preferredQuality != null &&
          _resolver.preferredQuality != 'Auto';
      if (wantsFixedQuality) _phase(PlaybackPhase.extractingQualities);
      final initialQualities = wantsFixedQuality ? await qualities : null;
      if (!_isCurrent(request)) return;

      state = state.copyWith(
        streams: streams,
        subtitles: tracks,
        activeSubtitle: subtitle,
      );
      await _openEpisodeStream(
        request,
        episode,
        stream,
        quality: initialQualities?.active,
        qualities: initialQualities?.list,
        startPosition: startPosition,
        autoPlay: autoPlay,
      );
      if (!_isCurrent(request)) return;
      if (state.activeSubtitle == subtitle && subtitle != SubtitleTrack.none) {
        _checkAndTriggerAutoTranslation(subtitle, state.subtitles);
      }
      unawaited(
        _loadOtherSubtitles(
          episodeRequest,
          sources,
          servers,
          alreadyLoaded: {selected: streams},
        ),
      );
      if (initialQualities == null) {
        final result = await qualities;
        if (!_isCurrent(request)) return;
        state = state.copyWith(
          qualities: result.list,
          activeQuality: result.active,
        );
      }
    } catch (error) {
      if (_isCurrent(request)) {
        _fail(error);
      }
    }
  }

  Future<void> _loadDirectAddonStreams(
    int request,
    int episodeRequest,
    UnifiedEpisode episode, {
    Duration? startPosition,
    required bool autoPlay,
  }) async {
    final media = _media;
    if (media == null) {
      throw const PlaybackFailure(PlaybackFailureKind.noStreams);
    }

    final defaultServer = VideoServer(id: 'auto', name: 'All addons');
    state = state.copyWith(
      servers: [defaultServer],
      activeServer: defaultServer,
    );
    _phase(PlaybackPhase.findingStreams);

    final identity = await ref
        .read(externalIdResolverProvider)
        .resolve(media, episode: episode, allowVideoIdLookup: true);
    if (!_isCurrent(request)) return;

    final token = fw.CancellationToken();
    _addonStreamToken = token;

    final collected = <VideoStream>[];
    final seenSubUrls = <String>{};
    final collectedSubs = <SubtitleTrack>[SubtitleTrack.none];
    var opened = false;
    Object? lastError;

    final completer = Completer<void>();
    token.onCancel(() {
      if (!completer.isCompleted) completer.complete();
    });
    _addonStreamSub = ref
        .read(addonStreamsProvider)
        .resolveProgressive(identity, cancellationToken: token)
        .listen(
          (batch) async {
            if (!_isCurrentEpisode(episodeRequest) || token.isCancelled) return;
            if (batch.hasError) {
              lastError ??= batch.error;
              return;
            }
            final newStreams = batch.streams
                .where((s) => s.isPlayableDirectly && s.url.isNotEmpty)
                .toList();
            if (newStreams.isEmpty) return;
            collected.addAll(newStreams);
            for (final s in newStreams) {
              for (final sub in s.subtitles) {
                if (sub.url.isNotEmpty && seenSubUrls.add(sub.url)) {
                  collectedSubs.add(sub);
                }
              }
            }
            if (opened) {
              state = state.copyWith(
                streams: List<VideoStream>.from(collected),
                subtitles: {...state.subtitles, ...collectedSubs}.toList(),
              );
              return;
            }
            opened = true;
            try {
              final stream = _resolver.resolveStream(collected);
              final subtitle = _resolver.resolveSubtitle(collectedSubs);
              final qualities = _resolver.resolveQualities(
                collected,
                stream,
                ref.read(httpClientProvider),
              );
              final wantsFixedQuality =
                  _resolver.preferredQuality != null &&
                  _resolver.preferredQuality != 'Auto';
              if (wantsFixedQuality) _phase(PlaybackPhase.extractingQualities);
              final initialQualities = wantsFixedQuality
                  ? await qualities
                  : null;
              if (!_isCurrent(request)) return;
              state = state.copyWith(
                streams: List<VideoStream>.from(collected),
                subtitles: List<SubtitleTrack>.from(collectedSubs),
                activeSubtitle: subtitle,
              );
              await _openEpisodeStream(
                request,
                episode,
                stream,
                quality: initialQualities?.active,
                qualities: initialQualities?.list,
                startPosition: startPosition,
                autoPlay: autoPlay,
              );
              if (!_isCurrent(request)) return;
              if (state.activeSubtitle == subtitle &&
                  subtitle != SubtitleTrack.none) {
                _checkAndTriggerAutoTranslation(subtitle, state.subtitles);
              }
              unawaited(() async {
                try {
                  final activeStream = state.activeStream;
                  final subIdentity = identity.withStreamHints(
                    videoHash: activeStream?.videoHash,
                    videoSize: activeStream?.videoSize,
                    filename: activeStream?.filename,
                  );
                  final extraSubs = await ref
                      .read(addonSubtitlesProvider)
                      .fetchSubtitles(subIdentity);
                  if (!_isCurrentEpisode(episodeRequest) || extraSubs.isEmpty) {
                    return;
                  }
                  final byUrl = {
                    for (final track in state.subtitles) track.url: track,
                    for (final track in extraSubs) track.url: track,
                  };
                  state = state.copyWith(subtitles: byUrl.values.toList());
                } catch (_) {}
              }());
              if (initialQualities == null) {
                final result = await qualities;
                if (!_isCurrent(request)) return;
                state = state.copyWith(
                  qualities: result.list,
                  activeQuality: result.active,
                );
              }
            } catch (e, stack) {
              if (_isCurrent(request)) _fail(e, stack);
            }
          },
          onError: (Object e) {
            lastError ??= e;
            if (!completer.isCompleted) completer.complete();
          },
          onDone: () {
            if (!completer.isCompleted) completer.complete();
          },
          cancelOnError: false,
        );

    await completer.future;
    if (!_isCurrent(request)) return;
    if (!opened) {
      if (lastError != null) throw lastError!;
      throw const PlaybackFailure(PlaybackFailureKind.noStreams);
    }
  }

  Future<void> _openEpisodeStream(
    int request,
    UnifiedEpisode episode,
    VideoStream stream, {
    VideoStream? quality,
    List<VideoStream>? qualities,
    Duration? startPosition,
    required bool autoPlay,
  }) async {
    final playbackStream = quality ?? stream;
    state = state.copyWith(
      streams: state.streams.isEmpty ? [stream] : state.streams,
      activeStream: stream,
      qualities: qualities ?? [playbackStream],
      activeQuality: playbackStream,
    );
    await _initVideoPlayer(
      playbackStream,
      request: request,
      startAt: startPosition,
      episode: episode,
      autoPlay: autoPlay,
    );
    if (!_isCurrent(request)) return;
    _completePreparation(request);
    _fetchSkipsIfNeeded();
    _updateDiscordRpc();
  }

  Future<void> _loadLocalPlaybackMetadata(
    int request,
    EpisodePlaybackSources sources,
  ) async {
    try {
      final servers = await sources.getServers();
      if (!_isCurrentEpisode(request) || servers.isEmpty) return;
      state = state.copyWith(servers: servers);
      await _loadOtherSubtitles(request, sources, servers, autoSelect: true);
    } catch (_) {
      // A failed extension request should never interrupt local playback.
    }
  }

  Future<void> _loadOtherSubtitles(
    int request,
    EpisodePlaybackSources sources,
    List<VideoServer> servers, {
    Map<VideoServer, List<VideoStream>> alreadyLoaded = const {},
    bool autoSelect = false,
  }) async {
    final selection = _subtitleSelection;
    final remoteSubtitles = await sources.getSubtitles(
      servers,
      alreadyLoaded: alreadyLoaded,
    );
    if (!_isCurrentEpisode(request)) return;

    List<SubtitleTrack> addonSubtitles = const [];
    final media = _media;
    if (media != null) {
      try {
        final activeStream = state.activeStream;
        final identity =
            (await ref
                    .read(externalIdResolverProvider)
                    .resolve(media, episode: state.activeEpisode))
                .withStreamHints(
                  videoHash: activeStream?.videoHash,
                  videoSize: activeStream?.videoSize,
                  filename: activeStream?.filename,
                );
        addonSubtitles = await ref
            .read(addonSubtitlesProvider)
            .fetchSubtitles(identity);
      } catch (_) {}
    }
    if (!_isCurrentEpisode(request)) return;

    final byUrl = {
      for (final track in state.subtitles) track.url: track,
      for (final track in remoteSubtitles) track.url: track,
      for (final track in addonSubtitles) track.url: track,
    };
    final subtitles = byUrl.values.toList();
    state = state.copyWith(subtitles: subtitles);
    if (autoSelect &&
        selection == _subtitleSelection &&
        (state.activeSubtitle == null ||
            state.activeSubtitle == SubtitleTrack.none)) {
      final subtitle = _resolver.resolveSubtitle(subtitles);
      if (subtitle == SubtitleTrack.none) return;
      state = state.copyWith(activeSubtitle: subtitle);
      await _applyNativeSubtitle(subtitle, reportError: false);
      if (_isCurrentEpisode(request) && state.activeSubtitle == subtitle) {
        _checkAndTriggerAutoTranslation(subtitle, subtitles);
      }
    }
  }

  Future<void> changeServer(VideoServer newServer) async {
    final episode = state.activeEpisode;
    if (episode == null) return;
    final active = state.activeServer;
    if (!state.isUsingLocalFile &&
        active != null &&
        newServer.id == active.id &&
        newServer.type == active.type) {
      return; // Already on this server
    }

    _resolver.preferredServerId = newServer.id;
    _resolver.preferredServerType = newServer.type;
    _rememberMediaPreference('serverType', newServer.type.name);

    final currentPos = _engine.currentPosition;
    await _loadData(episode, server: newServer, startPosition: currentPos);
  }

  // Switch between sub/dub server variants if available
  Future<void> changeServerType({bool? isDub, bool toggle = true}) async {
    ServerType targetType = isDub == true ? ServerType.dub : ServerType.sub;
    if (toggle && isDub == null) {
      targetType = state.activeServer?.type == ServerType.dub
          ? ServerType.sub
          : ServerType.dub;
    }

    final server = state.servers.firstWhereOrNull((s) => s.type == targetType);
    if (server == null) return;
    await changeServer(server);
  }

  Future<void> changeStreamType({bool? isDub, bool toggle = true}) async {
    final currentStream = state.activeStream;
    if (currentStream == null || state.isUsingLocalFile) return;

    bool targetDub = isDub ?? false;
    if (toggle && isDub == null) {
      final q = currentStream.displayTitle.toLowerCase();
      targetDub = !(q.contains('dub') || q.contains('english'));
    }

    _resolver.preferredServerType = targetDub ? ServerType.dub : ServerType.sub;
    _rememberMediaPreference('serverType', _resolver.preferredServerType!.name);

    VideoStream? targetStream;
    if (targetDub) {
      targetStream = state.streams.firstWhereOrNull((s) {
        final sq = s.displayTitle.toLowerCase();
        return sq.contains('dub') || sq.contains('english');
      });
    } else {
      // Prefer explicit "sub" / "japanese", fall back to anything non-dub
      targetStream = state.streams.firstWhereOrNull((s) {
        final sq = s.displayTitle.toLowerCase();
        return sq.contains('sub') || sq.contains('japanese');
      });
      targetStream ??= state.streams.firstWhereOrNull((s) {
        final sq = s.displayTitle.toLowerCase();
        return !sq.contains('dub') && !sq.contains('english');
      });
    }

    if (targetStream != null && targetStream != currentStream) {
      await changeStream(targetStream);
    }
  }

  Future<void> changeStream(
    VideoStream newStream, {
    bool automatic = false,
    Duration? startAt,
  }) async {
    if (state.isUsingLocalFile || !state.streams.contains(newStream)) return;
    if (!automatic) _recovery.reset();
    final request = ++_playbackRequest;
    _stopTorrentPolling();
    final currentPos =
        startAt ?? (automatic ? Duration.zero : _engine.currentPosition);
    _retryPosition = currentPos;
    final autoPlay = _openingAutoPlay = _shouldAutoPlay;

    state = state.copyWith(
      isLoading: true,
      phase: PlaybackPhase.extractingQualities,
      activeStream: newStream,
      clearActiveQuality: true,
      clearError: true,
    );

    try {
      final httpClient = ref.read(httpClientProvider);
      final qualityResult = await _resolver.resolveQualities(
        state.streams,
        newStream,
        httpClient,
      );

      if (!_isCurrent(request)) return;
      state = state.copyWith(
        qualities: qualityResult.list,
        activeQuality: qualityResult.active,
      );

      await _initVideoPlayer(
        qualityResult.active,
        request: request,
        startAt: currentPos,
        episode: state.activeEpisode,
        autoPlay: autoPlay,
      );
      _completePreparation(request);
    } catch (e, stack) {
      if (!_isCurrent(request)) return;
      _fail(e, stack);
    }
  }

  Future<void> changeQuality(VideoStream newQuality) async {
    if (state.activeQuality == newQuality) {
      return;
    }

    if (state.isUsingLocalFile || !state.qualities.contains(newQuality)) return;
    _recovery.reset();
    final request = ++_playbackRequest;
    _stopTorrentPolling();
    final cleanQuality = newQuality.resolution;
    _resolver.preferredQuality = cleanQuality;
    _rememberMediaPreference('quality', cleanQuality);

    final currentPos = _engine.currentPosition;
    _retryPosition = currentPos;
    final autoPlay = _openingAutoPlay = _shouldAutoPlay;

    state = state.copyWith(
      activeQuality: newQuality,
      isLoading: true,
      phase: PlaybackPhase.openingPlayer,
      clearError: true,
    );

    try {
      await _initVideoPlayer(
        newQuality,
        request: request,
        startAt: currentPos,
        episode: state.activeEpisode,
        autoPlay: autoPlay,
      );
      _completePreparation(request);
    } catch (e, stack) {
      if (!_isCurrent(request)) return;
      _fail(e, stack);
    }
  }

  Future<VideoStream> _resolveStream(
    VideoStream stream, {
    required int request,
    UnifiedEpisode? episode,
  }) async {
    VideoStream resolvedStream = stream;
    final addonService = ref.read(addonServiceProvider);

    if (addonService.isTorrentUrl(stream.url)) {
      final ep = episode ?? state.activeEpisode;
      final epString = ep != null
          ? (ep.number % 1 == 0 ? '${ep.number.toInt()}' : '${ep.number}')
          : null;

      _phase(PlaybackPhase.startingTorrent);
      final resolvedUrl = await addonService.resolveTorrentStream(
        url: stream.url,
        preferredFileIndex: stream.fileIdx,
        episode: epString,
        title: _media?.title.getPreferedTitle,
        isCancelled: () => !_isCurrent(request),
        onStage: (stage) {
          if (!_isCurrent(request)) return;
          _phase(switch (stage) {
            fw.TorrentPreparationStage.startingServer =>
              PlaybackPhase.startingTorrent,
            fw.TorrentPreparationStage.addingTorrent =>
              PlaybackPhase.addingTorrent,
            fw.TorrentPreparationStage.findingFiles =>
              PlaybackPhase.findingTorrentFiles,
          });
          if (stage == fw.TorrentPreparationStage.findingFiles) {
            _pollTorrent(addonService, request);
          }
        },
      );

      if (!_isCurrent(request)) return stream;
      if (resolvedUrl.isEmpty) {
        throw Exception('Failed to resolve torrent stream URL.');
      }

      resolvedStream = stream.copyWith(
        url: resolvedUrl,
        requiresProxy: false,
        headers: const {},
      );
    } else {
      await addonService.stopTorrentStream();
      if (!_isCurrent(request)) return stream;
    }

    _releaseHlsStream?.call();
    _releaseHlsStream = null;
    if (resolvedStream.needsHlsProxy) {
      // Keep autoDispose StreamServer alive during playback.
      final subscription = ref.listen(streamServerProvider, (_, _) {});
      final server = subscription.read();
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      void release() {
        server.unregister(id);
        subscription.close();
      }

      try {
        final localUrl = await server.register(
          HlsStream(
            id: id,
            upstreamUrl: resolvedStream.url,
            headers: resolvedStream.headers ?? {},
          ),
        );
        if (!_isCurrent(request)) {
          release();
          return stream;
        }
        resolvedStream = resolvedStream.copyWith(url: localUrl);
        _releaseHlsStream = release;
      } catch (_) {
        release();
        rethrow;
      }
    }

    return resolvedStream;
  }

  /// Serializes engine opens and drops superseded requests before they start.
  Future<void> _initVideoPlayer(
    VideoStream stream, {
    required int request,
    Duration? startAt,
    UnifiedEpisode? episode,
    required bool autoPlay,
  }) {
    return _queueEngineOperation(() async {
      if (!_isCurrent(request)) return;
      final streamToPlay = await _resolveStream(
        stream,
        request: request,
        episode: episode,
      );
      if (!_isCurrent(request)) return;

      AppLogger.scope('PlayerController').i(
        'Opening ${streamToPlay.kind.name} stream from ${Uri.tryParse(streamToPlay.url)?.host ?? ''}; '
        'headers=${streamToPlay.headers?.keys.join(', ') ?? 'none'}; '
        'response overrides=${streamToPlay.responseHeaders.keys.join(', ')}',
      );
      _phase(PlaybackPhase.openingPlayer);
      final useCustomSub = ref.read(subtitlePrefsProvider).useCustomSubtitle;
      final subtitle = state.activeSubtitle;
      final isInternal = subtitle?.url.startsWith('internal:') ?? false;
      final activeSub =
          subtitle == null ||
              subtitle.url.isEmpty ||
              (useCustomSub && !isInternal)
          ? null
          : subtitle;
      final engine = _engine;
      if (engine is VideoEnhancementSession) {
        (engine as VideoEnhancementSession).setAnimeContent(
          _media?.type == MediaType.ANIME,
        );
      }
      await _engine.initialize(
        streamToPlay,
        subtitle: activeSub,
        startAt: startAt,
        autoPlay: autoPlay,
      );
      if (_isCurrent(request)) {
        try {
          await _engine.setSpeed(state.playbackSpeed);
        } catch (error) {
          debugPrint('Failed to restore playback speed: $error');
        }
      }
    });
  }

  Future<void> _queueEngineOperation(Future<void> Function() action) {
    final operation = _engineOperation.then((_) async {
      if (!_isDisposed) await action();
    });
    _engineOperation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> changeSubtitle(
    SubtitleTrack? newSubtitle, {
    bool remember = true,
  }) async {
    ++_subtitleSelection;
    final request = _playbackRequest;
    if (newSubtitle != null && newSubtitle.url.isNotEmpty) {
      if (remember && newSubtitle.label != 'Local Files') {
        _resolver.preferredSubtitleLang = newSubtitle.language;
      }
      if (remember && newSubtitle.label != 'Local Files') {
        _rememberMediaPreference('subtitle', newSubtitle.language);
      }
      ref.read(runtimeSubtitleTranslationProvider.notifier).resetForNewStream();
    } else if (newSubtitle != null) {
      _resolver.preferredSubtitleLang = 'Off';
      if (remember) _rememberMediaPreference('subtitle', 'Off');
      ref
          .read(runtimeSubtitleTranslationProvider.notifier)
          .disableTranslation();
    }

    state = state.copyWith(
      activeSubtitle: newSubtitle,
      clearActiveSubtitle: newSubtitle == null,
    );
    await _applyNativeSubtitle(newSubtitle);
    if (_isCurrent(request) &&
        state.activeSubtitle == newSubtitle &&
        newSubtitle != null &&
        newSubtitle != SubtitleTrack.none &&
        newSubtitle.url.isNotEmpty) {
      _checkAndTriggerAutoTranslation(newSubtitle, state.subtitles);
    }
  }

  Future<void> loadLocalSubtitle(String path, String name) async {
    final newSub = SubtitleTrack(
      url: path,
      language: name,
      label: 'Local Files',
    );

    // Make sure we don't duplicate it if the user loads it twice
    final existingIndex = state.subtitles.indexWhere((s) => s.url == path);
    final newSubtitles = List<SubtitleTrack>.from(state.subtitles);

    if (existingIndex != -1) {
      newSubtitles[existingIndex] = newSub;
    } else {
      newSubtitles.add(newSub);
    }

    state = state.copyWith(subtitles: newSubtitles);
    await changeSubtitle(newSub);
  }

  Future<void> changeAudioTrack(AudioTrack track) async {
    if (track.language != null && track.language!.isNotEmpty) {
      _resolver.preferredAudioLang = track.language;
      _rememberMediaPreference('audio', track.language!);
    } else if (track.id != 'auto' && track.id != 'no') {
      _resolver.preferredAudioLang = track.label;
      _rememberMediaPreference('audio', track.label);
    } else if (track.id == 'auto') {
      _resolver.preferredAudioLang = 'Auto';
      _rememberMediaPreference('audio', 'Auto');
    }
    await _engine.setAudioTrack(track);
  }

  // Set native subtitle track (or clear it if using custom Flutter overlay)
  Future<void> _applyNativeSubtitle(
    SubtitleTrack? subtitle, {
    bool reportError = true,
  }) async {
    final request = _playbackRequest;
    final useCustom = ref.read(subtitlePrefsProvider).useCustomSubtitle;
    final isInternal = subtitle != null && subtitle.url.startsWith('internal:');
    try {
      if ((useCustom && !isInternal) ||
          subtitle == null ||
          subtitle == SubtitleTrack.none ||
          subtitle.url.isEmpty) {
        await _engine.setSubtitle(null);
      } else {
        await _engine.setSubtitle(subtitle);
      }
    } catch (e) {
      if (reportError &&
          _isCurrent(request) &&
          state.activeSubtitle == subtitle) {
        debugPrint('Failed to switch subtitle: $e');
      }
    }
  }

  void _checkAndTriggerAutoTranslation(
    SubtitleTrack activeSub,
    List<SubtitleTrack> availableSubs,
  ) {
    final translationConfig = ref.read(subtitleTranslationPrefsProvider);
    if (!translationConfig.enabled ||
        !translationConfig.autoTranslateIfPreferredMissing) {
      return;
    }

    final preferred = _resolver.preferredSubtitleLang;
    if (preferred == 'Off' || preferred?.toLowerCase() == 'none') {
      return;
    }

    final targetLang = translationConfig.defaultTargetLanguage.isNotEmpty
        ? translationConfig.defaultTargetLanguage
        : preferred;
    if (targetLang == null ||
        targetLang == 'Off' ||
        targetLang.toLowerCase() == 'none') {
      return;
    }

    // Check if any available stream track already matches the target language.
    final hasTargetTrack = availableSubs.any(
      (s) =>
          s.url.isNotEmpty && _resolver.matchesLanguage(s.language, targetLang),
    );

    if (!hasTargetTrack &&
        activeSub.url.isNotEmpty &&
        !_resolver.matchesLanguage(activeSub.language, targetLang)) {
      unawaited(
        ref
            .read(runtimeSubtitleTranslationProvider.notifier)
            .translateCurrentSubtitles(targetLang: targetLang),
      );
    }
  }

  Future<void> changeSpeed(double speed) async {
    state = state.copyWith(playbackSpeed: speed);
    _rememberMediaPreference('speed', speed);
    await _engine.setSpeed(speed);
  }

  Future<void> selectEpisode(UnifiedEpisode episode) async {
    if (_isDisposed || state.activeEpisode?.id == episode.id) return;
    final request = _playbackRequest;
    try {
      await saveExitProgress();
    } catch (_) {
      // Playback can continue even if history or tracking cannot be saved.
    }
    if (!_isCurrent(request)) return;
    await _loadData(episode);
  }

  // Skip to next/previous episode with re-entrancy protection
  Future<void> skipEpisode({bool forward = true}) async {
    if (_isSkipping) return;
    if (state.activeEpisode == null) return;

    _isSkipping = true;
    final request = _playbackRequest;
    try {
      final allEpisodes =
          _offlineEpisodes ??
          (_media != null && _source != null
              ? await ref.read(
                  episodesListProvider(MediaArgs.fromMedia(_media!))
                      .selectAsync((s) => s.episodes),
                )
              : null);
      if (!_isCurrent(request) || allEpisodes == null || allEpisodes.isEmpty) {
        return;
      }

      final episodes = _resolveSeasonEpisodes(
        allEpisodes,
        state.activeEpisode!,
      );
      final currentIndex = findEpisodeIndex(episodes, state.activeEpisode!);
      if (currentIndex == -1) return;

      final targetIndex = currentIndex + (forward ? 1 : -1);
      if (targetIndex < 0 || targetIndex >= episodes.length) return;

      await selectEpisode(episodes[targetIndex]);
    } finally {
      _isSkipping = false;
    }
  }

  bool get hasNextEpisode {
    if (state.activeEpisode == null) return false;

    final allEpisodes = _getEpisodesList();
    if (allEpisodes != null) {
      final episodes = _resolveSeasonEpisodes(
        allEpisodes,
        state.activeEpisode!,
      );
      final idx = findEpisodeIndex(episodes, state.activeEpisode!);
      if (idx != -1) return idx < episodes.length - 1;
    }

    if (_offlineEpisodes != null || _media == null) return false;

    // Fall back to total episode count if episode list isn't loaded yet
    final total = _media!.episodes;
    if (total != null && total > 0) return state.activeEpisode!.number < total;

    return true; // Assume yes if total is unknown
  }

  bool get hasPrevEpisode {
    if (state.activeEpisode == null) return false;

    final allEpisodes = _getEpisodesList();
    if (allEpisodes != null) {
      final episodes = _resolveSeasonEpisodes(
        allEpisodes,
        state.activeEpisode!,
      );
      final idx = findEpisodeIndex(episodes, state.activeEpisode!);
      if (idx != -1) return idx > 0;
    }

    return state.activeEpisode!.number > 1 && _offlineEpisodes == null;
  }

  List<UnifiedEpisode>? _getEpisodesList() {
    if (_offlineEpisodes != null) return _offlineEpisodes;
    if (_media == null || _source == null) return null;
    return ref
        .read(episodesListProvider(MediaArgs.fromMedia(_media!)))
        .value
        ?.episodes;
  }

  List<UnifiedEpisode> _resolveSeasonEpisodes(
    List<UnifiedEpisode> allEpisodes,
    UnifiedEpisode active,
  ) {
    final preferredScanlator = _media != null
        ? ref.read(preferredScanlatorProvider(_media!.id))
        : null;
    return resolveSeasonEpisodes(
      allEpisodes,
      active,
      preferredScanlator: preferredScanlator,
    );
  }

  Future<({bool success, String message})> takeAndShareScreenshot() async {
    _engine.pause();
    return ScreenshotHelper.captureAndShare(
      _screenshotController,
      mediaTitle: _media?.title.getPreferedTitle,
    );
  }

  Future<void> saveExitProgress({bool captureThumbnail = false}) {
    _activity.flush();
    if (_isDisposed || state.isLoading || state.error != null)
      return Future.value();
    return _progressTracker.flushProgress(skipCapture: !captureThumbnail);
  }

  void togglePlayback() {
    if (!_isDisposed && !state.isLoading && state.error == null) {
      unawaited(_engine.togglePlayback());
    }
  }

  void setPlaying(bool playing) {
    if (!_isDisposed && !state.isLoading && state.error == null) {
      unawaited(playing ? _engine.play() : _engine.pause());
    }
  }

  void setPlayerVisible(Object owner, bool visible) {
    if (!_isDisposed) _playbackLifecycle.setPlayerVisible(owner, visible);
  }

  bool _showInAppPip() {
    final mode = _activeMode;
    if (mode == null) return false;
    _engine.enterInAppPip(
      onExpand: () {
        if (!_isDisposed) ref.read(routerProvider).push('/player', extra: mode);
      },
      onClose: () async {
        try {
          await _engine.pause();
          await saveExitProgress(captureThumbnail: true);
        } finally {
          if (!_isDisposed) _engine.hideInAppPip();
        }
      },
    );
    return true;
  }

  Future<bool> enterPip(BuildContext context) async {
    final behavior = ref.read(playerPrefsProvider).pipBehavior;
    if (behavior == PipBehavior.disabled ||
        state.isLoading ||
        state.error != null)
      return false;
    if (behavior != PipBehavior.inAppOnExit && await _engine.enterSystemPip()) {
      return false;
    }
    if (_isDisposed ||
        !context.mounted ||
        ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    return _showInAppPip();
  }

  Future<void> handleExitWithPip() async {
    final behavior = ref.read(playerPrefsProvider).pipBehavior;
    if ((behavior == PipBehavior.inAppOnExit || behavior == PipBehavior.both) &&
        !state.isLoading &&
        state.error == null &&
        _showInAppPip()) {
      return;
    }
    try {
      await _engine.pause();
    } catch (_) {}
    await saveExitProgress();
  }

  void _updateDiscordRpc() {
    if (_isDisposed || _media == null) return;
    final activeEp = state.activeEpisode;
    if (activeEp == null) return;

    final isPlaying = _engine.statusNotifier.value == PlayerStatus.playing;

    ref
        .read(discordRpcProvider.notifier)
        .updateAnimePresence(
          anime: _media!,
          episodeNumber: activeEp.number.toInt(),
          episodeTitle: activeEp.title,
          positionMs: _engine.currentPosition.inMilliseconds,
          durationMs: _engine.currentDuration.inMilliseconds,
          totalEpisodes: _media!.episodes,
          isPlaying: isPlaying,
        );
  }
}

final playerControllerProvider =
    NotifierProvider.autoDispose<PlayerController, PlayerState>(
      PlayerController.new,
    );
