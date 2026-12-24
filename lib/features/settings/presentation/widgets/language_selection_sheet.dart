import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/i18n/generated/translation_coverage.g.dart';
import 'package:intl/intl.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/locale_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class LanguageSelectionSheet extends ConsumerWidget {
  const LanguageSelectionSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppSheet.show(
      context: context,
      title: context.t.settings.language,
      titleIcon: Icons.translate_rounded,
      child: const LanguageSelectionSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeLocale = ref.watch(appLocaleProvider);
    final t = context.t;
    final locale = Localizations.localeOf(context).languageCode;
    final numberFormat = NumberFormat.decimalPatternDigits(
      locale: locale == 'yue' ? 'zh_HK' : locale,
      decimalDigits: 1,
    );

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsGroup(
            padding: EdgeInsets.zero,
            children: [
              SettingsSelectionTile(
                title: t.settings.systemDefault,
                subtitle: t.settings.followSystemLanguage,
                isSelected: activeLocale == null,
                onSelect: () {
                  ref.read(appLocaleProvider.notifier).setLocale(null);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsGroup(
            padding: EdgeInsets.zero,
            children: kSupportedAppLanguages.map((lang) {
              final translated = translatedMessageCounts[lang.code] ?? 0;
              final percent = numberFormat.format(
                (translated * 1000 ~/ translationMessageCount) / 10,
              );
              return SettingsSelectionTile(
                title: lang.nativeName,
                subtitle: t.settings.translationCoverage(
                  percent: percent,
                  translated: translated,
                  total: translationMessageCount,
                ),
                footer: ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: translated / translationMessageCount,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                isSelected: activeLocale?.languageCode == lang.code,
                onSelect: () {
                  ref.read(appLocaleProvider.notifier).setLocale(lang.locale);
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            t.settings.translationCoverageNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
