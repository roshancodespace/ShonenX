import 'package:shonenx/shared/models/performance_profile.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

enum MediaKitAudioChannel {
  stereo('stereo'),
  mono('mono'),
  surround51('5.1'),
  surround71('7.1');

  final String value;
  const MediaKitAudioChannel(this.value);

  static MediaKitAudioChannel fromString(String? value) {
    if (value == null) return MediaKitAudioChannel.stereo;

    return MediaKitAudioChannel.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MediaKitAudioChannel.stereo,
    );
  }
}

enum MediaKitColorPreset {
  default_('Default', 0, 0, 0, 0, 0, 'default_'),
  vibrant('Vibrant', 5, 10, 30, 0, 0, 'vibrant'),
  anime('Anime (Colorful)', 5, 5, 40, 0, 0, 'anime'),
  film('Film (Cinematic)', -5, 20, -10, 10, 0, 'film'),
  cool('Cool (Bluish)', 0, 5, 10, 0, -5, 'cool'),
  warm('Warm (Yellowish)', 0, 5, 10, 0, 5, 'warm');

  final String label;
  final int brightness;
  final int contrast;
  final int saturation;
  final int gamma;
  final int hue;
  final String value;

  const MediaKitColorPreset(
    this.label,
    this.brightness,
    this.contrast,
    this.saturation,
    this.gamma,
    this.hue,
    this.value,
  );

  static MediaKitColorPreset fromString(String? val) {
    if (val == null) return MediaKitColorPreset.default_;
    return MediaKitColorPreset.values.firstWhere(
      (e) => e.value == val || e.name == val,
      orElse: () => MediaKitColorPreset.default_,
    );
  }
}

enum MediaKitAudioNormalizePreset {
  none('None', '', 'none'),
  light('Light', 'acompressor=ratio=2:makeup=2', 'light'),
  standard('Standard', 'acompressor=ratio=4:makeup=4', 'standard'),
  heavy('Heavy', 'acompressor=ratio=8:makeup=8', 'heavy'),
  night(
    'Night mode',
    'lavfi=[acompressor=threshold=0.05:ratio=6:attack=10:release=250]',
    'night',
  ),
  dialogue('Dialogue', 'lavfi=[equalizer=f=1600:t=q:w=1:g=3]', 'dialogue');

  final String label;
  final String filter;
  final String value;

  const MediaKitAudioNormalizePreset(this.label, this.filter, this.value);

  static MediaKitAudioNormalizePreset fromString(String? val) {
    if (val == null) return MediaKitAudioNormalizePreset.none;
    return MediaKitAudioNormalizePreset.values.firstWhere(
      (e) => e.value == val || e.name == val,
      orElse: () => MediaKitAudioNormalizePreset.none,
    );
  }
}

enum VideoEnhancementPreset {
  off('Off'),
  auto('Auto'),
  balanced('Lanczos'),
  quality('EWA Lanczos'),
  animeLite('Anime4K Lite'),
  animeQuality('Anime4K Quality');

  const VideoEnhancementPreset(this.label);
  final String label;
  String? get shader => switch (this) {
    animeLite => 'Anime4K_Upscale_CNN_x2_S.glsl',
    animeQuality => 'Anime4K_Upscale_CNN_x2_M.glsl',
    _ => null,
  };

  Map<String, String> get options => switch (this) {
    balanced ||
    animeLite => {'scale': 'lanczos', 'cscale': 'bilinear', 'deband': 'no'},
    quality || animeQuality => {
      'scale': 'ewa_lanczossharp',
      'cscale': 'spline36',
      'deband': 'yes',
    },
    _ => const {},
  };
}

