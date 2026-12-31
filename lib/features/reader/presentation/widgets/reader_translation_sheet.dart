import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/domain/subtitle_translation_models.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_prefs_provider.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class ReaderTranslationSheet extends ConsumerWidget {
  const ReaderTranslationSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppSheet.show(
      context: context,
      title: context.t.reader.translatePages,
      titleIcon: Icons.translate_rounded,
      adaptiveFloating: true,
      child: const ReaderTranslationSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(readerPrefsProvider);
    final prefsNotifier = ref.read(readerPrefsProvider.notifier);
    final config = ref.watch(subtitleTranslationPrefsProvider);
    final t = context.t;

    final visionReady =
        (config.providerEnabled[TranslationProviderType.gemini] ?? false) &&
            config.geminiApiKey.trim().isNotEmpty ||
        (config.providerEnabled[TranslationProviderType.openai] ?? false) &&
            config.openaiApiKey.trim().isNotEmpty;

    final selectedLanguage =
        kSupportedSubtitleLanguages.containsKey(
          prefs.mangaTranslationTargetLanguage,
        )
        ? prefs.mangaTranslationTargetLanguage
        : 'en';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsSection(
            title: t.settings.general,
            children: [
              SettingsSwitchTile(
                icon: Icons.translate_rounded,
                title: t.reader.translatePages,
                subtitle: t.reader.translatePagesSubtitle,
                value: prefs.mangaTranslationEnabled,
                onChanged: prefsNotifier.updateMangaTranslationEnabled,
              ),
              SettingsDropdownTile<String>(
                icon: Icons.language_rounded,
                title: t.reader.translationTargetLanguage,
                value: selectedLanguage,
                items: kSupportedSubtitleLanguages.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    prefsNotifier.updateMangaTranslationTargetLanguage(value);
                  }
                },
              ),
            ],
          ),
          if (!visionReady)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                t.reader.translationNeedsVisionProvider,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 12),
          SettingsSection(
            title: t.subtitle.transApiKeys,
            children: [
              SettingsActionTile(
                icon: Icons.key_rounded,
                title: t.reader.translationSettings,
                subtitle: t.reader.translationSettingsSubtitle,
                onTap: () => SubtitleTranslationSettingsSheet.show(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
