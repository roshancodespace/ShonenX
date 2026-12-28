import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';

typedef ShellItemBuilder =
    Widget? Function(
      BuildContext context,
      ShellItem item, {
      required bool vertical,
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
  final bool showPreviewGrid;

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
    this.showPreviewGrid = false,
  });

  bool get _isDocked => layoutMode == ShellLayoutMode.docked;
  bool get _isHug => layoutMode == ShellLayoutMode.hug;

  @override
  Widget build(BuildContext context) {
    final child = _buildBar(context);
    if (!isHighlighted && !showPreviewGrid) return child;
    final cs = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BarHighlightPainter(
        color: isHighlighted ? cs.error : cs.primary,
        edge: effectiveEdge,
        dominant: isHighlighted,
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
  }) {
    final gap = container.itemSpacing ?? 8.0 * config.itemScale;
    final built = <Widget>[];
    ShellItem? prevItem;
    for (final item in container.items) {
      var widget = itemBuilder(context, item, vertical: vertical);
      if (widget != null) {
        final isProfileGreetingPair =
            !vertical &&
            prevItem == ShellItem.profile &&
            item == ShellItem.greeting;
        if (built.isNotEmpty && !isProfileGreetingPair) {
          built.add(
            SizedBox(width: vertical ? 0 : gap, height: vertical ? gap : 0),
          );
        }
        final isAdaptive =
            item == ShellItem.actions ||
            (!vertical && item == ShellItem.greeting);
        if (isAdaptive) {
          widget = Flexible(fit: FlexFit.loose, child: widget);
        }
        built.add(widget);
        prevItem = item;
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

    final padding = 6.0 * config.itemScale;
    final island = ShellIsland(
      theme: resolvedTheme,
      layoutMode: layoutMode,
      edge: effectiveEdge,
      hugCurveRadius: hugCurveRadius,
      cornerRadiusOverride: container.cornerRadius,
      minHeight: _isHug ? (config.thickness + 8) : 0.0,
      padding: EdgeInsets.all(padding),
      child: vertical
          ? SizedBox(
              width: (config.thickness - padding * 2).clamp(
                0.0,
                double.infinity,
              ),
              child: child,
            )
          : child,
    );

    return island;
  }

  Widget _buildBarLayout(
    BuildContext context, {
    required bool vertical,
    required double availableExtent,
  }) {
    final lanes = <List<ShellContainer>>[];
    for (final container in config.containers) {
      if (container.breakBefore && lanes.isNotEmpty) {
        lanes.add([container]);
      } else if (lanes.isEmpty) {
        lanes.add([container]);
      } else {
        lanes.last.add(container);
      }
    }

    final builtLanes = <Widget>[];
    for (final lane in lanes) {
      final w = _buildLaneLayout(
        context,
        lane,
        vertical: vertical,
        availableExtent: availableExtent,
      );
      if (w != null) builtLanes.add(w);
    }

    if (builtLanes.isEmpty) return const SizedBox.shrink();
    if (builtLanes.length == 1) return builtLanes.first;

    final reverseEdge =
        effectiveEdge == ShellEdge.bottom || effectiveEdge == ShellEdge.right;

    final spacedLanes = <Widget>[
      for (var i = 0; i < builtLanes.length; i++) ...[
        if (i > 0)
          SizedBox(
            width: vertical ? 6 * config.itemScale : 0,
            height: vertical ? 0 : 6 * config.itemScale,
          ),
        Builder(
          builder: (_) {
            final level = reverseEdge ? (builtLanes.length - 1 - i) : i;
            final laneScale = (1.0 - 0.075 * level).clamp(0.775, 1.0);
            if (laneScale == 1.0 || availableExtent <= 0) {
              return builtLanes[i];
            }

            // Keep the lane's viewport full length while shrinking its depth.
            return SizedBox(
              width: vertical ? null : availableExtent,
              height: vertical ? availableExtent : null,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: vertical ? null : availableExtent / laneScale,
                  height: vertical ? availableExtent / laneScale : null,
                  child: builtLanes[i],
                ),
              ),
            );
          },
        ),
      ],
    ];

    return vertical
        ? Row(mainAxisSize: MainAxisSize.min, children: spacedLanes)
        : Column(mainAxisSize: MainAxisSize.min, children: spacedLanes);
  }

  Widget? _buildLaneLayout(
    BuildContext context,
    List<ShellContainer> laneContainers, {
    required bool vertical,
    required double availableExtent,
  }) {
    final islands = <Widget>[];
    for (final container in laneContainers) {
      final items = _buildContainerItems(
        context,
        container,
        vertical: vertical,
      );
      if (items.isEmpty) continue;
      Widget island = _wrapIsland(
        context,
        container,
        vertical
            ? Column(mainAxisSize: MainAxisSize.min, children: items)
            : Row(mainAxisSize: MainAxisSize.min, children: items),
        vertical: vertical,
      );
      if (!vertical && container.has(ShellItem.greeting)) {
        island = ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: (availableExtent * 0.55).clamp(110.0, 280.0),
          ),
          child: island,
        );
      }
      islands.add(island);
    }

    if (islands.isEmpty) return null;

    final mainAlign = switch (config.alignment) {
      ShellBarAlignment.start => MainAxisAlignment.start,
      ShellBarAlignment.center => MainAxisAlignment.center,
      ShellBarAlignment.end => MainAxisAlignment.end,
      ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
    };

    final spacedChildren = <Widget>[
      for (var i = 0; i < islands.length; i++) ...[
        if (i > 0 && config.alignment != ShellBarAlignment.spaceBetween)
          SizedBox(
            width: vertical ? 0 : 8 * config.itemScale,
            height: vertical ? 8 * config.itemScale : 0,
          ),
        islands[i],
      ],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final extent = vertical
            ? constraints.maxHeight
            : constraints.maxWidth;
        final viewportExtent = extent.isFinite ? extent : availableExtent;

        if (vertical) {
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewportExtent),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: islands.length == 1
                    ? MainAxisAlignment.center
                    : mainAlign,
                children: spacedChildren,
              ),
            ),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: viewportExtent),
            child: _EqualHeightIslandRow(
              mainAxisAlignment: islands.length == 1
                  ? (config.alignment == ShellBarAlignment.spaceBetween
                        ? MainAxisAlignment.center
                        : mainAlign)
                  : mainAlign,
              children: spacedChildren,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHorizontalBar(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        final availableWidth =
            (w -
                    (_isDocked
                        ? 24
                        : (_isHug ? 0 : shellTheme.floatingEdgeMargin * 2)))
                .clamp(0.0, double.infinity);

        final row = _buildBarLayout(
          context,
          vertical: false,
          availableExtent: availableWidth,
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

        final availableHeight =
            (h -
                    (_isDocked
                        ? 24
                        : (_isHug ? 0 : shellTheme.floatingEdgeMargin * 2)))
                .clamp(0.0, double.infinity);

        final col = _buildBarLayout(
          context,
          vertical: true,
          availableExtent: availableHeight,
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

/// Sizes each island at its natural width before matching the row's height.
class _EqualHeightIslandRow extends Row {
  const _EqualHeightIslandRow({
    required super.mainAxisAlignment,
    required super.children,
  }) : super(mainAxisSize: MainAxisSize.min);

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderIslandRow(
    mainAxisAlignment: mainAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
  );
}

class _RenderIslandRow extends RenderFlex {
  _RenderIslandRow({
    required super.mainAxisAlignment,
    required super.textDirection,
  }) : super(direction: Axis.horizontal, mainAxisSize: MainAxisSize.min);

  @override
  void performLayout() {
    super.performLayout();
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child.size.height == size.height) continue;

      final data = child.parentData! as FlexParentData;
      child.layout(
        BoxConstraints.tightFor(width: child.size.width, height: size.height),
        parentUsesSize: true,
      );
      data.offset = Offset(data.offset.dx, 0);
    }
  }
}

class _BarHighlightPainter extends CustomPainter {
  final Color color;
  final ShellEdge edge;
  final bool dominant;

  const _BarHighlightPainter({
    required this.color,
    required this.edge,
    required this.dominant,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final extra = dominant ? 48.0 : 32.0;
    final rect = switch (edge) {
      ShellEdge.top => Rect.fromLTWH(0, 0, size.width, size.height + extra),
      ShellEdge.bottom => Rect.fromLTWH(
        0,
        -extra,
        size.width,
        size.height + extra,
      ),
      ShellEdge.left => Rect.fromLTWH(0, 0, size.width + extra, size.height),
      ShellEdge.right => Rect.fromLTWH(
        -extra,
        0,
        size.width + extra,
        size.height,
      ),
      ShellEdge.auto => Offset.zero & size,
    };
    final (begin, end) = switch (edge) {
      ShellEdge.top => (Alignment.topCenter, Alignment.bottomCenter),
      ShellEdge.bottom => (Alignment.bottomCenter, Alignment.topCenter),
      ShellEdge.left => (Alignment.centerLeft, Alignment.centerRight),
      ShellEdge.right => (Alignment.centerRight, Alignment.centerLeft),
      ShellEdge.auto => (Alignment.topLeft, Alignment.bottomRight),
    };

    final washShader = LinearGradient(
      begin: begin,
      end: end,
      colors: [
        color.withValues(alpha: dominant ? 0.24 : 0.12),
        color.withValues(alpha: 0.0),
      ],
    ).createShader(rect);

    canvas.drawRect(rect, Paint()..shader = washShader);

    final gridShader = LinearGradient(
      begin: begin,
      end: end,
      colors: [
        color.withValues(alpha: dominant ? 0.5 : 0.26),
        color.withValues(alpha: 0.0),
      ],
    ).createShader(rect);

    final gridPaint = Paint()
      ..shader = gridShader
      ..strokeWidth = dominant ? 1.0 : 0.7;

    const step = 8.0;
    for (var x = rect.left + step; x < rect.right; x += step) {
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), gridPaint);
    }
    for (var y = rect.top + step; y < rect.bottom; y += step) {
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarHighlightPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.edge != edge ||
      oldDelegate.dominant != dominant;
}
