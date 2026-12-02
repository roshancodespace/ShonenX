import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/nav_bar_destinations.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_modules_editor.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

class ShellCustomizerScreen extends ConsumerStatefulWidget {
  const ShellCustomizerScreen({super.key});

  @override
  ConsumerState<ShellCustomizerScreen> createState() =>
      _ShellCustomizerScreenState();
}

class _ShellCustomizerScreenState extends ConsumerState<ShellCustomizerScreen> {
  late final ShellPrefs _initialPrefs;
  int _tab = 0; // 0: Presets, 1: Look, 2: Bars
  int _selectedBar = 0;
  int _previewBranch = 0;

  @override
  void initState() {
    super.initState();
    _initialPrefs = ref.read(shellPrefsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shellPrefs = ref.watch(shellPrefsProvider);
    final notifier = ref.read(shellPrefsProvider.notifier);

    return ShellFrame(
      activeIndex: _previewBranch,
      onDestinationTap: (i) => setState(() => _previewBranch = i),
      previewMode: true,
      highlightedBarIndex: _tab == 2 ? _selectedBar : null,
      child: Builder(
        builder: (context) {
          final insets = ShellFloatingInsets.of(context);
          return Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                16,
                16 + insets.top,
                16,
                24 + insets.bottom,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Shell',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        AppButton(
                          label: 'Revert',
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.small,
                          onPressed: () {
                            notifier.restore(_initialPrefs);
                            Navigator.of(context, rootNavigator: true).pop();
                          },
                        ),
                        const SizedBox(width: 6),
                        AppButton(
                          label: 'Done',
                          icon: Icons.check_rounded,
                          size: AppButtonSize.small,
                          onPressed: () => Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3-tab switcher
                    AppButtonGroup<int>(
                      expandSegments: true,
                      selected: {_tab},
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Presets')),
                        ButtonSegment(value: 1, label: Text('Look')),
                        ButtonSegment(value: 2, label: Text('Bars')),
                      ],
                      onSelectionChanged: (sel) {
                        if (sel.isNotEmpty) setState(() => _tab = sel.first);
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_tab == 0)
                      _buildPresetsTab(context, shellPrefs, notifier),
                    if (_tab == 1) _buildLookTab(theme, shellPrefs, notifier),
                    if (_tab == 2)
                      _buildBarsTab(context, theme, shellPrefs, notifier),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPresetsTab(
    BuildContext context,
    ShellPrefs shellPrefs,
    ShellPrefsNotifier notifier,
  ) {
    final presets = ShellPreset.forWidth(MediaQuery.sizeOf(context).width);
    return AppCardGroup(
      children: [
        for (final preset in presets)
          _PresetTile(
            preset: preset,
            selected: preset.matches(shellPrefs),
            onTap: () => notifier.applyPreset(preset),
          ),
      ],
    );
  }

  Widget _buildLookTab(
    ThemeData theme,
    ShellPrefs shellPrefs,
    ShellPrefsNotifier notifier,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel('Layout'),
        AppButtonGroup<ShellLayoutMode>(
          expandSegments: true,
          selected: {shellPrefs.layoutMode},
          segments: ShellLayoutMode.values
              .map((m) => ButtonSegment(value: m, label: Text(m.label)))
              .toList(),
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) notifier.setLayoutMode(sel.first);
          },
        ),
        const SizedBox(height: 16),

        _FieldLabel('Style'),
        AppChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: ShellStyle.values
              .map(
                (s) => AppChip(
                  label: s.label,
                  showBorder: false,
                  selected: shellPrefs.style == s,
                  onSelected: (_) => notifier.setStyle(s),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),

        _FieldLabel('Nav Labels'),
        AppButtonGroup<ShellNavLabelMode>(
          expandSegments: true,
          selected: {shellPrefs.navLabelMode},
          segments: ShellNavLabelMode.values
              .map((m) => ButtonSegment(value: m, label: Text(m.label)))
              .toList(),
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) notifier.setNavLabelMode(sel.first);
          },
        ),
        const SizedBox(height: 16),

        _SliderHeader(
          label: 'Primary Bar Thickness',
          value: '${shellPrefs.primaryBar.thickness.round()} px',
        ),
        AppSlider(
          value: shellPrefs.primaryBar.thickness,
          min: 38,
          max: 68,
          divisions: 30,
          onChanged: (v) => notifier.setBarThickness(0, v),
        ),
        if (shellPrefs.secondaryBar.enabled) ...[
          const SizedBox(height: 8),
          _SliderHeader(
            label: 'Secondary Bar Thickness',
            value: '${shellPrefs.secondaryBar.thickness.round()} px',
          ),
          AppSlider(
            value: shellPrefs.secondaryBar.thickness,
            min: 38,
            max: 68,
            divisions: 30,
            onChanged: (v) => notifier.setBarThickness(1, v),
          ),
        ],

        if (shellPrefs.layoutMode == ShellLayoutMode.hug) ...[
          const SizedBox(height: 12),
          _SliderHeader(
            label: 'Hug Curve',
            value: '${shellPrefs.hugCurveRadius.round()} px',
          ),
          AppSlider(
            value: shellPrefs.hugCurveRadius,
            min: 6,
            max: 28,
            divisions: 22,
            onChanged: notifier.setHugCurveRadius,
          ),
        ],
      ],
    );
  }

