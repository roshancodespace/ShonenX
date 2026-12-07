import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';

class ShellTheme {
  final Color barColor;
  final double? blurSigma;
  final Color activeBg;
  final Color activeFg;
  final Color inactiveFg;
  final double outerRadius;
  final double innerRadius;
  final List<BoxShadow>? shadow;
  final bool useNavigationRail;
  final bool compactSideRail;
  final bool showDotIndicator;
  final double sideRailWidth;
  final double iconSize;
  final double horizontalItemVPadding;
  final double horizontalNavBarHeight;
  final double floatingEdgeMargin;
  final ShellNavLabelMode navLabelMode;
  final ShellIndicatorStyle indicatorStyle;
  final bool useLiquidGlass;

  const ShellTheme({
    required this.barColor,
    required this.blurSigma,
    required this.activeBg,
    required this.activeFg,
    required this.inactiveFg,
    required this.outerRadius,
    required this.innerRadius,
    required this.shadow,
    required this.useNavigationRail,
    required this.compactSideRail,
    required this.showDotIndicator,
    required this.sideRailWidth,
    required this.iconSize,
    this.horizontalItemVPadding = 9.0,
    this.horizontalNavBarHeight = 70.0,
    this.floatingEdgeMargin = 8.0,
    this.navLabelMode = ShellNavLabelMode.selected,
    this.indicatorStyle = ShellIndicatorStyle.pill,
    this.useLiquidGlass = false,
  });

  factory ShellTheme.resolve(
    ShellStyle style,
    ColorScheme cs, {
    required ShellLayoutMode layoutMode,
    double screenWidth = 1024,
    ShellNavLabelMode navLabelMode = ShellNavLabelMode.selected,
    ShellIndicatorStyle indicatorStyle = ShellIndicatorStyle.pill,
  }) {
    final isMobile = screenWidth < 600;
    final isDesktop = screenWidth >= 1024;
    final railW = isMobile ? 60.0 : (isDesktop ? 70.0 : 66.0);
    final minRailW = isMobile ? 56.0 : (isDesktop ? 62.0 : 60.0);
    final hItemVPad = isMobile ? 8.0 : (isDesktop ? 7.0 : 7.5);
    final navH = isMobile ? 72.0 : (isDesktop ? 64.0 : 68.0);
    final edgeMargin = isMobile ? 8.0 : (isDesktop ? 10.0 : 9.0);
    final iconSz = isMobile ? 22.0 : (isDesktop ? 21.0 : 22.0);
    final isFloating = layoutMode == ShellLayoutMode.floating;
    final isDocked = layoutMode == ShellLayoutMode.docked;
    final isDark = cs.brightness == Brightness.dark;

    final floatingShadow = !isFloating
        ? null
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ];

    final surfaceBase = isFloating
        ? cs.surfaceContainerHigh
        : cs.surfaceContainer;

    final roundness = GlobalUI.uiRoundness;
    final innerRoundness = (roundness - 8.0).clamp(6.0, 999.0);

