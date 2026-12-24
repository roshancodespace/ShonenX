import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/providers/better_player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';

class BetterPlayerSettingsContent extends ConsumerWidget {
  const BetterPlayerSettingsContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(betterPlayerPrefsProvider);
    final prefsNotifier = ref.read(betterPlayerPrefsProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsSection(
          title: context.t.player.streamTracks,
          children: [
            SettingsSwitchTile(
              icon: Icons.subtitles,
              title: context.t.player.useAsmsSubtitles,
              subtitle: context.t.player.automaticallyParseHlsDashSubtitles,
              value: prefs.useAsmsSubtitles,
              onChanged: (val) => prefsNotifier.updatePrefs(
                prefs.copyWith(useAsmsSubtitles: val),
              ),
            ),
            SettingsSwitchTile(
              icon: Icons.audiotrack,
              title: context.t.player.useAsmsAudioTracks,
              subtitle: context.t.player.automaticallyParseHlsDashAudioTracks,
              value: prefs.useAsmsAudioTracks,
              onChanged: (val) => prefsNotifier.updatePrefs(
                prefs.copyWith(useAsmsAudioTracks: val),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: context.t.player.videoCache,
          children: [
            SettingsSwitchTile(
              icon: Icons.sd_storage,
              title: context.t.player.enableVideoCache,
              subtitle: context.t.player.cacheVideoChunksStorageSave,
              value: prefs.enableCache,
              onChanged: (val) =>
                  prefsNotifier.updatePrefs(prefs.copyWith(enableCache: val)),
            ),
            if (prefs.enableCache)
              SettingsDropdownTile<int>(
                icon: Icons.memory,
                title: context.t.player.maxCacheSize,
                value: prefs.maxCacheSizeMb,
                items: const [
                  DropdownMenuItem(value: 50, child: Text('50 MB')),
                  DropdownMenuItem(value: 100, child: Text('100 MB')),
                  DropdownMenuItem(value: 200, child: Text('200 MB')),
                  DropdownMenuItem(value: 500, child: Text('500 MB')),
                  DropdownMenuItem(value: 1024, child: Text('1 GB')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    prefsNotifier.updatePrefs(
                      prefs.copyWith(maxCacheSizeMb: val),
                    );
                  }
                },
              ),
          ],
        ),
      ],
    );
  }
}
