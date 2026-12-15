import 'package:flutter/services.dart';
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

import 'package:shonenx/shared/widgets/app_text_field.dart';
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
                          onPressed: () {
                            final hasActiveBar =
                                (shellPrefs.primaryBar.enabled &&
                                    shellPrefs.primaryBar.containers.any(
                                      (c) => c.items.isNotEmpty,
                                    )) ||
                                (shellPrefs.secondaryBar.enabled &&
                                    shellPrefs.secondaryBar.containers.any(
                                      (c) => c.items.isNotEmpty,
                                    ));
                            final hasActions =
                                (shellPrefs.primaryBar.enabled &&
                                    shellPrefs.primaryBar.has(
                                      ShellItem.actions,
                                    )) ||
                                (shellPrefs.secondaryBar.enabled &&
                                    shellPrefs.secondaryBar.has(
                                      ShellItem.actions,
                                    ));

                            if (!hasActiveBar) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'At least one bar must be active with items before saving.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              return;
                            }
                            if (!hasActions) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Add "Actions" to at least one active bar before saving.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              return;
                            }
                            Navigator.of(context, rootNavigator: true).pop();
                          },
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCardGroup(
          children: [
            for (final preset in presets)
              _PresetTile(
                preset: preset,
                selected: preset.matches(shellPrefs),
                onTap: () => notifier.applyPreset(preset),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Export JSON',
                icon: Icons.upload_rounded,
                variant: AppButtonVariant.tonal,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: notifier.exportJson()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Shell config copied to clipboard'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: 'Import JSON',
                icon: Icons.download_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: () => _showImportDialog(context, notifier),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showImportDialog(
    BuildContext context,
    ShellPrefsNotifier notifier,
  ) async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Shell Config'),
        content: AppTextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste exported JSON here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty || !context.mounted) return;
    final ok = notifier.importJson(raw);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Shell config imported' : 'Invalid shell config JSON',
        ),
      ),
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

        _FieldLabel('Active Indicator'),
        AppButtonGroup<ShellIndicatorStyle>(
          expandSegments: true,
          selected: {shellPrefs.indicatorStyle},
          segments: ShellIndicatorStyle.values
              .map((m) => ButtonSegment(value: m, label: Text(m.label)))
              .toList(),
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) notifier.setIndicatorStyle(sel.first);
          },
        ),
        const SizedBox(height: 16),

        _SliderHeader(
          label: 'Primary Bar Thickness',
          value: '${shellPrefs.primaryBar.thickness.round()} px',
        ),
        AppSlider(
          value: shellPrefs.primaryBar.thickness.clamp(42.0, 80.0),
          min: 42,
          max: 80,
          divisions: 38,
          onChanged: (v) => notifier.setBarThickness(0, v),
        ),
        if (shellPrefs.secondaryBar.enabled) ...[
          const SizedBox(height: 8),
          _SliderHeader(
            label: 'Secondary Bar Thickness',
            value: '${shellPrefs.secondaryBar.thickness.round()} px',
          ),
          AppSlider(
            value: shellPrefs.secondaryBar.thickness.clamp(42.0, 80.0),
            min: 42,
            max: 80,
            divisions: 38,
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
            value: activeBar.thickness.clamp(42.0, 80.0),
            min: 42,
            max: 80,
            divisions: 38,
            onChanged: (v) => notifier.setBarThickness(_selectedBar, v),
          ),
          const SizedBox(height: 12),

          ShellModulesEditor(
            containers: activeBar.containers,
            onAddContainer: () => notifier.addContainer(_selectedBar),
            onRemoveContainer: (cIdx) =>
                notifier.removeContainer(_selectedBar, cIdx),
            onReorderContainers: (o, n) =>
                notifier.reorderContainers(_selectedBar, o, n),
            onAddItem: (cIdx, item) =>
                notifier.addItemToContainer(_selectedBar, cIdx, item),
            onRemoveItem: (cIdx, iIdx) =>
                notifier.removeItemFromContainer(_selectedBar, cIdx, iIdx),
            onReorderItems: (cIdx, o, n) =>
                notifier.reorderItemsInContainer(_selectedBar, cIdx, o, n),
            onMoveItem: (fromC, iIdx, toC) =>
                notifier.moveItemToContainer(_selectedBar, fromC, iIdx, toC),
            onUpdateContainer: (cIdx, fn) =>
                notifier.updateContainer(_selectedBar, cIdx, fn),
          ),
          const SizedBox(height: 16),

          if (activeBar.has(ShellItem.navGroup)) ...[
            _FieldLabel('Navigation Tabs (Drag to Reorder)'),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: shellPrefs.navOrder.length,
              onReorder: notifier.reorderNavBranches,
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                elevation: 4,
                child: child,
              ),
              itemBuilder: (context, idx) {
                final branch = shellPrefs.navOrder[idx];
                final dest = destinations[branch];
                final visible = !shellPrefs.hiddenNavBranches.contains(branch);
                return Padding(
                  key: ValueKey('nav_tab_$branch'),
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AppCardSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        ReorderableDragStartListener(
                          index: idx,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: Icon(Icons.drag_handle_rounded, size: 18),
                          ),
                        ),
                        Icon(dest.activeIcon, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            dest.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Switch.adaptive(
                          value: visible,
                          onChanged: (_) => notifier.toggleNavBranch(branch),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],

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
