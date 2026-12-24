import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/nav_bar_destinations.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_modules_editor.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';

class ShellCustomizerScreen extends ConsumerStatefulWidget {
  const ShellCustomizerScreen({super.key});

  @override
  ConsumerState<ShellCustomizerScreen> createState() =>
      _ShellCustomizerScreenState();
}

class _ShellCustomizerScreenState extends ConsumerState<ShellCustomizerScreen> {
  static const _wideBreakpoint = 840.0;

  late final ShellPrefs _initialPrefs;
  int _section = 0;
  int _previewBranch = 0;

  @override
  void initState() {
    super.initState();
    _initialPrefs = ref.read(shellPrefsProvider);
  }

  int? get _highlightedBar => switch (_section) {
    2 => 0,
    3 => 1,
    _ => null,
  };

  bool _hasActiveBar(ShellPrefs prefs) =>
      (prefs.primaryBar.enabled &&
          prefs.primaryBar.containers.any((c) => c.items.isNotEmpty)) ||
      (prefs.secondaryBar.enabled &&
          prefs.secondaryBar.containers.any((c) => c.items.isNotEmpty));

  bool _hasSettingsAccess(ShellPrefs prefs) =>
      (prefs.primaryBar.enabled &&
          (prefs.primaryBar.has(ShellItem.actions) ||
              prefs.primaryBar.has(ShellItem.settings))) ||
      (prefs.secondaryBar.enabled &&
          (prefs.secondaryBar.has(ShellItem.actions) ||
              prefs.secondaryBar.has(ShellItem.settings)));

