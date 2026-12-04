import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/theme/standard_schemes.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

/// Target screen form factor a preset was designed for.
enum PresetFormFactor {
  mobile('Mobile'),
  desktop('Desktop'),
  both('Universal');

  final String label;
  const PresetFormFactor(this.label);

  static PresetFormFactor fromString(String? raw) {
    final normalized = raw?.toLowerCase().trim();
    return switch (normalized) {
      'mobile' || 'phone' => PresetFormFactor.mobile,
      'desktop' || 'wide' || 'widescreen' => PresetFormFactor.desktop,
      _ => PresetFormFactor.both,
    };
  }
}

/// User-selectable sections when applying a preset.
class PresetApplyScope {
  final bool theme;
  final bool wallpaper;
  final bool cardStyles;
  final bool shell;

  const PresetApplyScope({
    this.theme = true,
    this.wallpaper = true,
    this.cardStyles = true,
    this.shell = true,
  });

  bool get anySelected => theme || wallpaper || cardStyles || shell;

  PresetApplyScope copyWith({
    bool? theme,
    bool? wallpaper,
    bool? cardStyles,
    bool? shell,
  }) {
    return PresetApplyScope(
      theme: theme ?? this.theme,
      wallpaper: wallpaper ?? this.wallpaper,
      cardStyles: cardStyles ?? this.cardStyles,
      shell: shell ?? this.shell,
    );
  }
}

/// Shareable wallpaper & processing configuration inside a preset.
class PresetWallpaper {
  final String? imageUrl;
  final double blur;
  final double opacity;
  final double saturation;
  final double brightness;
  final int? imageColorSeed;

  const PresetWallpaper({
    this.imageUrl,
    this.blur = 0.0,
    this.opacity = 0.4,
    this.saturation = 1.0,
    this.brightness = 1.0,
    this.imageColorSeed,
  });

  Map<String, dynamic> toMap() => {
    if (imageUrl != null && imageUrl!.isNotEmpty) 'imageUrl': imageUrl,
    'blur': blur,
    'opacity': opacity,
    'saturation': saturation,
    'brightness': brightness,
    if (imageColorSeed != null) 'imageColorSeed': imageColorSeed,
  };

  factory PresetWallpaper.fromMap(Map<String, dynamic> map) {
    return PresetWallpaper(
      imageUrl: map['imageUrl']?.toString(),
      blur: (map['blur'] as num?)?.toDouble() ?? 0.0,
      opacity: (map['opacity'] as num?)?.toDouble() ?? 0.4,
      saturation: (map['saturation'] as num?)?.toDouble() ?? 1.0,
      brightness: (map['brightness'] as num?)?.toDouble() ?? 1.0,
      imageColorSeed: AppThemePreset._parseColor(map['imageColorSeed']),
    );
  }
}

class AppThemePreset {
  final String id;
  final String name;
  final String description;
  final String author;
  final int version;
  final List<int> previewColors;
  final PresetFormFactor formFactor;
  final String? previewImageUrl;

  // Theme & Colors
  final ThemeMode themeMode;
  final AppScheme flexScheme;
  final AppThemeVariant themeVariant;
  final bool useAmoled;
  final bool useDynamic;
  final String? exclusiveScheme;
  final int blendLevel;
  final bool useGradients;
  final BackgroundGradientStyle gradientStyle;
  final BackgroundGradientDirection gradientDirection;
  final BackgroundGradientColorPair gradientColorPair;
  final double gradientIntensity;
  final bool useNoiseOverlay;
  final double noiseOpacity;
  final double uiRoundness;
  final double fontScaleFactor;
  final double uiScaleFactor;
  final bool swapColors;
  final bool useImageColors;
  final int? colorSeed;
  final int? primaryColor;
  final int? secondaryColor;
  final int? tertiaryColor;
  final int? surfaceColor;

  // Processed Background / Wallpaper
  final PresetWallpaper? wallpaper;
  final Uint8List? embeddedWallpaperBytes;
  final String? embeddedWallpaperExt;

  // Card & List Styles
  final MediaCardStyle cardStyle;
  final ContinueWatchingStyle continueWatchingStyle;
  final ContinueReadingStyle continueReadingStyle;
  final EpisodeViewMode episodeViewMode;
  final HomeHeaderStyle homeHeaderStyle;
  final Map<String, bool> cardStyleWideModes;
  final bool showCardRatings;
  final bool showCardGenres;
  final bool showCardYear;

  // App Shell
  final ShellPrefs? shell;

