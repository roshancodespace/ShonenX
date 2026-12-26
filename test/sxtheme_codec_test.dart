import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/models/app_theme_preset.dart';
import 'package:shonenx/shared/models/preset_repo_models.dart';
import 'package:shonenx/shared/models/sxtheme_codec.dart';

void main() {
  test(
    'SxThemeCodec preserves preset, shell, and wallpaper bytes losslessly',
    () {
      final rawWallpaper = Uint8List.fromList(List.generate(256, (i) => i));
      final preset = AppThemePreset(
        id: 'test_preset',
        name: 'Test Preset',
        description: 'Lossless roundtrip test',
        author: '@tester',
        previewColors: const [0xFF112233, 0xFF445566],
        formFactor: PresetFormFactor.desktop,
        wallpaper: const PresetWallpaper(
          blur: 12.5,
          opacity: 0.65,
          saturation: 1.2,
          brightness: 0.9,
          imageColorSeed: 0xFF112233,
        ),
        shell: const ShellPrefs(
          layoutMode: ShellLayoutMode.docked,
          style: ShellStyle.frosted,
          navLabelMode: ShellNavLabelMode.always,
        ),
      );

      final encoded = SxThemeCodec.encode(
        preset,
        wallpaperBytes: rawWallpaper,
        wallpaperExtension: 'png',
      );
      expect(SxThemeCodec.isSxThemeBytes(encoded), isTrue);

      final decoded = SxThemeCodec.decode(encoded);
      expect(decoded.id, 'test_preset');
      expect(decoded.formFactor, PresetFormFactor.desktop);
      expect(decoded.wallpaper?.blur, 12.5);
      expect(decoded.wallpaper?.saturation, 1.2);
      expect(decoded.shell?.layoutMode, ShellLayoutMode.docked);
      expect(decoded.shell?.style, ShellStyle.frosted);
      expect(decoded.embeddedWallpaperExt, 'png');
      expect(decoded.embeddedWallpaperBytes, equals(rawWallpaper));
    },
  );

  test(
    'PresetRepo.normalizeUrl handles owner/repo, GitHub URLs, and raw URLs',
    () {
      expect(
        PresetRepo.normalizeUrl('roshancodespace/shonenx-presets'),
        'https://raw.githubusercontent.com/roshancodespace/shonenx-presets/main/index.json',
      );
      expect(
        PresetRepo.normalizeUrl(
          'https://github.com/roshancodespace/shonenx-presets',
        ),
        'https://raw.githubusercontent.com/roshancodespace/shonenx-presets/main/index.json',
      );
      expect(
        PresetRepo.normalizeUrl('https://example.com/custom/index.json'),
        'https://example.com/custom/index.json',
      );
    },
  );

  test('RemotePresetEntry parses 0xFF and # hex previewColors', () {
    final entry = RemotePresetEntry.fromMap(
      {
        'id': 'hex_test',
        'name': 'Hex Test',
        'previewColors': ['0xFFB794F6', '#FF6EC7', 0xFF140E24],
        'presetUrl': 'presets/hex.json',
      },
      repoId: 'official',
      repoIndexUrl: PresetRepo.officialUrl,
    );
    expect(entry.previewColors, [0xFFB794F6, 0xFFFF6EC7, 0xFF140E24]);
    expect(entry.hasWallpaper, isFalse);
  });

  test(
    'RemotePresetEntry honors explicit hasWallpaper and wallpaperUrl fallback',
    () {
      final embedded = RemotePresetEntry.fromMap(
        {
          'id': 'embedded_wp',
          'name': 'Embedded Wallpaper',
          'hasWallpaper': true,
          'presetUrl': 'presets/embedded.sxtheme',
        },
        repoId: 'official',
        repoIndexUrl: PresetRepo.officialUrl,
      );
      expect(embedded.hasWallpaper, isTrue);

      final linked = RemotePresetEntry.fromMap(
        {
          'id': 'linked_wp',
          'name': 'Linked Wallpaper',
          'wallpaperUrl': 'https://example.com/bg.png',
          'presetUrl': 'presets/linked.json',
        },
        repoId: 'official',
        repoIndexUrl: PresetRepo.officialUrl,
      );
      expect(linked.hasWallpaper, isTrue);
    },
  );
}