class MediaKitPrefs {
  final VideoEnhancementPreset enhancement;
  final bool enableHardwareAcceleration;
  final String hwdec;
  final String vo;
  final bool enableLowLatency;
  final Duration minBuffer;
  final Duration maxBuffer;
  final MediaKitAudioChannel audioChannel;
  final bool boostVolume;
  final MediaKitAudioNormalizePreset audioNormalizePreset;
  final MediaKitColorPreset colorPreset;
  final String rawConfiguration;
  final List<String> shaders;
  final List<String> disabledShaders;
  final bool libassEnabled;
  final int brightness;
  final int contrast;
  final int saturation;
  final int gamma;
  final int hue;

  const MediaKitPrefs({
    this.enhancement = VideoEnhancementPreset.off,
    this.enableHardwareAcceleration = true,
    this.hwdec = 'auto-copy',
    this.vo = 'auto',
    this.enableLowLatency = false,
    this.minBuffer = const Duration(seconds: 5),
    this.maxBuffer = const Duration(seconds: 30),
    this.audioChannel = MediaKitAudioChannel.stereo,
    this.boostVolume = false,
    this.audioNormalizePreset = MediaKitAudioNormalizePreset.none,
    this.colorPreset = MediaKitColorPreset.default_,
    this.rawConfiguration = '',
    this.shaders = const [],
    this.disabledShaders = const [],
    this.libassEnabled = false,
    this.brightness = 0,
    this.contrast = 0,
    this.saturation = 0,
    this.gamma = 0,
    this.hue = 0,
  });

  PerformanceProfile get performanceProfile {
    for (final profile in PerformanceProfile.presets) {
      final value = withPerformanceProfile(profile);
      if (value.minBuffer == minBuffer &&
          value.maxBuffer == maxBuffer &&
          value.enableLowLatency == enableLowLatency) return profile;
    }
    return PerformanceProfile.custom;
  }

  MediaKitPrefs withPerformanceProfile(PerformanceProfile profile) =>
      switch (profile) {
        PerformanceProfile.efficient => copyWith(
          minBuffer: const Duration(seconds: 3),
          maxBuffer: const Duration(seconds: 15),
          enableLowLatency: false,
        ),
        PerformanceProfile.balanced => copyWith(
          minBuffer: const Duration(seconds: 5),
          maxBuffer: const Duration(seconds: 30),
          enableLowLatency: false,
        ),
        PerformanceProfile.performance => copyWith(
          minBuffer: const Duration(seconds: 10),
          maxBuffer: const Duration(seconds: 60),
          enableLowLatency: false,
        ),
        PerformanceProfile.custom => this,
      };

  MediaKitPrefs copyWith({
    VideoEnhancementPreset? enhancement,
    bool? enableHardwareAcceleration,
    String? hwdec,
    String? vo,
    bool? enableLowLatency,
    Duration? minBuffer,
    Duration? maxBuffer,
    MediaKitAudioChannel? audioChannel,
    bool? boostVolume,
    MediaKitAudioNormalizePreset? audioNormalizePreset,
    MediaKitColorPreset? colorPreset,
    String? rawConfiguration,
    List<String>? shaders,
    List<String>? disabledShaders,
    bool? libassEnabled,
    int? brightness,
    int? contrast,
    int? saturation,
    int? gamma,
    int? hue,
  }) {
    return MediaKitPrefs(
      enhancement: enhancement ?? this.enhancement,
      enableHardwareAcceleration:
          enableHardwareAcceleration ?? this.enableHardwareAcceleration,
      hwdec: hwdec ?? this.hwdec,
      vo: vo ?? this.vo,
      enableLowLatency: enableLowLatency ?? this.enableLowLatency,
      minBuffer: minBuffer ?? this.minBuffer,
      maxBuffer: maxBuffer ?? this.maxBuffer,
      audioChannel: audioChannel ?? this.audioChannel,
      boostVolume: boostVolume ?? this.boostVolume,
      audioNormalizePreset: audioNormalizePreset ?? this.audioNormalizePreset,
      colorPreset: colorPreset ?? this.colorPreset,
      rawConfiguration: rawConfiguration ?? this.rawConfiguration,
      shaders: shaders ?? this.shaders,
      disabledShaders: disabledShaders ?? this.disabledShaders,
      libassEnabled: libassEnabled ?? this.libassEnabled,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      gamma: gamma ?? this.gamma,
      hue: hue ?? this.hue,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is MediaKitPrefs &&
            other.enhancement == enhancement &&
            other.enableHardwareAcceleration == enableHardwareAcceleration &&
            other.hwdec == hwdec &&
            other.vo == vo &&
            other.enableLowLatency == enableLowLatency &&
            other.minBuffer == minBuffer &&
            other.maxBuffer == maxBuffer &&
            other.audioChannel == audioChannel &&
            other.boostVolume == boostVolume &&
            other.audioNormalizePreset == audioNormalizePreset &&
            other.colorPreset == colorPreset &&
            other.rawConfiguration == rawConfiguration &&
            listEquals(other.shaders, shaders) &&
            listEquals(other.disabledShaders, disabledShaders) &&
            other.libassEnabled == libassEnabled &&
            other.brightness == brightness &&
            other.contrast == contrast &&
            other.saturation == saturation &&
            other.gamma == gamma &&
            other.hue == hue);
  }

