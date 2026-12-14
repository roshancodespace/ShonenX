import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/shared/models/unified_media.dart';

/// Manages Discord presence across Desktop IPC and Gateway WebSocket.
class DiscordRpcService {
  static const String applicationId = '1519961030078234666';
  static const String _socialSdkAppId = '1582044306318041210';
  static const MethodChannel _androidSocialChannel = MethodChannel(
    'com.roshancodespace.shonenx/discord_social_sdk',
  );
  static const String _appIconUrl =
      'https://raw.githubusercontent.com/roshancodespace/ShonenX/refs/heads/main/assets/images/app_icon.png';

  final _log = AppLogger.scope(DiscordRpcService);
  final _desktop = _DesktopRpc();
  late final _gateway = _GatewayConnection(
    token: () => _token,
    onReady: _onGatewayReady,
  );

  String? _token;
  RPCActivity? _lastDesktopActivity;
  Map<String, dynamic>? _lastGatewayPayload;
  int? _browsingStartMs;
  int? _mediaStartMs;
  final Map<String, String> _imageAssetCache = {};
  bool _androidSocialConnected = false;

  void setAndroidSocialConnectedListener(Future<void> Function() onConnected) {
    if (!_isAndroidPlatform) return;
    _androidSocialChannel.setMethodCallHandler((call) async {
      if (call.method == 'onConnected') {
        _androidSocialConnected = true;
        await onConnected();
      }
    });
  }

  bool get isDesktopPlatform =>
      !kIsWeb && (Platform.isLinux || Platform.isMacOS || Platform.isWindows);

  bool get _isAndroidPlatform => !kIsWeb && Platform.isAndroid;

  bool get isConnected =>
      _gateway.isConnected ||
      _androidSocialConnected ||
      (isDesktopPlatform && _desktop.isConnected);

  Map<String, dynamic>? get lastPresencePayload => _lastGatewayPayload;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  Future<void> connect([String? token, bool force = false]) async {
    _token = token ?? _token;

    if (isDesktopPlatform) {
      try {
        await _desktop.init(applicationId);
        await _desktop.connect(force: force);
        if (_desktop.isConnected && _lastDesktopActivity != null) {
          _desktop.setActivity(_lastDesktopActivity!);
        }
      } catch (e) {
        _log.d('Desktop RPC connect skipped: $e');
      }
    }

    if (_isAndroidPlatform) {
      try {
        final restored =
            await _androidSocialChannel.invokeMethod<bool>('restoreSession', {
          'appId': _socialSdkAppId,
        }) ??
                false;
        _androidSocialConnected = restored;
      } catch (e) {
        _androidSocialConnected = false;
        _log.d('Android Social SDK restoreSession skipped: $e');
      }
    }

    if (_token != null && _token!.isNotEmpty) {
      try {
        await _gateway.connect();
      } catch (e) {
        _log.d('Gateway connect skipped: $e');
      }
    }
  }

  Future<void> authorizeAndroidSocialSdk() async {
    if (!_isAndroidPlatform) return;
    await _androidSocialChannel.invokeMethod('authorize', {
      'appId': _socialSdkAppId,
    });
    _androidSocialConnected = true;
  }

