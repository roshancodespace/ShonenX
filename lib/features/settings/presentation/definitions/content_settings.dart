import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';

final contentSettings = SettingsPageDefinition(
  title: (l10n) => l10n.settingsContent,
  sections: [
    SettingsSectionDefinition(
      id: 'content-filters',
      title: (l10n) => l10n.settingsFilters,
      settings: [
        SettingDefinition(
          id: 'adult-content',
          title: (l10n) => l10n.settingsAdultContent,
          keywords: 'adult 18+ nsfw safe mixed anime manga',
          builder: (context, ref, title) {
            final l10n = context.l10n;
            return SettingsChoiceTile<AdultContentMode>(
              title: title,
              value: ref.watch(
                contentPrefsProvider.select((prefs) => prefs.adultContentMode),
              ),
              segments: [
                ButtonSegment(
                  value: AdultContentMode.safe,
                  label: Text(l10n.settingsSafe),
                ),
                ButtonSegment(
                  value: AdultContentMode.mixed,
                  label: Text(l10n.settingsMixed),
                ),
                ButtonSegment(
                  value: AdultContentMode.adultOnly,
                  label: Text(l10n.settingsAdultOnly),
                ),
              ],
              onChanged: ref
                  .read(contentPrefsProvider.notifier)
                  .setAdultContentMode,
            );
          },
        ),
        SettingDefinition(
          id: 'media-title-language',
          title: (l10n) => l10n.settingsTitleLanguage,
          keywords: 'english romaji native media titles',
          builder: (context, ref, title) =>
              SettingsDropdownTile<TitlePreference>(
                icon: Icons.title_rounded,
                title: title,
                value: ref.watch(
                  contentPrefsProvider.select((prefs) => prefs.titlePreference),
                ),
                items: [
                  for (final preference in TitlePreference.values)
                    DropdownMenuItem(
                      value: preference,
                      child: Text(preference.displayName),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  ref
                      .read(contentPrefsProvider.notifier)
                      .setTitlePreference(value);
                  ref.invalidate(homeSectionFeedProvider);
                },
              ),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'episode-metadata',
      title: (l10n) => l10n.contentEpisodeMetadata,
      settings: [
        SettingDefinition(
          id: 'episode-metadata-provider',
          title: (l10n) => l10n.contentEpisodeMetadataProvider,
          keywords: 'episode metadata provider anizip tenrai kitsu',
          builder: (context, ref, title) {
            final provider = ref.watch(
              contentPrefsProvider.select(
                (prefs) => prefs.episodeMetadataProvider,
              ),
            );
            return SettingsNavTile(
              icon: Icons.auto_awesome_rounded,
              title: title,
              subtitle: provider.displayName,
              onTap: () => _showMetadataProviderSheet(context, ref, provider),
            );
          },
        ),
      ],
    ),
  ],
);

void _showMetadataProviderSheet(
  BuildContext context,
  WidgetRef ref,
  EpisodeMetadataProviderType activeProvider,
) {
  final l10n = context.l10n;
  AppSheet.show(
    context: context,
    title: l10n.contentEpisodeMetadataProvider,
    titleIcon: Icons.auto_awesome_rounded,
    child: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionCardGroup(
            title: l10n.contentAvailableProviders,
            subtitle: l10n.contentAvailableProvidersSubtitle,
            children: [
              _buildProviderTile(
                context,
                type: EpisodeMetadataProviderType.auto,
                activeProvider: activeProvider,
                icon: Icons.auto_mode_rounded,
                title: l10n.contentProviderAutoTitle,
                subtitle: 'Anizip → Tenrai → Kitsu',
                showDivider: true,
                onTap: () {
                  ref
                      .read(contentPrefsProvider.notifier)
                      .setEpisodeMetadataProvider(
                        EpisodeMetadataProviderType.auto,
                      );
                  Navigator.pop(context);
                },
              ),
              _buildProviderTile(
                context,
                type: EpisodeMetadataProviderType.tenrai,
                activeProvider: activeProvider,
                icon: Icons.image_rounded,
                title: 'Tenrai',
                subtitle: l10n.contentProviderTenraiSubtitle,
                showDivider: true,
                onTap: () {
                  ref
                      .read(contentPrefsProvider.notifier)
                      .setEpisodeMetadataProvider(
                        EpisodeMetadataProviderType.tenrai,
                      );
                  Navigator.pop(context);
                },
              ),
              _buildProviderTile(
                context,
                type: EpisodeMetadataProviderType.kitsu,
                activeProvider: activeProvider,
                icon: Icons.collections_rounded,
                title: 'Kitsu',
                subtitle: l10n.contentProviderKitsuSubtitle,
                showDivider: true,
                onTap: () {
                  ref
                      .read(contentPrefsProvider.notifier)
                      .setEpisodeMetadataProvider(
                        EpisodeMetadataProviderType.kitsu,
                      );
                  Navigator.pop(context);
                },
              ),
              _buildProviderTile(
                context,
                type: EpisodeMetadataProviderType.anizip,
                activeProvider: activeProvider,
                icon: Icons.speed_rounded,
                title: 'AniZip',
                subtitle: l10n.contentProviderAnizipSubtitle,
                showDivider: true,
                onTap: () {
                  ref
                      .read(contentPrefsProvider.notifier)
                      .setEpisodeMetadataProvider(
                        EpisodeMetadataProviderType.anizip,
                      );
                  Navigator.pop(context);
                },
              ),
              _buildProviderTile(
                context,
                type: EpisodeMetadataProviderType.disabled,
                activeProvider: activeProvider,
                icon: Icons.do_not_disturb_on_rounded,
                title: l10n.contentProviderDisabled,
                subtitle: l10n.contentProviderDisabledSubtitle,
                showDivider: false,
                onTap: () {
                  ref
                      .read(contentPrefsProvider.notifier)
                      .setEpisodeMetadataProvider(
                        EpisodeMetadataProviderType.disabled,
                      );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _buildProviderTile(
  BuildContext context, {
  required EpisodeMetadataProviderType type,
  required EpisodeMetadataProviderType activeProvider,
  required IconData icon,
  required String title,
  required String subtitle,
  required bool showDivider,
  required VoidCallback onTap,
}) {
  final cs = Theme.of(context).colorScheme;
  final isSelected = type == activeProvider;

  return SelectionCardTile(
    isSelected: isSelected,
    showDivider: showDivider,
    leading: Icon(
      icon,
      size: 20,
      color: isSelected ? cs.primary : cs.onSurfaceVariant,
    ),
    title: title,
    subtitle: subtitle,
    onTap: onTap,
  );
}
