import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';

typedef ShellItemBuilder =
    Widget? Function(
      BuildContext context,
      ShellItem item, {
      required bool vertical,
      required int maxInlineActions,
      required bool hideGreeting,
    });

class ShellBar extends StatelessWidget {
  final ShellBarConfig config;
  final ShellEdge effectiveEdge;
  final ShellTheme shellTheme;
  final ShellLayoutMode layoutMode;
  final double hugCurveRadius;
  final ShellItemBuilder itemBuilder;
  final WidgetBuilder? dockedMaterialNavBuilder;
  final bool isHighlighted;

  const ShellBar({
    super.key,
    required this.config,
    required this.effectiveEdge,
    required this.shellTheme,
    required this.layoutMode,
    required this.hugCurveRadius,
    required this.itemBuilder,
    this.dockedMaterialNavBuilder,
    this.isHighlighted = false,
  });

  bool get _isDocked => layoutMode == ShellLayoutMode.docked;
  bool get _isHug => layoutMode == ShellLayoutMode.hug;

  @override
  Widget build(BuildContext context) {
    final child = _buildBar(context);
    if (!isHighlighted) return child;
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.primary, width: 2),
      ),
      child: child,
    );
  }

  Widget _buildBar(BuildContext context) {
    if (!config.enabled || config.containers.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_isDocked &&
        dockedMaterialNavBuilder != null &&
        config.has(ShellItem.navGroup) &&
        config.containers.length == 1 &&
        config.containers.first.items.length <= 2) {
      return dockedMaterialNavBuilder!(context);
    }

    return effectiveEdge.isVertical
        ? _buildVerticalBar(context)
        : _buildHorizontalBar(context);
  }

  List<Widget> _buildContainerItems(
    BuildContext context,
    ShellContainer container, {
    required bool vertical,
    required int maxInlineActions,
    required bool hideGreeting,
  }) {
    final gap = container.itemSpacing ?? 8.0;
    final built = <Widget>[];
    for (final item in container.items) {
      final widget = itemBuilder(
        context,
        item,
        vertical: vertical,
        maxInlineActions: maxInlineActions,
        hideGreeting: hideGreeting,
      );
      if (widget != null) {
        if (built.isNotEmpty) {
          built.add(SizedBox(width: vertical ? 0 : gap, height: vertical ? gap : 0));
        }
        built.add(widget);
      }
    }
    return built;
  }

  Widget _wrapIsland(
    BuildContext context,
    ShellContainer container,
    Widget child, {
    required bool vertical,
  }) {
    final resolvedTheme = container.styleOverride != null
        ? ShellTheme.resolve(
            container.styleOverride!,
            Theme.of(context).colorScheme,
            layoutMode: layoutMode,
            screenWidth: MediaQuery.sizeOf(context).width,
            navLabelMode: shellTheme.navLabelMode,
            indicatorStyle: shellTheme.indicatorStyle,
          )
        : shellTheme;

    final island = ShellIsland(
      theme: resolvedTheme,
      layoutMode: layoutMode,
      edge: effectiveEdge,
      hugCurveRadius: hugCurveRadius,
      cornerRadiusOverride: container.cornerRadius,
      minHeight: _isHug ? (config.thickness + 8) : 0.0,
      padding: const EdgeInsets.all(6),
      child: vertical
          ? SizedBox(
              width: (config.thickness - 12).clamp(0.0, double.infinity),
              child: child,
            )
          : child,
    );

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: island,
    );
  }

  Widget _buildHorizontalBar(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final hideGreeting = w < 460;
        final maxInlineActions = w < 400
            ? 0
            : (w < 540 ? 1 : (w < 720 ? 2 : (w < 960 ? 4 : 8)));

        final islands = <Widget>[];
        for (final container in config.containers) {
          final items = _buildContainerItems(
            context,
            container,
            vertical: false,
            maxInlineActions: maxInlineActions,
            hideGreeting: hideGreeting,
          );
          if (items.isEmpty) continue;
          islands.add(
            _wrapIsland(
              context,
              container,
              Row(mainAxisSize: MainAxisSize.min, children: items),
              vertical: false,
            ),
          );
        }

        if (islands.isEmpty) return const SizedBox.shrink();

        final mainAlign = switch (config.alignment) {
          ShellBarAlignment.start => MainAxisAlignment.start,
          ShellBarAlignment.center => MainAxisAlignment.center,
          ShellBarAlignment.end => MainAxisAlignment.end,
          ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
        };

        final availableWidth =
            (w -
                    (_isDocked
                        ? 24
                        : (_isHug ? 0 : shellTheme.floatingEdgeMargin * 2)))
                .clamp(0.0, double.infinity);

        final row = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: availableWidth),
            child: Row(
              mainAxisAlignment: islands.length == 1
                  ? (config.alignment == ShellBarAlignment.spaceBetween
                        ? MainAxisAlignment.center
                        : mainAlign)
                  : mainAlign,
              children: [
                for (var i = 0; i < islands.length; i++) ...[
                  if (i > 0 &&
                      config.alignment != ShellBarAlignment.spaceBetween)
                    const SizedBox(width: 8),
                  islands[i],
                ],
              ],
            ),
          ),
        );

        if (_isDocked) {
          return shellTheme.wrapBlur(
            radius: BorderRadius.zero,
            child: ColoredBox(
              color: shellTheme.barColor,
              child: SafeArea(
                top: effectiveEdge == ShellEdge.top,
                bottom: effectiveEdge == ShellEdge.bottom,
                left: false,
                right: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: row,
                ),
              ),
            ),
          );
        }

        if (_isHug) {
          return SafeArea(
            top: effectiveEdge == ShellEdge.top,
            bottom: effectiveEdge == ShellEdge.bottom,
            left: false,
            right: false,
            child: row,
          );
        }

        final m = shellTheme.floatingEdgeMargin;
        return SafeArea(
          top: effectiveEdge == ShellEdge.top,
          bottom: effectiveEdge == ShellEdge.bottom,
          left: false,
          right: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              m,
              effectiveEdge == ShellEdge.top ? m : 0,
              m,
              effectiveEdge == ShellEdge.bottom ? m : 0,
            ),
            child: row,
          ),
        );
      },
    );
  }

  Widget _buildVerticalBar(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;
        final maxInlineActions = h < 500 ? 1 : (h < 700 ? 2 : 4);

        final islands = <Widget>[];
        for (final container in config.containers) {
          final items = _buildContainerItems(
            context,
            container,
            vertical: true,
            maxInlineActions: maxInlineActions,
            hideGreeting: true,
          );
          if (items.isEmpty) continue;
          islands.add(
            _wrapIsland(
              context,
              container,
              Column(mainAxisSize: MainAxisSize.min, children: items),
              vertical: true,
            ),
          );
        }

        if (islands.isEmpty) return const SizedBox.shrink();

        final mainAlign = switch (config.alignment) {
          ShellBarAlignment.start => MainAxisAlignment.start,
          ShellBarAlignment.center => MainAxisAlignment.center,
          ShellBarAlignment.end => MainAxisAlignment.end,
          ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
        };

        final availableHeight =
            (h -
                    (_isDocked
                        ? 24
                        : (_isHug ? 0 : shellTheme.floatingEdgeMargin * 2)))
                .clamp(0.0, double.infinity);

        final col = SingleChildScrollView(
          scrollDirection: Axis.vertical,
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: availableHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: islands.length == 1
                  ? MainAxisAlignment.center
                  : mainAlign,
              children: [
                for (var i = 0; i < islands.length; i++) ...[
                  if (i > 0 &&
                      config.alignment != ShellBarAlignment.spaceBetween)
                    const SizedBox(height: 8),
                  islands[i],
                ],
              ],
            ),
          ),
        );

        if (_isDocked) {
          return shellTheme.wrapBlur(
            radius: BorderRadius.zero,
            child: ColoredBox(
              color: shellTheme.barColor,
              child: SafeArea(
                top: true,
                bottom: true,
                left: effectiveEdge == ShellEdge.left,
                right: effectiveEdge == ShellEdge.right,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                  child: col,
                ),
              ),
            ),
          );
        }

        if (_isHug) {
          return SafeArea(
            top: true,
            bottom: true,
            left: effectiveEdge == ShellEdge.left,
            right: effectiveEdge == ShellEdge.right,
            child: col,
          );
        }

        final m = shellTheme.floatingEdgeMargin;
        return SafeArea(
          top: true,
          bottom: true,
          left: effectiveEdge == ShellEdge.left,
          right: effectiveEdge == ShellEdge.right,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              effectiveEdge == ShellEdge.left ? m : 0,
              m,
              effectiveEdge == ShellEdge.right ? m : 0,
              m,
            ),
            child: col,
          ),
        );
      },
    );
  }
}
