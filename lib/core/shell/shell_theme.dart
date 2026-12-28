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
  final double itemScale;
  final double horizontalItemVPadding;
  final double horizontalNavBarHeight;
  final double floatingEdgeMargin;
  final ShellNavLabelMode navLabelMode;
  final ShellIndicatorStyle indicatorStyle;
  final bool useLiquidGlass;
  final bool useFrostedSheen;
  final BoxBorder? border;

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
    this.itemScale = 1.0,
    this.horizontalItemVPadding = 9.0,
    this.horizontalNavBarHeight = 70.0,
    this.floatingEdgeMargin = 8.0,
    this.navLabelMode = ShellNavLabelMode.selected,
    this.indicatorStyle = ShellIndicatorStyle.pill,
    this.useLiquidGlass = false,
    this.useFrostedSheen = false,
    this.border,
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
              color: cs.shadow.withValues(alpha: isDark ? 0.28 : 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ];

    final surfaceBase = isFloating
        ? cs.surfaceContainerHigh
        : cs.surfaceContainer;

    final pillTint = Color.alphaBlend(
      cs.primary.withValues(alpha: isDark ? 0.06 : 0.04),
      surfaceBase,
    );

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
        barColor: pillTint,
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
      ShellStyle.expressive => ShellTheme(
        barColor: isFloating ? cs.surfaceContainerHighest : cs.surfaceContainer,
        blurSigma: null,
        activeBg: cs.primary,
        activeFg: cs.onPrimary,
        inactiveFg: cs.onSurfaceVariant,
        outerRadius: 28,
        innerRadius: 18,
        shadow: floatingShadow,
        useNavigationRail: false,
        compactSideRail: !isDocked,
        showDotIndicator: false,
        sideRailWidth: railW,
        iconSize: iconSz + 1,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
      ),
      ShellStyle.tonal => ShellTheme(
        barColor: Color.alphaBlend(
          cs.primary.withValues(alpha: isDark ? 0.16 : 0.11),
          surfaceBase,
        ),
        blurSigma: null,
        activeBg: cs.primaryContainer,
        activeFg: cs.onPrimaryContainer,
        inactiveFg: cs.onSurface.withValues(alpha: 0.72),
        outerRadius: roundness.clamp(16.0, 26.0),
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
      ShellStyle.frosted => ShellTheme(
        barColor: isFloating
            ? cs.surfaceContainerHighest.withValues(
                alpha: isDark ? 0.56 : 0.72,
              )
            : cs.surfaceContainer.withValues(alpha: isDark ? 0.72 : 0.82),
        blurSigma: 26,
        activeBg: cs.primaryContainer.withValues(alpha: isDark ? 0.58 : 0.72),
        activeFg: cs.onPrimaryContainer,
        inactiveFg: cs.onSurface.withValues(alpha: 0.76),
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
        useFrostedSheen: true,
        border: Border.all(
          color: (isDark ? Colors.white : cs.outlineVariant).withValues(
            alpha: isDark ? 0.14 : 0.34,
          ),
          width: 0.9,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      ShellStyle.liquidGlass => ShellTheme(
        barColor: isFloating
            ? (isDark
                  ? cs.surfaceContainerHighest.withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.58))
            : cs.surfaceContainer.withValues(alpha: isDark ? 0.72 : 0.82),
        blurSigma: isFloating ? null : 24,
        activeBg: isDark
            ? cs.primaryContainer.withValues(alpha: 0.48)
            : cs.primary.withValues(alpha: 0.14),
        activeFg: isDark ? cs.onPrimaryContainer : cs.primary,
        inactiveFg: cs.onSurface.withValues(alpha: isDark ? 0.78 : 0.72),
        outerRadius: 24,
        innerRadius: 16,
        shadow: !isFloating
            ? null
            : [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: isDark ? 0.24 : 0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
              ],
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
        border: isDark
            ? null
            : Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.28),
                width: 0.8,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
      ),
      ShellStyle.outlined => ShellTheme(
        barColor: cs.surfaceContainerLow.withValues(
          alpha: isFloating ? 0.88 : 0.96,
        ),
        blurSigma: isFloating ? 14 : null,
        activeBg: cs.primary.withValues(alpha: 0.14),
        activeFg: cs.primary,
        inactiveFg: cs.onSurfaceVariant,
        outerRadius: roundness,
        innerRadius: innerRoundness,
        shadow: null,
        useNavigationRail: false,
        compactSideRail: !isDocked,
        showDotIndicator: false,
        sideRailWidth: railW - 2,
        iconSize: iconSz,
        horizontalItemVPadding: hItemVPad,
        horizontalNavBarHeight: navH,
        floatingEdgeMargin: edgeMargin,
        navLabelMode: navLabelMode,
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.55),
          width: 1.2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      ShellStyle.minimal => ShellTheme(
        barColor: cs.surfaceContainerLow.withValues(
          alpha: isFloating ? 0.92 : 1.0,
        ),
        blurSigma: isFloating ? 12 : null,
        activeBg: Colors.transparent,
        activeFg: cs.primary,
        inactiveFg: cs.onSurfaceVariant.withValues(alpha: 0.68),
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
        barColor: cs.surfaceContainer.withValues(
          alpha: isFloating ? 0.92 : 1.0,
        ),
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

  ShellTheme forBar(ShellBarConfig config) => copyWith(
    itemScale: config.itemScale,
    sideRailWidth: config.thickness + 16,
    iconSize: (iconSize * config.itemScale).clamp(18.0, 28.0),
    horizontalItemVPadding: ((config.thickness - 30) / 2).clamp(4.0, 16.0),
    horizontalNavBarHeight: config.thickness + 16,
  );

  ShellTheme copyWith({
    ShellIndicatorStyle? indicatorStyle,
    double? itemScale,
    double? sideRailWidth,
    double? iconSize,
    double? horizontalItemVPadding,
    double? horizontalNavBarHeight,
  }) {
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
      sideRailWidth: sideRailWidth ?? this.sideRailWidth,
      iconSize: iconSize ?? this.iconSize,
      itemScale: itemScale ?? this.itemScale,
      horizontalItemVPadding:
          horizontalItemVPadding ?? this.horizontalItemVPadding,
      horizontalNavBarHeight:
          horizontalNavBarHeight ?? this.horizontalNavBarHeight,
      floatingEdgeMargin: floatingEdgeMargin,
      navLabelMode: navLabelMode,
      indicatorStyle: indicatorStyle ?? this.indicatorStyle,
      useLiquidGlass: useLiquidGlass,
      useFrostedSheen: useFrostedSheen,
      border: border,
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
