import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/nav_bar_destinations.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_modules.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/widgets/svg_icon.dart';

class ShellBar extends ConsumerWidget {
  final ShellBarConfig config;
  final ShellEdge effectiveEdge;
  final ShellTheme shellTheme;
  final ShellPrefs shellPrefs;
  final int activeIndex;
  final ValueChanged<int> onDestinationTap;
  final bool previewMode;
  final bool isHighlighted;

  const ShellBar({
    super.key,
    required this.config,
    required this.effectiveEdge,
    required this.shellTheme,
    required this.shellPrefs,
    required this.activeIndex,
    required this.onDestinationTap,
    this.previewMode = false,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = _buildBar(context, ref);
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

  Widget _buildBar(BuildContext context, WidgetRef ref) {
    if (!config.enabled || config.modules.isEmpty) {
      return const SizedBox.shrink();
    }

    final cs = Theme.of(context).colorScheme;
    final layoutMode = shellPrefs.layoutMode;
    final isDocked = layoutMode == ShellLayoutMode.docked;
    final isHug = layoutMode == ShellLayoutMode.hug;

    // Docked Material NavigationBar / NavigationRail shortcut
    if (isDocked &&
        config.has(ShellModule.destinations) &&
        !config.has(ShellModule.spacer) &&
        config.modules.length <= 2) {
      return _buildDockedMaterialNav(context, ref, cs);
    }

    if (effectiveEdge.isVertical) {
      return _buildVerticalBar(context, ref, cs, layoutMode, isDocked, isHug);
    }
    return _buildHorizontalBar(context, ref, cs, layoutMode, isDocked, isHug);
  }

  Widget _buildDockedMaterialNav(
    BuildContext context,
    WidgetRef ref,
    ColorScheme cs,
  ) {
    final destinations = navBarDestinations(context);
    final activeDownloads = activeDownloadsCount(ref);
    final indicatorColor = shellTheme.activeBg == Colors.transparent
        ? Colors.transparent
        : shellTheme.activeBg;

    if (effectiveEdge.isHorizontal) {
      return shellTheme.wrapBlur(
        radius: BorderRadius.zero,
        child: NavigationBar(
          height: (config.thickness + 16).clamp(52.0, 84.0),
          selectedIndex: activeIndex,
          onDestinationSelected: onDestinationTap,
          backgroundColor: shellTheme.barColor,
          indicatorColor: indicatorColor,
          elevation: 0,
          destinations: [
            for (var i = 0; i < destinations.length; i++)
              NavigationDestination(
                icon: Icon(destinations[i].icon, color: shellTheme.inactiveFg),
                selectedIcon: Icon(
                  destinations[i].icon,
                  color: shellTheme.activeFg,
                ),
                label: destinations[i].label,
              ),
            if (config.has(ShellModule.downloads))
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeDownloads > 0,
                  label: Text('$activeDownloads'),
                  child: Icon(
                    Icons.download_outlined,
                    color: shellTheme.inactiveFg,
                  ),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeDownloads > 0,
                  label: Text('$activeDownloads'),
                  child: Icon(
                    Icons.download_rounded,
                    color: shellTheme.activeFg,
                  ),
                ),
                label: context.l10n.navDownloads,
              ),
          ],
        ),
      );
    }

    return shellTheme.wrapBlur(
      radius: BorderRadius.zero,
      child: NavigationRail(
        selectedIndex: activeIndex,
        onDestinationSelected: onDestinationTap,
        backgroundColor: shellTheme.barColor,
        indicatorColor: indicatorColor,
        groupAlignment: 0.0,
        labelType: NavigationRailLabelType.all,
        minWidth: config.thickness + 16,
        leading: config.has(ShellModule.logo)
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SvgIcon(shellLogoSvg, size: 24, color: cs.primary),
              )
            : null,
        trailing: config.has(ShellModule.actions)
            ? Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ShellActionsMenuButton(
                      color: shellTheme.inactiveFg,
                      previewMode: previewMode,
                    ),
                  ),
                ),
              )
            : null,
        destinations: [
          for (var i = 0; i < destinations.length; i++)
            NavigationRailDestination(
              icon: Icon(
                destinations[i].icon,
                size: shellTheme.iconSize,
                color: shellTheme.inactiveFg,
              ),
              selectedIcon: Icon(
                destinations[i].icon,
                size: shellTheme.iconSize,
                color: shellTheme.activeFg,
              ),
              label: Text(destinations[i].label),
            ),
          if (config.has(ShellModule.downloads))
            NavigationRailDestination(
              icon: Badge(
                isLabelVisible: activeDownloads > 0,
                label: Text('$activeDownloads'),
                child: Icon(
                  Icons.download_outlined,
                  size: shellTheme.iconSize,
                  color: shellTheme.inactiveFg,
                ),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeDownloads > 0,
                label: Text('$activeDownloads'),
                child: Icon(
                  Icons.download_rounded,
                  size: shellTheme.iconSize,
                  color: shellTheme.activeFg,
                ),
              ),
              label: Text(context.l10n.navDownloads),
            ),
        ],
      ),
    );
  }

  ShellTheme get _effectiveTheme {
    final vPad = ((config.thickness - 30) / 2).clamp(4.0, 16.0);
    return ShellTheme(
      barColor: shellTheme.barColor,
      blurSigma: shellTheme.blurSigma,
      activeBg: shellTheme.activeBg,
      activeFg: shellTheme.activeFg,
      inactiveFg: shellTheme.inactiveFg,
      outerRadius: shellTheme.outerRadius,
      innerRadius: shellTheme.innerRadius,
      shadow: shellTheme.shadow,
      useNavigationRail: shellTheme.useNavigationRail,
      compactSideRail: shellTheme.compactSideRail,
      showDotIndicator: shellTheme.showDotIndicator,
      sideRailWidth: config.thickness + 16,
      iconSize: shellTheme.iconSize,
      horizontalItemVPadding: vPad,
      horizontalNavBarHeight: config.thickness + 16,
      floatingEdgeMargin: shellTheme.floatingEdgeMargin,
    );
  }

  Widget? _renderModule(
    BuildContext context,
    WidgetRef ref,
    ColorScheme cs,
    ShellModule module, {
    required bool vertical,
    required int maxInlineActions,
    required bool hideGreeting,
  }) {
    final effectiveTheme = _effectiveTheme;
    switch (module) {
      case ShellModule.logo:
        return SvgIcon(shellLogoSvg, size: 22, color: cs.primary);
      case ShellModule.profile:
        return ShellProfileModule(
          style: shellPrefs.style,
          previewMode: previewMode,
        );
      case ShellModule.greeting:
        if (vertical || hideGreeting) return null;
        return const ShellGreetingModule();
      case ShellModule.destinations:
        return ShellDestinationsModule(
          shellTheme: effectiveTheme,
          activeIndex: activeIndex,
          onDestinationTap: onDestinationTap,
          vertical: vertical,
          previewMode: previewMode,
        );
      case ShellModule.downloads:
        return ShellDownloadsModule(
          shellTheme: effectiveTheme,
          activeIndex: activeIndex,
          onDestinationTap: onDestinationTap,
          vertical: vertical,
        );
      case ShellModule.selectables:
        final selectables = ref
            .watch(navBarProvider)
            .selectablesForBranch(activeIndex);
        if (!previewMode &&
            (selectables == null || selectables.items.isEmpty)) {
          return null;
        }
        return ShellSelectablesModule(
          shellTheme: effectiveTheme,
          activeIndex: activeIndex,
          vertical: vertical,
          previewMode: previewMode,
        );
      case ShellModule.actions:
        return ShellActionsModule(
          shellTheme: effectiveTheme,
          maxInlineActions: maxInlineActions,
          previewMode: previewMode,
        );
      case ShellModule.spacer:
        return null;
    }
  }

  /// Splits [config.modules] into widget groups separated by `null` (spacer).
  List<List<Widget>?> _buildSegments(
    BuildContext context,
    WidgetRef ref,
    ColorScheme cs, {
    required bool vertical,
    required int maxInlineActions,
    required bool hideGreeting,
  }) {
    final segments = <List<Widget>?>[];
    var current = <Widget>[];
    for (final m in config.modules) {
      if (m == ShellModule.spacer) {
        if (current.isNotEmpty) {
          segments.add(current);
          current = <Widget>[];
        }
        segments.add(null);
        continue;
      }
      final w = _renderModule(
        context,
        ref,
        cs,
        m,
        vertical: vertical,
        maxInlineActions: maxInlineActions,
        hideGreeting: hideGreeting,
      );
      if (w != null) current.add(w);
    }
    if (current.isNotEmpty) segments.add(current);
    return segments;
  }

  ShellIsland _buildIsland(
    List<Widget> items, {
    required ShellLayoutMode layoutMode,
    required bool vertical,
    bool scrollable = false,
  }) {
    final gap = vertical ? 8.0 : 10.0;
    final content = vertical
        ? SizedBox(
            width: config.thickness + 4,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) SizedBox(height: gap),
                  items[i],
                ],
              ],
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                items[i],
              ],
            ],
          );

    return ShellIsland(
      theme: shellTheme,
      layoutMode: layoutMode,
      edge: effectiveEdge,
      hugCurveRadius: shellPrefs.hugCurveRadius,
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

  Widget _buildVerticalBar(
    BuildContext context,
    WidgetRef ref,
    ColorScheme cs,
    ShellLayoutMode layoutMode,
    bool isDocked,
    bool isHug,
  ) {
    final segments = _buildSegments(
      context,
      ref,
      cs,
      vertical: true,
      maxInlineActions: 0,
      hideGreeting: true,
    );
    final groups = segments.whereType<List<Widget>>().toList();
    if (groups.isEmpty) return const SizedBox.shrink();
    final hasSpacer = segments.contains(null);

    Widget wrapVertical(Widget content, {bool padDocked = false}) {
      if (isDocked) {
        return Container(
          width: config.thickness + 16,
          color: shellTheme.barColor,
          padding: padDocked
              ? const EdgeInsets.symmetric(vertical: 12)
              : EdgeInsets.zero,
          child: content,
        );
      }
      if (isHug) {
        return Center(widthFactor: 1.0, child: content);
      }
      return SafeArea(
        left: effectiveEdge == ShellEdge.left,
        right: effectiveEdge == ShellEdge.right,
        child: Padding(
          padding: EdgeInsets.all(shellTheme.floatingEdgeMargin),
          child: content,
        ),
      );
    }

    if (!hasSpacer) {
      final island = SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: _buildIsland(
          groups.first,
          layoutMode: layoutMode,
          vertical: true,
        ),
      );
      if (isDocked || isHug) {
        return wrapVertical(isDocked ? Center(child: island) : island);
      }
      final isLeft = effectiveEdge == ShellEdge.left;
      final singleAlign = switch (config.alignment) {
        ShellBarAlignment.start =>
          isLeft ? Alignment.topLeft : Alignment.topRight,
        ShellBarAlignment.end =>
          isLeft ? Alignment.bottomLeft : Alignment.bottomRight,
        ShellBarAlignment.center || ShellBarAlignment.spaceBetween =>
          isLeft ? Alignment.centerLeft : Alignment.centerRight,
      };
      return wrapVertical(Align(alignment: singleAlign, child: island));
    }

    final useFlexSpacers = config.alignment == ShellBarAlignment.spaceBetween;
    final content = LayoutBuilder(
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
                            layoutMode: layoutMode,
                            vertical: true,
                          ),
                    ]
                  : [
                      for (var i = 0; i < groups.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _buildIsland(
                          groups[i],
                          layoutMode: layoutMode,
                          vertical: true,
                        ),
                      ],
                    ],
            ),
          ),
        ),
      ),
    );
    return wrapVertical(content, padDocked: true);
  }

  Widget _buildHorizontalBar(
    BuildContext context,
    WidgetRef ref,
    ColorScheme cs,
    ShellLayoutMode layoutMode,
    bool isDocked,
    bool isHug,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final maxInlineActions = w >= 600 ? 4 : (w >= 400 ? 2 : 0);
        final hasDenseModule =
            config.has(ShellModule.selectables) ||
            config.has(ShellModule.destinations);
        final hideGreeting = w < 380 || (hasDenseModule && w < 520);

        final segments = _buildSegments(
          context,
          ref,
          cs,
          vertical: false,
          maxInlineActions: maxInlineActions,
          hideGreeting: hideGreeting,
        );
        final groups = segments.whereType<List<Widget>>().toList();
        if (groups.isEmpty) return const SizedBox.shrink();
        final hasSpacer = segments.contains(null);

        Widget wrapHorizontal(Widget content) {
          if (isDocked) {
            return shellTheme.wrapBlur(
              radius: BorderRadius.zero,
              child: Container(
                color: shellTheme.barColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: content,
              ),
            );
          }
          if (isHug) {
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

        // Explicit stacked multi-island mode
        if (!isDocked &&
            hasSpacer &&
            groups.length > 1 &&
            config.stackMode == ShellStackMode.stack) {
          final ordered = effectiveEdge == ShellEdge.bottom
              ? groups.reversed.toList()
              : groups;
          return wrapHorizontal(
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < ordered.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Builder(
                    builder: (_) {
                      final isStackedAccessory =
                          (effectiveEdge == ShellEdge.bottom &&
                              i < ordered.length - 1) ||
                          (effectiveEdge == ShellEdge.top && i > 0);
                      final island = _buildIsland(
                        ordered[i],
                        layoutMode: (isHug && isStackedAccessory)
                            ? ShellLayoutMode.floating
                            : layoutMode,
                        vertical: false,
                        scrollable: true,
                      );
                      if (!isStackedAccessory) return island;
                      return Transform.scale(
                        scale: 0.8,
                        alignment: effectiveEdge == ShellEdge.bottom
                            ? Alignment.bottomCenter
                            : Alignment.topCenter,
                        child: island,
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        }

        Widget buildMergedIsland() {
          final merged = _buildIsland(
            [for (final g in groups) ...g],
            layoutMode: layoutMode,
            vertical: false,
            scrollable: true,
          );
          if (isHug) {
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
            ShellBarAlignment.center || ShellBarAlignment.spaceBetween =>
              isDocked ? Alignment.centerLeft : Alignment.center,
          };
          return Align(alignment: hAlign, heightFactor: 1.0, child: merged);
        }

        // Single island when there are no spacers or only one non-empty group
        if (!hasSpacer || groups.length <= 1) {
          return wrapHorizontal(buildMergedIsland());
        }

        // Multi-island row that cleanly merges into a single island on overflow
        final availWidth = (w - (isHug ? 20.0 : 24.0)).clamp(
          0.0,
          double.infinity,
        );

        final multiIslandRow = Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: _mainAlignment(config.alignment),
          crossAxisAlignment: isHug
              ? (effectiveEdge == ShellEdge.top
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end)
              : CrossAxisAlignment.center,
          children: [
            for (var i = 0; i < groups.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              _buildIsland(groups[i], layoutMode: layoutMode, vertical: false),
            ],
          ],
        );

        return wrapHorizontal(
          _FitOrMerge(
            maxWidth: availWidth,
            unmerged: multiIslandRow,
            merged: buildMergedIsland(),
          ),
        );
      },
    );
  }

  MainAxisAlignment _mainAlignment(ShellBarAlignment a) => switch (a) {
    ShellBarAlignment.start => MainAxisAlignment.start,
    ShellBarAlignment.center => MainAxisAlignment.center,
    ShellBarAlignment.end => MainAxisAlignment.end,
    ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
  };
}

/// Renders [unmerged] when its natural width fits within [maxWidth],
/// otherwise switches to [merged] in a single layout pass with zero flash.
class _FitOrMerge extends MultiChildRenderObjectWidget {
  final double maxWidth;

  _FitOrMerge({
    required this.maxWidth,
    required Widget unmerged,
    required Widget merged,
  }) : super(children: [unmerged, merged]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFitOrMerge(maxWidth);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderFitOrMerge renderObject,
  ) {
    renderObject.maxWidth = maxWidth;
  }
}

class _FitOrMergeParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFitOrMerge extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FitOrMergeParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FitOrMergeParentData> {
  double _maxWidth;
  RenderBox? _activeChild;

  _RenderFitOrMerge(this._maxWidth);

  set maxWidth(double value) {
    if (_maxWidth == value) return;
    _maxWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FitOrMergeParentData) {
      child.parentData = _FitOrMergeParentData();
    }
  }

  @override
  void performLayout() {
    final unmerged = firstChild!;
    final merged = (unmerged.parentData as _FitOrMergeParentData).nextSibling!;

    unmerged.layout(
      BoxConstraints(minHeight: 0, maxHeight: constraints.maxHeight),
      parentUsesSize: true,
    );

    if (unmerged.size.width <= _maxWidth + 0.5) {
      unmerged.layout(
        BoxConstraints(
          minWidth: _maxWidth,
          maxWidth: _maxWidth,
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
      _activeChild = unmerged;
      size = constraints.constrain(unmerged.size);
    } else {
      merged.layout(constraints, parentUsesSize: true);
      _activeChild = merged;
      size = constraints.constrain(merged.size);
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
