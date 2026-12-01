import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/nav_deep_links.dart';
import 'package:shonenx/core/router/nav_startup_tasks.dart';
import 'package:shonenx/core/shell/shell_bar.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/features/tv_mode/presentation/tv_shell.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

final _shellBreakpoints = ResponsiveBreakpoints.defaults.copyWith(
  heightNormal: 750,
  heightCompact: 600,
  heightTight: 500,
);

class AppShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with NavDeepLinkHandling<AppShell> {
  DateTime? _lastBackPressed;
  @override
  void initState() {
    super.initState();
    initNavDeepLinks();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      runNavStartupTasks(ref, isMounted: () => mounted);
      checkPendingDeepLink();
    });
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    checkPendingDeepLink();
  }

  @override
  void dispose() {
    disposeNavDeepLinks();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(uiPrefsProvider.select((p) => p.useNewUi))) {
      return TvShell(navigationShell: widget.navigationShell);
    }

    final index = widget.navigationShell.currentIndex;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (index != 0) {
          widget.navigationShell.goBranch(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPressed == null ||
            now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
          _lastBackPressed = now;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Press back again to exit'),
                duration: Duration(seconds: 2),
              ),
            );
          return;
        }
        SystemNavigator.pop();
      },
      child: ShellFrame(
        activeIndex: index,
        onDestinationTap: (i) =>
            widget.navigationShell.goBranch(i, initialLocation: i == index),
        child: widget.navigationShell,
      ),
    );
  }
}

class ShellFloatingInsets extends InheritedWidget {
  final EdgeInsets insets;

  const ShellFloatingInsets({
    super.key,
    required this.insets,
    required super.child,
  });

  static EdgeInsets of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShellFloatingInsets>()
          ?.insets ??
      EdgeInsets.zero;

  @override
  bool updateShouldNotify(ShellFloatingInsets oldWidget) =>
      insets != oldWidget.insets;
}

class ShellFrame extends ConsumerWidget {
  final int activeIndex;
  final ValueChanged<int> onDestinationTap;
  final Widget child;
  final bool previewMode;
  final int? highlightedBarIndex;

  const ShellFrame({
    super.key,
    required this.activeIndex,
    required this.onDestinationTap,
    required this.child,
    this.previewMode = false,
    this.highlightedBarIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final shellPrefs = ref.watch(shellPrefsProvider);
    final layoutMode = shellPrefs.layoutMode;
    final isDocked = layoutMode == ShellLayoutMode.docked;
    final isHug = layoutMode == ShellLayoutMode.hug;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final shellTheme = ShellTheme.resolve(
      shellPrefs.style,
      cs,
      layoutMode: layoutMode,
      screenWidth: screenWidth,
    );
    final navState = ref.watch(navBarProvider);
    final showSecondary =
        previewMode || shellPrefs.showsSecondaryOn(activeIndex);

    return ResponsiveHandler(
      breakpoints: _shellBreakpoints,
      builder: (context, r) {
        final isDesktop = r.isDesktop || r.isTabletLandscape;

        final secondaryEdge = shellPrefs.secondaryBar.edge;
        var primaryEdge = shellPrefs.primaryBar.edge;
        if (!isDesktop &&
            primaryEdge.isVertical &&
            (!showSecondary || secondaryEdge != ShellEdge.bottom)) {
          primaryEdge = ShellEdge.bottom;
        }

        final activeBars = <ShellEdge, (int index, ShellBarConfig config)>{
          if (shellPrefs.primaryBar.enabled &&
              shellPrefs.primaryBar.modules.isNotEmpty)
            primaryEdge: (0, shellPrefs.primaryBar),
          if (showSecondary && shellPrefs.secondaryBar.modules.isNotEmpty)
            secondaryEdge: (1, shellPrefs.secondaryBar),
        };

        Widget barFor(ShellEdge edge) {
          final entry = activeBars[edge]!;
          return ShellBar(
            config: entry.$2,
            effectiveEdge: edge,
            activeIndex: activeIndex,
            onDestinationTap: onDestinationTap,
            previewMode: previewMode,
            isHighlighted: highlightedBarIndex == entry.$1,
          );
        }

        final hasCustomBar = navState.customBar != null;
        if (hasCustomBar) {
          return AppScaffold(
            extendBody: true,
            body: Stack(
              fit: StackFit.expand,
              children: [
                child,
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: navState.customBar!,
                  ),
                ),
              ],
            ),
          );
        }

        if (isDocked) {
          final hasTop = activeBars.containsKey(ShellEdge.top);
          final hasBottom = activeBars.containsKey(ShellEdge.bottom);
          final hasLeft = activeBars.containsKey(ShellEdge.left);
          final hasRight = activeBars.containsKey(ShellEdge.right);

          final canvasRadius = BorderRadius.only(
            topLeft: Radius.circular(hasTop && hasLeft ? 18 : 0),
            topRight: Radius.circular(hasTop && hasRight ? 18 : 0),
            bottomLeft: Radius.circular(hasBottom && hasLeft ? 18 : 0),
            bottomRight: Radius.circular(hasBottom && hasRight ? 18 : 0),
          );

          return AppScaffold(
            extendBody: false,
            body: ColoredBox(
              color: shellTheme.barColor,
              child: Column(
                children: [
                  if (hasTop) barFor(ShellEdge.top),
                  Expanded(
                    child: Row(
                      children: [
                        if (hasLeft) barFor(ShellEdge.left),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: canvasRadius,
                            child: child,
                          ),
                        ),
                        if (hasRight) barFor(ShellEdge.right),
                      ],
                    ),
                  ),
                  if (hasBottom) barFor(ShellEdge.bottom),
                ],
              ),
            ),
          );
        }