    return switch (style) {
      ShellStyle.material => ShellTheme(
        barColor: surfaceBase,
        blurSigma: null,
        activeBg: cs.secondaryContainer,
        activeFg: cs.onSecondaryContainer,
        inactiveFg: cs.onSurfaceVariant,
        outerRadius: 24,
        innerRadius: 16,
        shadow: floatingShadow,
        useNavigationRail: true,
        compactSideRail: false,
        showDotIndicator: false,
        sideRailWidth: railW,
        iconSize: iconSz,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
      ),
      ShellStyle.materialPill => ShellTheme(
        barColor: surfaceBase,
        blurSigma: null,
        activeBg: cs.primaryContainer,
        activeFg: cs.onPrimaryContainer,
        inactiveFg: cs.onSurfaceVariant,
        outerRadius: 100,
        innerRadius: 100,
        shadow: floatingShadow,
        useNavigationRail: false,
        compactSideRail: !isDocked,
        showDotIndicator: false,
        sideRailWidth: railW - 2,
        iconSize: iconSz + 1,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
      ),
      ShellStyle.frosted => ShellTheme(
        barColor: isFloating
            ? (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : cs.surface.withValues(alpha: 0.55))
            : cs.surfaceContainer.withValues(alpha: 0.78),
        blurSigma: 24,
        activeBg: isDark
            ? Colors.white.withValues(alpha: 0.14)
            : cs.primary.withValues(alpha: 0.16),
        activeFg: isDark ? Colors.white : cs.primary,
        inactiveFg: isDark ? Colors.white60 : cs.onSurfaceVariant,
        outerRadius: roundness,
        innerRadius: innerRoundness,
        shadow: floatingShadow,
        useNavigationRail: false,
        compactSideRail: !isDocked,
        showDotIndicator: false,
        sideRailWidth: railW - 2,
        iconSize: iconSz,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
      ),
      ShellStyle.liquidGlass => ShellTheme(
        barColor: isFloating
            ? (isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : cs.surface.withValues(alpha: 0.42))
            : cs.surfaceContainer.withValues(alpha: 0.72),
        blurSigma: isFloating ? null : 24,
        activeBg: isDark
            ? Colors.white.withValues(alpha: 0.18)
            : cs.primary.withValues(alpha: 0.18),
        activeFg: isDark ? Colors.white : cs.primary,
        inactiveFg: isDark ? Colors.white70 : cs.onSurfaceVariant,
        outerRadius: 24,
        innerRadius: 16,
        shadow: floatingShadow,
        useNavigationRail: false,
        compactSideRail: !isDocked,
        showDotIndicator: false,
        sideRailWidth: railW - 2,
        iconSize: iconSz,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
        useLiquidGlass: true,
      ),
      ShellStyle.minimal => ShellTheme(
        barColor: isFloating
            ? cs.surface.withValues(alpha: 0.95)
            : cs.surfaceContainer,
        blurSigma: isFloating ? 12 : null,
        activeBg: Colors.transparent,
        activeFg: cs.primary,
        inactiveFg: cs.onSurfaceVariant.withValues(alpha: 0.55),
        outerRadius: roundness,
        innerRadius: innerRoundness,
        shadow: floatingShadow,
        useNavigationRail: false,
        compactSideRail: !isDocked,
        showDotIndicator: true,
        sideRailWidth: minRailW,
        iconSize: iconSz - 1,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
      ),
      ShellStyle.classic => ShellTheme(
        barColor: isFloating
            ? cs.surface.withValues(alpha: 0.8)
            : cs.surfaceContainer,
        blurSigma: isFloating ? 14 : null,
        activeBg: cs.primary,
        activeFg: cs.onPrimary,
        inactiveFg: cs.onSurfaceVariant,
        outerRadius: roundness,
        innerRadius: innerRoundness,
        shadow: floatingShadow,
        useNavigationRail: false,
        compactSideRail: false,
        showDotIndicator: false,
        sideRailWidth: railW,
        iconSize: iconSz,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
      ),
    }.copyWith(indicatorStyle: indicatorStyle);
  }

  ShellTheme copyWith({ShellIndicatorStyle? indicatorStyle}) {
    return ShellTheme(
      barColor: barColor,
      blurSigma: blurSigma,
      activeBg: activeBg,
      activeFg: activeFg,
      inactiveFg: inactiveFg,
      outerRadius: outerRadius,
      innerRadius: innerRadius,
      shadow: shadow,
      useNavigationRail: useNavigationRail,
      compactSideRail: compactSideRail,
      showDotIndicator: showDotIndicator,
      sideRailWidth: sideRailWidth,
      iconSize: iconSize,
      horizontalItemVPadding: horizontalItemVPadding,
      horizontalNavBarHeight: horizontalNavBarHeight,
      floatingEdgeMargin: floatingEdgeMargin,
      navLabelMode: navLabelMode,
      indicatorStyle: indicatorStyle ?? this.indicatorStyle,
      useLiquidGlass: useLiquidGlass,
    );
  }

  Widget wrapBlur({required BorderRadius radius, required Widget child}) {
    if (blurSigma == null) return child;
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma!, sigmaY: blurSigma!),
        child: child,
      ),
    );
  }
}
