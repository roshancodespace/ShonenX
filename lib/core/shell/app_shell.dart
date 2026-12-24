
import 'dart:async';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/nav_deep_links.dart';
import 'package:shonenx/core/router/nav_notifications.dart';
import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/core/router/nav_startup_tasks.dart';
import 'package:shonenx/core/shell/shell_bar.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_modules.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/features/player/presentation/widgets/in_app_pip_host.dart';
import 'package:shonenx/features/tv_mode/presentation/tv_shell.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/core/shell/shell_floating_insets.dart';

export 'package:shonenx/core/shell/shell_floating_insets.dart';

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
  StreamSubscription<String?>? _notificationTaps;

  Future<void> _openNotification(String? payload) async {
    if (!mounted) return;
    try {
      await openNotificationPayload(context, ref, payload);
    } catch (error, stack) {
      AppLogger.w('Notification', 'Could not open notification', error, stack);
    }
  }

  @override
  void initState() {
    super.initState();
    initNavDeepLinks();
    _notificationTaps = NotificationService.instance.tapPayloads.listen(
      _openNotification,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        _openNotification(NotificationService.instance.takePendingTap()),
      );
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
    _notificationTaps?.cancel();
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
              SnackBar(
                content: Text(context.t.shell.pressBackAgainToExit),
                duration: Duration(seconds: 2),
              ),
            );
          return;
        }
        SystemNavigator.pop();
      },
      child: ShellFrame(
        activeIndex: index,
        onDestinationTap: (destination) => widget.navigationShell.goBranch(
          destination,
          initialLocation: destination == index,
        ),
        child: widget.navigationShell,
      ),
    );
  }
}

class ShellBranchPage extends StatelessWidget {
  const ShellBranchPage({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navigation = StatefulNavigationShell.of(context);
    return ShellFrame(
      activeIndex: index,
      onDestinationTap: (destination) => navigation.goBranch(
        destination,
        initialLocation: destination == index,
      ),
      child: child,
    );
  }
}

class ShellFrame extends ConsumerStatefulWidget {
  final int activeIndex;
  final ValueChanged<int> onDestinationTap;
  final Widget child;
  final bool previewMode;
  final int? highlightedBarIndex;
  final ValueChanged<int>? onBarTap;

  const ShellFrame({
    super.key,
    required this.activeIndex,
    required this.onDestinationTap,
    required this.child,
    this.previewMode = false,
    this.highlightedBarIndex,
    this.onBarTap,
  });

  @override
  ConsumerState<ShellFrame> createState() => _ShellFrameState();
}

class _ShellFrameState extends ConsumerState<ShellFrame> {
  double? _measuredTopHeight;
  double? _measuredBottomHeight;
  double? _measuredLeftWidth;
  double? _measuredRightWidth;

