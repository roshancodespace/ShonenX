import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

/// Editor for adding, removing, styling, and reordering [ShellContainer]s and their [ShellItem]s.
class ShellModulesEditor extends StatelessWidget {
  final List<ShellContainer> containers;
  final VoidCallback onAddContainer;
  final ValueChanged<int> onRemoveContainer;
  final void Function(int oldIndex, int newIndex) onReorderContainers;
  final void Function(int containerIndex, ShellItem item) onAddItem;
  final void Function(int containerIndex, int itemIndex) onRemoveItem;
  final void Function(int containerIndex, int oldIndex, int newIndex)
  onReorderItems;
  final void Function(int fromContainer, int itemIndex, int toContainer)
  onMoveItem;
  final void Function(
    int containerIndex,
    ShellContainer Function(ShellContainer) fn,
  )
  onUpdateContainer;

  const ShellModulesEditor({
    super.key,
    required this.containers,
    required this.onAddContainer,
    required this.onRemoveContainer,
    required this.onReorderContainers,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.onReorderItems,
    required this.onMoveItem,
    required this.onUpdateContainer,
  });

  List<ShellItem> get _addableItems {
    final used = containers.expand((c) => c.items).toSet();
    return [
      for (final item in ShellItem.values)
        if (item.isRepeatable || !used.contains(item)) item,
    ];
  }