  void _handleSave(ShellPrefs prefs) {
    if (!_hasActiveBar(prefs)) {
      AppSnackbar.info(
        context,
        'Enable at least one bar with items before saving.',
      );
      return;
    }
    if (!_hasSettingsAccess(prefs)) {
      AppSnackbar.info(
        context,
        'Add "Actions" or "Settings" to an active bar before saving.',
      );
      return;
    }
    Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> _showImportDialog(
    BuildContext context,
    ShellPrefsNotifier notifier,
  ) async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t.shell.importShellConfig),
        content: AppTextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: context.t.shell.pasteExportedJsonHere,
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.t.common.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(context.t.common.importAction),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty || !context.mounted) return;
    final ok = notifier.importJson(raw);
    if (ok) {
      AppSnackbar.success(context, 'Shell config imported');
    } else {
      AppSnackbar.error(context, 'Invalid shell config JSON');
    }
  }

  void _exportJson(BuildContext context, ShellPrefsNotifier notifier) {
    Clipboard.setData(ClipboardData(text: notifier.exportJson()));
    AppSnackbar.success(context, 'Shell config copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final shellPrefs = ref.watch(shellPrefsProvider);
    final notifier = ref.read(shellPrefsProvider.notifier);
    final missingBar = !_hasActiveBar(shellPrefs);
    final missingSettings = !missingBar && !_hasSettingsAccess(shellPrefs);

    return ShellFrame(
      activeIndex: _previewBranch,
      onDestinationTap: (i) => setState(() => _previewBranch = i),
      previewMode: true,
      highlightedBarIndex: _highlightedBar,
      onBarTap: (barIndex) => setState(() => _section = barIndex == 0 ? 2 : 3),
      child: Builder(
        builder: (context) {
          final insets = ShellFloatingInsets.of(context);
          final size = MediaQuery.sizeOf(context);
          final isWide = size.width >= _wideBreakpoint;
          final warningText = missingBar
              ? 'At least one bar must be enabled with items.'
              : missingSettings
              ? 'Add "Actions" or "Settings" to keep Settings reachable.'
              : null;

          final content = switch (_section) {
            0 => _buildPresets(context, shellPrefs, notifier, isWide: isWide),
            1 => _buildLook(context, shellPrefs, notifier, isWide: isWide),
            2 => _buildBar(
              context,
              shellPrefs,
              notifier,
              barIndex: 0,
              isWide: isWide,
            ),
            _ => _buildBar(
              context,
              shellPrefs,
              notifier,
              barIndex: 1,
              isWide: isWide,
            ),
          };

          final cs = Theme.of(context).colorScheme;
          final body = isWide
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: 20 + insets.top,
                          bottom: 20 + insets.bottom,
                        ),
                        child: SizedBox(
                          width: 296,
                          child: _WideSidebar(
                            section: _section,
                            shellPrefs: shellPrefs,
                            warningText: warningText,
                            onSelectSection: (i) =>
                                setState(() => _section = i),
                            onToggleBar: (barIndex, enabled) =>
                                notifier.setBarEnabled(barIndex, enabled),
                            onRevert: () {
                              notifier.restore(_initialPrefs);
                              Navigator.of(context, rootNavigator: true).pop();
                            },
                            onSave: () => _handleSave(shellPrefs),
                            onExport: () => _exportJson(context, notifier),
                            onImport: () =>
                                _showImportDialog(context, notifier),
                          ),
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(
                            top: 20 + insets.top,
                            bottom: 84 + insets.bottom,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 140),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: KeyedSubtree(
                              key: ValueKey(_section),
                              child: content,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    14 + insets.top,
                    16,
                    84 + insets.bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HeaderRow(
                        onRevert: () {
                          notifier.restore(_initialPrefs);
                          Navigator.of(context, rootNavigator: true).pop();
                        },
                        onSave: () => _handleSave(shellPrefs),
                      ),
                      if (warningText != null) ...[
                        const SizedBox(height: 10),
                        _WarningStrip(message: warningText),
                      ],
                      const SizedBox(height: 14),
                      AppButtonGroup<int>(
                        expandSegments: true,
                        selected: {_section},
                        segments: [
                          ButtonSegment(
                            value: 0,
                            label: Text(context.t.settings.presets),
                          ),
                          ButtonSegment(
                            value: 1,
                            label: Text(context.t.shell.look),
                          ),
                          ButtonSegment(
                            value: 2,
                            label: Text(context.t.shell.bar1),
                          ),
                          ButtonSegment(
                            value: 3,
                            label: Text(context.t.shell.bar2),
                          ),
                        ],
                        onSelectionChanged: (sel) {
                          if (sel.isNotEmpty) {
                            setState(() => _section = sel.first);
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                      content,
                    ],
                  ),
                );

          return Stack(
            children: [
              Positioned.fill(child: body),
              if (insets.top > 0)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: insets.top + 28,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            cs.surface,
                            cs.surface.withValues(alpha: 0.85),
                            cs.surface.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              if (insets.bottom > 0)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: insets.bottom + 28,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            cs.surface,
                            cs.surface.withValues(alpha: 0.85),
                            cs.surface.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: isWide ? 28 : 16,
                bottom: 14 + insets.bottom,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: cs.shadow.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: AppActionButtonGroup(
                    variant: AppActionGroupVariant.surface,
                    height: 44,
                    items: [
                      AppActionItem(
                        icon: Icons.undo_rounded,
                        label: context.t.shell.revert,
                        onTap: () {
                          notifier.restore(_initialPrefs);
                          Navigator.of(context, rootNavigator: true).pop();
                        },
                      ),
                      AppActionItem(
                        icon: Icons.check_rounded,
                        label: context.t.common.done,
                        isActive: true,
                        onTap: () => _handleSave(shellPrefs),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPresets(
    BuildContext context,
    ShellPrefs shellPrefs,
    ShellPrefsNotifier notifier, {
    required bool isWide,
  }) {
    final cs = Theme.of(context).colorScheme;
    final presets = ShellPreset.forWidth(MediaQuery.sizeOf(context).width);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('PRESETS'),
        if (isWide)
          AppCardGrid.count(
            crossAxisCount: 2,
            gap: 3,
            items: [
              for (final preset in presets)
                AppCardGridItem(
                  color: preset.matches(shellPrefs)
                      ? cs.primaryContainer
                      : cs.surfaceContainerLow,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  onTap: () => notifier.applyPreset(preset),
                  child: _PresetContent(
                    preset: preset,
                    selected: preset.matches(shellPrefs),
                  ),
                ),
            ],
          )
        else ...[
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (final preset in presets)
                AppCardSurface(
                  selected: preset.matches(shellPrefs),
                  onTap: () => notifier.applyPreset(preset),
                  enableHaptics: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: _PresetContent(
                    preset: preset,
                    selected: preset.matches(shellPrefs),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          AppActionButtonGroup(
            expandItems: true,
            variant: AppActionGroupVariant.tonal,
            height: 40,
            items: [
              AppActionItem(
                icon: Icons.upload_rounded,
                label: context.t.common.exportAction,
                onTap: () => _exportJson(context, notifier),
              ),
              AppActionItem(
                icon: Icons.download_rounded,
                label: context.t.common.importAction,
                onTap: () => _showImportDialog(context, notifier),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildLook(
    BuildContext context,
    ShellPrefs shellPrefs,
    ShellPrefsNotifier notifier, {
    required bool isWide,
  }) {
    final cs = Theme.of(context).colorScheme;
    final layoutBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('LAYOUT'),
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
      ],
    );

    final styleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('STYLE'),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = (constraints.maxWidth / 168).floor().clamp(2, 5);
            return AppCardGrid.count(
              crossAxisCount: cols,
              gap: 3,
              items: [
                for (final s in ShellStyle.values)
                  AppCardGridItem(
                    color: shellPrefs.style == s
                        ? cs.primaryContainer
                        : cs.surfaceContainerLow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    onTap: () => notifier.setStyle(s),
                    child: _StyleContent(
                      style: s,
                      selected: shellPrefs.style == s,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );

    final labelsBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('LABELS'),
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
      ],
    );

    final indicatorBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('INDICATOR'),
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
      ],
    );

    final hugBlock = shellPrefs.layoutMode == ShellLayoutMode.hug
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SliderHeader(
                label: 'HUG CURVE',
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
          )
        : null;

    final thicknessBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SliderHeader(
          label: 'BAR THICKNESS',
          value: '${shellPrefs.primaryBar.thickness.round()} px',
        ),
        AppSlider(
          value: shellPrefs.primaryBar.thickness.clamp(42.0, 80.0),
          min: 42,
          max: 80,
          divisions: 38,
          onChanged: (v) {
            notifier.setBarThickness(0, v);
            notifier.setBarThickness(1, v);
          },
        ),
      ],
    );

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          layoutBlock,
          const SizedBox(height: 18),
          styleBlock,
          const SizedBox(height: 18),
          labelsBlock,
          const SizedBox(height: 18),
          indicatorBlock,
          const SizedBox(height: 18),
          thicknessBlock,
          if (hugBlock != null) ...[const SizedBox(height: 18), hugBlock],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: layoutBlock),
            const SizedBox(width: 24),
            Expanded(child: labelsBlock),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: indicatorBlock),
            const SizedBox(width: 24),
            Expanded(child: thicknessBlock),
          ],
        ),
        if (hugBlock != null) ...[const SizedBox(height: 22), hugBlock],
        const SizedBox(height: 22),
        styleBlock,
      ],
    );
  }

  Widget _buildBar(
    BuildContext context,
    ShellPrefs shellPrefs,
    ShellPrefsNotifier notifier, {
    required int barIndex,
    required bool isWide,
  }) {
    final activeBar = shellPrefs.barAt(barIndex);
    final destinations = navBarDestinations(context);
    final title = barIndex == 0 ? 'PRIMARY BAR' : 'SECONDARY BAR';

    final header = Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
        ),
        Switch.adaptive(
          value: activeBar.enabled,
          onChanged: (v) => notifier.setBarEnabled(barIndex, v),
        ),
      ],
    );

    if (!activeBar.enabled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 8),
          Text(
            context.t.shell.thisBarIsCurrentlyOff,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    final positionBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('POSITION'),
        AppButtonGroup<ShellEdge>(
          expandSegments: true,
          selected: {activeBar.edge},
          segments: [
            for (final e in ShellEdge.values)
              ButtonSegment(
                value: e,
                tooltip: e.label,
                icon: Icon(_edgeIcon(e), size: 17),
              ),
          ],
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) notifier.setBarEdge(barIndex, sel.first);
          },
        ),
      ],
    );

    final alignBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('ALIGNMENT'),
        AppButtonGroup<ShellBarAlignment>(
          expandSegments: true,
          selected: {activeBar.alignment},
          segments: [
            for (final a in ShellBarAlignment.values)
              ButtonSegment(
                value: a,
                tooltip: a.label,
                icon: Icon(_alignIcon(a), size: 17),
              ),
          ],
          onSelectionChanged: (sel) {
            if (sel.isNotEmpty) notifier.setBarAlignment(barIndex, sel.first);
          },
        ),
      ],
    );

    final thicknessBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SliderHeader(
          label: 'THICKNESS',
          value: '${activeBar.thickness.round()} px',
        ),
        AppSlider(
          value: activeBar.thickness.clamp(42.0, 80.0),
          min: 42,
          max: 80,
          divisions: 38,
          onChanged: (v) => notifier.setBarThickness(barIndex, v),
        ),
      ],
    );

    final modulesEditor = ShellModulesEditor(
      containers: activeBar.containers,
      onAddContainer: () => notifier.addContainer(barIndex),
      onRemoveContainer: (cIdx) => notifier.removeContainer(barIndex, cIdx),
      onReorderContainers: (o, n) => notifier.reorderContainers(barIndex, o, n),
      onAddItem: (cIdx, item) =>
          notifier.addItemToContainer(barIndex, cIdx, item),
      onRemoveItem: (cIdx, iIdx) =>
          notifier.removeItemFromContainer(barIndex, cIdx, iIdx),
      onReorderItems: (cIdx, o, n) =>
          notifier.reorderItemsInContainer(barIndex, cIdx, o, n),
      onMoveItem: (fromC, iIdx, toC) =>
          notifier.moveItemToContainer(barIndex, fromC, iIdx, toC),
      onUpdateContainer: (cIdx, fn) =>
          notifier.updateContainer(barIndex, cIdx, fn),
    );

    final navTabsBlock = activeBar.has(ShellItem.navGroup)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionLabel('NAVIGATION GROUP TABS'),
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
                  final visible = !shellPrefs.hiddenNavBranches.contains(
                    branch,
                  );
                  return Padding(
                    key: ValueKey('nav_tab_$branch'),
                    padding: const EdgeInsets.only(bottom: 4),
                    child: AppCardSurface(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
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
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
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
            ],
          )
        : null;

    final visibilityBlock = barIndex == 1
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('SHOW ON TABS'),
              AppChipGroup(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    AppChip(
                      label: destinations[i].label,
                      showBorder: false,
                      showCheckmark: false,
                      selected: shellPrefs.showsSecondaryOn(i),
                      onSelected: (_) => notifier.toggleSecondaryBranch(i),
                    ),
                ],
              ),
            ],
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 12),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: positionBlock),
              const SizedBox(width: 24),
              Expanded(child: alignBlock),
            ],
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 420) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: positionBlock),
                    const SizedBox(width: 12),
                    Expanded(flex: 4, child: alignBlock),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  positionBlock,
                  const SizedBox(height: 12),
                  alignBlock,
                ],
              );
            },
          ),
        const SizedBox(height: 14),
        thicknessBlock,
        const SizedBox(height: 16),
        modulesEditor,
        if (navTabsBlock != null) ...[const SizedBox(height: 18), navTabsBlock],
        if (visibilityBlock != null) ...[
          const SizedBox(height: 18),
          visibilityBlock,
        ],
      ],
    );
  }
}

