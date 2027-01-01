import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/reader/novel/novel_reader_prefs.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/models/performance_profile.dart';

class ReaderSettingsScreen extends StatelessWidget {
  const ReaderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.t.settings.reader,
      body: const ReaderSettingsContent(),
    );
  }
}

class ReaderSettingsContent extends ConsumerWidget {
  const ReaderSettingsContent({super.key, this.mediaKey});

  final String? mediaKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = mediaKey == null
        ? readerPrefsProvider
        : titleReaderPrefsProvider(mediaKey!);
    final readerPrefs = ref.watch(provider);
    final prefsNotifier = ref.read(provider.notifier);
    final t = context.t;

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 50),
      children: [
        if (mediaKey == null) const NovelReaderSettings(),
        if (mediaKey != null)
          SettingsSection(
            title: t.reader.readingSettings,
            child: SettingsActionTile(
              icon: Icons.restore,
              title: t.settings.resetDefaults,
              onTap: prefsNotifier.reset,
            ),
          ),
        SettingsSection(
          title: 'Manga · ${t.settings.display}',
          children: [
            SettingsChoiceTile<ReaderBackgroundColor>(
              title: t.reader.backgroundColor,
              value: readerPrefs.backgroundColor,
              segments: [
                ButtonSegment(
                  value: ReaderBackgroundColor.black,
                  label: Text(t.reader.bgBlack),
                ),
                ButtonSegment(
                  value: ReaderBackgroundColor.darkGrey,
                  label: Text(t.reader.bgDarkGrey),
                ),
                ButtonSegment(
                  value: ReaderBackgroundColor.white,
                  label: Text(t.reader.bgWhite),
                ),
              ],
              onChanged: prefsNotifier.updateBackgroundColor,
            ),
            SettingsDropdownTile<ReaderScaleType>(
              icon: Icons.aspect_ratio_outlined,
              title: t.reader.zoom,
              value: readerPrefs.scaleType,
              items: ReaderScaleType.values
                  .map(
                    (s) =>
                        DropdownMenuItem(value: s, child: Text(s.displayName)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  prefsNotifier.updateScaleType(value);
                }
              },
            ),
          ],
        ),
        SettingsSection(
          title: 'Manga · ${t.reader.mode}',
          children: [
            SettingsDropdownTile<ReaderDirection>(
              icon: Icons.chrome_reader_mode_outlined,
              title: t.reader.readingDirection,
              value: readerPrefs.direction,
              items: ReaderDirection.values
                  .map(
                    (s) =>
                        DropdownMenuItem(value: s, child: Text(s.displayName)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  prefsNotifier.updateDirection(value);
                }
              },
            ),
            if (readerPrefs.direction != ReaderDirection.webtoon) ...[
              SettingsDropdownTile<ReaderPageLayout>(
                icon: Icons.view_week_outlined,
                title: context.t.settings.pageLayout,
                value: readerPrefs.pageLayout,
                items: ReaderPageLayout.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    prefsNotifier.updatePageLayout(value);
                  }
                },
              ),
              if (readerPrefs.pageLayout != ReaderPageLayout.single) ...[
                SettingsSwitchTile(
                  icon: Icons.first_page_rounded,
                  title: context.t.settings.offsetCoverPage,
                  subtitle:
                      context.t.settings.keepPage1AsASingleCoverBeforeSpreads,
                  value: readerPrefs.doublePageShift,
                  onChanged: prefsNotifier.updateDoublePageShift,
                ),
                SettingsSliderTile(
                  icon: Icons.space_bar_rounded,
                  title: context.t.settings.spreadGap,
                  value: readerPrefs.doublePageGap,
                  min: 0,
                  max: 16,
                  divisions: 8,
                  label: '${readerPrefs.doublePageGap.toInt()} px',
                  onChanged: prefsNotifier.updateDoublePageGap,
                ),
              ],
              SettingsDropdownTile<ReaderTransition>(
                icon: Icons.animation_outlined,
                title: t.reader.pageTransition,
                value: readerPrefs.transition,
                items: ReaderTransition.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    prefsNotifier.updateTransition(value);
                  }
                },
              ),
            ] else ...[
              SettingsSliderTile(
                icon: Icons.width_normal_outlined,
                title: context.t.settings.webtoonPageWidth,
                subtitle: context.t.settings.maxWidthOnTabletAndDesktop1400Wide,
                value: readerPrefs.webtoonMaxWidth.clamp(500.0, 1400.0),
                min: 500,
                max: 1400,
                divisions: 18,
                label: '${readerPrefs.webtoonMaxWidth.toInt()} px',
                onChanged: prefsNotifier.updateWebtoonMaxWidth,
              ),
              SettingsSliderTile(
                icon: Icons.view_day_outlined,
                title: context.t.settings.pageSpacing,
                value: readerPrefs.webtoonPageGap,
                min: 0,
                max: 24,
                divisions: 12,
                label: '${readerPrefs.webtoonPageGap.toInt()} px',
                onChanged: prefsNotifier.updateWebtoonPageGap,
              ),
            ],
          ],
        ),
        SettingsSection(
          title: context.t.settings.mangaImageLoading,
          children: [
            SettingsDropdownTile<PerformanceProfile>(
              icon: Icons.speed_outlined,
              title: 'Performance profile',
              value: readerPrefs.performanceProfile,
              items: [
                for (final profile in PerformanceProfile.values)
                  DropdownMenuItem(
                    value: profile,
                    enabled: profile != PerformanceProfile.custom,
                    child: Text(profile.label),
                  ),
              ],
              onChanged: (profile) {
                if (profile != null) prefsNotifier.applyPerformanceProfile(profile);
              },
            ),
            SettingsDropdownTile<ReaderImageQuality>(
              icon: Icons.high_quality_outlined,
              title: context.t.settings.imageQuality,
              value: readerPrefs.imageQuality,
              items: ReaderImageQuality.values
                  .map(
                    (q) =>
                        DropdownMenuItem(value: q, child: Text(q.displayName)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  prefsNotifier.updateImageQuality(value);
                }
              },
            ),
            SettingsSliderTile(
              icon: Icons.downloading_rounded,
              title: context.t.settings.preloadPages,
              subtitle: context.t.settings.prefetchUpcomingPagesInTheBackground,
              value: readerPrefs.preloadPagesCount.toDouble(),
              min: 1,
              max: 8,
              divisions: 7,
              label: '${readerPrefs.preloadPagesCount} pages',
              onChanged: (v) =>
                  prefsNotifier.updatePreloadPagesCount(v.toInt()),
            ),
            SettingsSwitchTile(
              icon: Icons.donut_large_rounded,
              title: context.t.settings.showLoadingProgress,
              subtitle: context.t.settings.displayCircularProgressWhilePages,
              value: readerPrefs.showPageLoadingProgress,
              onChanged: prefsNotifier.updateShowPageLoadingProgress,
            ),
          ],
        ),
        SettingsSection(
          title: 'Manga · ${t.reader.controlsBehavior}',
          children: [
            SettingsSwitchTile(
              icon: Icons.swipe_vertical_rounded,
              title: context.t.settings.seamlessChapterTransition,
              subtitle: context.t.settings.showTransitionCardChapterEnds,
              value: readerPrefs.seamlessChapterTransition,
              onChanged: prefsNotifier.updateSeamlessChapterTransition,
            ),
            SettingsSwitchTile(
              icon: Icons.info_outline_rounded,
              title: t.reader.miniStatusPill,
              subtitle: t.reader.miniStatusPillSubtitle,
              value: readerPrefs.showMiniStatus,
              onChanged: (val) => prefsNotifier.updateShowMiniStatus(val),
            ),
            SettingsSwitchTile(
              icon: Icons.touch_app_outlined,
              title: t.reader.tapToTurnPages,
              subtitle: t.reader.tapToTurnPagesSubtitle,
              value: readerPrefs.tapToTurnPage,
              onChanged: (val) => prefsNotifier.updateTapToTurnPage(val),
            ),
            SettingsSwitchTile(
              icon: Icons.screen_lock_portrait_outlined,
              title: t.reader.keepScreenAwake,
              subtitle: t.reader.keepScreenAwakeSubtitle,
              value: readerPrefs.keepScreenOn,
              onChanged: (val) => prefsNotifier.updateKeepScreenOn(val),
            ),
          ],
        ),
      ],
    );
  }
}

