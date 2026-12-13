import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';

class AppExpandable extends ConsumerStatefulWidget {
  final Widget? leading;
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;

  final Widget Function(
    BuildContext context,
    bool isExpanded,
    VoidCallback toggle,
  )?
  headerBuilder;

  final List<Widget>? children;
  final bool wrapChildrenInGroup;
  final Widget? child;
  final WidgetBuilder? bodyBuilder;
  final Widget? footer;

  final bool? expanded;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;
  final VoidCallback? onHeaderTap;

  final bool flat;
  final bool selected;
  final Color? color;
  final Color? selectedColor;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? childrenPadding;
  final EdgeInsetsGeometry? bodyPadding;
  final double outerRadius;
  final double innerRadius;
  final double? selectedRadius;
  final double itemGap;
  final double dividerIndent;
  final bool showArrow;
  final String? expandTooltip;
  final String? collapseTooltip;
  final CrossAxisAlignment bodyCrossAxisAlignment;

  const AppExpandable({
    super.key,
    this.leading,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.headerBuilder,
    this.children,
    this.wrapChildrenInGroup = true,
    this.child,
    this.bodyBuilder,
    this.footer,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.onHeaderTap,
    this.flat = false,
    this.selected = false,
    this.color,
    this.selectedColor,
    this.headerPadding,
    this.childrenPadding,
    this.bodyPadding,
    this.outerRadius = 18.0,
    this.innerRadius = 6.0,
    this.selectedRadius,
    this.itemGap = 2.0,
    this.dividerIndent = 16.0,
    this.showArrow = true,
    this.expandTooltip,
    this.collapseTooltip,
    this.bodyCrossAxisAlignment = CrossAxisAlignment.stretch,
  });

  @override
  ConsumerState<AppExpandable> createState() => _AppExpandableState();
}

class _AppExpandableState extends ConsumerState<AppExpandable> {
  late bool _internalExpanded;

  @override
  void initState() {
    super.initState();
    final stored = PageStorage.maybeOf(context)?.readState(context);
    _internalExpanded = stored is bool ? stored : widget.initiallyExpanded;
  }

  bool get _isExpanded => widget.expanded ?? _internalExpanded;

  void _toggle() {
    final next = !_isExpanded;
    if (widget.expanded == null) {
      setState(() => _internalExpanded = next);
      PageStorage.maybeOf(context)?.writeState(context, next);
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cardScope = AppCardScope.maybeOf(context);
    final style =
        cardScope?.style ??
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle));
    final isClassic = style == SettingsStyle.classic;
    final isExpanded = _isExpanded;

    final header = widget.headerBuilder != null
        ? widget.headerBuilder!(context, isExpanded, _toggle)
        : _buildDefaultHeader(context, cs, isClassic, isExpanded);

    final body = _buildAnimatedBody(context, cs, isClassic, isExpanded);

