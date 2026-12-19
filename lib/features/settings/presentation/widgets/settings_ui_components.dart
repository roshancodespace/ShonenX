import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';

import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_group.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

const _compactBreakpoint = 400.0;
const _outerRadius = 18.0;
const _innerRadius = 6.0;
const _badgeRadius = 10.0;
const _groupGap = 2.0;
const _minTileHeight = 54.0;
const _morphDuration = Duration(milliseconds: 200);

extension _Responsive on BuildContext {
  double get _width => MediaQuery.sizeOf(this).width;
  bool get _isCompact => _width < _compactBreakpoint;
}

class _GroupPosition extends InheritedWidget {
  final AppCardPosition position;
  final BorderRadius? customRadius;

  const _GroupPosition({
    required this.position,
    this.customRadius,
    required super.child,
  });

  static _GroupPosition? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupPosition>();

  BorderRadius get radius =>
      customRadius ??
      position.radiusFor(outer: _outerRadius, inner: _innerRadius);

  @override
  bool updateShouldNotify(_GroupPosition oldWidget) =>
      position != oldWidget.position || customRadius != oldWidget.customRadius;
}

Text _title(
  ColorScheme colors,
  String text, {
  Color? color,
  int? maxLines,
  TextOverflow? overflow,
}) => Text(
  text,
  maxLines: maxLines,
  overflow: overflow,
  style: TextStyle(
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: color ?? colors.onSurface,
  ),
);

Text? _subtitle(
  ColorScheme colors,
  String? text, {
  Color? color,
  FontWeight? weight,
  int? maxLines,
  TextOverflow? overflow,
}) => text == null
    ? null
    : Text(
        text,
        maxLines: maxLines,
        overflow: overflow,
        style: TextStyle(
          fontSize: 13,
          height: 1.3,
          fontWeight: weight,
          color: color ?? colors.onSurfaceVariant,
        ),
      );

TextStyle _sectionLabelStyle(ColorScheme colors) => TextStyle(
  fontSize: 12.5,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.3,
  color: colors.onSurfaceVariant,
);

class _SettingsStyleScope extends InheritedWidget {
  final SettingsStyle style;
  final bool flat;

  const _SettingsStyleScope({
    required this.style,
    this.flat = false,
    required super.child,
  });

  static SettingsStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SettingsStyleScope>()?.style;

  @override
  bool updateShouldNotify(_SettingsStyleScope oldWidget) =>
      style != oldWidget.style || flat != oldWidget.flat;
}

class SettingsIconBadge extends ConsumerWidget {
  final IconData? icon;
  final Widget Function(Color color)? builder;
  final Color? background;
  final Color? foreground;

  const SettingsIconBadge({
    super.key,
    this.icon,
    this.builder,
    this.background,
    this.foreground,
  }) : assert((icon != null) ^ (builder != null));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final fg =
        foreground ??
        (background != null ? colors.onSecondaryContainer : colors.primary);
    Widget content(Color color) =>
        builder != null ? builder!(color) : Icon(icon, size: 20, color: color);

    if (background == null) {
      return content(fg);
    }
    return SizedBox.square(
      dimension: 34,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(_badgeRadius),
        ),
        child: Center(child: content(fg)),
      ),
    );
  }
}

Widget? _leading(
  ColorScheme colors,
  IconData? icon,
  Widget? leading, {
  Color? background,
  Color? foreground,
}) =>
    leading ??
    (icon == null
        ? null
        : SettingsIconBadge(
            icon: icon,
            background: background,
            foreground: foreground,
          ));

class _Tile extends ConsumerStatefulWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? body;
  final Widget? footer;
  final Widget? control;
  final bool adaptiveControl;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const _Tile({
    this.leading,
    this.title,
    this.subtitle,
    this.body,
    this.footer,
    this.control,
    this.adaptiveControl = true,
    this.onTap,
    this.onLongPress,
    this.color,
    this.padding,
  });

  @override
  ConsumerState<_Tile> createState() => _TileState();
}