  Widget _buildBarsTab(
    BuildContext context,
    ThemeData theme,
    ShellPrefs shellPrefs,
    ShellPrefsNotifier notifier,
  ) {
    final activeBar = shellPrefs.barAt(_selectedBar);
    final destinations = navBarDestinations(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppButtonGroup<int>(
                expandSegments: true,
                selected: {_selectedBar},
                segments: const [
                  ButtonSegment(value: 0, label: Text('Primary')),
                  ButtonSegment(value: 1, label: Text('Secondary')),
                ],
                onSelectionChanged: (sel) {
                  if (sel.isNotEmpty) setState(() => _selectedBar = sel.first);
                },
              ),
            ),
            const SizedBox(width: 12),
            Switch(
              value: activeBar.enabled,
              onChanged: (v) => notifier.setBarEnabled(_selectedBar, v),
            ),
          ],
        ),
        if (activeBar.enabled) ...[
          const SizedBox(height: 16),
          _FieldLabel('Position'),
          AppChipGroup(
            spacing: 8,
            runSpacing: 8,
            children: ShellEdge.values
                .map(
                  (e) => AppChip(
                    label: e.label,
                    showBorder: false,
                    selected: activeBar.edge == e,
                    onSelected: (_) => notifier.setBarEdge(_selectedBar, e),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),

          _SliderHeader(
            label: 'Thickness',
            value: '${activeBar.thickness.round()} px',
          ),
          AppSlider(
            value: activeBar.thickness,
            min: 38,
            max: 68,
            divisions: 30,
            onChanged: (v) => notifier.setBarThickness(_selectedBar, v),
          ),
          const SizedBox(height: 12),

          _FieldLabel('Blocks'),
          ShellModulesEditor(
            modules: activeBar.modules,
            onToggleModule: (m) => notifier.toggleBarModule(_selectedBar, m),
            onAddSpacer: () =>
                notifier.addBarModule(_selectedBar, ShellModule.spacer),
            onAddStackBreak: () =>
                notifier.addBarModule(_selectedBar, ShellModule.stackBreak),
            onRemoveAt: (index) =>
                notifier.removeBarModuleAt(_selectedBar, index),
            onReorder: (oldIndex, newIndex) =>
                notifier.reorderBarModules(_selectedBar, oldIndex, newIndex),
          ),
          const SizedBox(height: 16),

          _FieldLabel('Alignment'),
          AppChipGroup(
            spacing: 8,
            runSpacing: 8,
            children: ShellBarAlignment.values
                .map(
                  (a) => AppChip(
                    label: a.label,
                    showBorder: false,
                    selected: activeBar.alignment == a,
                    onSelected: (_) =>
                        notifier.setBarAlignment(_selectedBar, a),
                  ),
                )
                .toList(),
          ),

          if (_selectedBar == 1) ...[
            const SizedBox(height: 16),
            _FieldLabel('Show On Tabs'),
            AppChipGroup(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < destinations.length; i++)
                  AppChip(
                    label: destinations[i].label,
                    icon: destinations[i].icon,
                    showBorder: false,
                    selected: shellPrefs.showsSecondaryOn(i),
                    onSelected: (_) => notifier.toggleSecondaryBranch(i),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

class _PresetTile extends StatelessWidget {
  final ShellPreset preset;
  final bool selected;
  final VoidCallback onTap;

  const _PresetTile({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final radius = AppCardScope.radiusOf(context);

    return AppFocusHover(
      onTap: onTap,
      scaleFactor: 1.0,
      builder: (context, isFocused, isHovered) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? cs.primaryContainer
              : isHovered
              ? cs.surfaceContainer
              : cs.surfaceContainerLow,
          borderRadius: radius,
          border: isFocused ? Border.all(color: cs.primary, width: 2) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preset.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preset.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected
                          ? cs.onPrimaryContainer.withValues(alpha: 0.8)
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: cs.onPrimaryContainer,
              ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SliderHeader extends StatelessWidget {
  final String label;
  final String value;

  const _SliderHeader({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