  const AppThemePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.author,
    this.version = 2,
    required this.previewColors,
    this.formFactor = PresetFormFactor.both,
    this.previewImageUrl,
    this.themeMode = ThemeMode.system,
    this.flexScheme = AppScheme.deepBlue,
    this.themeVariant = AppThemeVariant.classic,
    this.useAmoled = false,
    this.useDynamic = false,
    this.exclusiveScheme,
    this.blendLevel = 10,
    this.useGradients = false,
    this.gradientStyle = BackgroundGradientStyle.linear,
    this.gradientDirection = BackgroundGradientDirection.diagonalUp,
    this.gradientColorPair = BackgroundGradientColorPair.surfaceContainer,
    this.gradientIntensity = 0.35,
    this.useNoiseOverlay = false,
    this.noiseOpacity = 0.03,
    this.uiRoundness = 12.0,
    this.fontScaleFactor = 1.0,
    this.uiScaleFactor = 1.0,
    this.swapColors = false,
    this.useImageColors = false,
    this.colorSeed,
    this.primaryColor,
    this.secondaryColor,
    this.tertiaryColor,
    this.surfaceColor,
    this.wallpaper,
    this.embeddedWallpaperBytes,
    this.embeddedWallpaperExt,
    this.cardStyle = MediaCardStyle.classic,
    this.continueWatchingStyle = ContinueWatchingStyle.classic,
    this.continueReadingStyle = ContinueReadingStyle.classic,
    this.episodeViewMode = EpisodeViewMode.classic,
    this.homeHeaderStyle = HomeHeaderStyle.classic,
    this.cardStyleWideModes = const {},
    this.showCardRatings = true,
    this.showCardGenres = true,
    this.showCardYear = true,
    this.shell,
  });

  bool get hasWallpaper =>
      embeddedWallpaperBytes != null ||
      (wallpaper?.imageUrl != null && wallpaper!.imageUrl!.isNotEmpty);

  AppThemePreset copyWith({
    String? id,
    String? name,
    String? description,
    String? author,
    int? version,
    List<int>? previewColors,
    PresetFormFactor? formFactor,
    String? previewImageUrl,
    PresetWallpaper? wallpaper,
    Uint8List? embeddedWallpaperBytes,
    String? embeddedWallpaperExt,
    bool clearWallpaper = false,
    ShellPrefs? shell,
  }) {
    return AppThemePreset(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      author: author ?? this.author,
      version: version ?? this.version,
      previewColors: previewColors ?? this.previewColors,
      formFactor: formFactor ?? this.formFactor,
      previewImageUrl: previewImageUrl ?? this.previewImageUrl,
      themeMode: themeMode,
      flexScheme: flexScheme,
      themeVariant: themeVariant,
      useAmoled: useAmoled,
      useDynamic: useDynamic,
      exclusiveScheme: exclusiveScheme,
      blendLevel: blendLevel,
      useGradients: useGradients,
      gradientStyle: gradientStyle,
      gradientDirection: gradientDirection,
      gradientColorPair: gradientColorPair,
      gradientIntensity: gradientIntensity,
      useNoiseOverlay: useNoiseOverlay,
      noiseOpacity: noiseOpacity,
      uiRoundness: uiRoundness,
      fontScaleFactor: fontScaleFactor,
      uiScaleFactor: uiScaleFactor,
      swapColors: swapColors,
      useImageColors: useImageColors,
      colorSeed: colorSeed,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      tertiaryColor: tertiaryColor,
      surfaceColor: surfaceColor,
      wallpaper: clearWallpaper ? null : (wallpaper ?? this.wallpaper),
      embeddedWallpaperBytes: clearWallpaper
          ? null
          : (embeddedWallpaperBytes ?? this.embeddedWallpaperBytes),
      embeddedWallpaperExt: clearWallpaper
          ? null
          : (embeddedWallpaperExt ?? this.embeddedWallpaperExt),
      cardStyle: cardStyle,
      continueWatchingStyle: continueWatchingStyle,
      continueReadingStyle: continueReadingStyle,
      episodeViewMode: episodeViewMode,
      homeHeaderStyle: homeHeaderStyle,
      cardStyleWideModes: cardStyleWideModes,
      showCardRatings: showCardRatings,
      showCardGenres: showCardGenres,
      showCardYear: showCardYear,
      shell: shell ?? this.shell,
    );
  }

  factory AppThemePreset.fromStates({
    required String id,
    required String name,
    required String description,
    required String author,
    required List<int> previewColors,
    PresetFormFactor formFactor = PresetFormFactor.both,
    String? previewImageUrl,
    String? wallpaperUrl,
    Uint8List? embeddedWallpaperBytes,
    String? embeddedWallpaperExt,
    required ThemePrefsState themePrefs,
    required UiPrefState uiPrefs,
    ShellPrefs? shellPrefs,
  }) {
    final wp = themePrefs.wallpaperSettings;
    final presetWallpaper = (wp != null || wallpaperUrl != null)
        ? PresetWallpaper(
            imageUrl: wallpaperUrl,
            blur: wp?.blur ?? 0.0,
            opacity: wp?.opacity ?? 0.4,
            saturation: wp?.saturation ?? 1.0,
            brightness: wp?.brightness ?? 1.0,
            imageColorSeed: wp?.imageColorSeed,
          )
        : null;

    return AppThemePreset(
      id: id,
      name: name,
      description: description,
      author: author,
      previewColors: previewColors,
      formFactor: formFactor,
      previewImageUrl: previewImageUrl,
      themeMode: themePrefs.themeMode,
      flexScheme: themePrefs.flexScheme,
      themeVariant: themePrefs.themeVariant,
      useAmoled: themePrefs.useAmoled,
      useDynamic: themePrefs.useDynamic,
      exclusiveScheme: themePrefs.exclusiveScheme,
      blendLevel: themePrefs.blendLevel,
      useGradients: themePrefs.useGradients,
      gradientStyle: themePrefs.gradientStyle,
      gradientDirection: themePrefs.gradientDirection,
      gradientColorPair: themePrefs.gradientColorPair,
      gradientIntensity: themePrefs.gradientIntensity,
      useNoiseOverlay: themePrefs.useNoiseOverlay,
      noiseOpacity: themePrefs.noiseOpacity,
      uiRoundness: themePrefs.uiRoundness,
      fontScaleFactor: themePrefs.fontScaleFactor,
      uiScaleFactor: themePrefs.uiScaleFactor,
      swapColors: themePrefs.swapColors,
      useImageColors: themePrefs.useImageColors,
      colorSeed: themePrefs.colorSeed,
      primaryColor: themePrefs.primaryColor,
      secondaryColor: themePrefs.secondaryColor,
      tertiaryColor: themePrefs.tertiaryColor,
      surfaceColor: themePrefs.surfaceColor,
      wallpaper: presetWallpaper,
      embeddedWallpaperBytes: embeddedWallpaperBytes,
      embeddedWallpaperExt: embeddedWallpaperExt,
      cardStyle: uiPrefs.cardStyle,
      continueWatchingStyle: uiPrefs.continueWatchingStyle,
      continueReadingStyle: uiPrefs.continueReadingStyle,
      episodeViewMode: uiPrefs.episodeViewMode,
      homeHeaderStyle: uiPrefs.homeHeaderStyle,
      cardStyleWideModes: uiPrefs.cardStyleWideModes,
      showCardRatings: uiPrefs.showCardRatings,
      showCardGenres: uiPrefs.showCardGenres,
      showCardYear: uiPrefs.showCardYear,
      shell: shellPrefs,
    );
  }

  ThemePrefsState applyToThemePrefs(ThemePrefsState current) {
    return current.copyWith(
      themeMode: themeMode,
      flexScheme: flexScheme,
      themeVariant: themeVariant,
      useAmoled: useAmoled,
      useDynamic: useDynamic,
      exclusiveScheme: exclusiveScheme,
      clearExclusiveScheme: exclusiveScheme == null,
      blendLevel: blendLevel,
      useGradients: useGradients,
      gradientStyle: gradientStyle,
      gradientDirection: gradientDirection,
      gradientColorPair: gradientColorPair,
      gradientIntensity: gradientIntensity,
      useNoiseOverlay: useNoiseOverlay,
      noiseOpacity: noiseOpacity,
      uiRoundness: uiRoundness,
      fontScaleFactor: fontScaleFactor,
      uiScaleFactor: uiScaleFactor,
      swapColors: swapColors,
      useImageColors: useImageColors,
      colorSeed: colorSeed,
      clearColorSeed: colorSeed == null,
      primaryColor: primaryColor,
      clearPrimaryColor: primaryColor == null,
      secondaryColor: secondaryColor,
      clearSecondaryColor: secondaryColor == null,
      tertiaryColor: tertiaryColor,
      clearTertiaryColor: tertiaryColor == null,
      surfaceColor: surfaceColor,
      clearSurfaceColor: surfaceColor == null,
    );
  }

  UiPrefState applyToUiPrefs(UiPrefState current) {
    return current.copyWith(
      cardStyle: cardStyle,
      continueWatchingStyle: continueWatchingStyle,
      continueReadingStyle: continueReadingStyle,
      episodeViewMode: episodeViewMode,
      homeHeaderStyle: homeHeaderStyle,
      cardStyleWideModes: {
        ...current.cardStyleWideModes,
        ...cardStyleWideModes,
      },
      showCardRatings: showCardRatings,
      showCardGenres: showCardGenres,
      showCardYear: showCardYear,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'author': author,
      'version': version,
      'previewColors': previewColors,
      'formFactor': formFactor.name,
      if (previewImageUrl != null && previewImageUrl!.isNotEmpty)
        'previewImageUrl': previewImageUrl,
      'themeMode': themeMode.name,
      'flexScheme': flexScheme.name,
      'themeVariant': themeVariant.name,
      'useAmoled': useAmoled,
      'useDynamic': useDynamic,
      if (exclusiveScheme != null) 'exclusiveScheme': exclusiveScheme,
      'blendLevel': blendLevel,
      'useGradients': useGradients,
      'gradientStyle': gradientStyle.name,
      'gradientDirection': gradientDirection.name,
      'gradientColorPair': gradientColorPair.name,
      'gradientIntensity': gradientIntensity,
      'useNoiseOverlay': useNoiseOverlay,
      'noiseOpacity': noiseOpacity,
      'uiRoundness': uiRoundness,
      'fontScaleFactor': fontScaleFactor,
      'uiScaleFactor': uiScaleFactor,
      'swapColors': swapColors,
      'useImageColors': useImageColors,
      if (colorSeed != null) 'colorSeed': colorSeed,
      if (primaryColor != null) 'primaryColor': primaryColor,
      if (secondaryColor != null) 'secondaryColor': secondaryColor,
      if (tertiaryColor != null) 'tertiaryColor': tertiaryColor,
      if (surfaceColor != null) 'surfaceColor': surfaceColor,
      if (wallpaper != null) 'wallpaper': wallpaper!.toMap(),
      if (embeddedWallpaperBytes != null &&
          embeddedWallpaperBytes!.isNotEmpty) ...{
        'embeddedWallpaperBase64': base64Encode(embeddedWallpaperBytes!),
        if (embeddedWallpaperExt != null)
          'embeddedWallpaperExt': embeddedWallpaperExt,
      },
      'cardStyle': cardStyle.name,
      'continueWatchingStyle': continueWatchingStyle.name,
      'continueReadingStyle': continueReadingStyle.name,
      'episodeViewMode': episodeViewMode.name,
      'homeHeaderStyle': homeHeaderStyle.name,
      'cardStyleWideModes': cardStyleWideModes,
      'showCardRatings': showCardRatings,
      'showCardGenres': showCardGenres,
      'showCardYear': showCardYear,
      if (shell != null) 'shell': shell!.toJson(),
    };
  }

  static int? _parseColor(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) {
      var hex = val.trim().replaceFirst('#', '');
      if (hex.toLowerCase().startsWith('0x')) {
        hex = hex.substring(2);
      }
      if (hex.length == 6) hex = 'FF$hex';
      return int.tryParse(hex, radix: 16);
    }
    return null;
  }

  static T _parseEnum<T extends Enum>(
    List<T> values,
    dynamic raw,
    T fallback,
  ) {
    if (raw is int && raw >= 0 && raw < values.length) return values[raw];
    if (raw is String) {
      return values.where((e) => e.name == raw).firstOrNull ?? fallback;
    }
    return fallback;
  }

  factory AppThemePreset.fromMap(Map<String, dynamic> map) {
    PresetWallpaper? parsedWallpaper;
    if (map['wallpaper'] is Map<String, dynamic>) {
      parsedWallpaper = PresetWallpaper.fromMap(
        map['wallpaper'] as Map<String, dynamic>,
      );
    } else if (map['customBackgroundImagePath'] != null ||
        map['backgroundBlur'] != null ||
        map['backgroundImageOpacity'] != null) {
      parsedWallpaper = PresetWallpaper(
        imageUrl: map['customBackgroundImagePath']?.toString(),
        blur: (map['backgroundBlur'] as num?)?.toDouble() ?? 0.0,
        opacity: (map['backgroundImageOpacity'] as num?)?.toDouble() ?? 0.4,
      );
    }

    Uint8List? parsedEmbeddedBytes;
    final rawBase64 = map['embeddedWallpaperBase64']?.toString();
    if (rawBase64 != null && rawBase64.isNotEmpty) {
      try {
        parsedEmbeddedBytes = base64Decode(rawBase64);
      } catch (_) {}
    }

    return AppThemePreset(
      id:
          map['id']?.toString() ??
          'custom_theme_${DateTime.now().millisecondsSinceEpoch}',
      name: map['name']?.toString() ?? 'Imported Preset',
      description:
          map['description']?.toString() ?? 'An imported theme preset.',
      author: map['author']?.toString() ?? 'Community',
      version: (map['version'] as num?)?.toInt() ?? 2,
      previewColors:
          (map['previewColors'] as List<dynamic>?)
              ?.map(_parseColor)
              .whereType<int>()
              .toList() ??
          [0xFF3D5AFE, 0xFF00E676, 0xFF1E1E2E],
      formFactor: PresetFormFactor.fromString(map['formFactor']?.toString()),
      previewImageUrl: map['previewImageUrl']?.toString(),
      themeMode: _parseEnum(
        ThemeMode.values,
        map['themeMode'],
        ThemeMode.system,
      ),
      flexScheme: _parseEnum(
        AppScheme.values,
        map['flexScheme'],
        AppScheme.custom,
      ),
      themeVariant: _parseEnum(
        AppThemeVariant.values,
        map['themeVariant'],
        AppThemeVariant.classic,
      ),
      useAmoled: map['useAmoled'] == true,
      useDynamic: map['useDynamic'] == true,
      exclusiveScheme: map['exclusiveScheme']?.toString(),
      blendLevel: (map['blendLevel'] as num?)?.toInt() ?? 10,
      useGradients: map['useGradients'] == true,
      gradientStyle: _parseEnum(
        BackgroundGradientStyle.values,
        map['gradientStyle'],
        BackgroundGradientStyle.linear,
      ),
      gradientDirection: _parseEnum(
        BackgroundGradientDirection.values,
        map['gradientDirection'],
        BackgroundGradientDirection.diagonalUp,
      ),
      gradientColorPair: _parseEnum(
        BackgroundGradientColorPair.values,
        map['gradientColorPair'],
        BackgroundGradientColorPair.surfaceContainer,
      ),
      gradientIntensity: (map['gradientIntensity'] as num?)?.toDouble() ?? 0.35,
      useNoiseOverlay: map['useNoiseOverlay'] == true,
      noiseOpacity: (map['noiseOpacity'] as num?)?.toDouble() ?? 0.03,
      uiRoundness: (map['uiRoundness'] as num?)?.toDouble() ?? 12.0,
      fontScaleFactor: (map['fontScaleFactor'] as num?)?.toDouble() ?? 1.0,
      uiScaleFactor: (map['uiScaleFactor'] as num?)?.toDouble() ?? 1.0,
      swapColors: map['swapColors'] == true,
      useImageColors: map['useImageColors'] == true,
      colorSeed: _parseColor(map['colorSeed'] ?? map['seedColor']),
      primaryColor: _parseColor(map['primaryColor'] ?? map['primary']),
      secondaryColor: _parseColor(map['secondaryColor'] ?? map['secondary']),
      tertiaryColor: _parseColor(map['tertiaryColor'] ?? map['tertiary']),
      surfaceColor: _parseColor(map['surfaceColor'] ?? map['surface']),
      wallpaper: parsedWallpaper,
      embeddedWallpaperBytes: parsedEmbeddedBytes,
      embeddedWallpaperExt: map['embeddedWallpaperExt']?.toString(),
      cardStyle: _parseEnum(
        MediaCardStyle.values,
        map['cardStyle'],
        MediaCardStyle.classic,
      ),
      continueWatchingStyle: _parseEnum(
        ContinueWatchingStyle.values,
        map['continueWatchingStyle'],
        ContinueWatchingStyle.classic,
      ),
      continueReadingStyle: _parseEnum(
        ContinueReadingStyle.values,
        map['continueReadingStyle'],
        ContinueReadingStyle.classic,
      ),
      episodeViewMode: _parseEnum(
        EpisodeViewMode.values,
        map['episodeViewMode'],
        EpisodeViewMode.classic,
      ),
      homeHeaderStyle: _parseEnum(
        HomeHeaderStyle.values,
        map['homeHeaderStyle'],
        HomeHeaderStyle.classic,
      ),
      cardStyleWideModes: (map['cardStyleWideModes'] is Map)
          ? Map<String, bool>.from(map['cardStyleWideModes'] as Map)
          : const {},
      showCardRatings: map['showCardRatings'] ?? true,
      showCardGenres: map['showCardGenres'] ?? true,
      showCardYear: map['showCardYear'] ?? true,
      shell: map['shell'] is Map<String, dynamic>
          ? ShellPrefs.fromJson(map['shell'] as Map<String, dynamic>)
          : null,
    );
  }

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toMap());

  factory AppThemePreset.fromJsonString(String source) =>
      AppThemePreset.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
