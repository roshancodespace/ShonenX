import 'package:shonenx/features/history/providers/media_queue_provider.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/media_queue_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/router/nav_bar_destinations.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/tracking/presentation/profile/profile_screen.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';
import 'package:shonenx/shared/widgets/svg_icon.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';
import 'package:shonenx/shared/widgets/task_activity_sheet.dart';

const String shellLogoSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 344 621" width="344" height="621"><path d="M 159.2 515.84Q 166.12 520.83 167.49 521.49C 172.06 523.67 180.09 528.8 184.78 531.41Q 219.92 550.94 256.51 573.47A 1.26 1.25 -65 0 1 257.04 574.94C 255.87 578.46 254.22 582.5 252.75 585.21Q 244.45 600.59 237.19 614.43A 1.33 1.33 31.71 0 1 235.24 614.89C 227.06 608.94 218.45 604.55 210.01 599.29C 193.4 588.93 176.06 579.32 155.06 567.44Q 147.18 562.98 109.83 540.2C 97.04 532.4 86.29 526.57 73.9 519.4C 67.14 515.48 59.22 509.59 54.8 506.16Q 54.63 506.03 53.92 505.17A 0.91 0.91 67.15 0 1 54.52 503.69C 60.1 503.08 64.95 502.84 71.02 501.17Q 72.33 500.81 89.35 496.55Q 101.66 493.46 119.05 486.77Q 137.28 479.76 159.61 468.85Q 169.97 463.78 194.14 448.57Q 198.69 445.7 203.85 441.87C 219.98 429.89 235.19 416.97 246.26 404Q 250.1 399.5 260.39 386.16Q 280.24 360.41 289.24 329.69C 290.71 324.68 291.56 318.79 293.35 313.14A 0.5 0.49 88.01 0 0 292.7 312.53Q 290.93 313.24 289.53 314.32Q 275.18 325.41 259.57 331.8Q 253.98 334.09 246.22 336.73Q 239.58 339 232.5 340.59Q 212.63 345.05 192.01 345.14C 163.09 345.26 137.23 342.19 111.5 345.5Q 101.69 346.76 85.79 351.67C 80.44 353.33 73.16 356.98 69.08 359.11Q 63.45 362.04 54.21 367.96C 38.89 377.77 24.21 389.7 11.41 401.64A 0.81 0.8 -24.97 0 1 10.06 401.15Q 9.21 394.22 7.25 384.01C 5.72 376.06 5.82 365.35 5.83 356.96C 5.86 341.18 8.01 324.22 11.39 308.04Q 14.69 292.21 19.24 279.7C 22.19 271.57 25.72 262.08 29.61 254.31Q 32.87 247.81 35.45 242.42Q 39.76 233.38 50.97 216.26C 53.81 211.94 56.73 208.45 61.34 202.34Q 76.35 182.46 86.83 172.09Q 96.85 162.16 116.13 146.15Q 131.98 132.99 154.15 121.9Q 162.54 117.71 167.51 115.15Q 175.65 110.95 184.9 107.93A 0.32 0.32 54.25 0 0 184.99 107.37Q 182.33 105.39 178.73 103.35C 172.05 99.55 165.01 94.17 157.69 90.11Q 146.18 83.73 135.21 77.62Q 111.34 64.32 87.3 50.43Q 84.4 48.75 81.78 46.31A 0.63 0.62 -53.26 0 1 81.67 45.54Q 85.61 38.72 86.2 37.41Q 87.74 33.95 99.41 6.47A 1.75 1.74 27.99 0 1 101.97 5.69C 114.9 14.13 130.42 22.13 141.64 29.15C 151.11 35.08 168.97 44.59 182.1 52.6Q 190.98 58.01 199.78 62.68C 210.79 68.52 220.93 75.29 231.78 81.46Q 252.65 93.31 277 108.02Q 284.11 112.32 290.07 118.21A 0.91 0.91 47.25 0 1 290.02 119.55C 287.31 121.87 284.93 122.89 280.88 123.51Q 247.19 128.65 215.87 140.86Q 212.75 142.08 201.12 147.24C 181.62 155.89 163.5 166.89 146.05 179.81C 138.72 185.24 130.26 192.64 122.61 200.38C 114.38 208.71 105.26 217.66 97.8 227.79Q 83.36 247.43 73.61 265.09Q 64.38 281.83 59.62 297.32Q 54.45 314.15 54.24 315.49Q 53.81 318.24 53.72 319.52A 0.38 0.38 77.97 0 0 54.27 319.88Q 63.41 315.06 73.47 310.47Q 81.63 306.75 89.01 305.29Q 97.8 303.54 98.69 303.33Q 104.48 301.98 108.42 301.7C 113.46 301.34 123.39 299.54 130.57 299.45Q 149.37 299.21 168.51 300.3Q 184.06 301.19 199.89 300.28Q 217.38 299.27 230.8 295.3Q 255.83 287.87 275.41 273.42Q 297.99 256.74 317.97 233.19C 320.97 229.66 323.49 227 326.37 223.13Q 327.87 221.12 331.33 217.94A 0.78 0.78 40.63 0 1 332.29 217.87Q 333.59 218.76 334.03 220.38Q 337.96 234.72 338.76 240.26C 339.88 248.14 341.36 254.57 341.61 261.32Q 342.17 276.24 341.73 293.34Q 341.55 300.31 340.36 307.22Q 340.27 307.75 338.3 321.06Q 337.3 327.8 333.27 342.67Q 330.48 353.01 326 363.61Q 316.75 385.56 308.39 399.67Q 304.94 405.5 298.25 415.44Q 293.4 422.66 286.92 430.38Q 266.06 455.23 239.53 474.52Q 238.21 475.47 228.14 482.31C 214.59 491.51 200.62 498.95 184.69 505.92Q 176.14 509.67 169.38 511.59C 165.34 512.74 162.76 514.23 159.29 515.31A 0.3 0.3 -35.58 0 0 159.2 515.84Z" fill="#ff0000"/></svg>';

