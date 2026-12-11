import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/utils/wallpaper_processor.dart';
import 'package:shonenx/shared/models/app_theme_preset.dart';
import 'package:shonenx/shared/models/built_in_presets.dart';
import 'package:shonenx/shared/models/sxtheme_codec.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

class PresetState {
  final List<AppThemePreset> customPresets;
  final String? activePresetId;

  const PresetState({this.customPresets = const [], this.activePresetId});

  List<AppThemePreset> get allPresets => [
    ...BuiltInPresets.all,
    ...customPresets,
  ];

  AppThemePreset? get activePreset {
    if (activePresetId == null) return null;
    try {
      return allPresets.firstWhere((p) => p.id == activePresetId);
    } catch (_) {
      return null;
    }
  }

  PresetState copyWith({
    List<AppThemePreset>? customPresets,
    String? activePresetId,
    bool clearActivePresetId = false,
  }) {
    return PresetState(
      customPresets: customPresets ?? this.customPresets,
      activePresetId: clearActivePresetId
          ? null
          : (activePresetId ?? this.activePresetId),
    );
  }
}

class PresetNotifier extends Notifier<PresetState> {
  static const _presetsKey = 'app_custom_presets_list';

  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  PresetState build() {
    final prefsJson = _storage.getString(_presetsKey);
    List<AppThemePreset> loaded = [];

    if (prefsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(prefsJson) as List<dynamic>;
        loaded = decoded
            .map((item) => AppThemePreset.fromMap(item as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    return PresetState(customPresets: loaded, activePresetId: null);
  }

  /// Applies [preset] selectively according to [scope].
  Future<void> applyPreset(
    AppThemePreset preset, {
    PresetApplyScope scope = const PresetApplyScope(),
  }) async {
    if (!scope.anySelected) return;

    final themeNotifier = ref.read(themePrefsProvider.notifier);
    final uiNotifier = ref.read(uiPrefsProvider.notifier);

    if (scope.theme) {
      themeNotifier.updateTheme((current) => preset.applyToThemePrefs(current));
    }

    if (scope.wallpaper) {
      await _applyWallpaperFromPreset(preset, themeNotifier);
    }

    if (scope.cardStyles) {
      uiNotifier.updateUiPrefs((current) => preset.applyToUiPrefs(current));
    }

    if (scope.shell && preset.shell != null) {
      ref.read(shellPrefsProvider.notifier).restore(preset.shell!);
    }

    state = state.copyWith(clearActivePresetId: true);
  }

  Future<void> _applyWallpaperFromPreset(
    AppThemePreset preset,
    ThemePrefsNotifier themeNotifier,
  ) async {
    Uint8List? imageBytes = preset.embeddedWallpaperBytes;
    String ext = preset.embeddedWallpaperExt ?? 'png';

    if (imageBytes == null &&
        preset.wallpaper?.imageUrl != null &&
        preset.wallpaper!.imageUrl!.isNotEmpty) {
      final url = preset.wallpaper!.imageUrl!;
      final http = ref.read(httpClientProvider);
      final resp = await http.get(url);
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        imageBytes = resp.bodyBytes;
        final uriPath = Uri.tryParse(url)?.path ?? '';
        final candidateExt = uriPath.split('.').last.toLowerCase();
        if (['png', 'jpg', 'jpeg', 'webp'].contains(candidateExt)) {
          ext = candidateExt;
        }
      }
    }

    if (imageBytes == null || imageBytes.isEmpty) {
      if (preset.wallpaper == null) {
        themeNotifier.updateTheme(
          (c) => c.copyWith(clearWallpaperSettings: true),
        );
      }
      return;
    }

    final originalPath = await WallpaperProcessor.saveWallpaperBytes(
      imageBytes,
      extension: ext,
    );

    final wp = preset.wallpaper ?? const PresetWallpaper();
    final processed = await WallpaperProcessor.process(
      originalPath: originalPath,
      blurSigma: wp.blur,
      saturation: wp.saturation,
      brightness: wp.brightness,
    );

    themeNotifier.updateTheme(
      (c) => c.copyWith(
        wallpaperSettings: WallpaperSettings(
          imagePath: originalPath,
          processedPath: processed?.processedPath,
          blur: wp.blur,
          opacity: wp.opacity,
          saturation: wp.saturation,
          brightness: wp.brightness,
          imageColorSeed: wp.imageColorSeed ?? processed?.imageColorSeed,
        ),
      ),
    );
  }

  /// Captures current Theme, Wallpaper, Card Styles, and Shell into a custom preset.
  Future<AppThemePreset> saveCustomPreset({
    required String name,
    required String author,
    required String description,
    required List<int> previewColors,
    PresetFormFactor formFactor = PresetFormFactor.both,
    bool includeWallpaperBytes = true,
  }) async {
    final themePrefs = ref.read(themePrefsProvider);
    final uiPrefs = ref.read(uiPrefsProvider);
    final shellPrefs = ref.read(shellPrefsProvider);

    Uint8List? wallpaperBytes;
    String? wallpaperExt;
    if (includeWallpaperBytes && themePrefs.wallpaperSettings != null) {
      final file = File(themePrefs.wallpaperSettings!.imagePath);
      if (await file.exists()) {
        wallpaperBytes = await file.readAsBytes();
        wallpaperExt = file.path.split('.').last.toLowerCase();
      }
    }

    final newPreset = AppThemePreset.fromStates(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      author: author,
      previewColors: previewColors,
      formFactor: formFactor,
      embeddedWallpaperBytes: wallpaperBytes,
      embeddedWallpaperExt: wallpaperExt,
      themePrefs: themePrefs,
      uiPrefs: uiPrefs,
      shellPrefs: shellPrefs,
    );

    final updatedList = [...state.customPresets, newPreset];
    state = state.copyWith(
      customPresets: updatedList,
      clearActivePresetId: true,
    );
    _savePresets();
    return newPreset;
  }

  /// Encodes [preset] (or current state) into lossless `.sxtheme` bytes.
  Future<AppThemePreset> prepareExportPreset(
    AppThemePreset preset, {
    bool includeWallpaper = true,
  }) async {
    if (!includeWallpaper) {
      return preset.copyWith(clearWallpaper: true);
    }

    Uint8List? bytes = preset.embeddedWallpaperBytes;
    String ext = preset.embeddedWallpaperExt ?? 'png';

    if (bytes == null) {
      final currentWp = ref.read(themePrefsProvider).wallpaperSettings;
      if (currentWp != null) {
        final file = File(currentWp.imagePath);
        if (await file.exists()) {
          bytes = await file.readAsBytes();
          ext = file.path.split('.').last.toLowerCase();
        }
      }
    }

    if (bytes == null) return preset;
    return preset.copyWith(
      embeddedWallpaperBytes: bytes,
      embeddedWallpaperExt: ext,
    );
  }

  Future<Uint8List> exportSxThemeBytes(
    AppThemePreset preset, {
    bool includeWallpaper = true,
  }) async {
    final prepared = await prepareExportPreset(
      preset,
      includeWallpaper: includeWallpaper,
    );
    final wpBytes = prepared.embeddedWallpaperBytes;
    final wpExt = prepared.embeddedWallpaperExt ?? 'png';
    final metadataPreset = wpBytes != null
        ? AppThemePreset.fromMap(
            prepared.toMap()
              ..remove('embeddedWallpaperBase64')
              ..remove('embeddedWallpaperExt'),
          )
        : prepared;

    return SxThemeCodec.encode(
      metadataPreset,
      wallpaperBytes: wpBytes,
      wallpaperExtension: wpExt,
    );
  }

  Future<AppThemePreset> importPresetFromJson(
    String jsonString, {
    bool apply = true,
    PresetApplyScope scope = const PresetApplyScope(),
  }) async {
    final preset = AppThemePreset.fromJsonString(jsonString);
    await _saveImportedPreset(preset, apply: apply, scope: scope);
    return preset;
  }

  Future<AppThemePreset> importPresetFromBytes(
    Uint8List bytes, {
    bool apply = true,
    PresetApplyScope scope = const PresetApplyScope(),
  }) async {
    final preset = SxThemeCodec.decode(bytes);
    await _saveImportedPreset(preset, apply: apply, scope: scope);
    return preset;
  }

  Future<void> _saveImportedPreset(
    AppThemePreset preset, {
    required bool apply,
    required PresetApplyScope scope,
  }) async {
    final existingIndex = state.customPresets.indexWhere(
      (p) => p.id == preset.id,
    );
    final List<AppThemePreset> updatedList;
    if (existingIndex != -1) {
      updatedList = [...state.customPresets];
      updatedList[existingIndex] = preset;
    } else {
      updatedList = [...state.customPresets, preset];
    }

    state = state.copyWith(customPresets: updatedList);
    _savePresets();

    if (apply) {
      await applyPreset(preset, scope: scope);
    }
  }

  void deleteCustomPreset(String id) {
    final updatedList = state.customPresets.where((p) => p.id != id).toList();
    state = state.copyWith(
      customPresets: updatedList,
      clearActivePresetId: state.activePresetId == id,
    );
    _savePresets();
  }

  void clearActivePresetMark() {
    if (state.activePresetId != null) {
      state = state.copyWith(clearActivePresetId: true);
    }
  }

  void _savePresets() {
    final jsonList = state.customPresets.map((p) => p.toMap()).toList();
    _storage.setString(_presetsKey, jsonEncode(jsonList));
    _storage.remove('app_active_preset_id');
  }
}

final presetProvider = NotifierProvider.autoDispose<PresetNotifier, PresetState>(
  PresetNotifier.new,
);