        if (isHug) {
          final hasTop = activeBars.containsKey(ShellEdge.top);
          final hasBottom = activeBars.containsKey(ShellEdge.bottom);
          final hasLeft = activeBars.containsKey(ShellEdge.left);
          final hasRight = activeBars.containsKey(ShellEdge.right);
          final rHug = shellPrefs.hugCurveRadius;

          final topStrip = hasTop ? 6.0 : 0.0;
          final bottomStrip = hasBottom ? 6.0 : 0.0;
          final leftStrip = hasLeft ? 6.0 : 0.0;
          final rightStrip = hasRight ? 6.0 : 0.0;

          final contentTopPad = hasTop ? 64.0 : 0.0;
          final contentBottomPad = hasBottom ? 64.0 : 0.0;
          final contentLeftPad = hasLeft ? shellTheme.sideRailWidth - 6 : 0.0;
          final contentRightPad = hasRight ? shellTheme.sideRailWidth - 6 : 0.0;

          return AppScaffold(
            extendBody: false,
            body: ColoredBox(
              color: shellTheme.barColor,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: topStrip,
                    bottom: bottomStrip,
                    left: leftStrip,
                    right: rightStrip,
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(
                          (hasTop || hasLeft) ? rHug : 0,
                        ),
                        topRight: Radius.circular(
                          (hasTop || hasRight) ? rHug : 0,
                        ),
                        bottomLeft: Radius.circular(
                          (hasBottom || hasLeft) ? rHug : 0,
                        ),
                        bottomRight: Radius.circular(
                          (hasBottom || hasRight) ? rHug : 0,
                        ),
                      ),
                      child: ColoredBox(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: contentTopPad,
                            bottom: contentBottomPad,
                            left: contentLeftPad,
                            right: contentRightPad,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                  if (hasTop)
                    Positioned(
                      top: topStrip,
                      left: leftStrip,
                      right: rightStrip,
                      child: barFor(ShellEdge.top),
                    ),
                  if (hasBottom)
                    Positioned(
                      bottom: bottomStrip,
                      left: leftStrip,
                      right: rightStrip,
                      child: barFor(ShellEdge.bottom),
                    ),
                  if (hasLeft)
                    Positioned(
                      top: topStrip,
                      bottom: bottomStrip,
                      left: leftStrip,
                      child: barFor(ShellEdge.left),
                    ),
                  if (hasRight)
                    Positioned(
                      top: topStrip,
                      bottom: bottomStrip,
                      right: rightStrip,
                      child: barFor(ShellEdge.right),
                    ),
                ],
              ),
            ),
          );
        }

        // Floating mode
        final hasLeft = activeBars.containsKey(ShellEdge.left);
        final hasRight = activeBars.containsKey(ShellEdge.right);
        final railInset =
            shellTheme.sideRailWidth + shellTheme.floatingEdgeMargin + 4.0;

        return AppScaffold(
          extendBody: true,
          body: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: hasLeft ? railInset : 0,
                  right: hasRight ? railInset : 0,
                ),
                child: ShellFloatingInsets(
                  insets: EdgeInsets.only(
                    top: activeBars.containsKey(ShellEdge.top)
                        ? (screenWidth < 600 ? 68.0 : 60.0)
                        : 0.0,
                    bottom: activeBars.containsKey(ShellEdge.bottom)
                        ? (screenWidth < 600 ? 76.0 : 66.0)
                        : 0.0,
                  ),
                  child: child,
                ),
              ),
              if (activeBars.containsKey(ShellEdge.top))
                Positioned(
                  top: 0,
                  left: hasLeft ? railInset : 0,
                  right: hasRight ? railInset : 0,
                  child: barFor(ShellEdge.top),
                ),
              if (activeBars.containsKey(ShellEdge.bottom))
                Positioned(
                  bottom: 0,
                  left: hasLeft ? railInset : 0,
                  right: hasRight ? railInset : 0,
                  child: barFor(ShellEdge.bottom),
                ),
              if (hasLeft)
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  child: barFor(ShellEdge.left),
                ),
              if (hasRight)
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  child: barFor(ShellEdge.right),
                ),
            ],
          ),
        );
      },
    );
  }
}