  void _updateBarSize(ShellEdge edge, Size size) {
    if (edge == ShellEdge.top) {
      if (_measuredTopHeight == null ||
          (_measuredTopHeight! - size.height).abs() > 0.5) {
        setState(() => _measuredTopHeight = size.height);
      }
    } else if (edge == ShellEdge.bottom) {
      if (_measuredBottomHeight == null ||
          (_measuredBottomHeight! - size.height).abs() > 0.5) {
        setState(() => _measuredBottomHeight = size.height);
      }
    } else if (edge == ShellEdge.left) {
      if (_measuredLeftWidth == null ||
          (_measuredLeftWidth! - size.width).abs() > 0.5) {
        setState(() => _measuredLeftWidth = size.width);
      }
    } else if (edge == ShellEdge.right) {
      if (_measuredRightWidth == null ||
          (_measuredRightWidth! - size.width).abs() > 0.5) {
        setState(() => _measuredRightWidth = size.width);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shellPrefs = ref.watch(shellPrefsProvider);
    final layoutMode = shellPrefs.layoutMode;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final shellTheme = ShellTheme.resolve(
      shellPrefs.style,
      cs,
      layoutMode: layoutMode,
      screenWidth: screenWidth,
      navLabelMode: shellPrefs.navLabelMode,
      indicatorStyle: shellPrefs.indicatorStyle,
    );
    final navState = ref.watch(navBarProvider);
    final showSecondary =
        widget.previewMode || shellPrefs.showsSecondaryOn(widget.activeIndex);

    return ResponsiveHandler(
      breakpoints: _shellBreakpoints,
      builder: (context, r) {
        final isDesktop = r.isDesktop || r.isTabletLandscape;

        final secondaryEdge = shellPrefs.secondaryBar.edge.resolve(
          isDesktop: isDesktop,
          mobileEdge: ShellEdge.top,
          desktopEdge: ShellEdge.top,
        );
        var primaryEdge = shellPrefs.primaryBar.edge.resolve(
          isDesktop: isDesktop,
          mobileEdge: ShellEdge.bottom,
          desktopEdge: ShellEdge.left,
        );
        if (!isDesktop &&
            primaryEdge.isVertical &&
            (!showSecondary || secondaryEdge != ShellEdge.bottom)) {
          primaryEdge = ShellEdge.bottom;
        }
        if (showSecondary && primaryEdge == secondaryEdge) {
          primaryEdge = secondaryEdge == ShellEdge.bottom
              ? ShellEdge.left
              : ShellEdge.bottom;
        }

        final activeBars = <ShellEdge, (int index, ShellBarConfig config)>{
          if (shellPrefs.primaryBar.enabled &&
              shellPrefs.primaryBar.containers.any((c) => c.items.isNotEmpty))
            primaryEdge: (0, shellPrefs.primaryBar),
          if (showSecondary &&
              shellPrefs.secondaryBar.containers.any((c) => c.items.isNotEmpty))
            secondaryEdge: (1, shellPrefs.secondaryBar),
        };

        Widget barFor(ShellEdge edge) {
          final entry = activeBars[edge]!;
          final bar = ShellBar(
            config: entry.$2,
            effectiveEdge: edge,
            shellTheme: shellTheme,
            layoutMode: layoutMode,
            hugCurveRadius: shellPrefs.hugCurveRadius,
            isHighlighted: widget.highlightedBarIndex == entry.$1,
            showPreviewGrid: widget.previewMode,
            itemBuilder: (ctx, item, {required vertical}) =>
                ShonenxShellModules.buildItem(
                  context: ctx,
                  ref: ref,
                  item: item,
                  config: entry.$2,
                  shellTheme: shellTheme,
                  style: shellPrefs.style,
                  activeIndex: widget.activeIndex,
                  onDestinationTap: widget.onDestinationTap,
                  vertical: vertical,
                  previewMode: widget.previewMode,
                  hiddenNavBranches: shellPrefs.hiddenNavBranches,
                  navOrder: shellPrefs.navOrder,
                ),
            dockedMaterialNavBuilder: (ctx) =>
                ShonenxShellModules.buildDockedNav(
                  context: ctx,
                  ref: ref,
                  config: entry.$2,
                  effectiveEdge: edge,
                  shellTheme: shellTheme,
                  activeIndex: widget.activeIndex,
                  onDestinationTap: widget.onDestinationTap,
                  previewMode: widget.previewMode,
                  hiddenNavBranches: shellPrefs.hiddenNavBranches,
                  navOrder: shellPrefs.navOrder,
                ),
          );
          final wrappedBar = widget.onBarTap != null
              ? GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => widget.onBarTap!(entry.$1),
                  child: bar,
                )
              : bar;
          return _BarSizeReporter(
            key: ValueKey(edge),
            onSizeChanged: (size) => _updateBarSize(edge, size),
            child: wrappedBar,
          );
        }

        final customBar = navState.customBar;
        final frame = customBar != null
            ? AppScaffold(
                extendBody: true,
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    widget.child,
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: _BarSizeReporter(
                        onSizeChanged: (size) =>
                            _updateBarSize(ShellEdge.bottom, size),
                        child: SafeArea(child: customBar),
                      ),
                    ),
                  ],
                ),
              )
            : switch (layoutMode) {
                ShellLayoutMode.docked => _buildDocked(
                  shellTheme,
                  activeBars,
                  barFor,
                ),
                ShellLayoutMode.hug => _buildHug(
                  context,
                  shellPrefs,
                  shellTheme,
                  activeBars,
                  barFor,
                ),
                ShellLayoutMode.floating => _buildFloating(
                  screenWidth,
                  shellTheme,
                  activeBars,
                  barFor,
                ),
              };
        if (widget.previewMode) return frame;
        final hugInset = layoutMode == ShellLayoutMode.hug ? 6.0 : 0.0;

        return InAppPipBounds(
          active: TickerMode.of(context),
          insets: customBar != null
              ? EdgeInsets.only(bottom: _measuredBottomHeight ?? 0)
              : EdgeInsets.fromLTRB(
                  activeBars.containsKey(ShellEdge.left)
                      ? (_measuredLeftWidth ?? 0) + hugInset
                      : 0,
                  activeBars.containsKey(ShellEdge.top)
                      ? (_measuredTopHeight ?? 0) + hugInset
                      : 0,
                  activeBars.containsKey(ShellEdge.right)
                      ? (_measuredRightWidth ?? 0) + hugInset
                      : 0,
                  activeBars.containsKey(ShellEdge.bottom)
                      ? (_measuredBottomHeight ?? 0) + hugInset
                      : 0,
                ),
          child: frame,
        );
      },
    );
  }

  Widget _buildDocked(
    ShellTheme shellTheme,
    Map<ShellEdge, (int, ShellBarConfig)> activeBars,
    Widget Function(ShellEdge) barFor,
  ) {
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
      body: Column(
        children: [
          if (hasTop) barFor(ShellEdge.top),
          Expanded(
            child: Row(
              children: [
                if (hasLeft) barFor(ShellEdge.left),
                Expanded(
                  child: ClipRRect(
                    borderRadius: canvasRadius,
                    child: widget.child,
                  ),
                ),
                if (hasRight) barFor(ShellEdge.right),
              ],
            ),
          ),
          if (hasBottom) barFor(ShellEdge.bottom),
        ],
      ),
    );
  }

  Widget _buildHug(
    BuildContext context,
    ShellPrefs shellPrefs,
    ShellTheme shellTheme,
    Map<ShellEdge, (int, ShellBarConfig)> activeBars,
    Widget Function(ShellEdge) barFor,
  ) {
    final hasTop = activeBars.containsKey(ShellEdge.top);
    final hasBottom = activeBars.containsKey(ShellEdge.bottom);
    final hasLeft = activeBars.containsKey(ShellEdge.left);
    final hasRight = activeBars.containsKey(ShellEdge.right);
    final rHug = shellPrefs.hugCurveRadius;

    final topStrip = hasTop ? 6.0 : 0.0;
    final bottomStrip = hasBottom ? 6.0 : 0.0;
    final leftStrip = hasLeft ? 6.0 : 0.0;
    final rightStrip = hasRight ? 6.0 : 0.0;

    final topInset = hasTop ? (_measuredTopHeight ?? 64.0) : 0.0;
    final bottomInset = hasBottom ? (_measuredBottomHeight ?? 64.0) : 0.0;

    final cutoutRadius = BorderRadius.only(
      topLeft: Radius.circular((hasTop || hasLeft) ? rHug : 0),
      topRight: Radius.circular((hasTop || hasRight) ? rHug : 0),
      bottomLeft: Radius.circular((hasBottom || hasLeft) ? rHug : 0),
      bottomRight: Radius.circular((hasBottom || hasRight) ? rHug : 0),
    );
    final frameInsets = EdgeInsets.fromLTRB(
      leftStrip,
      topStrip,
      rightStrip,
      bottomStrip,
    );

    return AppScaffold(
      extendBody: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: topStrip,
            bottom: bottomStrip,
            left: leftStrip,
            right: rightStrip,
            child: ClipRRect(
              borderRadius: cutoutRadius,
              child: Padding(
                padding: EdgeInsets.only(
                  left: hasLeft
                      ? activeBars[ShellEdge.left]!.$2.thickness + 10
                      : 0.0,
                  right: hasRight
                      ? activeBars[ShellEdge.right]!.$2.thickness + 10
                      : 0.0,
                ),
                child: ShellFloatingInsets(
                  insets: EdgeInsets.only(top: topInset, bottom: bottomInset),
                  child: widget.child,
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: CustomPaint(
              painter: _HugFramePainter(
                color: shellTheme.barColor,
                insets: frameInsets,
                borderRadius: cutoutRadius,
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
    );
  }

  Widget _buildFloating(
    double screenWidth,
    ShellTheme shellTheme,
    Map<ShellEdge, (int, ShellBarConfig)> activeBars,
    Widget Function(ShellEdge) barFor,
  ) {
    final hasTop = activeBars.containsKey(ShellEdge.top);
    final hasBottom = activeBars.containsKey(ShellEdge.bottom);
    final hasLeft = activeBars.containsKey(ShellEdge.left);
    final hasRight = activeBars.containsKey(ShellEdge.right);
    final leftInset = hasLeft
        ? (_measuredLeftWidth ??
              (activeBars[ShellEdge.left]!.$2.thickness +
                  shellTheme.floatingEdgeMargin +
                  8.0))
        : 0.0;
    final rightInset = hasRight
        ? (_measuredRightWidth ??
              (activeBars[ShellEdge.right]!.$2.thickness +
                  shellTheme.floatingEdgeMargin +
                  8.0))
        : 0.0;

    final topInset = hasTop
        ? (_measuredTopHeight ?? (screenWidth < 600 ? 68.0 : 60.0))
        : 0.0;
    final bottomInset = hasBottom
        ? (_measuredBottomHeight ?? (screenWidth < 600 ? 76.0 : 66.0))
        : 0.0;

    final content = Padding(
      padding: EdgeInsets.only(left: leftInset, right: rightInset),
      child: ShellFloatingInsets(
        insets: EdgeInsets.only(top: topInset, bottom: bottomInset),
        child: widget.child,
      ),
    );

    final bars = [
      if (hasTop)
        Positioned(
          top: 0,
          left: leftInset,
          right: rightInset,
          child: barFor(ShellEdge.top),
        ),
      if (hasBottom)
        Positioned(
          bottom: 0,
          left: leftInset,
          right: rightInset,
          child: barFor(ShellEdge.bottom),
        ),
      if (hasLeft)
        Positioned(top: 0, bottom: 0, left: 0, child: barFor(ShellEdge.left)),
      if (hasRight)
        Positioned(top: 0, bottom: 0, right: 0, child: barFor(ShellEdge.right)),
    ];

    return AppScaffold(
      extendBody: true,
      body: shellTheme.useLiquidGlass
          ? LiquidGlassView(
              pixelRatio: 0.5,
              realTimeCapture: true,
              refreshRate: LiquidGlassRefreshRate.low,
              backgroundWidget: content,
              child: Stack(fit: StackFit.expand, children: bars),
            )
          : Stack(fit: StackFit.expand, children: [content, ...bars]),
    );
  }
}

class _BarSizeReporter extends StatefulWidget {
  final ValueChanged<Size> onSizeChanged;
  final Widget child;

  const _BarSizeReporter({
    super.key,
    required this.onSizeChanged,
    required this.child,
  });

  @override
  State<_BarSizeReporter> createState() => _BarSizeReporterState();
}

class _BarSizeReporterState extends State<_BarSizeReporter> {
  Size? _lastSize;

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant _BarSizeReporter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.hasSize) return;
      final s = renderBox.size;
      if (_lastSize == null ||
          (_lastSize!.width - s.width).abs() > 0.5 ||
          (_lastSize!.height - s.height).abs() > 0.5) {
        _lastSize = s;
        widget.onSizeChanged(s);
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          _scheduleMeasure();
          return false;
        },
        child: SizeChangedLayoutNotifier(child: widget.child),
      );
}

class _HugFramePainter extends CustomPainter {
  final Color color;
  final EdgeInsets insets;
  final BorderRadius borderRadius;

  const _HugFramePainter({
    required this.color,
    required this.insets,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (insets == EdgeInsets.zero) return;
    final outer = Path()..addRect(Offset.zero & size);
    final innerRect = insets.deflateRect(Offset.zero & size);
    final inner = Path()..addRRect(borderRadius.toRRect(innerRect));
    final frame = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(frame, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _HugFramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.insets != insets ||
      oldDelegate.borderRadius != borderRadius;
}
