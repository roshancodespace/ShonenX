import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';

/// Modular editor for adding, removing, and reordering [ShellModule]s in a bar.
class ShellModulesEditor extends StatelessWidget {
  final List<ShellModule> modules;
  final ValueChanged<ShellModule> onAddModule;
  final ValueChanged<int> onRemoveAt;
  final void Function(int oldIndex, int newIndex) onReorder;

  const ShellModulesEditor({
    super.key,
    required this.modules,
    required this.onAddModule,
    required this.onRemoveAt,
    required this.onReorder,
  });

  List<ShellModule> get _addableModules => [
    for (final m in ShellModule.values)
      if (m.isBreak || !modules.contains(m)) m,
  ];

  Future<void> _showAddSheet(BuildContext context) async {
    final options = _addableModules;
    final picked = await AppBottomSheet.show<ShellModule>(
      context: context,
      title: 'Add Block',
      titleIcon: Icons.widgets_outlined,
      child: Builder(
        builder: (ctx) {
          final theme = Theme.of(ctx);
          final cs = theme.colorScheme;
          return SingleChildScrollView(
            child: AppCardGroup(
              padding: EdgeInsets.zero,
              children: [
                for (final m in options)
                  AppCardSurface(
                    onTap: () => Navigator.of(ctx).pop(m),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _iconFor(m),
                          size: 20,
                          color: m.isBreak
                              ? (m == ShellModule.stackBreak
                                    ? cs.tertiary
                                    : cs.primary)
                              : cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                m.label,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_subtitleFor(m) case final sub?)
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
    if (picked != null) onAddModule(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Blocks',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AppButton(
              label: 'Add',
              icon: Icons.add_rounded,
              size: AppButtonSize.small,
              variant: AppButtonVariant.tonal,
              onPressed: () => _showAddSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (modules.isEmpty)
          AppCardSurface(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Text(
              'No blocks yet — tap Add to build this bar.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          )
        else
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (var i = 0; i < modules.length; i++)
                _ModuleOrderTile(
                  module: modules[i],
                  canMoveUp: i > 0,
                  canMoveDown: i < modules.length - 1,
                  onMoveUp: () => onReorder(i, i - 1),
                  onMoveDown: () => onReorder(i, i + 2),
                  onRemove: () => onRemoveAt(i),
                ),
            ],
          ),
      ],
    );
  }
}

class _ModuleOrderTile extends StatelessWidget {
  final ShellModule module;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  const _ModuleOrderTile({
    required this.module,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isBreak = module.isBreak;
    final accent = module == ShellModule.stackBreak ? cs.tertiary : cs.primary;
    final subtitle = _subtitleFor(module);

    return AppCardSurface(
      color: isBreak ? accent.withValues(alpha: 0.12) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Icon(
            _iconFor(module),
            size: 18,
            color: isBreak ? accent : cs.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  module.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isBreak ? accent : cs.onSurface,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 20),
            visualDensity: VisualDensity.compact,
            tooltip: 'Move ${module.label} up',
            onPressed: canMoveUp ? onMoveUp : null,
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            visualDensity: VisualDensity.compact,
            tooltip: 'Move ${module.label} down',
            onPressed: canMoveDown ? onMoveDown : null,
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 18),
            visualDensity: VisualDensity.compact,
            tooltip: 'Remove ${module.label}',
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

String? _subtitleFor(ShellModule module) => switch (module) {
  ShellModule.spacer => 'Splits into separate islands',
  ShellModule.stackBreak => 'Starts a new stacked row/column',
  _ => null,
};

IconData _iconFor(ShellModule module) => switch (module) {
  ShellModule.logo => Icons.auto_awesome_rounded,
  ShellModule.profile => Icons.person_outline_rounded,
  ShellModule.greeting => Icons.waving_hand_outlined,
  ShellModule.destinations => Icons.explore_outlined,
  ShellModule.downloads => Icons.download_outlined,
  ShellModule.selectables => Icons.swap_horiz_rounded,
  ShellModule.actions => Icons.tune_rounded,
  ShellModule.spacer => Icons.view_column_outlined,
  ShellModule.stackBreak => Icons.view_agenda_outlined,
};
