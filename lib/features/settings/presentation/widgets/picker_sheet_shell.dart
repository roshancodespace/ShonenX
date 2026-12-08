import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';

void showUiStylePickerSheet<T>({
  required BuildContext context,
  required String title,
  required String optionsTitle,
  required List<T> values,
  required T Function(UiPrefState) selector,
  required IconData Function(T) iconOf,
  required String Function(T) labelOf,
  required String Function(BuildContext, T) descriptionOf,
  required void Function(UiPrefsNotifier, T) onSelected,
  required Widget Function(BuildContext, UiPrefState, T) previewBuilder,
  String? togglesTitle,
  Widget Function(BuildContext, WidgetRef, UiPrefState)? togglesBuilder,
}) {
  final cs = Theme.of(context).colorScheme;

  AppBottomSheet.show(
    context: context,
    title: title,
    child: UiSettingsSheetLayout(
      preview: Consumer(
        builder: (ctx, r, _) {
          final uiState = r.watch(uiPrefsProvider);
          return previewBuilder(ctx, uiState, selector(uiState));
        },
      ),
      optionsTitle: optionsTitle,
      options: Consumer(
        builder: (ctx, r, _) {
          final notifier = r.read(uiPrefsProvider.notifier);
          final current = r.watch(uiPrefsProvider.select(selector));
          return PickerOptionsGrid(
            options: [
              for (final value in values)
                PickerOption(
                  icon: iconOf(value),
                  title: labelOf(value),
                  subtitle: descriptionOf(ctx, value),
                  selected: current == value,
                  onTap: () => onSelected(notifier, value),
                ),
            ],
            selectedColor: cs.primary,
          );
        },
      ),
      togglesTitle: togglesTitle,
      toggles: togglesBuilder == null
          ? null
          : Consumer(
              builder: (ctx, r, _) =>
                  togglesBuilder(ctx, r, r.watch(uiPrefsProvider)),
            ),
    ),
  );
}

class UiSettingsSheetLayout extends StatelessWidget {
  final Widget preview;
  final String optionsTitle;
  final Widget options;
  final String? togglesTitle;
  final Widget? toggles;

  const UiSettingsSheetLayout({
    super.key,
    required this.preview,
    required this.optionsTitle,
    required this.options,
    this.togglesTitle,
    this.toggles,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 4),
          Center(child: preview),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              optionsTitle,
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: options,
          ),
          if (toggles != null) ...[
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                togglesTitle ?? context.l10n.pickerDisplayOptions,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: toggles!,
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class PickerOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const PickerOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });
}

class PickerOptionCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color selectedColor;
  final VoidCallback onTap;

  const PickerOptionCard({
    super.key,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = AppCardScope.radiusOf(context);

    return AppFocusHover(
      onTap: onTap,
      scaleFactor: 1.0,
      builder: (context, isFocused, isHovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? selectedColor.withValues(alpha: 0.15)
              : isHovered
              ? cs.surfaceContainerLow.withValues(alpha: 0.7)
              : cs.surfaceContainerLow.withValues(alpha: 0.4),
          borderRadius: radius,
          border: isFocused ? Border.all(color: cs.primary, width: 2) : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? selectedColor : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: cs.onSurfaceVariant.withValues(
                        alpha: selected ? 0.9 : 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              Icon(Icons.check_rounded, size: 16, color: selectedColor),
            ],
          ],
        ),
      ),
    );
  }
}

class PickerOptionsGrid extends StatelessWidget {
  final List<PickerOption> options;
  final Color selectedColor;

  const PickerOptionsGrid({
    super.key,
    required this.options,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cols = MediaQuery.sizeOf(context).width >= 720 ? 3 : 2;

    return AppCardGrid.count(
      crossAxisCount: cols,
      items: [
        for (final option in options)
          AppCardGridItem(
            color: option.selected
                ? Color.alphaBlend(
                    selectedColor.withValues(alpha: 0.15),
                    cs.surfaceContainerHigh,
                  )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            onTap: option.onTap,
            child: Row(
              children: [
                Icon(
                  option.icon,
                  size: 20,
                  color: option.selected ? selectedColor : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        option.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: option.selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: option.selected
                              ? cs.onSurface
                              : cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        option.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: cs.onSurfaceVariant.withValues(
                            alpha: option.selected ? 0.9 : 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (option.selected) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.check_rounded, size: 16, color: selectedColor),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