  @override
  int get hashCode => Object.hash(
    enhancement,
    enableHardwareAcceleration,
    hwdec,
    vo,
    enableLowLatency,
    minBuffer,
    maxBuffer,
    audioChannel,
    boostVolume,
    audioNormalizePreset,
    colorPreset,
    rawConfiguration,
    Object.hashAll(shaders),
    Object.hashAll(disabledShaders),
    libassEnabled,
    brightness,
    contrast,
    saturation,
    gamma,
    hue,
  );

  @override
  String toString() {
    return 'MediaKitPrefs('
        'hwAccel: $enableHardwareAcceleration, '
        'hwdec: $hwdec, '
        'vo: $vo, '
        'lowLatency: $enableLowLatency, '
        'minBuffer: $minBuffer, '
        'maxBuffer: $maxBuffer, '
        'audioChannel: $audioChannel, '
        'boostVolume: $boostVolume, '
        'audioNorm: $audioNormalizePreset, '
        'colorPreset: $colorPreset, '
        'rawConfiguration: $rawConfiguration, '
        'libassEnabled: $libassEnabled, '
        'brightness: $brightness, '
        'contrast: $contrast, '
        'saturation: $saturation, '
        'gamma: $gamma, '
        'hue: $hue'
        ')';
  }

  List<String> diff(MediaKitPrefs other) {
    final changes = <String>[];
    if (brightness != other.brightness) {
      changes.add('brightness: $brightness -> ${other.brightness}');
    }
    if (contrast != other.contrast) {
      changes.add('contrast: $contrast -> ${other.contrast}');
    }
    if (saturation != other.saturation) {
      changes.add('saturation: $saturation -> ${other.saturation}');
    }
    if (gamma != other.gamma) {
      changes.add('gamma: $gamma -> ${other.gamma}');
    }
    if (hue != other.hue) {
      changes.add('hue: $hue -> ${other.hue}');
    }
    if (colorPreset != other.colorPreset) {
      changes.add(
        'colorPreset: ${colorPreset.name} -> ${other.colorPreset.name}',
      );
    }
    if (hwdec != other.hwdec) {
      changes.add('hwdec: $hwdec -> ${other.hwdec}');
    }
    if (vo != other.vo) {
      changes.add('vo: $vo -> ${other.vo}');
    }
    if (enableHardwareAcceleration != other.enableHardwareAcceleration) {
      changes.add(
        'hwaccel: $enableHardwareAcceleration -> ${other.enableHardwareAcceleration}',
      );
    }
    if (enableLowLatency != other.enableLowLatency) {
      changes.add('lowLatency: $enableLowLatency -> ${other.enableLowLatency}');
    }
    if (minBuffer != other.minBuffer) {
      changes.add(
        'minBuffer: ${minBuffer.inSeconds}s -> ${other.minBuffer.inSeconds}s',
      );
    }
    if (maxBuffer != other.maxBuffer) {
      changes.add(
        'maxBuffer: ${maxBuffer.inSeconds}s -> ${other.maxBuffer.inSeconds}s',
      );
    }
    if (audioChannel != other.audioChannel) {
      changes.add(
        'audioChannel: ${audioChannel.name} -> ${other.audioChannel.name}',
      );
    }
    if (boostVolume != other.boostVolume) {
      changes.add('boostVolume: $boostVolume -> ${other.boostVolume}');
    }
    if (audioNormalizePreset != other.audioNormalizePreset) {
      changes.add(
        'audioNormalize: ${audioNormalizePreset.name} -> ${other.audioNormalizePreset.name}',
      );
    }
    if (libassEnabled != other.libassEnabled) {
      changes.add('libass: $libassEnabled -> ${other.libassEnabled}');
    }
    if (rawConfiguration != other.rawConfiguration) {
      changes.add('rawConfiguration changed');
    }
    return changes;
  }