int activeDownloadsCount(WidgetRef ref) {
  final tasks = ref.watch(downloadTasksProvider).value ?? [];
  return tasks
      .where(
        (t) => t.status.name == 'downloading' || t.status.name == 'pending',
      )
      .length;
}

class ShellPill extends StatelessWidget {
  final ShellTheme shellTheme;
  final IconData icon;
  final String label;
  final bool active;
  final bool vertical;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final int badgeCount;
  final bool alwaysShowLabel;
  final bool compact;
  final BorderRadiusGeometry? radius;
  final BorderRadiusGeometry? pressedRadius;
  final Color? inactiveBg;

  const ShellPill({
    super.key,
    required this.shellTheme,
    required this.icon,
    required this.label,
    required this.active,
    required this.vertical,
    required this.onTap,
    this.onLongPress,
    this.badgeCount = 0,
    this.alwaysShowLabel = false,
    this.compact = false,
    this.radius,
    this.pressedRadius,
    this.inactiveBg,
  });

  @override
  Widget build(BuildContext context) {
    final labelMode = shellTheme.navLabelMode;
    return AppPillNavItem(
      icon: icon,
      label: label,
      active: active,
      badgeCount: badgeCount,
      vertical: vertical,
      alwaysShowLabel: alwaysShowLabel || labelMode == ShellNavLabelMode.always,
      hideLabel: !alwaysShowLabel && labelMode == ShellNavLabelMode.hidden,
      activeBg: shellTheme.activeBg,
      inactiveBg: inactiveBg,
      activeFg: shellTheme.activeFg,
      inactiveFg: shellTheme.inactiveFg,
      radius: radius ?? BorderRadius.circular(shellTheme.innerRadius),
      pressedRadius: pressedRadius,
      iconSize: vertical
          ? shellTheme.iconSize
          : compact
          ? 18 * shellTheme.itemScale
          : shellTheme.iconSize - 2,
      horizontalVPadding: compact && !vertical
          ? 6 * shellTheme.itemScale
          : shellTheme.horizontalItemVPadding,
      horizontalHPadding: compact && !vertical
          ? 8 * shellTheme.itemScale
          : null,
      showDotIndicator:
          shellTheme.showDotIndicator ||
          shellTheme.indicatorStyle == ShellIndicatorStyle.dot,
      outlineIndicator:
          shellTheme.indicatorStyle == ShellIndicatorStyle.outline,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

BorderRadiusGeometry _connectedPillRadius({
  required int index,
  required int count,
  required bool active,
  required bool vertical,
  required double outerRadius,
  required double innerRadius,
}) => BorderRadius.circular(outerRadius);

Color _connectedInactiveBg(ShellTheme shellTheme, ColorScheme cs) {
  if (shellTheme.showDotIndicator) return Colors.transparent;
  if (shellTheme.useLiquidGlass || shellTheme.blurSigma != null) {
    return cs.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.05)
        : cs.onSurface.withValues(alpha: 0.04);
  }
  return cs.surfaceContainerHighest.withValues(alpha: 0.45);
}

class ShellProfileModule extends ConsumerWidget {
  final ShellStyle style;
  final bool previewMode;
  final double size;

  const ShellProfileModule({
    super.key,
    required this.style,
    required this.previewMode,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(trackerProfileProvider);
    final trackerType = ref.watch(profileTrackerProvider);
    final avatarUrl = profiles[trackerType]?.avatarUrl;
    final avatarRadius = style == ShellStyle.classic ? 10.0 : 999.0;
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: previewMode
          ? null
          : () {
              HapticFeedback.selectionClick();
              ProfileScreen.open(context, trackerType: trackerType);
            },
      borderRadius: BorderRadius.circular(avatarRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(avatarRadius),
          border: Border.all(
            color: cs.outlineVariant.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1.5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(avatarRadius),
            child: TrackerAvatarWidget(imageUrl: avatarUrl, size: size),
          ),
        ),
      ),
    );
  }
}

class ShellGreetingModule extends ConsumerWidget {
  final double scale;

  const ShellGreetingModule({super.key, this.scale = 1.0});