class NovelReaderSettings extends ConsumerWidget {
  const NovelReaderSettings({super.key, this.mediaKey});

  final String? mediaKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = mediaKey == null
        ? novelReaderPrefsProvider
        : titleNovelReaderPrefsProvider(mediaKey!);
    final prefs = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    return SettingsSection(
      title: context.t.settings.novelReadingAppearance,
      children: [
        if (mediaKey != null)
          SettingsActionTile(
            icon: Icons.restore,
            title: context.t.settings.resetDefaults,
            onTap: notifier.resetTitle,
          ),
        SettingsDropdownTile<NovelTheme>(
          icon: Icons.palette_outlined,
          title: context.t.settings.theme,
          value: prefs.theme,
          items: [
            DropdownMenuItem(
              value: NovelTheme.system,
              child: Text(context.t.settings.themeSystem),
            ),
            DropdownMenuItem(
              value: NovelTheme.paper,
              child: Text(context.t.settings.paper),
            ),
            DropdownMenuItem(
              value: NovelTheme.dark,
              child: Text(context.t.settings.themeDark),
            ),
          ],
          onChanged: (theme) => notifier.update(theme: theme),
        ),
        SettingsSwitchTile(
          icon: Icons.font_download_outlined,
          title: context.t.settings.serifFont,
          value: prefs.serif,
          onChanged: (value) => notifier.update(serif: value),
        ),
        SettingsSliderTile(
          icon: Icons.format_size_rounded,
          title: context.t.settings.fontSize,
          value: prefs.fontSize,
          min: 14,
          max: 32,
          divisions: 9,
          label: '${prefs.fontSize.toInt()}',
          onChanged: (v) => notifier.update(fontSize: v),
        ),
        SettingsSliderTile(
          icon: Icons.format_line_spacing_rounded,
          title: context.t.settings.lineHeight,
          value: prefs.lineHeight,
          min: 1.2,
          max: 2.2,
          divisions: 10,
          label: prefs.lineHeight.toStringAsFixed(2),
          onChanged: (v) => notifier.update(lineHeight: v),
        ),
        SettingsSliderTile(
          icon: Icons.format_align_left_rounded,
          title: context.t.settings.paragraphSpacing,
          value: prefs.paragraphGap,
          min: 0,
          max: 32,
          divisions: 8,
          label: '${prefs.paragraphGap.toInt()} px',
          onChanged: (v) => notifier.update(paragraphGap: v),
        ),
        SettingsSliderTile(
          icon: Icons.width_normal_outlined,
          title: context.t.settings.readingWidth,
          value: prefs.maxWidth,
          min: 480,
          max: 960,
          divisions: 8,
          label: '${prefs.maxWidth.toInt()} px',
          onChanged: (v) => notifier.update(maxWidth: v),
        ),
      ],
    );
  }
}