class _TileState extends ConsumerState<_Tile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cardScope = AppCardScope.maybeOf(context);
    final settingsScope = context
        .dependOnInheritedWidgetOfExactType<_SettingsStyleScope>();
    final SettingsStyle style =
        settingsScope?.style ??
        cardScope?.style ??
        ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;
    final radius = switch ((isClassic, _pressed)) {
      (true, _) => BorderRadius.circular(10),
      (_, true) => BorderRadius.circular(_outerRadius),
      _ =>
        _GroupPosition.maybeOf(context)?.radius ??
            cardScope?.restingRadius ??
            BorderRadius.circular(_outerRadius),
    };
    final base = isClassic || settingsScope?.flat == true
        ? (widget.color ?? Colors.transparent)
        : (widget.color ?? colors.surfaceContainerHigh);

    final compact = context._isCompact;
    final control = widget.control;
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.title != null) widget.title!,
        if (widget.subtitle != null) ...[
          const SizedBox(height: 2),
          widget.subtitle!,
        ],
        if (widget.body != null) ...[
          if (widget.title != null || widget.subtitle != null)
            const SizedBox(height: 6),
          SizedBox(width: double.infinity, child: widget.body!),
        ],
      ],
    );
    final leading = [
      if (widget.leading != null) ...[
        widget.leading!,
        SizedBox(width: isClassic ? 14 : (compact ? 12 : 16)),
      ],
    ];
    final Widget content;
    if (widget.adaptiveControl && control != null) {
      content = OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        spacing: 12,
        overflowSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...leading,
              Flexible(child: label),
            ],
          ),
          control,
        ],
      );
    } else {
      content = Row(
        children: [
          ...leading,
          Expanded(child: label),
          if (control != null) ...[const SizedBox(width: 12), control],
        ],
      );
    }

    return AppFocusHover(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      canRequestFocus: widget.onTap != null,
      scaleFactor: 1.0,
      onHighlightChanged: widget.onTap == null
          ? null
          : (v) => setState(() => _pressed = v),
      builder: (context, isFocused, isHovered) {
        final overlay = _pressed
            ? 0.12
            : (isHovered || isFocused)
            ? 0.08
            : 0.0;
        final fill = overlay == 0
            ? base
            : (base == Colors.transparent
                  ? colors.onSurface.withValues(alpha: overlay)
                  : Color.alphaBlend(
                      colors.onSurface.withValues(alpha: overlay),
                      base,
                    ));

        return AnimatedContainer(
          duration: _morphDuration,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(color: fill, borderRadius: radius),
          foregroundDecoration: isFocused
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: colors.primary, width: 2),
                )
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: isClassic ? 52.0 : _minTileHeight,
            ),
            child: Padding(
              padding:
                  widget.padding ??
                  (isClassic
                      ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                      : EdgeInsets.symmetric(
                          horizontal: compact ? 12 : 16,
                          vertical: 12,
                        )),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  content,
                  if (widget.footer != null) ...[
                    const SizedBox(height: 10),
                    widget.footer!,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String? tooltip;

  const _InfoButton({required this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: const Icon(Icons.info_outline_rounded, size: 20),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}

class SettingsGroupItem extends ConsumerWidget {
  final int index;
  final int count;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const SettingsGroupItem({
    super.key,
    required this.index,
    required this.count,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;

    return _SettingsStyleScope(
      style: style,
      child: Padding(
        padding:
            padding ??
            AppPageInsets.sidesOf(
              context,
            ).copyWith(bottom: !isClassic && index < count - 1 ? _groupGap : 0),
        child: _GroupPosition(
          position: AppCardPosition.at(index, count),
          child: child,
        ),
      ),
    );
  }
}

class SettingsGroup extends ConsumerWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final int? crossAxisCount;
  final bool flat;

  const SettingsGroup({
    super.key,
    required this.children,
    this.padding,
    this.crossAxisCount,
    this.flat = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (children.isEmpty) return const SizedBox.shrink();
    final style = ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;
    final cols = crossAxisCount ?? 1;

    final rows = [
      if (cols > 1)
        for (var index = 0; index < children.length; index += cols)
          children.sublist(index, (index + cols).clamp(0, children.length)),
    ];
    final gap = isClassic ? (cols <= 1 ? 0.0 : 6.0) : _groupGap;
    final items = cols <= 1
        ? [
            for (final (index, child) in children.indexed)
              _GroupPosition(
                position: AppCardPosition.at(index, children.length),
                child: child,
              ),
          ]
        : [
            for (final (rowIndex, row) in rows.indexed)
              IntrinsicHeight(
                child: AppGroup(
                  expandItems: true,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  gap: gap,
                  children: [
                    for (final (columnIndex, child) in row.indexed)
                      _GroupPosition(
                        position: AppCardPosition.single,
                        customRadius: AppCardGrid.radiusForCell(
                          isClassic: isClassic,
                          rowIndex: rowIndex,
                          rowCount: rows.length,
                          colIndex: columnIndex,
                          colCount: row.length,
                          outerRadius: _outerRadius,
                          innerRadius: _innerRadius,
                        ),
                        child: child,
                      ),
                  ],
                ),
              ),
          ];
    return _SettingsStyleScope(
      style: style,
      flat: flat,
      child: Padding(
        padding: padding ?? AppPageInsets.sidesOf(context),
        child: AppGroup(
          direction: Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: gap,
          separator: flat
              ? SizedBox(
                  height: 1,
                  child: ColoredBox(
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: 0.16),
                  ),
                )
              : null,
          children: items,
        ),
      ),
    );
  }
}

class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurfaceVariant,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          _subtitle(colors, subtitle)!,
        ],
      ],
    );
    return Padding(
      padding:
          padding ??
          AppPageInsets.sidesOf(
            context,
          ).copyWith(top: AppPageInsets.top, bottom: 6),
      child: trailing == null
          ? label
          : OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.start,
              spacing: 12,
              overflowSpacing: 10,
              children: [label, trailing!],
            ),
    );
  }
}

