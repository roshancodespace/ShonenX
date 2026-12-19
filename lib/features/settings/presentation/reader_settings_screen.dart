import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_list.dart';

class ReaderSettingsScreen extends StatelessWidget {
  const ReaderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.settingsReader,
      body: const ReaderSettingsContent(),
    );
  }
}

class ReaderSettingsContent extends ConsumerWidget {
  const ReaderSettingsContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readerPrefs = ref.watch(readerPrefsProvider);
    final prefsNotifier = ref.read(readerPrefsProvider.notifier);
    final l10n = context.l10n;

    return SettingsList(
      shrinkWrap: true,
      children: [
        SettingsSection(
          title: l10n.settingsDisplay,
          children: [
            SettingsChoiceTile<ReaderBackgroundColor>(
              title: l10n.readerBackgroundColor,
              value: readerPrefs.backgroundColor,
              segments: [
                ButtonSegment(
                  value: ReaderBackgroundColor.black,
                  label: Text(l10n.readerBgBlack),
                ),
                ButtonSegment(
                  value: ReaderBackgroundColor.darkGrey,
                  label: Text(l10n.readerBgDarkGrey),
                ),
                ButtonSegment(
                  value: ReaderBackgroundColor.white,
                  label: Text(l10n.readerBgWhite),
                ),
              ],
              onChanged: prefsNotifier.updateBackgroundColor,
            ),
            SettingsDropdownTile<ReaderScaleType>(
              icon: Icons.aspect_ratio_outlined,
              title: l10n.readerZoom,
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
          title: l10n.readerMode,
          children: [
            SettingsDropdownTile<ReaderDirection>(
              icon: Icons.chrome_reader_mode_outlined,
              title: l10n.readerReadingDirection,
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
                title: 'Page Layout',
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
                  title: 'Offset Cover Page',
                  subtitle: 'Keep page 1 as a single cover before spreads',
                  value: readerPrefs.doublePageShift,
                  onChanged: prefsNotifier.updateDoublePageShift,
                ),
                SettingsSliderTile(
                  icon: Icons.space_bar_rounded,
                  title: 'Spread Gap',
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
                title: l10n.readerPageTransition,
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
                title: 'Webtoon Page Width',
                subtitle: 'Max width on tablet and desktop (1400 = wide)',
                value: readerPrefs.webtoonMaxWidth.clamp(500.0, 1400.0),
                min: 500,
                max: 1400,
                divisions: 18,
                label: '${readerPrefs.webtoonMaxWidth.toInt()} px',
                onChanged: prefsNotifier.updateWebtoonMaxWidth,
              ),
              SettingsSliderTile(
                icon: Icons.view_day_outlined,
                title: 'Page Spacing',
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
          title: 'Image Loading',
          children: [
            SettingsDropdownTile<ReaderImageQuality>(
              icon: Icons.high_quality_outlined,
              title: 'Image Quality',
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
              title: 'Preload Pages',
              subtitle: 'Prefetch upcoming pages in the background',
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
              title: 'Show Loading Progress',
              subtitle: 'Display circular progress while pages download',
              value: readerPrefs.showPageLoadingProgress,
              onChanged: prefsNotifier.updateShowPageLoadingProgress,
            ),
          ],
        ),
        SettingsSection(
          title: l10n.readerControlsBehavior,
          children: [
            SettingsSwitchTile(
              icon: Icons.swipe_vertical_rounded,
              title: 'Seamless Chapter Transition',
              subtitle:
                  'Show transition card at chapter ends and continue scrolling',
              value: readerPrefs.seamlessChapterTransition,
              onChanged: prefsNotifier.updateSeamlessChapterTransition,
            ),
            SettingsSwitchTile(
              icon: Icons.info_outline_rounded,
              title: l10n.readerMiniStatusPill,
              subtitle: l10n.readerMiniStatusPillSubtitle,
              value: readerPrefs.showMiniStatus,
              onChanged: (val) => prefsNotifier.updateShowMiniStatus(val),
            ),
            SettingsSwitchTile(
              icon: Icons.touch_app_outlined,
              title: l10n.readerTapToTurnPages,
              subtitle: l10n.readerTapToTurnPagesSubtitle,
              value: readerPrefs.tapToTurnPage,
              onChanged: (val) => prefsNotifier.updateTapToTurnPage(val),
            ),
            SettingsSwitchTile(
              icon: Icons.screen_lock_portrait_outlined,
              title: l10n.readerKeepScreenAwake,
              subtitle: l10n.readerKeepScreenAwakeSubtitle,
              value: readerPrefs.keepScreenOn,
              onChanged: (val) => prefsNotifier.updateKeepScreenOn(val),
            ),
          ],
        ),
      ],
    );
  }
}
