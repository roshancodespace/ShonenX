import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';

final _reader = SettingsSource(
  readerPrefsProvider,
  readerPrefsProvider.notifier,
);

bool _paged(WidgetRef ref) =>
    ref.watch(readerPrefsProvider).direction != ReaderDirection.webtoon;
bool _spreads(WidgetRef ref) =>
    _paged(ref) &&
    ref.watch(readerPrefsProvider).pageLayout != ReaderPageLayout.single;
String _pixels(double value) => '${value.toInt()} px';

final readerSettings = SettingsPageDefinition(
  title: (l10n) => l10n.settingsReader,
  sections: [
    SettingsSectionDefinition(
      id: 'reader-display',
      title: (l10n) => l10n.settingsDisplay,
      settings: [
        SettingDefinition.select(
          id: 'reader-background',
          title: (l10n) => l10n.readerBackgroundColor,
          icon: Icons.palette_outlined,
          binding: _reader.bind(
            (p) => p.backgroundColor,
            (n, v) => n.updateBackgroundColor(v),
          ),
          options: ReaderBackgroundColor.values,
          optionLabel: (value, l10n) => switch (value) {
            ReaderBackgroundColor.black => l10n.readerBgBlack,
            ReaderBackgroundColor.darkGrey => l10n.readerBgDarkGrey,
            ReaderBackgroundColor.white => l10n.readerBgWhite,
          },
          keywords: 'black white display background',
        ),
        SettingDefinition.select(
          id: 'reader-zoom',
          title: (l10n) => l10n.readerZoom,
          icon: Icons.aspect_ratio_outlined,
          binding: _reader.bind(
            (p) => p.scaleType,
            (n, v) => n.updateScaleType(v),
          ),
          options: ReaderScaleType.values,
          optionLabel: (value, _) => value.displayName,
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'reader-mode',
      title: (l10n) => l10n.readerMode,
      settings: [
        SettingDefinition.select(
          id: 'reader-direction',
          title: (l10n) => l10n.readerReadingDirection,
          icon: Icons.chrome_reader_mode_outlined,
          binding: _reader.bind(
            (p) => p.direction,
            (n, v) => n.updateDirection(v),
          ),
          options: ReaderDirection.values,
          optionLabel: (value, _) => value.displayName,
          keywords: 'webtoon left right manga vertical',
        ),
        SettingDefinition.select(
          id: 'reader-page-layout',
          title: (_) => 'Page Layout',
          icon: Icons.view_week_outlined,
          binding: _reader.bind(
            (p) => p.pageLayout,
            (n, v) => n.updatePageLayout(v),
          ),
          options: ReaderPageLayout.values,
          optionLabel: (value, _) => value.displayName,
          visibleWhen: _paged,
        ),
        SettingDefinition.toggle(
          id: 'reader-offset-cover',
          title: (_) => 'Offset Cover Page',
          subtitle: (_) => 'Keep page 1 as a single cover before spreads',
          icon: Icons.first_page_rounded,
          binding: _reader.bind(
            (p) => p.doublePageShift,
            (n, v) => n.updateDoublePageShift(v),
          ),
          visibleWhen: _spreads,
        ),
        SettingDefinition.slider(
          id: 'reader-spread-gap',
          title: (_) => 'Spread Gap',
          icon: Icons.space_bar_rounded,
          binding: _reader.bind(
            (p) => p.doublePageGap,
            (n, v) => n.updateDoublePageGap(v),
          ),
          min: 0,
          max: 16,
          divisions: 8,
          format: _pixels,
          visibleWhen: _spreads,
        ),
        SettingDefinition.select(
          id: 'reader-transition',
          title: (l10n) => l10n.readerPageTransition,
          icon: Icons.animation_outlined,
          binding: _reader.bind(
            (p) => p.transition,
            (n, v) => n.updateTransition(v),
          ),
          options: ReaderTransition.values,
          optionLabel: (value, _) => value.displayName,
          visibleWhen: _paged,
        ),
        SettingDefinition.slider(
          id: 'reader-webtoon-width',
          title: (_) => 'Webtoon Page Width',
          subtitle: (_) => 'Maximum width on tablet and desktop',
          icon: Icons.width_normal_outlined,
          binding: _reader.bind(
            (p) => p.webtoonMaxWidth,
            (n, v) => n.updateWebtoonMaxWidth(v),
          ),
          min: 500,
          max: 1400,
          divisions: 18,
          format: _pixels,
          visibleWhen: (ref) => !_paged(ref),
        ),
        SettingDefinition.slider(
          id: 'reader-webtoon-gap',
          title: (_) => 'Page Spacing',
          icon: Icons.view_day_outlined,
          binding: _reader.bind(
            (p) => p.webtoonPageGap,
            (n, v) => n.updateWebtoonPageGap(v),
          ),
          min: 0,
          max: 24,
          divisions: 12,
          format: _pixels,
          visibleWhen: (ref) => !_paged(ref),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'reader-loading',
      title: (_) => 'Image Loading',
      settings: [
        SettingDefinition.select(
          id: 'reader-image-quality',
          title: (_) => 'Image Quality',
          icon: Icons.high_quality_outlined,
          binding: _reader.bind(
            (p) => p.imageQuality,
            (n, v) => n.updateImageQuality(v),
          ),
          options: ReaderImageQuality.values,
          optionLabel: (value, _) => value.displayName,
        ),
        SettingDefinition.slider(
          id: 'reader-preload',
          title: (_) => 'Preload Pages',
          subtitle: (_) => 'Prefetch upcoming pages in the background',
          icon: Icons.downloading_rounded,
          keywords: 'prefetch manga webtoon cache loading page preloading',
          binding: _reader.bind(
            (p) => p.preloadPagesCount.toDouble(),
            (n, v) => n.updatePreloadPagesCount(v.toInt()),
          ),
          min: 1,
          max: 8,
          divisions: 7,
          format: (value) => '${value.toInt()} pages',
        ),
        SettingDefinition.toggle(
          id: 'reader-loading-progress',
          title: (_) => 'Show Loading Progress',
          icon: Icons.donut_large_rounded,
          binding: _reader.bind(
            (p) => p.showPageLoadingProgress,
            (n, v) => n.updateShowPageLoadingProgress(v),
          ),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'reader-controls',
      title: (l10n) => l10n.readerControlsBehavior,
      settings: [
        SettingDefinition.toggle(
          id: 'reader-seamless-chapters',
          title: (_) => 'Seamless Chapter Transition',
          subtitle: (_) => 'Continue scrolling at the end of a chapter',
          icon: Icons.swipe_vertical_rounded,
          binding: _reader.bind(
            (p) => p.seamlessChapterTransition,
            (n, v) => n.updateSeamlessChapterTransition(v),
          ),
        ),
        SettingDefinition.toggle(
          id: 'reader-mini-status',
          title: (l10n) => l10n.readerMiniStatusPill,
          subtitle: (l10n) => l10n.readerMiniStatusPillSubtitle,
          icon: Icons.info_outline_rounded,
          binding: _reader.bind(
            (p) => p.showMiniStatus,
            (n, v) => n.updateShowMiniStatus(v),
          ),
        ),
        SettingDefinition.toggle(
          id: 'reader-tap-turn',
          title: (l10n) => l10n.readerTapToTurnPages,
          subtitle: (l10n) => l10n.readerTapToTurnPagesSubtitle,
          icon: Icons.touch_app_outlined,
          binding: _reader.bind(
            (p) => p.tapToTurnPage,
            (n, v) => n.updateTapToTurnPage(v),
          ),
        ),
        SettingDefinition.toggle(
          id: 'reader-keep-awake',
          title: (l10n) => l10n.readerKeepScreenAwake,
          subtitle: (l10n) => l10n.readerKeepScreenAwakeSubtitle,
          icon: Icons.screen_lock_portrait_outlined,
          binding: _reader.bind(
            (p) => p.keepScreenOn,
            (n, v) => n.updateKeepScreenOn(v),
          ),
        ),
      ],
    ),
  ],
);
