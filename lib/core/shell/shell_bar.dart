import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';

typedef ShellModuleBuilder =
    Widget? Function(
      BuildContext context,
      ShellModule module, {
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
  final ShellModuleBuilder moduleBuilder;
  final WidgetBuilder? dockedMaterialNavBuilder;
  final bool isHighlighted;

  const ShellBar({
    super.key,
    required this.config,
    required this.effectiveEdge,
    required this.shellTheme,
    required this.layoutMode,
    required this.hugCurveRadius,
    required this.moduleBuilder,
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
    if (!config.enabled || config.modules.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_isDocked &&
        dockedMaterialNavBuilder != null &&
        config.has(ShellModule.destinations) &&
        !config.modules.any((m) => m.isBreak) &&
        config.modules.length <= 2) {
      return dockedMaterialNavBuilder!(context);
    }

    return effectiveEdge.isVertical
        ? _buildVerticalBar(context)
        : _buildHorizontalBar(context);
  }

  /// Splits [config.modules] into stacks (separated by [ShellModule.stackBreak]),
  /// where each stack is a list of widget groups separated by `null` ([ShellModule.spacer]).
  List<List<List<({ShellModule module, Widget widget})>?>> _buildStacks(
    BuildContext context, {
    required bool vertical,
    required int maxInlineActions,
    required bool hideGreeting,
  }) {
    final legacySpacerAsStack =
        !config.has(ShellModule.stackBreak) &&
        config.stackMode == ShellStackMode.stack;

    final stacks = <List<List<({ShellModule module, Widget widget})>?>>[];
    var segments = <List<({ShellModule module, Widget widget})>?>[];
    var current = <({ShellModule module, Widget widget})>[];

    void flushGroup() {
      if (current.isNotEmpty) {
        segments.add(current);
        current = <({ShellModule module, Widget widget})>[];
      }
    }

    void flushStack() {
      flushGroup();
      if (segments.any((s) => s != null && s.isNotEmpty)) {
        stacks.add(segments);
      }
      segments = <List<({ShellModule module, Widget widget})>?>[];
    }

    for (final m in config.modules) {
      if (m == ShellModule.stackBreak ||
          (legacySpacerAsStack && m == ShellModule.spacer)) {
        flushStack();
        continue;
      }
      if (m == ShellModule.spacer) {
        flushGroup();
        segments.add(null);
        continue;
      }
      final w = moduleBuilder(
        context,
        m,
        vertical: vertical,
        maxInlineActions: maxInlineActions,
        hideGreeting: hideGreeting,
      );
      if (w != null) current.add((module: m, widget: w));
    }
    flushStack();
    return stacks;
  }

  static bool _isAdjacentNav(ShellModule a, ShellModule b) =>
      (a == ShellModule.destinations && b == ShellModule.downloads) ||
      (a == ShellModule.downloads && b == ShellModule.destinations);

  ShellIsland _buildIsland(
    List<({ShellModule module, Widget widget})> items, {
    required bool vertical,
    bool scrollable = false,
    ShellLayoutMode? overrideMode,
  }) {
    final defaultGap = vertical ? 8.0 : 10.0;
    final content = vertical
        ? SizedBox(
            width: config.thickness + 4,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0 &&
                      !_isAdjacentNav(items[i - 1].module, items[i].module))
                    SizedBox(height: defaultGap),
                  items[i].widget,
                ],
              ],
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0 &&
                    !_isAdjacentNav(items[i - 1].module, items[i].module))
                  SizedBox(width: defaultGap),
                items[i].widget,
              ],
            ],
          );

    return ShellIsland(
      theme: shellTheme,
      layoutMode: overrideMode ?? layoutMode,
      edge: effectiveEdge,
      hugCurveRadius: hugCurveRadius,
      minHeight: config.thickness,
      padding: EdgeInsets.all(vertical ? 6 : 5),
      child: scrollable
          ? ClipRRect(
              borderRadius: BorderRadius.circular(shellTheme.innerRadius),
              child: SingleChildScrollView(
                scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: content,
              ),
            )
          : content,
    );
  }

  Widget _wrapVertical(Widget content, {bool padDocked = false}) {
    if (_isDocked) {
      return Container(
        width: config.thickness + 16,
        color: shellTheme.barColor,
        padding: padDocked
            ? const EdgeInsets.symmetric(vertical: 12)
            : EdgeInsets.zero,
        child: content,
      );
    }
    if (_isHug) return Center(widthFactor: 1.0, child: content);
    return SafeArea(
      left: effectiveEdge == ShellEdge.left,
      right: effectiveEdge == ShellEdge.right,
      child: Padding(
        padding: EdgeInsets.all(shellTheme.floatingEdgeMargin),
        child: content,
      ),
    );
  }

  Widget _wrapHorizontal(Widget content) {
    if (_isDocked) {
      return shellTheme.wrapBlur(
        radius: BorderRadius.zero,
        child: Container(
          color: shellTheme.barColor,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: content,
        ),
      );
    }
    if (_isHug) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: content,
      );
    }
    return SafeArea(
      top: effectiveEdge == ShellEdge.top,
      bottom: effectiveEdge == ShellEdge.bottom,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: shellTheme.floatingEdgeMargin + 2,
          vertical: shellTheme.floatingEdgeMargin,
        ),
        child: content,
      ),
    );
  }

  Widget _buildVerticalColumn(
    List<List<({ShellModule module, Widget widget})>?> segments, {
    ShellLayoutMode? overrideMode,
  }) {
    final groups = segments
        .whereType<List<({ShellModule module, Widget widget})>>()
        .toList();
    final hasSpacer = segments.contains(null);

    if (!hasSpacer || groups.length == 1) {
      final island = SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: _buildIsland(
          groups.first,
          vertical: true,
          overrideMode: overrideMode,
        ),
      );
      if (_isDocked || _isHug) {
        return _isDocked ? Center(child: island) : island;
      }
      final isLeft = effectiveEdge == ShellEdge.left;
      final align = switch (config.alignment) {
        ShellBarAlignment.start =>
          isLeft ? Alignment.topLeft : Alignment.topRight,
        ShellBarAlignment.end =>
          isLeft ? Alignment.bottomLeft : Alignment.bottomRight,
        ShellBarAlignment.center || ShellBarAlignment.spaceBetween =>
          isLeft ? Alignment.centerLeft : Alignment.centerRight,
      };
      return Align(alignment: align, child: island);
    }

    final useFlexSpacers = config.alignment == ShellBarAlignment.spaceBetween;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              mainAxisAlignment: _mainAlignment(config.alignment),
              children: useFlexSpacers
                  ? [
                      for (final seg in segments)
                        if (seg == null)
                          const Spacer()
                        else
                          _buildIsland(
                            seg,
                            vertical: true,
                            overrideMode: overrideMode,
                          ),
                    ]
                  : [
                      for (var i = 0; i < groups.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _buildIsland(
                          groups[i],
                          vertical: true,
                          overrideMode: overrideMode,
                        ),
                      ],
                    ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalBar(BuildContext context) {
    final stacks = _buildStacks(
      context,
      vertical: true,
      maxInlineActions: 0,
      hideGreeting: true,
    );
    if (stacks.isEmpty) return const SizedBox.shrink();

    if (stacks.length == 1) {
      final hasSpacer = stacks.first.contains(null);
      return _wrapVertical(
        _buildVerticalColumn(stacks.first),
        padDocked: hasSpacer,
      );
    }

    final ordered = effectiveEdge == ShellEdge.right
        ? stacks.reversed.toList()
        : stacks;
    return _wrapVertical(
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: _crossAlignment(config.alignment),
        children: [
          for (var i = 0; i < ordered.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _buildVerticalColumn(
              ordered[i],
              overrideMode: (_isHug && i > 0) ? ShellLayoutMode.floating : null,
            ),
          ],
        ],
      ),
      padDocked: true,
    );
  }

  Widget _buildHorizontalRow(
    BuildContext context, {
    required int stackIndex,
    required double availWidth,
    ShellLayoutMode? overrideMode,
  }) {
    final hasActions = config.has(ShellModule.actions);
    final hasGreeting = config.has(ShellModule.greeting);

    final variants = <({int maxInlineActions, bool hideGreeting})>[
      (maxInlineActions: 99, hideGreeting: false),
      if (hasActions) (maxInlineActions: 1, hideGreeting: false),
      if (hasActions || hasGreeting) (maxInlineActions: 0, hideGreeting: true),
    ];

    Widget buildVariant(
      ({int maxInlineActions, bool hideGreeting}) v, {
      required bool forceMerged,
    }) {
      final stacks = _buildStacks(
        context,
        vertical: false,
        maxInlineActions: v.maxInlineActions,
        hideGreeting: v.hideGreeting,
      );
      if (stackIndex >= stacks.length) return const SizedBox.shrink();
      final segments = stacks[stackIndex];
      final groups = segments
          .whereType<List<({ShellModule module, Widget widget})>>()
          .toList();
      final hasSpacer = segments.contains(null);

      Widget buildMergedIsland() {
        final merged = _buildIsland(
          [for (final g in groups) ...g],
          vertical: false,
          scrollable: true,
          overrideMode: overrideMode,
        );
        if (_isHug && overrideMode == null) {
          return Align(
            alignment: switch (config.alignment) {
              ShellBarAlignment.start => Alignment.topLeft,
              ShellBarAlignment.end => Alignment.topRight,
              ShellBarAlignment.center ||
              ShellBarAlignment.spaceBetween => Alignment.topCenter,
            },
            child: merged,
          );
        }
        final hAlign = switch (config.alignment) {
          ShellBarAlignment.start => Alignment.centerLeft,
          ShellBarAlignment.end => Alignment.centerRight,
          ShellBarAlignment.center ||
          ShellBarAlignment.spaceBetween => Alignment.center,
        };
        return Align(alignment: hAlign, heightFactor: 1.0, child: merged);
      }

      if (forceMerged || !hasSpacer || groups.length <= 1) {
        return buildMergedIsland();
      }

      return Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: _mainAlignment(config.alignment),
        crossAxisAlignment: (_isHug && overrideMode == null)
            ? (effectiveEdge == ShellEdge.top
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end)
            : CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            _buildIsland(
              groups[i],
              vertical: false,
              overrideMode: overrideMode,
            ),
          ],
        ],
      );
    }

    final baseStacks = _buildStacks(
      context,
      vertical: false,
      maxInlineActions: 99,
      hideGreeting: false,
    );
    if (stackIndex >= baseStacks.length) return const SizedBox.shrink();
    final baseSegments = baseStacks[stackIndex];
    final baseHasMultiIsland =
        baseSegments.contains(null) &&
        baseSegments
                .whereType<List<({ShellModule module, Widget widget})>>()
                .length >
            1;

    if (variants.length == 1 && !baseHasMultiIsland) {
      return buildVariant(variants.first, forceMerged: true);
    }

    final candidates = <Widget>[
      for (final v in variants) buildVariant(v, forceMerged: false),
      if (baseHasMultiIsland) buildVariant(variants.last, forceMerged: true),
    ];

    return _FitFirst(
      maxWidth: availWidth,
      expandCandidate: baseHasMultiIsland,
      children: candidates,
    );
  }

  Widget _buildHorizontalBar(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final stacks = _buildStacks(
          context,
          vertical: false,
          maxInlineActions: 99,
          hideGreeting: false,
        );
        if (stacks.isEmpty) return const SizedBox.shrink();

        final availWidth = (w - (_isHug ? 20.0 : 24.0)).clamp(
          0.0,
          double.infinity,
        );

        if (stacks.length == 1) {
          return _wrapHorizontal(
            _buildHorizontalRow(context, stackIndex: 0, availWidth: availWidth),
          );
        }

        final indices = [for (var i = 0; i < stacks.length; i++) i];
        final ordered = effectiveEdge == ShellEdge.bottom
            ? indices.reversed.toList()
            : indices;

        return _wrapHorizontal(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < ordered.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _buildStackedRow(
                  context,
                  stackIndex: ordered[i],
                  availWidth: availWidth,
                  isAccessory:
                      !_isDocked &&
                      ((effectiveEdge == ShellEdge.bottom &&
                              i < ordered.length - 1) ||
                          (effectiveEdge == ShellEdge.top && i > 0)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStackedRow(
    BuildContext context, {
    required int stackIndex,
    required double availWidth,
    required bool isAccessory,
  }) {
    final row = _buildHorizontalRow(
      context,
      stackIndex: stackIndex,
      availWidth: availWidth,
      overrideMode: (_isHug && isAccessory) ? ShellLayoutMode.floating : null,
    );
    if (!isAccessory) return row;
    return Transform.scale(
      scale: 0.8,
      alignment: effectiveEdge == ShellEdge.bottom
          ? Alignment.bottomCenter
          : Alignment.topCenter,
      child: row,
    );
  }

  MainAxisAlignment _mainAlignment(ShellBarAlignment a) => switch (a) {
    ShellBarAlignment.start => MainAxisAlignment.start,
    ShellBarAlignment.center => MainAxisAlignment.center,
    ShellBarAlignment.end => MainAxisAlignment.end,
    ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
  };

  CrossAxisAlignment _crossAlignment(ShellBarAlignment a) => switch (a) {
    ShellBarAlignment.start => CrossAxisAlignment.start,
    ShellBarAlignment.center ||
    ShellBarAlignment.spaceBetween => CrossAxisAlignment.center,
    ShellBarAlignment.end => CrossAxisAlignment.end,
  };
}

/// Renders the first child in [children] whose natural width fits within
/// [maxWidth], falling back to the last child if none fit.
class _FitFirst extends MultiChildRenderObjectWidget {
  final double maxWidth;
  final bool expandCandidate;

  const _FitFirst({
    required this.maxWidth,
    required this.expandCandidate,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitFirst(maxWidth, expandCandidate);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderFitFirst renderObject,
  ) {
    renderObject
      ..maxWidth = maxWidth
      ..expandCandidate = expandCandidate;
  }
}

class _FitFirstParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFitFirst extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FitFirstParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FitFirstParentData> {
  double _maxWidth;
  bool _expandCandidate;
  RenderBox? _activeChild;

  _RenderFitFirst(this._maxWidth, this._expandCandidate);

  set maxWidth(double value) {
    if (_maxWidth == value) return;
    _maxWidth = value;
    markNeedsLayout();
  }

  set expandCandidate(bool value) {
    if (_expandCandidate == value) return;
    _expandCandidate = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FitFirstParentData) {
      child.parentData = _FitFirstParentData();
    }
  }

  @override
  void performLayout() {
    var child = firstChild;
    var index = 0;
    final count = childCount;

    while (child != null) {
      final isLast = index == count - 1;
      if (isLast) {
        child.layout(constraints, parentUsesSize: true);
        _activeChild = child;
        size = constraints.constrain(child.size);
        return;
      }

      child.layout(
        BoxConstraints(minHeight: 0, maxHeight: constraints.maxHeight),
        parentUsesSize: true,
      );

      if (child.size.width <= _maxWidth + 0.5) {
        if (_expandCandidate) {
          child.layout(
            BoxConstraints(
              minWidth: _maxWidth,
              maxWidth: _maxWidth,
              maxHeight: constraints.maxHeight,
            ),
            parentUsesSize: true,
          );
        }
        _activeChild = child;
        size = constraints.constrain(child.size);
        return;
      }

      child = (child.parentData as _FitFirstParentData).nextSibling;
      index++;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_activeChild != null) {
      context.paintChild(_activeChild!, offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return _activeChild?.hitTest(result, position: position) ?? false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_activeChild != null) visitor(_activeChild!);
  }
}
