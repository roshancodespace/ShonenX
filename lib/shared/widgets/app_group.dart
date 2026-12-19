import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class AppGroup extends ConsumerWidget {
  const AppGroup({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.gap = 8,
    this.expandItems = false,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.separator,
  }) : _cards = null,
       _chips = null;

  const AppGroup.chips({
    super.key,
    required this.children,
    String? title,
    bool grouped = false,
    double spacing = 8,
    double runSpacing = 8,
    WrapAlignment alignment = WrapAlignment.start,
  }) : _chips = (
         title: title,
         grouped: grouped,
         runSpacing: runSpacing,
         alignment: alignment,
       ),
       _cards = null,
       direction = Axis.horizontal,
       gap = spacing,
       expandItems = false,
       crossAxisAlignment = CrossAxisAlignment.center,
       separator = null;

  const AppGroup.cards({
    super.key,
    required this.children,
    Axis direction = Axis.vertical,
    this.gap = 2,
    EdgeInsetsGeometry? padding,
    double outerRadius = 24,
    double innerRadius = 8,
    double pressedRadius = 16,
    double selectedRadius = 24,
    double dividerIndent = 64,
    Color? dividerColor,
    double? maxWidth,
    Widget? header,
    Widget? footer,
  }) : _cards = (
         padding: padding,
         outerRadius: outerRadius,
         innerRadius: innerRadius,
         pressedRadius: pressedRadius,
         selectedRadius: selectedRadius,
         dividerIndent: dividerIndent,
         dividerColor: dividerColor,
         maxWidth: maxWidth,
         header: header,
         footer: footer,
       ),
       _chips = null,
       direction = direction,
       expandItems = direction == Axis.horizontal,
       crossAxisAlignment = direction == Axis.horizontal
           ? CrossAxisAlignment.center
           : CrossAxisAlignment.stretch,
       separator = null;

  final List<Widget> children;
  final Axis direction;
  final double gap;
  final bool expandItems;
  final CrossAxisAlignment crossAxisAlignment;
  final Widget? separator;
  final ({
    String? title,
    bool grouped,
    double runSpacing,
    WrapAlignment alignment,
  })?
  _chips;
  final ({
    EdgeInsetsGeometry? padding,
    double outerRadius,
    double innerRadius,
    double pressedRadius,
    double selectedRadius,
    double dividerIndent,
    Color? dividerColor,
    double? maxWidth,
    Widget? header,
    Widget? footer,
  })?
  _cards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (children.isEmpty) return const SizedBox.shrink();
    if (_cards != null) return _buildCards(context, ref);
    if (_chips != null) return _buildChips(context, ref);
    return _layout(children);
  }

  Widget _layout(List<Widget> items, {Widget? separator}) {
    final gapWidget =
        separator ??
        this.separator ??
        (direction == Axis.horizontal
            ? SizedBox(width: gap)
            : SizedBox(height: gap));
    return Flex(
      direction: direction,
      mainAxisSize: expandItems ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) gapWidget,
          if (expandItems) Expanded(child: item) else item,
        ],
      ],
    );
  }

  Widget _buildCards(BuildContext context, WidgetRef ref) {
    final options = _cards!;
    final style = ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;
    final isHorizontal = direction == Axis.horizontal;
    final group = _layout(
      [
        for (var index = 0; index < children.length; index++)
          AppCardScope(
            style: style,
            direction: direction,
            position: AppCardPosition.at(index, children.length),
            outerRadius: options.outerRadius,
            innerRadius: options.innerRadius,
            pressedRadius: options.pressedRadius,
            selectedRadius: options.selectedRadius,
            child: children[index],
          ),
      ],
      separator: isClassic && !isHorizontal
          ? Divider(
              height: 1,
              indent: options.dividerIndent,
              color:
                  options.dividerColor ??
                  Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withValues(alpha: 0.35),
            )
          : null,
    );
    final content = Padding(
      padding: options.padding ?? AppPageInsets.sides,
      child: options.header != null || options.footer != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (options.header case final header?) ...[
                  header,
                  const SizedBox(height: 8),
                ],
                group,
                if (options.footer case final footer?) ...[
                  const SizedBox(height: 8),
                  footer,
                ],
              ],
            )
          : group,
    );

    final maxWidth = options.maxWidth;
    return maxWidth == null
        ? content
        : Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: content,
            ),
          );
  }

  Widget _buildChips(BuildContext context, WidgetRef ref) {
    final options = _chips!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final wrap = Wrap(
      spacing: gap,
      runSpacing: options.runSpacing,
      alignment: options.alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (options.title case final title?) ...[
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
        ],
        wrap,
      ],
    );
    if (!options.grouped) return content;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(
          ref.watch(settingsStyleProvider).isExpressive ? 20 : 10,
        ),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: content,
    );
  }
}

enum AppCardPosition {
  single,
  first,
  middle,
  last;

  static AppCardPosition at(int index, int count) {
    if (count <= 1) return single;
    if (index == 0) return first;
    if (index == count - 1) return last;
    return middle;
  }
}

extension AppCardPositionRadius on AppCardPosition {
  BorderRadius get expressiveRadius => radiusFor();

  BorderRadius radiusFor({
    double outer = 24.0,
    double inner = 8.0,
    Axis direction = Axis.vertical,
  }) {
    final outerR = Radius.circular(outer);
    final innerR = Radius.circular(inner);
    final (start, end) = switch (this) {
      AppCardPosition.single => (outerR, outerR),
      AppCardPosition.first => (outerR, innerR),
      AppCardPosition.middle => (innerR, innerR),
      AppCardPosition.last => (innerR, outerR),
    };
    return direction == Axis.horizontal
        ? BorderRadius.horizontal(left: start, right: end)
        : BorderRadius.vertical(top: start, bottom: end);
  }
}

class AppCardScope extends InheritedWidget {
  final SettingsStyle style;
  final AppCardPosition position;
  final Axis direction;
  final double outerRadius;
  final double innerRadius;
  final double pressedRadius;
  final double selectedRadius;

  const AppCardScope({
    super.key,
    required this.style,
    required this.position,
    this.direction = Axis.vertical,
    this.outerRadius = 24.0,
    this.innerRadius = 8.0,
    this.pressedRadius = 16.0,
    this.selectedRadius = 24.0,
    required super.child,
  });

  static AppCardScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppCardScope>();

  static BorderRadius radiusOf(
    BuildContext context, {
    bool pressed = false,
    bool selected = false,
  }) {
    final scope = maybeOf(context);
    if (scope?.style == SettingsStyle.classic) {
      return BorderRadius.circular(10.0);
    }
    if (pressed) {
      return BorderRadius.circular(scope?.pressedRadius ?? 16.0);
    }
    if (selected) {
      return BorderRadius.circular(scope?.selectedRadius ?? 24.0);
    }
    return scope?.restingRadius ?? BorderRadius.circular(24);
  }

  BorderRadius get restingRadius => position.radiusFor(
    outer: outerRadius,
    inner: innerRadius,
    direction: direction,
  );

  @override
  bool updateShouldNotify(AppCardScope oldWidget) =>
      style != oldWidget.style ||
      position != oldWidget.position ||
      direction != oldWidget.direction ||
      outerRadius != oldWidget.outerRadius ||
      innerRadius != oldWidget.innerRadius ||
      pressedRadius != oldWidget.pressedRadius ||
      selectedRadius != oldWidget.selectedRadius;
}
