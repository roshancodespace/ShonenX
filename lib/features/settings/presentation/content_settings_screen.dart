import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';

class ContentSettingsScreen extends ConsumerWidget {
  const ContentSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(contentPrefsProvider);

    return AppScaffold(
      title: context.t.settings.content,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          SettingsSection(
            title: context.t.settings.mediaTypes,
            children: [
              for (final type in MediaType.values)
                SettingsSwitchTile(
                  title: type.displayName,
                  value: prefs.enabledMediaTypes.contains(type),
                  onChanged:
                      prefs.enabledMediaTypes.length == 1 &&
                          prefs.enabledMediaTypes.contains(type)
                      ? null
                      : (enabled) => ref
                            .read(contentPrefsProvider.notifier)
                            .setMediaTypeEnabled(type, enabled),
                ),
            ],
          ),
          SettingsSection(
            title: context.t.settings.filters,
            children: [
              SettingsChoiceTile<AdultContentMode>(
                title: context.t.settings.adultContent,
                value: prefs.adultContentMode,
                segments: [
                  ButtonSegment(
                    value: AdultContentMode.safe,
                    label: Text(context.t.settings.safe),
                  ),
                  ButtonSegment(
                    value: AdultContentMode.mixed,
                    label: Text(context.t.settings.mixed),
                  ),
                  ButtonSegment(
                    value: AdultContentMode.adultOnly,
                    label: Text(context.t.settings.adultOnly),
                  ),
                ],
                onChanged: (mode) => ref
                    .read(contentPrefsProvider.notifier)
                    .setAdultContentMode(mode),
              ),
              SettingsDropdownTile<TitlePreference>(
                icon: Icons.title_rounded,
                title: context.t.settings.titleLanguage,
                value: prefs.titlePreference,
                items: TitlePreference.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(contentPrefsProvider.notifier)
                        .setTitlePreference(val);
                    ref.invalidate(homeSectionFeedProvider);
                  }
                },
              ),
            ],
          ),
          SettingsSection(
            title: context.t.content.episodeMetadata,
            child: SettingsNavTile(
              icon: Icons.auto_awesome_rounded,
              title: context.t.content.episodeMetadataProvider,
              subtitle: prefs.episodeMetadataProvider.displayName,
              onTap: () => _showMetadataProviderSheet(
                context,
                ref,
                prefs.episodeMetadataProvider,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMetadataProviderSheet(
    BuildContext context,
    WidgetRef ref,
    EpisodeMetadataProviderType activeProvider,
  ) {
    final t = context.t;
    AppSheet.show(
      context: context,
      title: t.content.episodeMetadataProvider,
      titleIcon: Icons.auto_awesome_rounded,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectionCardGroup(
              title: t.content.availableProviders,
              subtitle: t.content.availableProvidersSubtitle,
              children: [
                _buildProviderTile(
                  context,
                  type: EpisodeMetadataProviderType.auto,
                  activeProvider: activeProvider,
                  icon: Icons.auto_mode_rounded,
                  title: t.content.providerAutoTitle,
                  subtitle: context.t.settings.anizipTenraiKitsu,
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
                  subtitle: t.content.providerTenraiSubtitle,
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
                  subtitle: t.content.providerKitsuSubtitle,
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
                  subtitle: t.content.providerAnizipSubtitle,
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
                  title: t.content.providerDisabled,
                  subtitle: t.content.providerDisabledSubtitle,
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
}
