import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/shared/widgets/app_group.dart';

class AppChip extends ConsumerStatefulWidget {
  final String label;
  final IconData? icon;
  final Widget? avatar;
  final bool? selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;
  final bool showCheckmark;
  final bool showBorder;
  final String? tooltip;
  final bool enabled;
  final EdgeInsetsGeometry? padding;

  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.avatar,
    this.selected,
    this.onSelected,
    this.onTap,
    this.onDeleted,
    this.showCheckmark = true,
    this.showBorder = true,
    this.tooltip,
    this.enabled = true,
    this.padding,
  });

  @override
  ConsumerState<AppChip> createState() => _AppChipState();
}

class _AppChipState extends ConsumerState<AppChip> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isClassic = !ref.watch(settingsStyleProvider).isExpressive;

    final isFilter = widget.selected != null;
    final isSelected = widget.selected ?? false;
    final interactive =
        widget.enabled &&
        (widget.onSelected != null ||
            widget.onTap != null ||
            widget.onDeleted != null);

    final unselectedBg = widget.showBorder
        ? cs.surfaceContainerLow
        : cs.surfaceContainerHigh;
    final bg = isSelected
        ? cs.primaryContainer
        : (_hovered ? cs.surfaceContainerHighest : unselectedBg);

    final fg = isSelected ? cs.onPrimaryContainer : cs.onSurface;
    final iconColor = isSelected ? cs.onPrimaryContainer : cs.primary;

    final borderColor = isSelected
        ? cs.primary.withValues(alpha: isClassic ? 0.8 : 0.45)
        : cs.outlineVariant.withValues(alpha: 0.45);

    final radius = isClassic
        ? BorderRadius.circular(8)
        : BorderRadius.circular(isSelected ? 10 : 999);

    Widget? leading = widget.avatar;
    if (leading == null) {
      if (isFilter && isSelected && widget.showCheckmark) {
        leading = Icon(Icons.check_rounded, size: 16, color: iconColor);
      } else if (widget.icon != null) {
        leading = Icon(widget.icon, size: 16, color: iconColor);
      }
    }

    Widget chip = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: widget.enabled ? bg : bg.withValues(alpha: 0.5),
        borderRadius: radius,
        border: _focused
            ? Border.all(
                color: isSelected ? cs.onPrimaryContainer : cs.primary,
                width: 2,
              )
            : widget.showBorder
            ? Border.all(color: borderColor)
            : null,
      ),
      child: AppFocusHover(
        onTap: interactive
            ? () {
                if (widget.onSelected != null) {
                  widget.onSelected!(!isSelected);
                } else if (widget.onTap != null) {
                  widget.onTap!.call();
                } else {
                  widget.onDeleted?.call();
                }
              }
            : null,
        canRequestFocus: interactive,
        scaleFactor: 1.0,
        onHoverChange: interactive ? (v) => setState(() => _hovered = v) : null,
        onFocusChange: interactive ? (v) => setState(() => _focused = v) : null,
        child: Padding(
          padding:
              widget.padding ??
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: iconColor),
                  child: leading,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: widget.enabled ? fg : fg.withValues(alpha: 0.45),
                ),
              ),
              if (widget.onDeleted != null) ...[
                const SizedBox(width: 4),
                Icon(Icons.close_rounded, size: 15, color: iconColor),
              ],
            ],
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      chip = Tooltip(message: widget.tooltip!, child: chip);
    }

    return chip;
  }
}

class AppChipGroup extends AppGroup {
  const AppChipGroup({
    super.key,
    required super.children,
    super.title,
    super.grouped,
    super.spacing,
    super.runSpacing,
    super.alignment,
  }) : super.chips();
}