  Future<Map<String, String>?> getAndroidSocialUser() async {
    if (!_isAndroidPlatform) return null;
    try {
      final raw = await _androidSocialChannel.invokeMethod<Map<Object?, Object?>>(
        'getCurrentUser',
      );
      if (raw != null && (raw['username']?.toString().isNotEmpty ?? false)) {
        return {
          'username': raw['username']?.toString() ?? '',
          'displayName': raw['displayName']?.toString() ?? '',
          'avatarUrl': raw['avatarUrl']?.toString() ?? '',
        };
      }
      final token = await _androidSocialChannel.invokeMethod<String>('getSavedToken');
      if (token != null && token.isNotEmpty) {
        final res = await http.get(
          Uri.parse('https://discord.com/api/v10/users/@me'),
          headers: {'Authorization': 'Bearer $token'},
        );
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final id = data['id']?.toString() ?? '';
          final username = data['username']?.toString() ?? '';
          final globalName = data['global_name']?.toString() ?? '';
          final avatar = data['avatar']?.toString() ?? '';
          final avatarUrl = (id.isNotEmpty && avatar.isNotEmpty)
              ? 'https://cdn.discordapp.com/avatars/$id/$avatar.png'
              : '';
          return {
            'username': username,
            'displayName': globalName.isNotEmpty ? globalName : username,
            'avatarUrl': avatarUrl,
          };
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> disconnect() async {
    _log.i('Disconnecting Discord RPC');
    try {
      _desktop.disconnect();
    } catch (_) {}
    try {
      await _gateway.disconnect();
    } catch (_) {}
    if (_androidSocialConnected) {
      _androidSocialConnected = false;
      try {
        await _androidSocialChannel.invokeMethod('disconnect');
      } catch (_) {}
    }
  }

  // ---------------------------------------------------------------------------
  // Presence
  // ---------------------------------------------------------------------------

  /// Updates presence for anime playback (watching or paused).
  Future<void> updateAnimePresence({
    required UnifiedMedia anime,
    required int episodeNumber,
    String? episodeTitle,
    int? positionMs,
    int? durationMs,
    int? timeStampMs,
    int? totalEpisodes,
    bool isPlaying = true,
    bool showEpisodeNumber = true,
    bool showProgress = true,
    bool showMediaImage = true,
    bool showButtons = true,
  }) async {
    _resetTimestamps(media: true);

    final pos = positionMs ?? timeStampMs ?? 0;
    final dur = durationMs ?? 0;
    final title = anime.title.getPreferedTitle;
    final epCount = totalEpisodes != null ? '/$totalEpisodes' : '';
    final epLabel = showEpisodeNumber
        ? 'Episode $episodeNumber$epCount'
        : 'Watching';

    final stateParts = <String>[];
    if (showEpisodeNumber) stateParts.add(epLabel);
    if (episodeTitle != null) stateParts.add(episodeTitle);

    final baseStateText = _joinNonEmpty(
      stateParts.isEmpty ? [epLabel] : stateParts,
    );
    final progressText = (showProgress && !isPlaying)
        ? _progressText(pos, dur)
        : null;

    final stateText = isPlaying
        ? baseStateText
        : '${_joinNonEmpty([baseStateText, progressText])} (Paused)';

    final coverUrl = showMediaImage ? (anime.cover ?? anime.banner) : null;
    final mediaUrl = anime.url ?? 'https://anilist.co/anime/${anime.id}';

    final now = DateTime.now().millisecondsSinceEpoch;
    int? startMs;
    int? endMs;

    if (isPlaying && showProgress) {
      startMs = pos > 0 ? now - pos : now;
      endMs = (dur > 0 && pos > 0 && dur > pos) ? startMs + dur : null;

      // Deduplicate timestamp jitter to avoid spamming updates for the same state
      final lastStart = _lastDesktopActivity?.timestamps?.start;
      if (lastStart != null &&
          _lastDesktopActivity?.details == title &&
          (lastStart - startMs).abs() < 2500) {
        startMs = lastStart;
        if (endMs != null) {
          endMs = startMs + dur;
        }
      }
    }

    _log.i('Anime presence: $title ($stateText)');

    await _dispatch(
      desktop: RPCActivity(
        activityType: ActivityType.watching,
        details: title,
        state: stateText,
        timestamps: startMs != null
            ? RPCTimestamps(start: startMs, end: endMs)
            : null,
        assets: RPCAssets(
          largeImage: coverUrl ?? _appIconUrl,
          largeText: title,
          smallImage: _appIconUrl,
          smallText: 'ShonenX',
        ),
        buttons: showButtons
            ? [RPCButton(label: 'View Anime', url: mediaUrl)]
            : [],
      ),
      gateway: _gatewayPresence(
        name: title,
        type: 3, // Watching
        details: title,
        state: stateText,
        timestamps: {
          if (isPlaying && startMs != null) 'start': startMs,
          if (isPlaying && endMs != null) 'end': endMs,
        },
        coverUrl: coverUrl,
        largeText: title,
        buttonLabel: showButtons ? 'View Anime' : null,
        buttonUrl: showButtons ? mediaUrl : null,
      ),
    );
  }

  /// Updates presence for paused anime playback.
  Future<void> updateAnimePresencePaused({
    required UnifiedMedia anime,
    required int episodeNumber,
    int? positionMs,
    int? durationMs,
    int? timeStampMs,
  }) => updateAnimePresence(
    anime: anime,
    episodeNumber: episodeNumber,
    positionMs: positionMs ?? timeStampMs,
    durationMs: durationMs,
    isPlaying: false,
  );

  Future<void> updateMangaPresence({
    required UnifiedMedia manga,
    int? chapterNumber,
    String? chapterTitle,
    int? currentPage,
    int? totalPages,
    int? totalChapters,
    bool showEpisodeNumber = true,
    bool showProgress = true,
    bool showMediaImage = true,
    bool showButtons = true,
  }) async {
    _mediaStartMs ??= DateTime.now().millisecondsSinceEpoch;
    _browsingStartMs = null;

    final title = manga.title.getPreferedTitle;
    final chTotal = totalChapters != null ? '/$totalChapters' : '';
    final chLabel = (chapterNumber != null && showEpisodeNumber)
        ? 'Chapter $chapterNumber$chTotal'
        : 'Reading';

    final pageLabel =
        (currentPage != null && totalPages != null && showProgress)
        ? 'Page $currentPage/$totalPages'
        : null;

    final stateParts = <String>[];
    if (showEpisodeNumber || chapterNumber == null) stateParts.add(chLabel);
    if (chapterTitle != null) stateParts.add(chapterTitle);
    if (pageLabel != null) stateParts.add(pageLabel);

    final stateText = _joinNonEmpty(
      stateParts.isEmpty ? ['Reading'] : stateParts,
    );

    final coverUrl = showMediaImage ? (manga.cover ?? manga.banner) : null;
    final mediaUrl = manga.url ?? 'https://anilist.co/manga/${manga.id}';

    _log.i('Manga presence: $title ($stateText)');

    await _dispatch(
      desktop: RPCActivity(
        activityType: ActivityType.listening,
        details: title,
        state: stateText,
        timestamps: RPCTimestamps(start: _mediaStartMs),
        assets: RPCAssets(
          largeImage: coverUrl ?? _appIconUrl,
          largeText: title,
          smallImage: _appIconUrl,
          smallText: 'ShonenX',
        ),
        buttons: showButtons
            ? [RPCButton(label: 'View Manga', url: mediaUrl)]
            : [],
      ),
      gateway: _gatewayPresence(
        name: title,
        type: 0,
        details: title,
        state: stateText,
        timestamps: {'start': _mediaStartMs},
        coverUrl: coverUrl,
        largeText: title,
        buttonLabel: showButtons ? 'View Manga' : null,
        buttonUrl: showButtons ? mediaUrl : null,
      ),
    );
  }

  /// Updates presence when viewing media details.
  Future<void> updateMediaPresence({
    required UnifiedMedia media,
    bool showMediaImage = true,
    bool showButtons = true,
  }) async {
    _mediaStartMs = DateTime.now().millisecondsSinceEpoch;
    _browsingStartMs = null;

    final title = media.title.getPreferedTitle;
    final typeStr = media.type == MediaType.MANGA ? 'Manga' : 'Anime';
    final coverUrl = showMediaImage ? (media.cover ?? media.banner) : null;
    final mediaUrl =
        media.url ??
        'https://anilist.co/${media.type.name.toLowerCase()}/${media.id}';
    final stateText = 'Viewing $typeStr Details';

    _log.i('Media presence: $title');

    await _dispatch(
      desktop: RPCActivity(
        details: title,
        state: stateText,
        timestamps: RPCTimestamps(start: _mediaStartMs),
        assets: RPCAssets(
          largeImage: coverUrl ?? _appIconUrl,
          largeText: title,
          smallImage: _appIconUrl,
          smallText: 'ShonenX',
        ),
        buttons: showButtons
            ? [RPCButton(label: 'View $typeStr', url: mediaUrl)]
            : [],
      ),
      gateway: _gatewayPresence(
        name: title,
        type: 0,
        details: title,
        state: stateText,
        timestamps: {'start': _mediaStartMs},
        coverUrl: coverUrl,
        largeText: title,
        buttonLabel: showButtons ? 'View $typeStr' : null,
        buttonUrl: showButtons ? mediaUrl : null,
      ),
    );
  }

  /// Updates presence when browsing catalog or idle.
  Future<void> updateBrowsingPresence({
    String? activity,
    String? details,
  }) async {
    _browsingStartMs ??= DateTime.now().millisecondsSinceEpoch;
    _mediaStartMs = null;

    final primary = activity ?? 'Browsing Catalog';
    final secondary = details ?? 'Exploring Anime & Manga';

    _log.i('Browsing presence: $primary');

    await _dispatch(
      desktop: RPCActivity(
        details: primary,
        state: secondary,
        timestamps: RPCTimestamps(start: _browsingStartMs),
        assets: const RPCAssets(largeImage: _appIconUrl, largeText: 'ShonenX'),
      ),
      gateway: _gatewayPresence(
        name: 'ShonenX',
        type: 0,
        details: primary,
        state: secondary,
        timestamps: {'start': _browsingStartMs},
      ),
    );
  }

  /// Clears active presence on all platforms.
  Future<void> clearPresence() async {
    _log.i('Clearing presence');
    resetPresenceState();
    try {
      _desktop.clearActivity();
    } catch (_) {}
    if (_androidSocialConnected) {
      try {
        await _androidSocialChannel.invokeMethod('clearPresence');
      } catch (_) {}
    }
    if (_gateway.isConnected) {
      try {
        _gateway.sendPresenceUpdate({'activities': [], 'status': 'online'});
      } catch (_) {}
    }
  }

  /// Resets cached presence state without dispatching updates.
  void resetPresenceState() {
    _lastGatewayPayload = null;
    _lastDesktopActivity = null;
    _mediaStartMs = null;
    _browsingStartMs = null;
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _resetTimestamps({bool media = false}) {
    if (media) {
      _browsingStartMs = null;
      _mediaStartMs = null;
    }
  }

  Future<void> _sendAndroidSocialPresence(RPCActivity activity) async {
    try {
      await _androidSocialChannel.invokeMethod('updatePresence', {
        'details': activity.details,
        'state': activity.state,
        'largeImage': activity.assets?.largeImage,
        'largeText': activity.assets?.largeText,
        'smallImage': activity.assets?.smallImage,
        'smallText': activity.assets?.smallText,
        'startTimestampSec': (activity.timestamps?.start ?? 0) ~/ 1000,
        'endTimestampSec': (activity.timestamps?.end ?? 0) ~/ 1000,
        'activityType': 3,
      });
    } catch (e) {
      _log.d('Android Social SDK updatePresence failed: $e');
    }
  }

  void _onGatewayReady() {
    if (_lastGatewayPayload != null) {
      _gateway.send(_lastGatewayPayload!);
    } else {
      updateBrowsingPresence();
    }
  }

  Future<void> _dispatch({
    required RPCActivity desktop,
    required Future<Map<String, dynamic>> gateway,
  }) async {
    // Deduplicate Desktop IPC / Android Social SDK updates
    final shouldSendActivity =
        _lastDesktopActivity?.state != desktop.state ||
        _lastDesktopActivity?.details != desktop.details ||
        _lastDesktopActivity?.timestamps?.start != desktop.timestamps?.start ||
        _lastDesktopActivity?.timestamps?.end != desktop.timestamps?.end ||
        _lastDesktopActivity?.assets?.largeImage != desktop.assets?.largeImage;

    if (isDesktopPlatform && _desktop.isConnected) {
      if (shouldSendActivity) {
        _lastDesktopActivity = desktop;
        try {
          _desktop.setActivity(desktop);
        } catch (_) {}
      }
    } else if (_androidSocialConnected) {
      if (shouldSendActivity) {
        _lastDesktopActivity = desktop;
        await _sendAndroidSocialPresence(desktop);
      }
    } else {
      _lastDesktopActivity = desktop;
    }

    // Deduplicate Gateway WebSocket updates
    if (_gateway.isConnected) {
      try {
        final payload = await gateway;
        final payloadJson = jsonEncode(payload);
        final lastPayloadJson = _lastGatewayPayload != null
            ? jsonEncode(_lastGatewayPayload)
            : null;

        if (payloadJson != lastPayloadJson) {
          _lastGatewayPayload = payload;
          _gateway.send(payload);
        }
      } catch (_) {}
    } else {
      try {
        _lastGatewayPayload = await gateway;
      } catch (_) {}
    }
  }

  Future<Map<String, dynamic>> _gatewayPresence({
    required String name,
    required int type,
    required String details,
    required String state,
    required Map<String, dynamic> timestamps,
    String? coverUrl,
    String? largeText,
    String? buttonLabel,
    String? buttonUrl,
  }) async {
    final assets = <String, dynamic>{
      'large_image': await _resolveAsset(coverUrl ?? _appIconUrl),
      'large_text': largeText ?? 'ShonenX',
      'small_image': await _resolveAsset(_appIconUrl),
      'small_text': 'ShonenX',
    };

    if (coverUrl == null) {
      assets.remove('small_image');
      assets.remove('small_text');
    }

    final activity = <String, dynamic>{
      'application_id': applicationId,
      'name': name,
      'type': type,
      'details': details,
      'state': state,
      'timestamps': timestamps,
      'assets': assets,
    };

    if (buttonLabel != null && buttonUrl != null) {
      activity['buttons'] = [buttonLabel];
      activity['metadata'] = {
        'button_urls': [buttonUrl],
      };
    }

    return {
      'op': 3,
      'd': {
        'since': null,
        'activities': [activity],
        'status': 'online',
        'afk': false,
      },
    };
  }

  Future<String> _resolveAsset(String? url) async {
    if (url == null || url.isEmpty || _token == null || _token!.isEmpty) {
      return 'app_icon';
    }
    final cached = _imageAssetCache[url];
    if (cached != null) return cached;

    try {
      final response = await http
          .post(
            Uri.parse(
              'https://discord.com/api/v9/applications/$applicationId/external-assets',
            ),
            headers: {
              'Authorization': _token!,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'urls': [url],
            }),
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        if (data.isNotEmpty && data[0]['external_asset_path'] != null) {
          final path = 'mp:${data[0]['external_asset_path']}';
          _imageAssetCache[url] = path;
          return path;
        }
      }
    } catch (_) {
      // Fall back to default app icon if resolution fails.
    }

    return 'app_icon';
  }

  String _joinNonEmpty(List<String?> parts) =>
      parts.where((p) => p != null && p.isNotEmpty).join(' • ');

  String? _progressText(int posMs, int durMs) {
    if (posMs <= 0 || durMs <= 0) return null;
    return '${_fmtDuration(Duration(milliseconds: posMs))} / '
        '${_fmtDuration(Duration(milliseconds: durMs))}';
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '${h.toString().padLeft(2, '0')}:$m:$s' : '$m:$s';
  }
}

enum ActivityType {
  playing(0),
  streaming(1),
  listening(2),
  watching(3),
  competing(5);

  final int value;
  const ActivityType(this.value);
}

class RPCTimestamps {
  final int? start;
  final int? end;
  const RPCTimestamps({this.start, this.end});

  Map<String, dynamic> toJson() => {
    if (start != null) 'start': start,
    if (end != null) 'end': end,
  };
}

class RPCAssets {
  final String? largeImage;
  final String? largeText;
  final String? smallImage;
  final String? smallText;

  const RPCAssets({
    this.largeImage,
    this.largeText,
    this.smallImage,
    this.smallText,
  });

  Map<String, dynamic> toJson() => {
    if (largeImage != null) 'large_image': largeImage,
    if (largeText != null) 'large_text': largeText,
    if (smallImage != null) 'small_image': smallImage,
    if (smallText != null) 'small_text': smallText,
  };
}

class RPCButton {
  final String label;
  final String url;
  const RPCButton({required this.label, required this.url});

  Map<String, dynamic> toJson() => {'label': label, 'url': url};
}

class RPCActivity {
  final String? details;
  final String? state;
  final RPCTimestamps? timestamps;
  final RPCAssets? assets;
  final List<RPCButton>? buttons;
  final ActivityType activityType;

  const RPCActivity({
    this.details,
    this.state,
    this.timestamps,
    this.assets,
    this.buttons,
    this.activityType = ActivityType.playing,
  });

  Map<String, dynamic> toJson() => {
    'type': activityType.value,
    if (details != null && details!.isNotEmpty) 'details': details,
    if (state != null && state!.isNotEmpty) 'state': state,
    if (timestamps != null) 'timestamps': timestamps!.toJson(),
    if (assets != null) 'assets': assets!.toJson(),
    if (buttons != null && buttons!.isNotEmpty)
      'buttons': buttons!.map((b) => b.toJson()).toList(),
  };
}

/// Pure-Dart Discord Desktop IPC client (Unix socket on Linux/macOS, named pipe on Windows).
class _DesktopRpc {
  static const int _opHandshake = 0;
  static const int _opFrame = 1;
  static const int _opClose = 2;
  static const int _opPing = 3;
  static const int _opPong = 4;
  static const Duration _retryCooldown = Duration(seconds: 30);

  final _log = AppLogger.scope(_DesktopRpc);
  String? _appId;
  bool _initialized = false;
  bool _connected = false;
  DateTime? _lastConnectAttempt;

  Socket? _socket;
  StreamSubscription<Uint8List>? _socketSub;
  RandomAccessFile? _winPipe;

  bool get isInitialized => _initialized;
  bool get isConnected => _connected;

  Future<void> init(String appId) async {
    if (_initialized) return;
    _appId = appId;
    _initialized = true;
    _log.s('Desktop IPC initialized');
  }

  Future<void> connect({bool force = false}) async {
    if (!_initialized || _connected || _appId == null) return;

    final now = DateTime.now();
    if (!force &&
        _lastConnectAttempt != null &&
        now.difference(_lastConnectAttempt!) < _retryCooldown) {
      return;
    }
    _lastConnectAttempt = now;

    try {
      if (Platform.isWindows) {
        await _connectWindows();
      } else {
        await _connectUnix();
      }
      _sendFrame(_opHandshake, {'v': 1, 'client_id': _appId});
      _connected = true;
      _log.s('Desktop IPC connected');
    } catch (e) {
      _cleanupTransport();
      _log.d('Desktop IPC connect skipped (Discord client not running): $e');
    }
  }

  Future<void> _connectUnix() async {
    final dirs = <String>{
      if (Platform.environment['XDG_RUNTIME_DIR'] case final d?
          when d.isNotEmpty) ...[
        d,
        '$d/app/com.discordapp.Discord',
        '$d/snap.discord',
      ],
      if (Platform.environment['TMPDIR'] case final d? when d.isNotEmpty) d,
      if (Platform.environment['TMP'] case final d? when d.isNotEmpty) d,
      if (Platform.environment['TEMP'] case final d? when d.isNotEmpty) d,
      '/tmp',
    };

    for (final dir in dirs) {
      for (var i = 0; i < 10; i++) {
        final path = '$dir/discord-ipc-$i';
        if (FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound) {
          continue;
        }
        try {
          final sock = await Socket.connect(
            InternetAddress(path, type: InternetAddressType.unix),
            0,
            timeout: const Duration(milliseconds: 500),
          );
          _socket = sock;
          _socketSub = sock.listen(
            _onUnixData,
            onError: (_) => _cleanupTransport(),
            onDone: _cleanupTransport,
            cancelOnError: true,
          );
          return;
        } catch (_) {
          // Try next IPC socket slot.
        }
      }
    }
    throw const SocketException('No active discord-ipc socket found');
  }

  Future<void> _connectWindows() async {
    for (var i = 0; i < 10; i++) {
      final path =
          r'\.\pipe\discord-ipc-'
          '$i';
      try {
        _winPipe = await File(path).open(mode: FileMode.write);
        return;
      } catch (_) {
        // Try next named pipe slot.
      }
    }
    throw const FileSystemException('No active discord-ipc named pipe found');
  }

  void _onUnixData(Uint8List data) {
    if (data.length < 8) return;
    final header = ByteData.sublistView(data, 0, 8);
    final op = header.getUint32(0, Endian.little);
    if (op == _opPing) {
      _sendFrame(_opPong, {});
    } else if (op == _opClose) {
      _cleanupTransport();
    }
  }

  void _sendFrame(int opcode, Map<String, dynamic> payload) {
    final body = utf8.encode(jsonEncode(payload));
    final packet = Uint8List(8 + body.length);
    final header = ByteData.sublistView(packet, 0, 8);
    header.setUint32(0, opcode, Endian.little);
    header.setUint32(4, body.length, Endian.little);
    packet.setRange(8, packet.length, body);

    if (_socket != null) {
      _socket!.add(packet);
    } else if (_winPipe != null) {
      _winPipe!.writeFromSync(packet);
    }
  }

  void setActivity(RPCActivity activity) {
    if (!_initialized || !_connected) return;
    try {
      _sendFrame(_opFrame, {
        'cmd': 'SET_ACTIVITY',
        'args': {'pid': pid, 'activity': activity.toJson()},
        'nonce': '${DateTime.now().microsecondsSinceEpoch}',
      });
    } catch (e, s) {
      _log.e('Failed to set desktop activity:', e, s);
      _cleanupTransport();
    }
  }

  void clearActivity() {
    if (!_initialized || !_connected) return;
    try {
      _sendFrame(_opFrame, {
        'cmd': 'SET_ACTIVITY',
        'args': {'pid': pid},
        'nonce': '${DateTime.now().microsecondsSinceEpoch}',
      });
    } catch (e) {
      _log.d('Failed to clear desktop activity: $e');
      _cleanupTransport();
    }
  }

  void disconnect() {
    if (!_initialized || !_connected) return;
    try {
      _sendFrame(_opClose, {});
    } catch (_) {
      // Ignore close write errors on already-closed sockets.
    } finally {
      _cleanupTransport();
    }
  }

  void _cleanupTransport() {
    _connected = false;
    _socketSub?.cancel();
    _socketSub = null;
    try {
      _socket?.destroy();
    } catch (_) {}
    _socket = null;
    try {
      _winPipe?.closeSync();
    } catch (_) {}
    _winPipe = null;
  }
}

/// Manages the Discord Gateway WebSocket connection and heartbeat.
class _GatewayConnection {
  static const String _gatewayUrl =
      'wss://gateway.discord.gg/?v=10&encoding=json';

  final _log = AppLogger.scope(_GatewayConnection);
  final String? Function() token;
  final VoidCallback onReady;

  _GatewayConnection({required this.token, required this.onReady});

  WebSocket? _socket;
  Timer? _heartbeatTimer;
  int? _heartbeatInterval;
  int? _seq;
  bool _ackReceived = true;
  bool _connected = false;
  bool _connecting = false;

  bool get isConnected => _connected;

  Future<void> connect() async {
    if (_connecting) return;
    _connecting = true;

    try {
      await _close();
      _socket = await WebSocket.connect(_gatewayUrl);
      _socket!.listen(
        _onMessage,
        onError: (e) {
          _log.e('Gateway socket error', e);
          _connected = false;
        },
        onDone: () {
          _log.w('Gateway connection closed');
          _connected = false;
          _heartbeatTimer?.cancel();
        },
      );
    } catch (e, s) {
      _log.e('Failed to connect Gateway', e, s);
    } finally {
      _connecting = false;
    }
  }

  Future<void> disconnect() async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _seq = null;
    _connected = false;
    await _close();
  }

  void send(Map<String, dynamic> payload) {
    try {
      _socket?.add(jsonEncode(payload));
    } catch (e, s) {
      _log.e('Failed to send Gateway payload', e, s);
      _connected = false;
    }
  }

  void sendPresenceUpdate(Map<String, dynamic> presenceData) {
    send({
      'op': 3,
      'd': {'since': null, 'afk': false, ...presenceData},
    });
  }

  void _onMessage(dynamic raw) {
    try {
      final data = jsonDecode(raw as String);
      final op = data['op'] as int?;
      _seq = data['s'] as int? ?? _seq;

      switch (op) {
        case 10: // HELLO
          _heartbeatInterval = data['d']['heartbeat_interval'] as int?;
          _ackReceived = true;
          _identify();
          _startHeartbeat();
          break;
        case 0: // DISPATCH
          if (data['t'] == 'READY') {
            _connected = true;
            _log.s('Gateway READY');
            onReady();
          }
          break;
        case 11: // HEARTBEAT ACK
          _ackReceived = true;
          break;
      }
    } catch (e, s) {
      _log.e('Error handling Gateway message', e, s);
    }
  }

  void _identify() {
    final t = token();
    if (t == null || t.isEmpty) return;
    send({
      'op': 2,
      'd': {
        'token': t,
        'properties': {
          '\$os': Platform.operatingSystem,
          '\$browser': 'ShonenX',
          '\$device': 'ShonenX Client',
        },
        'presence': {'status': 'online', 'afk': false},
      },
    });
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    final interval = _heartbeatInterval;
    if (interval == null) return;
    _heartbeatTimer = Timer.periodic(
      Duration(milliseconds: interval),
      (_) => _sendHeartbeat(),
    );
  }

  void _sendHeartbeat() {
    if (!_ackReceived) {
      _log.w('Heartbeat ACK missed, reconnecting');
      connect();
      return;
    }
    _ackReceived = false;
    send({'op': 1, 'd': _seq});
  }

  Future<void> _close() async {
    try {
      await _socket?.close();
    } catch (_) {
      // Socket may already be closed.
    }
    _socket = null;
  }
}
