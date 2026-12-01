import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/nav_bar_destinations.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

class ShellCustomizerScreen extends ConsumerStatefulWidget {
  const ShellCustomizerScreen({super.key});

  @override
  ConsumerState<ShellCustomizerScreen> createState() =>
      _ShellCustomizerScreenState();
}

class _ShellCustomizerScreenState extends ConsumerState<ShellCustomizerScreen> {
  late final ShellPrefs _initialPrefs;
  int _selectedBar = 0;
  int _previewTab = 0;

  @override
  void initState() {
    super.initState();
    _initialPrefs = ref.read(shellPrefsProvider);
  }

  IconData _moduleIcon(ShellModule m) => switch (m) {
    ShellModule.logo => Icons.auto_awesome_rounded,
    ShellModule.profile => Icons.account_circle_outlined,
    ShellModule.greeting => Icons.waving_hand_outlined,
    ShellModule.destinations => Icons.explore_outlined,
    ShellModule.downloads => Icons.download_outlined,
    ShellModule.selectables => Icons.swap_horiz_rounded,
    ShellModule.actions => Icons.tune_rounded,
    ShellModule.spacer => Icons.space_bar_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shellPrefs = ref.watch(shellPrefsProvider);
    final notifier = ref.read(shellPrefsProvider.notifier);
    final destinations = navBarDestinations(context);

    final activeBar = _selectedBar == 0
        ? shellPrefs.primaryBar
        : shellPrefs.secondaryBar;

    return ShellFrame(
      activeIndex: _previewTab,
      onDestinationTap: (i) => setState(() => _previewTab = i),
      previewMode: true,
      highlightedBarIndex: _selectedBar,
      child: Builder(
        builder: (context) {
          final shellInsets = ShellFloatingInsets.of(context);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  16 + shellInsets.top,
                  20,
                  80 + shellInsets.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Shell Customizer',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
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
                        const SizedBox(width: 8),
                        AppButton(
                          label: 'Done',
                          icon: Icons.check_rounded,
                          size: AppButtonSize.small,
                          onPressed: () =>
                              Navigator.of(context, rootNavigator: true).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    _sectionTitle(theme, 'Presets'),
                    AppChipGroup(
                      spacing: 8,
                      runSpacing: 8,
                      children: ShellPreset.presets.map((preset) {
                        final selected =
                            shellPrefs.layoutMode == preset.layoutMode &&
                            shellPrefs.style == preset.style &&
                            shellPrefs.primaryBar.enabled ==
                                preset.primaryBar.enabled &&
                            shellPrefs.secondaryBar.enabled ==
                                preset.secondaryBar.enabled;
                        return AppChip(
                          label: preset.label,
                          showBorder: false,
                          selected: selected,
                          onSelected: (_) => notifier.applyPreset(preset),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),

                    _sectionTitle(theme, 'Layout & Style'),
                    AppButtonGroup<ShellLayoutMode>(
                      expandSegments: true,
                      selected: {shellPrefs.layoutMode},
                      segments: ShellLayoutMode.values
                          .map(
                            (m) =>
                                ButtonSegment(value: m, label: Text(m.label)),
                          )
                          .toList(),
                      onSelectionChanged: (sel) {
                        if (sel.isNotEmpty) notifier.setLayoutMode(sel.first);
                      },
                    ),
                    const SizedBox(height: 12),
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
                    if (shellPrefs.layoutMode == ShellLayoutMode.hug) ...[
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Hug Curve', style: theme.textTheme.titleSmall),
                          Text(
                            '${shellPrefs.hugCurveRadius.round()} px',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      AppSlider(
                        value: shellPrefs.hugCurveRadius,
                        min: 6,
                        max: 28,
                        divisions: 22,
                        onChanged: notifier.setHugCurveRadius,
                      ),
                    ],
                    const SizedBox(height: 24),

                    _sectionTitle(theme, 'Bars & Blocks'),
                    AppButtonGroup<int>(
                      expandSegments: true,
                      selected: {_selectedBar},
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Primary Bar')),
                        ButtonSegment(value: 1, label: Text('Secondary Bar')),
                      ],
                      onSelectionChanged: (sel) {
                        if (sel.isNotEmpty) {
                          setState(() => _selectedBar = sel.first);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Enabled',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Switch(
                          value: activeBar.enabled,
                          onChanged: (v) =>
                              notifier.setBarEnabled(_selectedBar, v),
                        ),
                      ],
                    ),
                    if (activeBar.enabled) ...[
                      const SizedBox(height: 10),
                      _subLabel(theme, 'Edge'),
                      AppChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: ShellEdge.values
                            .map(
                              (e) => AppChip(
                                label: e.label,
                                showBorder: false,
                                selected: activeBar.edge == e,
                                onSelected: (_) =>
                                    notifier.setBarEdge(_selectedBar, e),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      _subLabel(theme, 'Alignment'),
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
                      if (activeBar.edge.isHorizontal &&
                          activeBar.has(ShellModule.spacer)) ...[
                        const SizedBox(height: 14),
                        _subLabel(theme, 'Multi-Island Layout'),
                        AppChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: ShellStackMode.values
                              .map(
                                (m) => AppChip(
                                  label: m.label,
                                  showBorder: false,
                                  selected: activeBar.stackMode == m,
                                  onSelected: (_) =>
                                      notifier.setBarStackMode(_selectedBar, m),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _subLabel(theme, 'Order (Drag to Reorder)'),
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        itemCount: activeBar.modules.length,
                        onReorder: (oldIdx, newIdx) => notifier
                            .reorderBarModules(_selectedBar, oldIdx, newIdx),
                        itemBuilder: (context, index) {
                          final m = activeBar.modules[index];
                          return Container(
                            key: ValueKey('$_selectedBar-$index-${m.name}'),
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                ReorderableDragStartListener(
                                  index: index,
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    size: 20,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(
                                  _moduleIcon(m),
                                  size: 18,
                                  color: cs.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    m.label,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => notifier.removeBarModuleAt(
                                    _selectedBar,
                                    index,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _subLabel(theme, 'Add Block'),
                      AppChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: ShellModule.values
                            .where(
                              (m) =>
                                  m == ShellModule.spacer || !activeBar.has(m),
                            )
                            .map(
                              (m) => AppChip(
                                label: m.label,
                                icon: Icons.add_rounded,
                                showBorder: false,
                                onTap: () =>
                                    notifier.addBarModule(_selectedBar, m),
                              ),
                            )
                            .toList(),
                      ),
                      if (_selectedBar == 1) ...[
                        const SizedBox(height: 16),
                        _subLabel(theme, 'Show On Tabs'),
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
                                onSelected: (_) =>
                                    notifier.toggleSecondaryBranch(i),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  Widget _subLabel(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