    if (widget.flat) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [header, body],
      );
    }

    final containerRadius = isClassic
        ? BorderRadius.circular(10.0)
        : (cardScope?.position ?? AppCardPosition.single).radiusFor(
            outer: cardScope?.outerRadius ?? 22.0,
            inner: cardScope?.innerRadius ?? 8.0,
          );

    final hasListChildren = widget.children != null;
    final containerColor = widget.selected
        ? (widget.selectedColor ??
              (isClassic
                  ? cs.primaryContainer.withValues(alpha: 0.45)
                  : cs.secondaryContainer))
        : (widget.color ??
              (isClassic
                  ? cs.surfaceContainerLow.withValues(alpha: 0.6)
                  : (isExpanded && hasListChildren
                        ? cs.surfaceContainerLow
                        : cs.surfaceContainer)));

    final containerBorder = isClassic
        ? Border.all(color: cs.outline.withValues(alpha: 0.15))
        : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: containerRadius,
        border: containerBorder,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [header, body],
        ),
      ),
    );
  }

  Widget _buildDefaultHeader(
    BuildContext context,
    ColorScheme cs,
    bool isClassic,
    bool isExpanded,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final fgColor = widget.selected ? cs.onSecondaryContainer : cs.onSurface;
    final subColor = widget.selected
        ? cs.onSecondaryContainer.withValues(alpha: 0.78)
        : cs.onSurfaceVariant;

    final arrowWidget = AnimatedRotation(
      turns: isExpanded ? 0.5 : 0.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 22,
        color: isExpanded && !isClassic ? cs.primary : subColor,
      ),
    );

    final chevron = !widget.showArrow
        ? null
        : widget.onHeaderTap != null
        ? AppIconButton(
            size: 34,
            radius: 17,
            tooltip: isExpanded
                ? (widget.collapseTooltip ?? 'Collapse')
                : (widget.expandTooltip ?? 'Expand'),
            icon: arrowWidget,
            onPressed: _toggle,
          )
        : Container(
            width: isClassic || widget.flat ? 28 : 32,
            height: isClassic || widget.flat ? 28 : 32,
            decoration: isClassic || widget.flat
                ? null
                : BoxDecoration(
                    color: isExpanded
                        ? cs.primaryContainer.withValues(alpha: 0.85)
                        : cs.surfaceContainerHighest.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(isExpanded ? 10 : 16),
                  ),
            alignment: Alignment.center,
            child: arrowWidget,
          );

    final titleNode =
        widget.titleWidget ??
        (widget.title != null
            ? Text(
                widget.title!,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
              )
            : null);

    final subtitleNode =
        widget.subtitleWidget ??
        (widget.subtitle != null
            ? Text(
                widget.subtitle!,
                style: textTheme.bodySmall?.copyWith(color: subColor),
              )
            : null);

    return InkWell(
      onTap: widget.onHeaderTap ?? _toggle,
      borderRadius: widget.flat
          ? BorderRadius.circular(isClassic ? 10 : 16)
          : null,
      child: Padding(
        padding:
            widget.headerPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (widget.leading != null) ...[
              widget.leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (titleNode != null) titleNode,
                  if (titleNode != null && subtitleNode != null)
                    const SizedBox(height: 2),
                  if (subtitleNode != null) subtitleNode,
                ],
              ),
            ),
            if (widget.trailing != null) ...[
              const SizedBox(width: 8),
              widget.trailing!,
            ],
            if (chevron != null) ...[const SizedBox(width: 8), chevron],
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBody(
    BuildContext context,
    ColorScheme cs,
    bool isClassic,
    bool isExpanded,
  ) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.fastOutSlowIn,
      alignment: Alignment.topCenter,
      child: isExpanded
          ? _buildExpandedContent(context, cs, isClassic)
          : const SizedBox(width: double.infinity, height: 0),
    );
  }

  Widget _buildExpandedContent(
    BuildContext context,
    ColorScheme cs,
    bool isClassic,
  ) {
    final items = widget.children;
    final customBody = widget.bodyBuilder?.call(context) ?? widget.child;

    Widget? listWidget;
    if (items != null && items.isNotEmpty) {
      if (widget.wrapChildrenInGroup) {
        listWidget = AppCardGroup(
          padding:
              widget.childrenPadding ??
              (widget.flat
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(10, 0, 10, 10)),
          gap: widget.itemGap,
          outerRadius: widget.outerRadius,
          innerRadius: widget.innerRadius,
          selectedRadius: widget.selectedRadius ?? 24.0,
          dividerIndent: widget.dividerIndent,
          children: items,
        );
      } else {
        listWidget = Padding(
          padding:
              widget.childrenPadding ??
              (widget.flat
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(10, 0, 10, 10)),
          child: Column(
            crossAxisAlignment: widget.bodyCrossAxisAlignment,
            mainAxisSize: MainAxisSize.min,
            children: items,
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: widget.bodyCrossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.flat && isClassic)
          Divider(
            height: 1,
            color: cs.outlineVariant.withValues(alpha: 0.3),
          ),
        if (listWidget != null)
          Padding(
            padding: EdgeInsets.only(top: isClassic && !widget.flat ? 6 : 2),
            child: listWidget,
          ),
        if (customBody != null)
          widget.bodyPadding != null
              ? Padding(padding: widget.bodyPadding!, child: customBody)
              : customBody,
        if (widget.footer != null) widget.footer!,
      ],
    );
  }
}
