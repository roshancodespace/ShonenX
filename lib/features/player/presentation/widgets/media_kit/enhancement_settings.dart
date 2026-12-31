import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/features/player/engine/media_kit/mpv_enhancement.dart';
import 'package:shonenx/features/player/providers/media_kit_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class EnhancementSettings extends ConsumerWidget {
  const EnhancementSettings({super.key});

  static void show(BuildContext context) => AppSheet.show(
    context: context,
    title: 'Enhancement',
    child: const SingleChildScrollView(child: EnhancementSettings()),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(mediaKitPrefsProvider);
    final notifier = ref.read(mediaKitPrefsProvider.notifier);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (MpvEnhancement.supported)
          SettingsSection(
            title: 'Video',
            subtitle: 'GPU scaling and restoration. Auto reduces quality if frames are dropped.',
            children: [
              for (final preset in VideoEnhancementPreset.values)
                SettingsActionTile(
                  title: preset.label,
                  subtitle: switch (preset) {
                    VideoEnhancementPreset.off => 'Original renderer settings',
                    VideoEnhancementPreset.auto =>
                      'Adaptive, based on media type',
                    VideoEnhancementPreset.balanced => 'Lightweight scaling',
                    VideoEnhancementPreset.quality =>
                      'High quality scaling and debanding',
                    VideoEnhancementPreset.animeLite => 'Small CNN shader',
                    VideoEnhancementPreset.animeQuality =>
                      'Medium CNN shader; higher GPU load',
                  },
                  trailing: Icon(
                    prefs.enhancement == preset
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  onTap: () =>
                      notifier.updatePrefs(prefs.copyWith(enhancement: preset)),
                ),
            ],
          ),
        SettingsSection(
          title: 'Audio',
          child: SettingsDropdownTile<MediaKitAudioNormalizePreset>(
            icon: Icons.graphic_eq_rounded,
            title: 'Audio processing',
            value: prefs.audioNormalizePreset,
            items: [
              for (final preset in MediaKitAudioNormalizePreset.values)
                DropdownMenuItem(value: preset, child: Text(preset.label)),
            ],
            onChanged: (preset) {
              if (preset != null)
                notifier.updatePrefs(
                  prefs.copyWith(audioNormalizePreset: preset),
                );
            },
          ),
        ),
      ],
    );
  }
}