  factory MediaKitPrefs.fromMap(Map<String, dynamic> map) {
    String defaultHwdec = 'auto-copy';
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      defaultHwdec = 'auto-safe';
    }

    return MediaKitPrefs(
      enhancement:
          VideoEnhancementPreset.values
              .where((preset) => preset.name == map['enhancement'])
              .firstOrNull ??
          VideoEnhancementPreset.off,
      enableHardwareAcceleration:
          map['enableHardwareAcceleration'] as bool? ?? true,
      hwdec: map['hwdec'] as String? ?? defaultHwdec,
      vo: map['vo'] as String? ?? 'auto',
      enableLowLatency: map['enableLowLatency'] as bool? ?? false,
      minBuffer: Duration(milliseconds: map['minBufferMs'] as int? ?? 5000),
      maxBuffer: Duration(milliseconds: map['maxBufferMs'] as int? ?? 30000),
      audioChannel: MediaKitAudioChannel.fromString(
        map['audioChannel'] as String?,
      ),
      boostVolume: map['boostVolume'] as bool? ?? false,
      audioNormalizePreset: MediaKitAudioNormalizePreset.fromString(
        map['audioNormalizePreset'] as String?,
      ),
      colorPreset: MediaKitColorPreset.fromString(
        map['colorPreset'] as String?,
      ),
      rawConfiguration: map['rawConfiguration'] as String? ?? '',
      shaders: List<String>.from(map['shaders'] as List? ?? const []),
      disabledShaders: List<String>.from(
        map['disabledShaders'] as List? ?? const [],
      ),
      libassEnabled: map['libassEnabled'] as bool? ?? false,
      brightness: map['brightness'] as int? ?? 0,
      contrast: map['contrast'] as int? ?? 0,
      saturation: map['saturation'] as int? ?? 0,
      gamma: map['gamma'] as int? ?? 0,
      hue: map['hue'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enhancement': enhancement.name,
      'enableHardwareAcceleration': enableHardwareAcceleration,
      'hwdec': hwdec,
      'vo': vo,
      'enableLowLatency': enableLowLatency,
      'minBufferMs': minBuffer.inMilliseconds,
      'maxBufferMs': maxBuffer.inMilliseconds,
      'audioChannel': audioChannel.value,
      'boostVolume': boostVolume,
      'audioNormalizePreset': audioNormalizePreset.value,
      'colorPreset': colorPreset.value,
      'rawConfiguration': rawConfiguration,
      'shaders': shaders,
      'disabledShaders': disabledShaders,
      'libassEnabled': libassEnabled,
      'brightness': brightness,
      'contrast': contrast,
      'saturation': saturation,
      'gamma': gamma,
      'hue': hue,
    };
  }

  factory MediaKitPrefs.fromJson(String source) =>
      MediaKitPrefs.fromMap(jsonDecode(source));

  String toJson() => jsonEncode(toMap());
}