class SettingsSection extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final Widget? child;
  final List<Widget>? children;
  final bool advanced;
  final bool flat;

  const SettingsSection({
    super.key,
    required this.title,
    this.subtitle,
    this.child,
    this.children,
    this.advanced = false,
    this.flat = false,
  }) : assert(
         (child != null) ^ (children != null),
         'Provide either child or children, not both.',
       );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;

    final content = SettingsGroup(flat: flat, children: children ?? [child!]);
    return _SettingsStyleScope(
      style: style,
      child: Padding(
        padding: EdgeInsets.only(bottom: isClassic ? 10 : 14),
        child: advanced
            ? ExpansionTile(
                key: PageStorageKey(title),
                tilePadding: AppPageInsets.sidesOf(context),
                visualDensity: VisualDensity.compact,
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  title,
                  style: _sectionLabelStyle(Theme.of(context).colorScheme),
                ),
                subtitle: subtitle == null ? null : Text(subtitle!),
                children: [content],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsSectionHeader(title: title, subtitle: subtitle),
                  content,
                ],
              ),
      ),
    );
  }
}

class SettingsGridSection extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final List<List<AppCardGridItem>>? rows;
  final List<AppCardGridItem>? items;
  final int crossAxisCount;

  const SettingsGridSection({
    super.key,
    required this.title,
    this.subtitle,
    this.rows,
    this.items,
    this.crossAxisCount = 2,
  }) : assert(
         (rows != null) ^ (items != null),
         'Provide either rows or items, not both.',
       );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;

    final grid = rows != null
        ? AppCardGrid(padding: AppPageInsets.sidesOf(context), rows: rows!)
        : AppCardGrid.count(
            padding: AppPageInsets.sidesOf(context),
            crossAxisCount: crossAxisCount,
            items: items!,
          );

    return _SettingsStyleScope(
      style: style,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(title: title, subtitle: subtitle),
          grid,
          SizedBox(height: isClassic ? 10 : 14),
        ],
      ),
    );
  }
}

class SettingsGridTile extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SettingsGridTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (leading != null)
              leading!
            else if (icon != null)
              SettingsIconBadge(icon: icon),
            const Spacer(),
            trailing ??
                Icon(
                  Icons.north_east_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                ),
          ],
        ),
        const SizedBox(height: 12),
        _title(colors, title, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          _subtitle(
            colors,
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          )!,
        ],
      ],
    );
  }
}

class SettingsNavTile extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const SettingsNavTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return _Tile(
      adaptiveControl: false,
      leading: _leading(colors, icon, leading),
      title: _title(colors, title),
      subtitle: _subtitle(colors, subtitle),
      control: Icon(
        CupertinoIcons.chevron_forward,
        size: 18,
        color: colors.onSurfaceVariant,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class SettingsSwitchTile extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onInfoCallback;
  final Widget? trailingAction;

  const SettingsSwitchTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.onInfoCallback,
    this.trailingAction,
  });

  static final WidgetStateProperty<Icon?> _thumbIcon =
      WidgetStateProperty.resolveWith<Icon?>(
        (states) => states.contains(WidgetState.selected)
            ? const Icon(Icons.check_rounded)
            : const Icon(Icons.close_rounded),
      );

  void _toggle(bool next) {
    final callback = onChanged;
    if (callback == null) return;
    unawaited(HapticFeedback.selectionClick());
    callback(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onChanged != null;

    final hasActions = onInfoCallback != null || trailingAction != null;
    final toggle = Switch.adaptive(
      value: value,
      onChanged: enabled ? _toggle : null,
      thumbIcon: _thumbIcon,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final tile = _Tile(
      adaptiveControl: false,
      leading: _leading(colors, icon, leading),
      title: _title(colors, title),
      subtitle: _subtitle(colors, subtitle),
      control: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onInfoCallback != null)
            _InfoButton(
              onPressed: onInfoCallback!,
              tooltip: context.l10n.settingsInfo,
            ),
          if (hasActions) Semantics(label: title, child: toggle) else toggle,
          if (trailingAction case final action?) ...[
            const SizedBox(width: 4),
            action,
          ],
        ],
      ),
      onTap: enabled ? () => _toggle(!value) : null,
    );
    return hasActions
        ? tile
        : MergeSemantics(
            child: Semantics(toggled: value, enabled: enabled, child: tile),
          );
  }
}

class SettingsActionTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool isDestructive;
  final Color? accentColor;
  final Color? tileColor;
  final Color? foregroundColor;
  final int? titleMaxLines;
  final TextOverflow? titleOverflow;
  final int? subtitleMaxLines;
  final TextOverflow? subtitleOverflow;

  const SettingsActionTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.leading,
    this.trailing,
    this.isDestructive = false,
    this.accentColor,
    this.tileColor,
    this.foregroundColor,
    this.titleMaxLines = 1,
    this.titleOverflow = TextOverflow.ellipsis,
    this.subtitleMaxLines,
    this.subtitleOverflow,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = isDestructive ? colors.onErrorContainer : foregroundColor;
    final badgeColor = tint ?? accentColor;

    return _Tile(
      adaptiveControl: false,
      color: tileColor ?? (isDestructive ? colors.errorContainer : null),
      leading: _leading(
        colors,
        icon,
        leading,
        foreground: badgeColor,
        background: badgeColor?.withValues(alpha: 0.16),
      ),
      title: _title(
        colors,
        title,
        color: tint,
        maxLines: titleMaxLines,
        overflow: titleOverflow,
      ),
      subtitle: _subtitle(
        colors,
        subtitle,
        color: tint?.withValues(alpha: 0.8),
        maxLines: subtitleMaxLines,
        overflow: subtitleOverflow,
      ),
      control: trailing,
      onTap: onTap,
    );
  }
}

class SettingsChoiceTile<T> extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final T value;
  final List<ButtonSegment<T>> segments;
  final ValueChanged<T> onChanged;

  const SettingsChoiceTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.segments,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _Tile(
      adaptiveControl: false,
      leading: _leading(colors, icon, null),
      title: _title(colors, title),
      subtitle: _subtitle(colors, subtitle),
      footer: AppButtonGroup<T>(
        expandSegments: true,
        selected: {value},
        segments: segments,
        onSelectionChanged: (set) {
          if (set.isNotEmpty) onChanged(set.first);
        },
      ),
    );
  }
}

class SettingsSegmentedTile<T> extends ConsumerWidget {
  final String? title;
  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final void Function(Set<T>)? onSelectionChanged;
  final EdgeInsetsGeometry? padding;

  const SettingsSegmentedTile({
    super.key,
    this.title,
    required this.segments,
    required this.selected,
    this.onSelectionChanged,
    this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final SettingsStyle style =
        _SettingsStyleScope.maybeOf(context) ??
        ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackControl =
            constraints.maxWidth < 540 ||
            (segments.length >= 3 && constraints.maxWidth < 680);

        final group = AppButtonGroup<T>(
          segments: segments,
          selected: selected,
          onSelectionChanged: onSelectionChanged,
          expandSegments: stackControl,
          showSelectedIcon: isClassic && !context._isCompact,
        );

        return _Tile(
          padding: padding,
          adaptiveControl: false,
          title: title == null
              ? null
              : Text(title!, style: _sectionLabelStyle(colors)),
          body: stackControl ? group : null,
          control: stackControl
              ? null
              : FittedBox(fit: BoxFit.scaleDown, child: group),
        );
      },
    );
  }
}

class SettingsRadioTile<T> extends StatelessWidget {
  final String title;
  final String? subtitle;
  final T value;
  final T groupValue;
  final ValueChanged<T?>? onChanged;

  const SettingsRadioTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = value == groupValue;