class _WideSidebar extends StatelessWidget {
  final int section;
  final ShellPrefs shellPrefs;
  final String? warningText;
  final ValueChanged<int> onSelectSection;
  final void Function(int barIndex, bool enabled) onToggleBar;
  final VoidCallback onRevert;
  final VoidCallback onSave;
  final VoidCallback onExport;
  final VoidCallback onImport;

  const _WideSidebar({
    required this.section,
    required this.shellPrefs,
    required this.warningText,
    required this.onSelectSection,
    required this.onToggleBar,
    required this.onRevert,
    required this.onSave,
    required this.onExport,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = shellPrefs.primaryBar;
    final s = shellPrefs.secondaryBar;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeaderRow(onRevert: onRevert, onSave: onSave),
        const SizedBox(height: 16),
        AppCardGroup(
          padding: EdgeInsets.zero,
          children: [
            _SidebarItem(
              label: 'Presets',
              subtitle: 'Quick starting layouts',
              selected: section == 0,
              onTap: () => onSelectSection(0),
            ),
            _SidebarItem(
              label: 'Look',
              subtitle:
                  '${shellPrefs.layoutMode.label} · ${shellPrefs.style.label}',
              selected: section == 1,
              onTap: () => onSelectSection(1),
            ),
            _SidebarItem(
              label: 'Primary Bar',
              subtitle: p.enabled ? p.edge.label : 'Off',
              statusColor: p.enabled ? cs.primary : cs.outlineVariant,
              selected: section == 2,
              onTap: () => onSelectSection(2),
              trailing: Switch.adaptive(
                value: p.enabled,
                onChanged: (v) => onToggleBar(0, v),
              ),
            ),
            _SidebarItem(
              label: 'Secondary Bar',
              subtitle: s.enabled ? s.edge.label : 'Off',
              statusColor: s.enabled ? cs.primary : cs.outlineVariant,
              selected: section == 3,
              onTap: () => onSelectSection(3),
              trailing: Switch.adaptive(
                value: s.enabled,
                onChanged: (v) => onToggleBar(1, v),
              ),
            ),
          ],
        ),
        if (warningText != null) ...[
          const SizedBox(height: 12),
          _WarningStrip(message: warningText!),
        ],
        const SizedBox(height: 14),
        AppActionButtonGroup(
          expandItems: true,
          variant: AppActionGroupVariant.tonal,
          height: 40,
          items: [
            AppActionItem(
              icon: Icons.upload_rounded,
              label: context.t.common.exportAction,
              onTap: onExport,
            ),
            AppActionItem(
              icon: Icons.download_rounded,
              label: context.t.common.importAction,
              onTap: onImport,
            ),
          ],
        ),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final String label;
  final String subtitle;
  final Color? statusColor;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SidebarItem({
    required this.label,
    required this.subtitle,
    this.statusColor,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return AppCardSurface(
      selected: selected,
      onTap: onTap,
      enableHaptics: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (statusColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? cs.onPrimaryContainer : statusColor,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? cs.onPrimaryContainer : cs.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? cs.onPrimaryContainer.withValues(alpha: 0.78)
                        : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  final VoidCallback onRevert;
  final VoidCallback onSave;

  const _HeaderRow({required this.onRevert, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.t.shell.shell,
      style: Theme.of(context).textTheme.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
    );
  }
}

class _WarningStrip extends StatelessWidget {
  final String message;

  const _WarningStrip({required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: cs.onErrorContainer, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _StyleContent extends StatelessWidget {
  final ShellStyle style;
  final bool selected;

  const _StyleContent({required this.style, required this.selected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            style.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? cs.onPrimaryContainer : cs.onSurface,
            ),
          ),
        ),
        if (selected)
          Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: cs.onPrimaryContainer,
          ),
      ],
    );
  }
}

class _PresetContent extends StatelessWidget {
  final ShellPreset preset;
  final bool selected;

  const _PresetContent({required this.preset, required this.selected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: selected
                      ? cs.onPrimaryContainer.withValues(alpha: 0.78)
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
    );
  }
}

IconData _edgeIcon(ShellEdge edge) => switch (edge) {
  ShellEdge.auto => Icons.autorenew_rounded,
  ShellEdge.top => Icons.align_vertical_top_rounded,
  ShellEdge.bottom => Icons.align_vertical_bottom_rounded,
  ShellEdge.left => Icons.align_horizontal_left_rounded,
  ShellEdge.right => Icons.align_horizontal_right_rounded,
};

IconData _alignIcon(ShellBarAlignment alignment) => switch (alignment) {
  ShellBarAlignment.start => Icons.format_align_left_rounded,
  ShellBarAlignment.center => Icons.format_align_center_rounded,
  ShellBarAlignment.end => Icons.format_align_right_rounded,
  ShellBarAlignment.spaceBetween => Icons.view_column_rounded,
};

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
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
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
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
