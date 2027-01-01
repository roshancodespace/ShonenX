import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/features/player/domain/subtitle_prefs.dart';
import 'package:shonenx/features/player/providers/subtitle_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_color_tile.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class SubtitleSettingsSheet extends ConsumerStatefulWidget {
  const SubtitleSettingsSheet({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<SubtitleSettingsSheet> createState() =>
      _SubtitleSettingsSheetState();
}

class _SubtitleSettingsSheetState extends ConsumerState<SubtitleSettingsSheet> {
  static const _previewImageUrl =
      'https://i.pinimg.com/736x/90/64/ee/9064eed5aabcfc7a30e8af33d040b565.jpg';

  bool _showLivePreview = true;
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(subtitlePrefsProvider);
    final notifier = ref.read(subtitlePrefsProvider.notifier);
    final r = context.responsiveOrNull ?? ResponsiveData.from(context);
    final responsiveFontSize = getResponsiveSubtitleSize(
      r.width,
      prefs.fontSize,
    );
    final isLandscapePhone = r.isLandscape && r.height < 520;

    final actions = [
        AppActionItem(
          icon: _showLivePreview
              ? Icons.visibility_rounded
              : Icons.visibility_off_rounded,
          isSelected: _showLivePreview,
          tooltip: context.t.settings.togglePreview,
          onTap: () => setState(() => _showLivePreview = !_showLivePreview),
        ),
        AppActionItem(
          icon: Icons.refresh_rounded,
          isDestructive: true,
          tooltip: context.t.common.reset,
          onTap: () {
            notifier.updatePrefs(const SubtitlePrefs());
            AppSnackbar.info(context, 'Subtitle settings reset');
          },
        ),
    ];
    final settings = <Widget>[
      if (isLandscapePhone) ...[
        _buildPresetsStrip(prefs, notifier, horizontalPadding: 0),
        const SizedBox(height: 12),
      ],
      ..._buildActiveTabContent(prefs, notifier),
    ];
    final content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.embedded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Row(
                children: [
                  Expanded(child: Text(
                    context.t.player.subtitlePreferences,
                    style: Theme.of(context).textTheme.titleSmall,
                  )),
                  AppActionButtonGroup(
                    height: 36,
                    variant: AppActionGroupVariant.surface,
                    items: actions,
                  ),
                ],
              ),
            ),
          if (_showLivePreview)
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                2,
                16,
                isLandscapePhone ? 6 : 10,
              ),
              child: isLandscapePhone
                  ? SizedBox(
                      height: 92,
                      width: double.infinity,
                      child: _buildPreviewCard(
                        prefs,
                        responsiveFontSize,
                        radius: 14,
                      ),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: _buildPreviewCard(
                          prefs,
                          responsiveFontSize,
                          radius: 18,
                        ),
                      ),
                    ),
            ),
          if (!isLandscapePhone) ...[
            _buildPresetsStrip(prefs, notifier),
            const SizedBox(height: 8),
          ],
          _buildTabStrip(),
          const SizedBox(height: 4),
          if (widget.embedded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: settings,
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                children: settings,
              ),
            ),
        ],
    );
    return widget.embedded
        ? content
        : AppSheet(
            title: context.t.player.subtitlePreferences,
            contentPadding: EdgeInsets.zero,
            actionItems: actions,
            child: content,
          );
  }

  Widget _buildPresetsStrip(
    SubtitlePrefs prefs,
    SubtitlePrefsNotifier notifier, {
    double horizontalPadding = 16,
  }) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        itemCount: kSubtitlePresets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final preset = kSubtitlePresets[index];
          return AppChip(
            label: preset.name,
            selected: prefs.matchesPreset(preset),
            showBorder: false,
            showCheckmark: false,
            onSelected: (_) => notifier.updatePrefs(prefs.applyPreset(preset)),
          );
        },
      ),
    );
  }

  Widget _buildTabStrip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
      child: AppActionButtonGroup(
        expandItems: true,
        height: 38,
        variant: AppActionGroupVariant.surface,
        items: [
          AppActionItem(
            icon: Icons.palette_outlined,
            label: context.t.settings.style,
            isSelected: _tabIndex == 0,
            onTap: () => setState(() => _tabIndex = 0),
          ),
          AppActionItem(
            icon: Icons.tune_rounded,
            label: context.t.settings.layout,
            isSelected: _tabIndex == 1,
            onTap: () => setState(() => _tabIndex = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(
    SubtitlePrefs prefs,
    double responsiveFontSize, {
    required double radius,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.sizeOf(context).width;
          final ratio = screenWidth > 0
              ? (constraints.maxWidth / screenWidth).clamp(0.5, 1.0)
              : 1.0;

          return Stack(
            fit: StackFit.expand,
            children: [
              SmartImage(
                imageUrl: _previewImageUrl,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.45),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.08),
                      Colors.black.withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  (prefs.bottomPadding * ratio).clamp(8.0, 72.0),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _buildPreviewText(prefs, responsiveFontSize * ratio),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPreviewText(SubtitlePrefs prefs, double responsiveFontSize) {
    final fontSize = responsiveFontSize.clamp(10.0, 100.0);
    final appStyle = Theme.of(context).textTheme.bodyMedium;
    final strokeStyle = getSubtitleStrokeStyle(
      prefs,
      fontSize,
      appStyle: appStyle,
    );
    final textStyle = getSubtitleTextStyle(prefs, fontSize, appStyle: appStyle);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: ['何も…… なかった。', 'Nothing... happened.']
          .map(
            (line) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(vertical: 2),
              padding: EdgeInsets.symmetric(
                horizontal: prefs.padding * 1.5,
                vertical: prefs.padding * 0.5,
              ),
              decoration: prefs.backgroundColor != 0x00000000
                  ? BoxDecoration(
                      color: Color(prefs.backgroundColor),
                      borderRadius: BorderRadius.circular(6.0),
                    )
                  : null,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (strokeStyle != null)
                    Text(line, textAlign: TextAlign.center, style: strokeStyle),
                  Text(line, textAlign: TextAlign.center, style: textStyle),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  List<Widget> _buildActiveTabContent(
    SubtitlePrefs prefs,
    SubtitlePrefsNotifier notifier,
  ) {
    return _tabIndex == 0
        ? _buildStyleTab(prefs, notifier)
        : _buildLayoutTab(prefs, notifier);
  }

  List<Widget> _buildStyleTab(
    SubtitlePrefs prefs,
    SubtitlePrefsNotifier notifier,
  ) {
    final t = context.t;
    return [
      const _SectionEyebrow(label: 'TYPOGRAPHY'),
      const SizedBox(height: 8),
      AppCardGroup(
        padding: EdgeInsets.zero,
        gap: 3,
        children: [
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kSubtitleFonts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final font = kSubtitleFonts[index];
                  return AppChip(
                    label: font,
                    selected: prefs.fontFamily == font,
                    showBorder: false,
                    showCheckmark: false,
                    onSelected: (_) =>
                        notifier.updatePrefs(prefs.copyWith(fontFamily: font)),
                  );
                },
              ),
            ),
          ),
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      t.subtitle.sizeScale,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    _ValuePill(text: '${prefs.fontSize.toStringAsFixed(1)}x'),
                    const Spacer(),
                    AppActionButtonGroup(
                      height: 32,
                      variant: AppActionGroupVariant.tonal,
                      items: [
                        AppActionItem(
                          icon: Icons.format_bold_rounded,
                          tooltip: t.subtitle.boldText,
                          isSelected: prefs.bold,
                          onTap: () => notifier.updatePrefs(
                            prefs.copyWith(bold: !prefs.bold),
                          ),
                        ),
                        AppActionItem(
                          icon: Icons.format_italic_rounded,
                          tooltip: context.t.settings.italic,
                          isSelected: prefs.italic,
                          onTap: () => notifier.updatePrefs(
                            prefs.copyWith(italic: !prefs.italic),
                          ),
                        ),
                        AppActionItem(
                          icon: Icons.format_underlined_rounded,
                          tooltip: context.t.settings.underline,
                          isSelected: prefs.underline,
                          onTap: () => notifier.updatePrefs(
                            prefs.copyWith(underline: !prefs.underline),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AppSlider(
                  value: prefs.fontSize,
                  min: 0.5,
                  max: 3.0,
                  divisions: 25,
                  trackHeight: 8,
                  thumbHeight: 24,
                  label: '${prefs.fontSize.toStringAsFixed(1)}x',
                  onChanged: (value) =>
                      notifier.updatePrefs(prefs.copyWith(fontSize: value)),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      const _SectionEyebrow(label: 'COLORS & EDGE'),
      const SizedBox(height: 8),
      AppCardGroup(
        padding: EdgeInsets.zero,
        gap: 3,
        children: [
          AppCardSurface(
            padding: EdgeInsets.zero,
            child: SubtitleColorTile(
              title: t.subtitle.fontColor,
              currentValue: prefs.fontColor,
              options: const [
                0xFFFFFFFF,
                0xFFE0E0E0,
                0xFFFFEB3B,
                0xFF00E5FF,
                0xFF69F0AE,
              ],
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(fontColor: v)),
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            child: SubtitleColorTile(
              title: t.reader.backgroundColor,
              currentValue: prefs.backgroundColor,
              options: const [0x00000000, 0x80000000, 0xCC000000, 0x80FFFFFF],
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(backgroundColor: v)),
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SubtitleColorTile(
                  title: t.subtitle.outlineColor,
                  currentValue: prefs.outlineColor,
                  options: const [
                    0x00000000,
                    0x80000000,
                    0xFF000000,
                    0xFFFFFFFF,
                  ],
                  onChanged: (v) =>
                      notifier.updatePrefs(prefs.copyWith(outlineColor: v)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _CompactSliderRow(
                    label: t.subtitle.outlineSize,
                    valueLabel: prefs.outlineSize.toStringAsFixed(1),
                    value: prefs.outlineSize,
                    min: 0.0,
                    max: 5.0,
                    divisions: 10,
                    onChanged: (v) =>
                        notifier.updatePrefs(prefs.copyWith(outlineSize: v)),
                  ),
                ),
              ],
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SubtitleColorTile(
                  title: t.subtitle.shadowColor,
                  currentValue: prefs.shadowColor,
                  options: const [
                    0x00000000,
                    0x80000000,
                    0xB3000000,
                    0xFF000000,
                  ],
                  onChanged: (v) =>
                      notifier.updatePrefs(prefs.copyWith(shadowColor: v)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _CompactSliderRow(
                    label: t.subtitle.shadowBlur,
                    valueLabel: prefs.shadowBlur.toStringAsFixed(1),
                    value: prefs.shadowBlur,
                    min: 0.0,
                    max: 10.0,
                    divisions: 20,
                    onChanged: (v) =>
                        notifier.updatePrefs(prefs.copyWith(shadowBlur: v)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildLayoutTab(
    SubtitlePrefs prefs,
    SubtitlePrefsNotifier notifier,
  ) {
    final t = context.t;
    return [
      const _SectionEyebrow(label: 'POSITION & SPACING'),
      const SizedBox(height: 8),
      AppCardGroup(
        padding: EdgeInsets.zero,
        gap: 3,
        children: [
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: _CompactSliderRow(
              label: t.subtitle.bottomPadding,
              valueLabel: '${prefs.bottomPadding.round()}px',
              value: prefs.bottomPadding,
              min: 0,
              max: 100,
              divisions: 20,
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(bottomPadding: v)),
            ),
          ),
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: _CompactSliderRow(
              label: t.subtitle.bgPadding,
              valueLabel: '${prefs.padding.round()}px',
              value: prefs.padding,
              min: 0,
              max: 30,
              divisions: 15,
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(padding: v)),
            ),
          ),
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: _CompactSliderRow(
              label: t.subtitle.lineHeight,
              valueLabel: '${prefs.lineHeight.toStringAsFixed(2)}x',
              value: prefs.lineHeight,
              min: 0.8,
              max: 2.0,
              divisions: 24,
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(lineHeight: v)),
            ),
          ),
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: _CompactSliderRow(
              label: t.subtitle.letterSpacing,
              valueLabel: '${prefs.letterSpacing.toStringAsFixed(1)}px',
              value: prefs.letterSpacing,
              min: -2.0,
              max: 5.0,
              divisions: 14,
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(letterSpacing: v)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      const _SectionEyebrow(label: 'RENDERER'),
      const SizedBox(height: 8),
      AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          AppCardSurface(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppActionButtonGroup(
                  expandItems: true,
                  height: 36,
                  variant: AppActionGroupVariant.surface,
                  items: [
                    for (final mode in SubtitleEngineMode.values)
                      AppActionItem(
                        icon: switch (mode) {
                          SubtitleEngineMode.auto => Icons.auto_awesome_rounded,
                          SubtitleEngineMode.customOverlay =>
                            Icons.layers_outlined,
                          SubtitleEngineMode.nativePlayer =>
                            Icons.smart_display_outlined,
                        },
                        label: mode.label,
                        isSelected: prefs.engineMode == mode,
                        onTap: () => notifier.updatePrefs(
                          prefs.copyWith(engineMode: mode),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  prefs.engineMode.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];
  }
}

class _SectionEyebrow extends StatelessWidget {
  final String label;

  const _SectionEyebrow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _ValuePill extends StatelessWidget {
  final String text;

  const _ValuePill({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _CompactSliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _CompactSliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            _ValuePill(text: valueLabel),
          ],
        ),
        const SizedBox(height: 4),
        AppSlider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          trackHeight: 8,
          thumbHeight: 24,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