  Future<void> _showAddItemSheet(
    BuildContext context,
    int containerIndex,
  ) async {
    final options = _addableItems;
    if (options.isEmpty) return;

    final picked = await AppSheet.show<ShellItem>(
      context: context,
      title: 'Add Item to Container ${containerIndex + 1}',
      titleIcon: Icons.widgets_outlined,
      child: Builder(
        builder: (ctx) {
          final theme = Theme.of(ctx);
          final cs = theme.colorScheme;
          return SingleChildScrollView(
            child: AppCardGroup(
              padding: EdgeInsets.zero,
              children: [
                for (final item in options)
                  AppCardSurface(
                    onTap: () => Navigator.of(ctx).pop(item),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _iconFor(item),
                          size: 20,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.label,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_subtitleFor(item) case final sub?)
                                Text(
                                  sub,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
    if (picked != null) onAddItem(containerIndex, picked);
  }

  Future<void> _showContainerStyleSheet(
    BuildContext context,
    int containerIndex,
    ShellContainer initial,
  ) async {
    var current = initial;
    await AppSheet.show<void>(
      context: context,
      title: 'Container ${containerIndex + 1} Style',
      titleIcon: Icons.tune_rounded,
      child: StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          final cs = theme.colorScheme;

          void apply(ShellContainer Function(ShellContainer) fn) {
            current = fn(current);
            setSheetState(() {});
            onUpdateContainer(containerIndex, fn);
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'STYLE OVERRIDE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                AppChipGroup(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppChip(
                      label: 'Default',
                      showBorder: false,
                      selected: current.styleOverride == null,
                      onSelected: (_) =>
                          apply((c) => c.copyWith(clearStyleOverride: true)),
                    ),
                    for (final s in ShellStyle.values)
                      AppChip(
                        label: s.label,
                        showBorder: false,
                        selected: current.styleOverride == s,
                        onSelected: (_) =>
                            apply((c) => c.copyWith(styleOverride: s)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CORNER RADIUS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      current.cornerRadius == null
                          ? 'Auto'
                          : '${current.cornerRadius!.round()} px',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                AppSlider(
                  value: current.cornerRadius ?? 20.0,
                  min: 6,
                  max: 40,
                  divisions: 34,
                  onChanged: (v) => apply((c) => c.copyWith(cornerRadius: v)),
                ),
                if (current.cornerRadius != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppButton(
                      label: 'Reset Radius',
                      variant: AppButtonVariant.text,
                      size: AppButtonSize.small,
                      onPressed: () =>
                          apply((c) => c.copyWith(clearCornerRadius: true)),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ITEM SPACING',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${(current.itemSpacing ?? 8.0).round()} px',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                AppSlider(
                  value: current.itemSpacing ?? 8.0,
                  min: 2,
                  max: 20,
                  divisions: 18,
                  onChanged: (v) => apply((c) => c.copyWith(itemSpacing: v)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final canAddItems = _addableItems.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CONTAINERS',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: cs.onSurfaceVariant,
              ),
            ),
            AppButton(
              label: 'New Container',
              icon: Icons.add_box_outlined,
              size: AppButtonSize.small,
              variant: AppButtonVariant.tonal,
              onPressed: onAddContainer,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (containers.isEmpty)
          AppCardSurface(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Text(
              'No containers yet — tap "New Container" to add one.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: containers.length,
            onReorder: onReorderContainers,
            proxyDecorator: (child, index, animation) =>
                Material(color: Colors.transparent, elevation: 6, child: child),
            itemBuilder: (context, cIdx) {
              final container = containers[cIdx];
              final hasOverrides =
                  container.styleOverride != null ||
                  container.cornerRadius != null ||
                  container.itemSpacing != null;
              return Padding(
                key: ValueKey('container_$cIdx'),
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCardSurface(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          ReorderableDragStartListener(
                            index: cIdx,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Icon(
                                Icons.drag_indicator_rounded,
                                size: 18,
                                color: cs.onSurfaceVariant.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Container ${cIdx + 1}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          if (cIdx > 0)
                            IconButton(
                              tooltip: container.breakBefore
                                  ? 'New row/column enabled (tap to merge)'
                                  : 'Start on new row/column',
                              icon: Icon(
                                Icons.wrap_text_rounded,
                                size: 18,
                                color: container.breakBefore
                                    ? cs.primary
                                    : cs.onSurfaceVariant,
                              ),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onUpdateContainer(
                                cIdx,
                                (c) => c.copyWith(breakBefore: !c.breakBefore),
                              ),
                            ),
                          if (canAddItems)
                            AppButton(
                              label: 'Item',
                              icon: Icons.add_rounded,
                              size: AppButtonSize.small,
                              variant: AppButtonVariant.text,
                              onPressed: () => _showAddItemSheet(context, cIdx),
                            ),
                          IconButton(
                            tooltip: 'Container Style',
                            onPressed: () => _showContainerStyleSheet(
                              context,
                              cIdx,
                              container,
                            ),
                            icon: Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: hasOverrides
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                          ),
                          IconButton(
                            onPressed: () => onRemoveContainer(cIdx),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: cs.error,
                            ),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                          ),
                        ],
                      ),
                      if (container.items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Empty container — tap "+ Item" to add items.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        )
                      else ...[
                        const SizedBox(height: 6),
                        ReorderableListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          buildDefaultDragHandles: false,
                          itemCount: container.items.length,
                          onReorder: (o, n) => onReorderItems(cIdx, o, n),
                          proxyDecorator: (child, index, animation) => Material(
                            color: Colors.transparent,
                            elevation: 4,
                            child: child,
                          ),
                          itemBuilder: (context, iIdx) {
                            final item = container.items[iIdx];
                            return Padding(
                              key: ValueKey('c_${cIdx}_item_${item.name}_$iIdx'),
                              padding: const EdgeInsets.only(bottom: 4),
                              child: _ItemRow(
                                item: item,
                                index: iIdx,
                                containerCount: containers.length,
                                currentContainer: cIdx,
                                onMoveTo: (target) =>
                                    onMoveItem(cIdx, iIdx, target),
                                onRemove: () => onRemoveItem(cIdx, iIdx),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ShellItem item;
  final int index;
  final int containerCount;
  final int currentContainer;
  final ValueChanged<int> onMoveTo;
  final VoidCallback onRemove;

  const _ItemRow({
    required this.item,
    required this.index,
    required this.containerCount,
    required this.currentContainer,
    required this.onMoveTo,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                Icons.drag_handle_rounded,
                size: 16,
                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ),
          ),
          Icon(_iconFor(item), size: 17, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (containerCount > 1)
            PopupMenuButton<int>(
              tooltip: 'Move to Container',
              icon: Icon(
                Icons.drive_file_move_outline,
                size: 16,
                color: cs.onSurfaceVariant,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
              onSelected: onMoveTo,
              itemBuilder: (_) => [
                for (var i = 0; i < containerCount; i++)
                  if (i != currentContainer)
                    PopupMenuItem(
                      value: i,
                      child: Text('Move to Container ${i + 1}'),
                    ),
              ],
            ),
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.close_rounded,
              size: 16,
              color: cs.onSurfaceVariant,
            ),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
          ),
        ],
      ),
    );
  }
}

String? _subtitleFor(ShellItem item) => switch (item) {
  ShellItem.navGroup => 'All tabs together (Home, Search, Library & Downloads)',
  ShellItem.navHome => 'Individual Home navigation tab',
  ShellItem.navSearch => 'Individual Search navigation tab',
  ShellItem.navLibrary => 'Individual Library navigation tab',
  ShellItem.navDownloads => 'Individual Downloads navigation tab',
  ShellItem.selectables => 'Anime / Manga / Novel switcher',
  ShellItem.actions => 'Contextual page actions',
  ShellItem.settings => 'Direct shortcut to Settings',
  ShellItem.divider => 'Hairline separator inside a container',
  _ => null,
};

IconData _iconFor(ShellItem item) => switch (item) {
  ShellItem.logo => Icons.auto_awesome_rounded,
  ShellItem.profile => Icons.person_outline_rounded,
  ShellItem.greeting => Icons.waving_hand_outlined,
  ShellItem.navGroup => Icons.explore_outlined,
  ShellItem.navHome => Icons.home_outlined,
  ShellItem.navSearch => Icons.search_rounded,
  ShellItem.navLibrary => Icons.library_books_outlined,
  ShellItem.navDownloads => Icons.download_outlined,
  ShellItem.selectables => Icons.swap_horiz_rounded,
  ShellItem.actions => Icons.tune_rounded,
  ShellItem.settings => Icons.settings_outlined,
  ShellItem.divider => Icons.horizontal_rule_rounded,
};