  ({String label, IconData icon}) _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return (label: context.t.home.goodMorning, icon: Icons.wb_twilight);
    }
    if (hour < 17) {
      return (
        label: context.t.home.goodAfternoon,
        icon: Icons.wb_sunny_outlined,
      );
    }
    return (label: context.t.home.goodEvening, icon: Icons.dark_mode_outlined);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final profiles = ref.watch(trackerProfileProvider);
    final trackerType = ref.watch(profileTrackerProvider);
    final rawName = profiles[trackerType]?.username;
    final username = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : 'Guest';
    final greeting = _greeting(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 80 * scale) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(greeting.icon, size: 11 * scale, color: cs.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      greeting.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 11 * scale,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  height: 1.15,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ShellDestinationsModule extends ConsumerWidget {
  final ShellTheme shellTheme;
  final int activeIndex;
  final ValueChanged<int> onDestinationTap;
  final bool vertical;
  final bool previewMode;
  final Set<int> hiddenNavBranches;
  final List<int> navOrder;

  const ShellDestinationsModule({
    super.key,
    required this.shellTheme,
    required this.activeIndex,
    required this.onDestinationTap,
    required this.vertical,
    required this.previewMode,
    this.hiddenNavBranches = const {},
    this.navOrder = ShellPrefs.defaultNavOrder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allDestinations = navBarDestinations(context);
    final destinations = [
      for (final branch in navOrder)
        if (!hiddenNavBranches.contains(branch) &&
            branch >= 0 &&
            branch < allDestinations.length)
          allDestinations[branch],
    ];
    final activeDownloads = activeDownloadsCount(ref);

    if (shellTheme.useNavigationRail) {
      return _buildMaterialNav(destinations, activeDownloads);
    }

    final cs = Theme.of(context).colorScheme;
    final outerR = shellTheme.innerRadius;
    final innerR = (outerR * 0.42).clamp(4.0, 10.0);
    final pressedR = BorderRadius.circular((outerR * 0.55).clamp(8.0, 14.0));
    final inactiveBg = _connectedInactiveBg(shellTheme, cs);
    final gap = shellTheme.showDotIndicator ? 0.0 : 3.0 * shellTheme.itemScale;

    final children = <Widget>[
      for (var i = 0; i < destinations.length; i++) ...[
        if (i > 0 && gap > 0)
          SizedBox(width: vertical ? 0 : gap, height: vertical ? gap : 0),
        if (destinations[i].branchIndex == 0)
          _HomeNavPill(
            previewMode: previewMode,
            childBuilder: (onLongPress) => ShellPill(
              shellTheme: shellTheme,
              icon: activeIndex == destinations[i].branchIndex
                  ? destinations[i].activeIcon
                  : destinations[i].icon,
              label: destinations[i].label,
              active: activeIndex == destinations[i].branchIndex,
              vertical: vertical,
              radius: _connectedPillRadius(
                index: i,
                count: destinations.length,
                active: activeIndex == destinations[i].branchIndex,
                vertical: vertical,
                outerRadius: outerR,
                innerRadius: innerR,
              ),
              pressedRadius: pressedR,
              inactiveBg: inactiveBg,
              onTap: () => onDestinationTap(destinations[i].branchIndex),
              onLongPress: onLongPress,
            ),
          )
        else
          ShellPill(
            shellTheme: shellTheme,
            icon: activeIndex == destinations[i].branchIndex
                ? destinations[i].activeIcon
                : destinations[i].icon,
            label: destinations[i].label,
            active: activeIndex == destinations[i].branchIndex,
            badgeCount: destinations[i].branchIndex == 3 ? activeDownloads : 0,
            vertical: vertical,
            radius: _connectedPillRadius(
              index: i,
              count: destinations.length,
              active: activeIndex == destinations[i].branchIndex,
              vertical: vertical,
              outerRadius: outerR,
              innerRadius: innerR,
            ),
            pressedRadius: pressedR,
            inactiveBg: inactiveBg,
            onTap: () => onDestinationTap(destinations[i].branchIndex),
          ),
      ],
    ];

    return vertical
        ? Column(mainAxisSize: MainAxisSize.min, children: children)
        : Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  Widget _buildMaterialNav(
    List<NavBarDestination> destinations,
    int activeDownloads,
  ) {
    final children = [
      for (final d in destinations)
        _MaterialNavItem(
          shellTheme: shellTheme,
          icon: activeIndex == d.branchIndex ? d.activeIcon : d.icon,
          label: d.label,
          active: activeIndex == d.branchIndex,
          badgeCount: d.branchIndex == 3 ? activeDownloads : 0,
          onTap: () => onDestinationTap(d.branchIndex),
        ),
    ];

    return vertical
        ? Column(mainAxisSize: MainAxisSize.min, children: children)
        : Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}

class _MaterialNavItem extends StatefulWidget {
  final ShellTheme shellTheme;
  final IconData icon;
  final String label;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  const _MaterialNavItem({
    required this.shellTheme,
    required this.icon,
    required this.label,
    required this.active,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  State<_MaterialNavItem> createState() => _MaterialNavItemState();
}

class _MaterialNavItemState extends State<_MaterialNavItem> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scale = widget.shellTheme.itemScale;
    final showLabel = switch (widget.shellTheme.navLabelMode) {
      ShellNavLabelMode.selected => widget.active,
      ShellNavLabelMode.always => true,
      ShellNavLabelMode.hidden => false,
    };
    final fg = widget.active
        ? widget.shellTheme.activeFg
        : widget.shellTheme.inactiveFg;
    final baseIndicator =
        widget.active && widget.shellTheme.activeBg != Colors.transparent
        ? widget.shellTheme.activeBg
        : Colors.transparent;
    final indicatorColor = _pressed
        ? Color.alphaBlend(fg.withValues(alpha: 0.14), baseIndicator)
        : _hovered
        ? Color.alphaBlend(fg.withValues(alpha: 0.08), baseIndicator)
        : baseIndicator;

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) {
        if (_hovered != v) setState(() => _hovered = v);
      },
      onShowFocusHighlight: (v) {
        if (_focused != v) setState(() => _focused = v);
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            HapticFeedback.selectionClick();
            widget.onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        onTapDown: (_) {
          if (!_pressed) setState(() => _pressed = true);
        },
        onTapUp: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        onTapCancel: () {
          if (_pressed) setState(() => _pressed = false);
        },
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 6 * scale,
            vertical: 4 * scale,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: _morphCurve,
                width: (_pressed ? 52 : 56) * scale,
                height: 32 * scale,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  borderRadius: BorderRadius.circular(
                    (_pressed ? 11 : 16) * scale,
                  ),
                  border: _focused
                      ? Border.all(color: cs.primary, width: 2)
                      : null,
                ),
                alignment: Alignment.center,
                child: Badge(
                  isLabelVisible: widget.badgeCount > 0,
                  label: Text('${widget.badgeCount}'),
                  child: Icon(
                    widget.icon,
                    size: widget.shellTheme.iconSize,
                    color: fg,
                  ),
                ),
              ),
              if (showLabel) ...[
                SizedBox(height: 4 * scale),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontSize: 12 * scale,
                    color: fg,
                    fontWeight: widget.active
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ShellSelectablesModule extends ConsumerWidget {
  final ShellTheme shellTheme;
  final int activeIndex;
  final bool vertical;
  final bool previewMode;

  const ShellSelectablesModule({
    super.key,
    required this.shellTheme,
    required this.activeIndex,
    required this.vertical,
    this.previewMode = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final outerR = shellTheme.innerRadius;
    final innerR = (outerR * 0.42).clamp(4.0, 10.0);
    final pressedR = BorderRadius.circular((outerR * 0.55).clamp(8.0, 14.0));
    final inactiveBg = _connectedInactiveBg(shellTheme, cs);
    final gap = shellTheme.showDotIndicator ? 0.0 : 3.0 * shellTheme.itemScale;

    final selectables = ref
        .watch(navBarProvider)
        .selectablesForBranch(activeIndex);
    if (selectables == null || selectables.items.isEmpty) {
      if (!previewMode) return const SizedBox.shrink();
      final previewSpecs = [
        (icon: Icons.movie_outlined, label: 'Anime', active: true),
        (icon: Icons.menu_book_outlined, label: 'Manga', active: false),
      ];
      final previewItems = [
        for (var i = 0; i < previewSpecs.length; i++) ...[
          if (i > 0 && gap > 0)
            SizedBox(width: vertical ? 0 : gap, height: vertical ? gap : 0),
          ShellPill(
            shellTheme: shellTheme,
            icon: previewSpecs[i].icon,
            label: previewSpecs[i].label,
            active: previewSpecs[i].active,
            vertical: vertical,
            alwaysShowLabel: !vertical,
            compact: !vertical,
            radius: _connectedPillRadius(
              index: i,
              count: previewSpecs.length,
              active: previewSpecs[i].active,
              vertical: vertical,
              outerRadius: outerR,
              innerRadius: innerR,
            ),
            pressedRadius: pressedR,
            inactiveBg: inactiveBg,
            onTap: () {},
          ),
        ],
      ];
      return vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: previewItems)
          : Row(mainAxisSize: MainAxisSize.min, children: previewItems);
    }

    final children = [
      for (var i = 0; i < selectables.items.length; i++) ...[
        if (i > 0 && gap > 0)
          SizedBox(width: vertical ? 0 : gap, height: vertical ? gap : 0),
        ShellPill(
          shellTheme: shellTheme,
          icon: selectables.items[i].icon,
          label: selectables.items[i].label,
          badgeCount: selectables.items[i].badgeCount,
          compact: !vertical,
          active: selectables.items[i].id == selectables.selectedId,
          vertical: vertical,
          alwaysShowLabel: !vertical,
          radius: _connectedPillRadius(
            index: i,
            count: selectables.items.length,
            active: selectables.items[i].id == selectables.selectedId,
            vertical: vertical,
            outerRadius: outerR,
            innerRadius: innerR,
          ),
          pressedRadius: pressedR,
          inactiveBg: inactiveBg,
          onTap: () => selectables.onSelected(selectables.items[i].id),
        ),
      ],
    ];

    if (vertical) {
      return Column(mainAxisSize: MainAxisSize.min, children: children);
    }
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}

class ShellActionSpec {
  final int id;
  final String tooltip;
  final String menuLabel;
  final Widget icon;
  final Widget menuIcon;
  final VoidCallback onTap;

  const ShellActionSpec({
    required this.id,
    required this.tooltip,
    required this.menuLabel,
    required this.icon,
    required this.menuIcon,
    required this.onTap,
  });
}

List<ShellActionSpec> _buildShellActions(
  BuildContext context,
  WidgetRef ref,
  ShellTheme shellTheme, {
  bool previewMode = false,
}) {
  final cs = Theme.of(context).colorScheme;
  final sources = ref.watch(selectedDiscoverySourcesProvider);
  final unique = {for (final source in sources) source.key: source}.values
      .toList();
  final queueCount = previewMode || ref.watch(securityPrefsProvider.select((p) => p.incognitoMode))
      ? 0 : ref.watch(mediaQueueProvider.select((items) => items.length));
  final activityCount = previewMode ? 0 : ref.watch(taskActivityCountProvider);
  final unreadNotifs = previewMode
      ? 0
      : ref.watch(unreadNotificationsCountProvider);
  final display = discoveryDisplaySource(
    unique,
  );
  final discoveryLabel = display?.name ?? context.t.extensions.sourcesTitle;

  return [
    ShellActionSpec(
      id: 0,
      tooltip: context.t.source.selectSources,
      menuLabel: discoveryLabel,
      icon: display != null
          ? SourceAvatarIcon(
              source: display,
              size: 20 * shellTheme.itemScale,
              color: shellTheme.inactiveFg,
            )
          : Icon(
              Icons.travel_explore_rounded,
              size: 20 * shellTheme.itemScale,
              color: shellTheme.inactiveFg,
            ),
      menuIcon: display != null
          ? SourceAvatarIcon(source: display, size: 18, color: cs.primary)
          : Icon(Icons.travel_explore_rounded, size: 18, color: cs.primary),
      onTap: () => DiscoverySourcesSheet.show(context),
    ),
    ShellActionSpec(
      id: 2,
      tooltip: context.t.settings.notifications,
      menuLabel: context.t.settings.notifications,
      icon: Badge(
        isLabelVisible: unreadNotifs > 0,
        label: Text('$unreadNotifs'),
        child: Icon(
          unreadNotifs > 0
              ? Icons.notifications_active_outlined
              : Icons.notifications_outlined,
          size: 20 * shellTheme.itemScale,
          color: unreadNotifs > 0 ? shellTheme.activeFg : shellTheme.inactiveFg,
        ),
      ),
      menuIcon: Badge(
        isLabelVisible: unreadNotifs > 0,
        label: Text('$unreadNotifs'),
        child: const Icon(Icons.notifications_outlined, size: 18),
      ),
      onTap: () => context.pushSettingsNotifications(),
    ),
    ShellActionSpec(
      id: 1,
      tooltip: 'Calendar',
      menuLabel: 'Calendar',
      icon: Icon(
        Icons.calendar_month_outlined,
        size: 20 * shellTheme.itemScale,
        color: shellTheme.inactiveFg,
      ),
      menuIcon: const Icon(Icons.calendar_month_outlined, size: 18),
      onTap: () => context.pushCalendar(),
    ),
    if (queueCount > 0)
      ShellActionSpec(
        id: 5,
        tooltip: 'Up next',
        menuLabel: 'Up next',
        icon: Icon(Icons.playlist_play_rounded,
            size: 20 * shellTheme.itemScale, color: shellTheme.inactiveFg),
        menuIcon: const Icon(Icons.playlist_play_rounded, size: 18),
        onTap: () => MediaQueueSheet.show(context, ref),
      ),
    if (activityCount > 0)
      ShellActionSpec(
        id: 4,
        tooltip: 'Activity',
        menuLabel: 'Activity',
        icon: Badge(
          label: Text('$activityCount'),
          child: Icon(
            Icons.pending_actions_outlined,
            size: 20 * shellTheme.itemScale,
            color: shellTheme.inactiveFg,
          ),
        ),
        menuIcon: const Icon(Icons.pending_actions_outlined, size: 18),
        onTap: () => TaskActivitySheet.show(context),
      ),
    ShellActionSpec(
      id: 3,
      tooltip: context.t.settings.title,
      menuLabel: context.t.settings.title,
      icon: Icon(
        Icons.settings_outlined,
        size: 20 * shellTheme.itemScale,
        color: shellTheme.inactiveFg,
      ),
      menuIcon: const Icon(Icons.settings_outlined, size: 18),
      onTap: () => context.pushSettings(),
    ),
  ];
}

class ShellActionsModule extends ConsumerWidget {
  final ShellTheme shellTheme;
  final bool previewMode;
  final bool vertical;

  const ShellActionsModule({
    super.key,
    required this.shellTheme,
    required this.previewMode,
    this.vertical = false,
  });

  int _fitInlineCount(
    double availableExtent, {
    required int total,
    required double itemExtent,
    required double menuExtent,
    required double gap,
  }) {
    if (!availableExtent.isFinite) return total;
    final allExtent = total * itemExtent + (total - 1).clamp(0, total) * gap;
    if (allExtent <= availableExtent) return total;
    for (var k = total - 1; k >= 1; k--) {
      final needed = k * itemExtent + menuExtent + k * gap;
      if (needed <= availableExtent) return k;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = _buildShellActions(
      context,
      ref,
      shellTheme,
      previewMode: previewMode,
    );
    final size = MediaQuery.sizeOf(context);
    final scale = shellTheme.itemScale;
    final gap = (vertical
        ? (size.height >= 900 ? 10.0 : (size.height >= 700 ? 6.0 : 2.0))
        : (size.width >= 1000 ? 8.0 : (size.width >= 600 ? 4.0 : 2.0))) *
        scale;
    final itemExtent = shellTheme.iconSize + 14 * scale;
    final menuExtent = 34.0 * scale;

    return LayoutBuilder(
      builder: (context, constraints) {
        final rawAvailable = vertical
            ? constraints.maxHeight
            : constraints.maxWidth;
        final available = rawAvailable.isFinite
            ? rawAvailable
            : (vertical
                  ? (size.height - 220.0).clamp(menuExtent, double.infinity)
                  : (size.width - 180.0).clamp(menuExtent, double.infinity));
        final inlineCount = _fitInlineCount(
          available,
          total: all.length,
          itemExtent: itemExtent,
          menuExtent: menuExtent,
          gap: gap,
        );
        final inline = all.take(inlineCount).toList();
        final overflow = all.skip(inlineCount).toList();

        if (inline.isEmpty) {
          return ShellActionsMenuButton(
            color: shellTheme.inactiveFg,
            previewMode: previewMode,
            actions: overflow,
            scale: scale,
          );
        }

        final rawItems = [
          for (final a in inline)
            _ShellIconAction(
              icon: a.icon,
              tooltip: a.tooltip,
              size: shellTheme.iconSize,
              scale: scale,
              onTap: previewMode ? null : a.onTap,
            ),
          if (overflow.isNotEmpty)
            ShellActionsMenuButton(
              color: shellTheme.inactiveFg,
              previewMode: previewMode,
              actions: overflow,
              scale: scale,
            ),
        ];

        final children = [
          for (var i = 0; i < rawItems.length; i++) ...[
            if (i > 0)
              SizedBox(width: vertical ? 0 : gap, height: vertical ? gap : 0),
            rawItems[i],
          ],
        ];

        return vertical
            ? Column(mainAxisSize: MainAxisSize.min, children: children)
            : Row(mainAxisSize: MainAxisSize.min, children: children);
      },
    );
  }
}

class _ShellIconAction extends StatefulWidget {
  final Widget icon;
  final String tooltip;
  final double size;
  final double scale;
  final VoidCallback? onTap;

  const _ShellIconAction({
    required this.icon,
    required this.tooltip,
    this.size = 20,
    this.scale = 1.0,
    this.onTap,
  });

  @override
  State<_ShellIconAction> createState() => _ShellIconActionState();
}

class _ShellIconActionState extends State<_ShellIconAction> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  void _handleTap() {
    if (widget.onTap == null) return;
    HapticFeedback.selectionClick();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = _pressed
        ? cs.onSurface.withValues(alpha: 0.14)
        : _hovered
        ? cs.onSurface.withValues(alpha: 0.08)
        : Colors.transparent;

    return Tooltip(
      message: widget.tooltip,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        mouseCursor: widget.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) {
          if (_hovered != v) setState(() => _hovered = v);
        },
        onShowFocusHighlight: (v) {
          if (_focused != v) setState(() => _focused = v);
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onTap != null ? _handleTap : null,
          onTapDown: (_) {
            if (!_pressed) setState(() => _pressed = true);
          },
          onTapUp: (_) {
            if (_pressed) setState(() => _pressed = false);
          },
          onTapCancel: () {
            if (_pressed) setState(() => _pressed = false);
          },
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: _morphCurve,
            padding: EdgeInsets.all(7 * widget.scale),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(_pressed ? 10 : 999),
              border: _focused ? Border.all(color: cs.primary, width: 2) : null,
            ),
            child: SizedBox.square(
              dimension: widget.size,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: widget.size),
                  child: widget.icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ShellActionsMenuButton extends ConsumerWidget {
  final Color color;
  final bool previewMode;
  final List<ShellActionSpec>? actions;
  final double scale;

  const ShellActionsMenuButton({
    super.key,
    required this.color,
    required this.previewMode,
    this.actions,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadNotifs = previewMode
        ? 0
        : ref.watch(unreadNotificationsCountProvider);
    final items =
        actions ??
        _buildShellActions(
          context,
          ref,
          ShellTheme.resolve(
            ShellStyle.material,
            Theme.of(context).colorScheme,
            layoutMode: ShellLayoutMode.floating,
          ),
          previewMode: previewMode,
        );
    final showBadge = unreadNotifs > 0 && items.any((a) => a.id == 2);

    return AppDropdown<int>(
      value: null,
      isExpanded: false,
      customTrigger: Padding(
        padding: EdgeInsets.all(6 * scale),
        child: Badge(
          isLabelVisible: showBadge,
          label: Text('$unreadNotifs'),
          child: Icon(Icons.menu_rounded, color: color, size: 22 * scale),
        ),
      ),
      onChanged: previewMode
          ? null
          : (value) {
              final match = items.where((a) => a.id == value).firstOrNull;
              match?.onTap();
            },
      items: [
        for (final a in items)
          DropdownMenuItem(
            value: a.id,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                a.menuIcon,
                const SizedBox(width: 10),
                Flexible(child: Text(a.menuLabel)),
              ],
            ),
          ),
      ],
    );
  }
}

class _HomeNavPill extends StatefulWidget {
  final bool previewMode;
  final Widget Function(VoidCallback? onLongPress) childBuilder;

  const _HomeNavPill({required this.previewMode, required this.childBuilder});

  @override
  State<_HomeNavPill> createState() => _HomeNavPillState();
}

class _HomeNavPillState extends State<_HomeNavPill> {
  final _menuKey = GlobalKey<AppDropdownState<int>>();

  @override
  Widget build(BuildContext context) {
    return AppDropdown<int>(
      key: _menuKey,
      value: null,
      isExpanded: false,
      openOnTap: false,
      customTrigger: widget.childBuilder(
        widget.previewMode ? null : () => _menuKey.currentState?.openMenu(),
      ),
      onChanged: widget.previewMode
          ? null
          : (value) {
              if (value == 0) context.pushSettingsHome();
              if (value == 1) context.pushSettingsUi();
            },
      items: [
        DropdownMenuItem(
          value: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home_outlined, size: 18),
              const SizedBox(width: 10),
              Flexible(child: Text(context.t.settings.home)),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.view_comfortable_outlined, size: 18),
              const SizedBox(width: 10),
              Flexible(child: Text(context.t.settings.ui)),
            ],
          ),
        ),
      ],
    );
  }
}

class ShonenxShellModules {
  const ShonenxShellModules._();

  static Widget? buildItem({
    required BuildContext context,
    required WidgetRef ref,
    required ShellItem item,
    required ShellBarConfig config,
    required ShellTheme shellTheme,
    required ShellStyle style,
    required int activeIndex,
    required ValueChanged<int> onDestinationTap,
    required bool vertical,
    required bool previewMode,
    Set<int> hiddenNavBranches = const {},
    List<int> navOrder = ShellPrefs.defaultNavOrder,
  }) {
    final cs = Theme.of(context).colorScheme;
    final effectiveTheme = shellTheme.forBar(config);
    final scale = effectiveTheme.itemScale;

    switch (item) {
      case ShellItem.logo:
        return SvgIcon(
          shellLogoSvg,
          size: (22 * scale).clamp(18.0, 30.0),
          color: cs.primary,
        );
      case ShellItem.profile:
        return ShellProfileModule(
          style: style,
          previewMode: previewMode,
          size: (32 * scale).clamp(24.0, 44.0),
        );
      case ShellItem.greeting:
        if (vertical) return null;
        return ShellGreetingModule(scale: scale);
      case ShellItem.navGroup:
        return ShellDestinationsModule(
          shellTheme: effectiveTheme,
          activeIndex: activeIndex,
          onDestinationTap: onDestinationTap,
          vertical: vertical,
          previewMode: previewMode,
          hiddenNavBranches: hiddenNavBranches,
          navOrder: navOrder,
        );
      case ShellItem.navHome:
      case ShellItem.navSearch:
      case ShellItem.navLibrary:
      case ShellItem.navDownloads:
        final branch = item.branchIndex!;
        final allDestinations = navBarDestinations(context);
        if (branch < 0 || branch >= allDestinations.length) return null;
        final dest = allDestinations[branch];
        final isActive = activeIndex == dest.branchIndex;
        final outerR = effectiveTheme.innerRadius;
        final pressedR = BorderRadius.circular(
          (outerR * 0.55).clamp(8.0, 14.0),
        );
        final inactiveBg = _connectedInactiveBg(effectiveTheme, cs);
        final badgeCount = dest.branchIndex == 3
            ? activeDownloadsCount(ref)
            : 0;
        if (dest.branchIndex == 0) {
          return _HomeNavPill(
            previewMode: previewMode,
            childBuilder: (onLongPress) => ShellPill(
              shellTheme: effectiveTheme,
              icon: isActive ? dest.activeIcon : dest.icon,
              label: dest.label,
              active: isActive,
              vertical: vertical,
              radius: BorderRadius.circular(outerR),
              pressedRadius: pressedR,
              inactiveBg: inactiveBg,
              onTap: () => onDestinationTap(dest.branchIndex),
              onLongPress: onLongPress,
            ),
          );
        }
        return ShellPill(
          shellTheme: effectiveTheme,
          icon: isActive ? dest.activeIcon : dest.icon,
          label: dest.label,
          active: isActive,
          badgeCount: badgeCount,
          vertical: vertical,
          radius: BorderRadius.circular(outerR),
          pressedRadius: pressedR,
          inactiveBg: inactiveBg,
          onTap: () => onDestinationTap(dest.branchIndex),
        );
      case ShellItem.selectables:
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
      case ShellItem.actions:
        return ShellActionsModule(
          shellTheme: effectiveTheme,
          previewMode: previewMode,
          vertical: vertical,
        );
      case ShellItem.settings:
        return _ShellIconAction(
          tooltip: context.t.nav.settings,
          size: effectiveTheme.iconSize,
          scale: scale,
          icon: Icon(
            Icons.settings_outlined,
            size: effectiveTheme.iconSize,
            color: effectiveTheme.inactiveFg,
          ),
          onTap: previewMode ? null : () => context.pushSettings(),
        );
      case ShellItem.divider:
        return Container(
          width: vertical ? 20 : 1,
          height: vertical ? 1 : 20,
          color: cs.outlineVariant.withValues(alpha: 0.45),
        );
    }
  }

  static Widget buildDockedNav({
    required BuildContext context,
    required WidgetRef ref,
    required ShellBarConfig config,
    required ShellEdge effectiveEdge,
    required ShellTheme shellTheme,
    required int activeIndex,
    required ValueChanged<int> onDestinationTap,
    required bool previewMode,
    Set<int> hiddenNavBranches = const {},
    List<int> navOrder = ShellPrefs.defaultNavOrder,
  }) {
    final cs = Theme.of(context).colorScheme;
    final allDestinations = navBarDestinations(context);
    final destinations = [
      for (final branch in navOrder)
        if (!hiddenNavBranches.contains(branch) &&
            branch >= 0 &&
            branch < allDestinations.length)
          allDestinations[branch],
    ];
    if (destinations.isEmpty) return const SizedBox.shrink();

    final activeDownloads = activeDownloadsCount(ref);
    final selectedIdx = destinations.indexWhere(
      (d) => d.branchIndex == activeIndex,
    );
    final safeSelectedIdx = selectedIdx >= 0 ? selectedIdx : 0;
    final indicatorColor = shellTheme.activeBg == Colors.transparent
        ? Colors.transparent
        : shellTheme.activeBg;

    Widget iconFor(NavBarDestination d, bool selected) {
      final icon = Icon(
        selected ? d.activeIcon : d.icon,
        size: effectiveEdge.isVertical ? shellTheme.iconSize : null,
        color: selected ? shellTheme.activeFg : shellTheme.inactiveFg,
      );
      if (d.branchIndex != 3) return icon;
      return Badge(
        isLabelVisible: activeDownloads > 0,
        label: Text('$activeDownloads'),
        child: icon,
      );
    }

    if (effectiveEdge.isHorizontal) {
      return shellTheme.wrapBlur(
        radius: BorderRadius.zero,
        child: NavigationBar(
          height: (config.thickness + 16).clamp(52.0, 84.0),
          selectedIndex: safeSelectedIdx,
          onDestinationSelected: (i) =>
              onDestinationTap(destinations[i].branchIndex),
          backgroundColor: shellTheme.barColor,
          indicatorColor: indicatorColor,
          elevation: 0,
          labelBehavior: switch (shellTheme.navLabelMode) {
            ShellNavLabelMode.selected =>
              NavigationDestinationLabelBehavior.onlyShowSelected,
            ShellNavLabelMode.always =>
              NavigationDestinationLabelBehavior.alwaysShow,
            ShellNavLabelMode.hidden =>
              NavigationDestinationLabelBehavior.alwaysHide,
          },
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: iconFor(d, false),
                selectedIcon: iconFor(d, true),
                label: d.label,
              ),
          ],
        ),
      );
    }

    return shellTheme.wrapBlur(
      radius: BorderRadius.zero,
      child: NavigationRail(
        selectedIndex: safeSelectedIdx,
        onDestinationSelected: (i) =>
            onDestinationTap(destinations[i].branchIndex),
        backgroundColor: shellTheme.barColor,
        indicatorColor: indicatorColor,
        groupAlignment: 0.0,
        labelType: switch (shellTheme.navLabelMode) {
          ShellNavLabelMode.selected => NavigationRailLabelType.selected,
          ShellNavLabelMode.always => NavigationRailLabelType.all,
          ShellNavLabelMode.hidden => NavigationRailLabelType.none,
        },
        minWidth: config.thickness + 16,
        leading: config.has(ShellItem.logo)
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SvgIcon(shellLogoSvg, size: 24, color: cs.primary),
              )
            : null,
        trailing: config.has(ShellItem.actions)
            ? Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ShellActionsMenuButton(
                      color: shellTheme.inactiveFg,
                      previewMode: previewMode,
                      scale: config.itemScale,
                    ),
                  ),
                ),
              )
            : null,
        destinations: [
          for (final d in destinations)
            NavigationRailDestination(
              icon: iconFor(d, false),
              selectedIcon: iconFor(d, true),
              label: Text(d.label),
            ),
        ],
      ),
    );
  }
}
