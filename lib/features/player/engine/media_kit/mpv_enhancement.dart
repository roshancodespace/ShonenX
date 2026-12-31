import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/features/player/domain/mpv_config.dart';

class MpvEnhancement {
  static final _log = AppLogger.scope('MpvEnhancement');
  static bool get supported =>
      Platform.isLinux || Platform.isWindows || Platform.isMacOS;

  NativePlayer? _native;
  MediaKitPrefs? _prefs;
  bool _anime = false;
  bool _disposed = false;
  final _baseline = <String, String>{};
  Future<void> _pending = Future.value();
  Timer? _monitor;
  int? _previousDrops;
  int _badSamples = 0;
  bool _sampling = false;
  VideoEnhancementPreset _configured = VideoEnhancementPreset.off;

  String get status => _configured.label;

  Future<void> configure(
    NativePlayer player,
    MediaKitPrefs prefs, {
    required bool anime,
    required bool Function() isPlaying,
    bool newStream = false,
  }) {
    final reset =
        !identical(_native, player) ||
        _prefs?.enhancement != prefs.enhancement ||
        _anime != anime ||
        newStream;
    if (!identical(_native, player)) _baseline.clear();
    _native = player;
    _prefs = prefs;
    _anime = anime;
    if (reset) {
      _configured = prefs.enhancement == VideoEnhancementPreset.auto
          ? (anime
                ? VideoEnhancementPreset.animeLite
                : VideoEnhancementPreset.quality)
          : prefs.enhancement;
      _previousDrops = null;
      _badSamples = 0;
    }
    if (!supported) _configured = VideoEnhancementPreset.off;
    _monitor?.cancel();
    if (supported && prefs.enhancement == VideoEnhancementPreset.auto) {
      _monitor = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _sample(isPlaying),
      );
    }
    return _apply();
  }

  Future<void> _sample(bool Function() isPlaying) async {
    if (_sampling || _disposed || !isPlaying()) {
      if (!_sampling) {
        _previousDrops = null;
        _badSamples = 0;
      }
      return;
    }
    final player = _native;
    if (player == null || _configured == VideoEnhancementPreset.off) return;
    _sampling = true;
    try {
      final drops =
          int.tryParse(await player.getProperty('frame-drop-count')) ?? 0;
      final renderer =
          int.tryParse(await player.getProperty('vo-drop-frame-count')) ?? 0;
      if (_disposed ||
          !identical(player, _native) ||
          _prefs?.enhancement != VideoEnhancementPreset.auto)
        return;
      final total = drops + renderer;
      final previous = _previousDrops;
      _previousDrops = total;
      _badSamples = previous != null && total - previous >= 4
          ? _badSamples + 1
          : 0;
      if (_badSamples >= 2) {
        _badSamples = 0;
        _configured = _configured == VideoEnhancementPreset.balanced
            ? VideoEnhancementPreset.off
            : VideoEnhancementPreset.balanced;
        await _apply();
      }
    } catch (_) {
      _previousDrops = null;
    } finally {
      _sampling = false;
    }
  }

  Future<void> _apply() {
    final player = _native;
    final prefs = _prefs;
    final preset = _configured;
    final operation = _pending.then((_) async {
      if (_disposed ||
          player == null ||
          prefs == null ||
          !identical(player, _native))
        return;
      final overrides = parseMpvConfig(prefs.rawConfiguration);
      try {
        if (supported) {
          for (final key in ['scale', 'cscale', 'deband']) {
            if (overrides.containsKey(key)) continue;
            if (preset == VideoEnhancementPreset.off &&
                !_baseline.containsKey(key))
              continue;
            if (!_baseline.containsKey(key)) {
              final value = await player.getProperty(key);
              if (value.isNotEmpty) _baseline[key] = value;
            }
            final value = preset.options[key] ?? _baseline[key];
            if (value != null) await player.setProperty(key, value);
          }
        }
        if (overrides.containsKey('glsl-shaders')) return;
        final shaders = [
          ...prefs.shaders.where(
            (path) =>
                !prefs.disabledShaders.contains(path) &&
                File(path).existsSync(),
          ),
        ];
        final shader = preset.shader;
        if (supported && shader != null) {
          final root = await getApplicationSupportDirectory();
          final dir = Directory(p.join(root.path, 'bundled-shaders'));
          await dir.create(recursive: true);
          final file = File(p.join(dir.path, shader));
          final asset = await rootBundle.load('assets/shaders/$shader');
          if (!await file.exists() ||
              await file.length() != asset.lengthInBytes) {
            await file.writeAsBytes(
              asset.buffer.asUint8List(
                asset.offsetInBytes,
                asset.lengthInBytes,
              ),
              flush: true,
            );
          }
          shaders.add(file.path);
        }
        if (!_disposed && identical(player, _native)) {
          await player.setProperty(
            'glsl-shaders',
            shaders.join(Platform.isWindows ? ';' : ':'),
          );
        }
      } catch (error) {
        _log.w('Could not configure video enhancement: $error');
      }
    });
    _pending = operation.catchError((Object _) {});
    return operation;
  }

  void dispose() {
    _disposed = true;
    _monitor?.cancel();
  }
}