    return _Tile(
      color: isSelected ? colors.primaryContainer : null,
      leading: Radio<T>(
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
      ),
      title: _title(
        colors,
        title,
        color: isSelected ? colors.onPrimaryContainer : null,
      ),
      subtitle: _subtitle(
        colors,
        subtitle,
        color: isSelected ? colors.onPrimaryContainer : null,
      ),
      onTap: onChanged == null ? null : () => onChanged!(value),
    );
  }
}

class SettingsSliderTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String label;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final FocusNode? focusNode;

  const SettingsSliderTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions = 10,
    required this.label,
    this.onChanged,
    this.onChangeEnd,
    this.focusNode,
  });

  @override
  State<SettingsSliderTile> createState() => _SettingsSliderTileState();
}

class _SettingsSliderTileState extends State<SettingsSliderTile> {
  FocusNode? _internalFocusNode;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ??
      (_internalFocusNode ??= FocusNode(
        debugLabel: 'SettingsSliderTile_${widget.title}',
        onKeyEvent: _handleKeyEvent,
      ));

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _step(double direction) {
    final onChanged = widget.onChanged;
    final range = widget.max - widget.min;
    if (onChanged == null || range <= 0) return;

    final step = range / (widget.divisions > 0 ? widget.divisions : 20);
    final next = double.parse(
      (widget.value + direction * step)
          .clamp(widget.min, widget.max)
          .toStringAsFixed(4),
    );
    if (next != widget.value) onChanged(next);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      node.focusInDirection(TraversalDirection.up);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      node.focusInDirection(TraversalDirection.down);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _step(1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _step(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return _Tile(
      adaptiveControl: false,
      leading: _leading(colors, widget.icon, null),
      title: _title(colors, widget.title),
      subtitle: _subtitle(colors, widget.subtitle),
      control: SettingsValueChip(label: widget.label),
      footer: AppSlider(
        focusNode: _effectiveFocusNode,
        value: widget.value,
        min: widget.min,
        max: widget.max,
        divisions: widget.divisions,
        label: widget.label,
        trackHeight: 6.0,
        trackGap: 4.0,
        thumbHeight: 22.0,
        onChanged: widget.onChanged,
        onChangeEnd: widget.onChangeEnd,
      ),
    );
  }
}

class SettingsDropdownTile<T> extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final DropdownButtonBuilder? selectedItemBuilder;
  final VoidCallback? onInfoCallback;

  const SettingsDropdownTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.items,
    this.onChanged,
    this.selectedItemBuilder,
    this.onInfoCallback,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dropdown = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: AppDropdown<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        selectedItemBuilder: selectedItemBuilder,
      ),
    );

    return _Tile(
      leading: _leading(colors, icon, null),
      title: _title(colors, title),
      subtitle: _subtitle(colors, subtitle),
      control: onInfoCallback == null
          ? dropdown
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: dropdown),
                _InfoButton(
                  onPressed: onInfoCallback!,
                  tooltip: context.l10n.settingsInfo,
                ),
              ],
            ),
    );
  }
}

class SettingsSelectionTile extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback? onSelect;
  final VoidCallback? onCustomize;
  final String? customizeLabel;
  final IconData customizeIcon;

  const SettingsSelectionTile({
    super.key,
    this.leading,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    this.onSelect,
    this.onCustomize,
    this.customizeLabel,
    this.customizeIcon = Icons.edit_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = customizeLabel ?? context.l10n.settingsCustomize;

    return _Tile(
      color: isSelected ? colors.primaryContainer : null,
      onTap: onSelect,
      leading: _leading(
        colors,
        isSelected ? Icons.check_rounded : Icons.circle_outlined,
        leading,
        background: isSelected
            ? colors.primary
            : colors.surfaceContainerHighest,
        foreground: isSelected ? colors.onPrimary : colors.onSurfaceVariant,
      ),
      title: _title(
        colors,
        title,
        color: isSelected ? colors.onPrimaryContainer : null,
      ),
      subtitle: _subtitle(
        colors,
        subtitle,
        color: isSelected ? colors.onPrimaryContainer : null,
        weight: isSelected ? FontWeight.w700 : FontWeight.normal,
      ),
      control: onCustomize == null
          ? null
          : FilledButton.tonalIcon(
              onPressed: onCustomize,
              icon: Icon(customizeIcon, size: 18),
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
    );
  }
}

class SettingsValueChip extends StatelessWidget {
  final String label;

  const SettingsValueChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: context._width * 0.4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsCustomTile extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final VoidCallback? onTap;

  const SettingsCustomTile({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _Tile(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 8, 16, 14),
      color: color,
      onTap: onTap,
      body: child,
    );
  }
}
