import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/router/nav_bar_destinations.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode_sheet.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_profile_sheet.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';
import 'package:shonenx/shared/widgets/svg_icon.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';

const String _logoSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 344 621" width="344" height="621"><path d="M 159.2 515.84Q 166.12 520.83 167.49 521.49C 172.06 523.67 180.09 528.8 184.78 531.41Q 219.92 550.94 256.51 573.47A 1.26 1.25 -65 0 1 257.04 574.94C 255.87 578.46 254.22 582.5 252.75 585.21Q 244.45 600.59 237.19 614.43A 1.33 1.33 31.71 0 1 235.24 614.89C 227.06 608.94 218.45 604.55 210.01 599.29C 193.4 588.93 176.06 579.32 155.06 567.44Q 147.18 562.98 109.83 540.2C 97.04 532.4 86.29 526.57 73.9 519.4C 67.14 515.48 59.22 509.59 54.8 506.16Q 54.63 506.03 53.92 505.17A 0.91 0.91 67.15 0 1 54.52 503.69C 60.1 503.08 64.95 502.84 71.02 501.17Q 72.33 500.81 89.35 496.55Q 101.66 493.46 119.05 486.77Q 137.28 479.76 159.61 468.85Q 169.97 463.78 194.14 448.57Q 198.69 445.7 203.85 441.87C 219.98 429.89 235.19 416.97 246.26 404Q 250.1 399.5 260.39 386.16Q 280.24 360.41 289.24 329.69C 290.71 324.68 291.56 318.79 293.35 313.14A 0.5 0.49 88.01 0 0 292.7 312.53Q 290.93 313.24 289.53 314.32Q 275.18 325.41 259.57 331.8Q 253.98 334.09 246.22 336.73Q 239.58 339 232.5 340.59Q 212.63 345.05 192.01 345.14C 163.09 345.26 137.23 342.19 111.5 345.5Q 101.69 346.76 85.79 351.67C 80.44 353.33 73.16 356.98 69.08 359.11Q 63.45 362.04 54.21 367.96C 38.89 377.77 24.21 389.7 11.41 401.64A 0.81 0.8 -24.97 0 1 10.06 401.15Q 9.21 394.22 7.25 384.01C 5.72 376.06 5.82 365.35 5.83 356.96C 5.86 341.18 8.01 324.22 11.39 308.04Q 14.69 292.21 19.24 279.7C 22.19 271.57 25.72 262.08 29.61 254.31Q 32.87 247.81 35.45 242.42Q 39.76 233.38 50.97 216.26C 53.81 211.94 56.73 208.45 61.34 202.34Q 76.35 182.46 86.83 172.09Q 96.85 162.16 116.13 146.15Q 131.98 132.99 154.15 121.9Q 162.54 117.71 167.51 115.15Q 175.65 110.95 184.9 107.93A 0.32 0.32 54.25 0 0 184.99 107.37Q 182.33 105.39 178.73 103.35C 172.05 99.55 165.01 94.17 157.69 90.11Q 146.18 83.73 135.21 77.62Q 111.34 64.32 87.3 50.43Q 84.4 48.75 81.78 46.31A 0.63 0.62 -53.26 0 1 81.67 45.54Q 85.61 38.72 86.2 37.41Q 87.74 33.95 99.41 6.47A 1.75 1.74 27.99 0 1 101.97 5.69C 114.9 14.13 130.42 22.13 141.64 29.15C 151.11 35.08 168.97 44.59 182.1 52.6Q 190.98 58.01 199.78 62.68C 210.79 68.52 220.93 75.29 231.78 81.46Q 252.65 93.31 277 108.02Q 284.11 112.32 290.07 118.21A 0.91 0.91 47.25 0 1 290.02 119.55C 287.31 121.87 284.93 122.89 280.88 123.51Q 247.19 128.65 215.87 140.86Q 212.75 142.08 201.12 147.24C 181.62 155.89 163.5 166.89 146.05 179.81C 138.72 185.24 130.26 192.64 122.61 200.38C 114.38 208.71 105.26 217.66 97.8 227.79Q 83.36 247.43 73.61 265.09Q 64.38 281.83 59.62 297.32Q 54.45 314.15 54.24 315.49Q 53.81 318.24 53.72 319.52A 0.38 0.38 77.97 0 0 54.27 319.88Q 63.41 315.06 73.47 310.47Q 81.63 306.75 89.01 305.29Q 97.8 303.54 98.69 303.33Q 104.48 301.98 108.42 301.7C 113.46 301.34 123.39 299.54 130.57 299.45Q 149.37 299.21 168.51 300.3Q 184.06 301.19 199.89 300.28Q 217.38 299.27 230.8 295.3Q 255.83 287.87 275.41 273.42Q 297.99 256.74 317.97 233.19C 320.97 229.66 323.49 227 326.37 223.13Q 327.87 221.12 331.33 217.94A 0.78 0.78 40.63 0 1 332.29 217.87Q 333.59 218.76 334.03 220.38Q 337.96 234.72 338.76 240.26C 339.88 248.14 341.36 254.57 341.61 261.32Q 342.17 276.24 341.73 293.34Q 341.55 300.31 340.36 307.22Q 340.27 307.75 338.3 321.06Q 337.3 327.8 333.27 342.67Q 330.48 353.01 326 363.61Q 316.75 385.56 308.39 399.67Q 304.94 405.5 298.25 415.44Q 293.4 422.66 286.92 430.38Q 266.06 455.23 239.53 474.52Q 238.21 475.47 228.14 482.31C 214.59 491.51 200.62 498.95 184.69 505.92Q 176.14 509.67 169.38 511.59C 165.34 512.74 162.76 514.23 159.29 515.31A 0.3 0.3 -35.58 0 0 159.2 515.84Z" fill="#ff0000"/></svg>';

class ShellBar extends ConsumerWidget {
  final ShellBarConfig config;
  final ShellEdge effectiveEdge;
  final int activeIndex;
  final ValueChanged<int> onDestinationTap;
  final bool previewMode;
  final bool isHighlighted;

  const ShellBar({
    super.key,
    required this.config,
    required this.effectiveEdge,
    required this.activeIndex,
    required this.onDestinationTap,
    this.previewMode = false,
    this.isHighlighted = false,
  });

  ({String label, IconData icon}) _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return (label: context.l10n.homeGoodMorning, icon: Icons.wb_twilight);
    }
    if (hour < 17) {
      return (
        label: context.l10n.homeGoodAfternoon,
        icon: Icons.wb_sunny_outlined,
      );
    }
    return (
      label: context.l10n.homeGoodEvening,
      icon: Icons.dark_mode_outlined,
    );
  }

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

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shellPrefs = ref.watch(shellPrefsProvider);
    final layoutMode = shellPrefs.layoutMode;
    final isDocked = layoutMode == ShellLayoutMode.docked;
    final isHug = layoutMode == ShellLayoutMode.hug;
    final shellTheme = ShellTheme.resolve(
      shellPrefs.style,
      cs,
      layoutMode: layoutMode,
      screenWidth: MediaQuery.sizeOf(context).width,
    );

    final destinations = navBarDestinations(context);
    final tasks = ref.watch(downloadTasksProvider).value ?? [];
    final activeDownloads = tasks
        .where(
          (t) => t.status.name == 'downloading' || t.status.name == 'pending',
        )
        .length;
    final selectables = ref
        .watch(navBarProvider)
        .selectablesForBranch(activeIndex);

    // Docked Material NavigationBar (horizontal)
    if (isDocked &&
        effectiveEdge.isHorizontal &&
        config.has(ShellModule.destinations) &&
        !config.has(ShellModule.spacer) &&
        config.modules.length <= 2) {
      return shellTheme.wrapBlur(
        radius: BorderRadius.zero,
        child: NavigationBar(
          height: shellTheme.horizontalNavBarHeight,
          selectedIndex: activeIndex,
          onDestinationSelected: onDestinationTap,
          backgroundColor: shellTheme.barColor,
          indicatorColor: shellTheme.activeBg == Colors.transparent
              ? Colors.transparent
              : shellTheme.activeBg,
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

    // Docked Material NavigationRail (vertical)
    if (isDocked &&
        effectiveEdge.isVertical &&
        config.has(ShellModule.destinations) &&
        !config.has(ShellModule.spacer) &&
        config.modules.length <= 2) {
      final railRadius = BorderRadius.circular(shellTheme.outerRadius);
      final rail = shellTheme.wrapBlur(
        radius: isDocked ? BorderRadius.zero : railRadius,
        child: NavigationRail(
          selectedIndex: activeIndex,
          onDestinationSelected: onDestinationTap,
          backgroundColor: shellTheme.barColor,
          indicatorColor: shellTheme.activeBg == Colors.transparent
              ? Colors.transparent
              : shellTheme.activeBg,
          groupAlignment: 0.0,
          labelType: NavigationRailLabelType.all,
          minWidth: shellTheme.sideRailWidth,
          leading: config.has(ShellModule.logo)
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: SvgIcon(_logoSvg, size: 24, color: cs.primary),
                )
              : null,
          trailing: config.has(ShellModule.actions)
              ? Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ActionsMenuButton(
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

      if (isDocked) return rail;
      return SafeArea(
        left: effectiveEdge == ShellEdge.left,
        right: effectiveEdge == ShellEdge.right,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: railRadius,
              boxShadow: shellTheme.shadow,
            ),
            child: rail,
          ),
        ),
      );
    }

    final profiles = ref.watch(trackerProfileProvider);
    final trackerType = ref.watch(primaryTrackerProvider.select((s) => s.type));
    final rawName = profiles[trackerType]?.username;
    final username = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : 'Guest';
    final avatarUrl = profiles[trackerType]?.avatarUrl;
    final greeting = _greeting(context);
    final avatarRadius = shellPrefs.style == ShellStyle.classic ? 10.0 : 999.0;

    Widget buildProfile() => InkWell(
      onTap: previewMode
          ? null
          : () => TrackerProfileSheet.show(context, trackerType: trackerType),
      borderRadius: BorderRadius.circular(avatarRadius),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(avatarRadius),
        child: TrackerAvatarWidget(imageUrl: avatarUrl, size: 32),
      ),
    );

    Widget buildGreetingText() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(greeting.icon, size: 11, color: cs.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                greeting.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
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
    );

    final discoveryPrefs = ref.watch(discoveryPrefsProvider);
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);
    final trackerTypeMeta = ref.watch(metadataSourceProvider).type;
    final isTrackerMode = discoveryPrefs.mode == MetadataMode.tracker;
    final discoveryTooltip = isTrackerMode
        ? (discoveryPrefs.metadataTrackerId == null
              ? 'Discovery mode: Auto (${trackerTypeMeta.displayName})'
              : 'Discovery mode: ${trackerTypeMeta.displayName}')
        : 'Discovery mode: Extensions';

    Widget buildActions({bool compactMenu = false}) {
      if (compactMenu || effectiveEdge.isVertical) {
        return _ActionsMenuButton(
          color: shellTheme.inactiveFg,
          previewMode: previewMode,
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: discoveryTooltip,
            icon: isTrackerMode
                ? trackerTypeMeta.getIconWidget(
                    size: 20,
                    color: shellTheme.activeFg,
                  )
                : Icon(
                    Icons.extension_outlined,
                    size: 20,
                    color: shellTheme.inactiveFg,
                  ),
            onPressed: previewMode
                ? null
                : () => DiscoveryModeSheet.show(context),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Calendar',
            icon: Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: shellTheme.inactiveFg,
            ),
            onPressed: previewMode ? null : () => context.pushCalendar(),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: context.l10n.settingsNotifications,
            icon: Badge(
              isLabelVisible: unreadNotifs > 0,
              label: Text('$unreadNotifs'),
              child: Icon(
                unreadNotifs > 0
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_outlined,
                size: 20,
                color: unreadNotifs > 0
                    ? shellTheme.activeFg
                    : shellTheme.inactiveFg,
              ),
            ),
            onPressed: previewMode
                ? null
                : () => context.pushSettingsNotifications(),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: context.l10n.settingsTitle,
            icon: Icon(
              Icons.settings_outlined,
              size: 20,
              color: shellTheme.inactiveFg,
            ),
            onPressed: previewMode ? null : () => context.pushSettings(),
          ),
        ],
      );
    }

    Widget buildPill({
      required IconData icon,
      required String label,
      required bool active,
      required bool vertical,
      required VoidCallback onTap,
      VoidCallback? onLongPress,
      int badgeCount = 0,
      bool alwaysShowLabel = false,
    }) {
      return AppPillNavItem(
        icon: icon,
        label: label,
        active: active,
        badgeCount: badgeCount,
        vertical: vertical,
        alwaysShowLabel: alwaysShowLabel,
        activeBg: shellTheme.activeBg,
        activeFg: shellTheme.activeFg,
        inactiveFg: shellTheme.inactiveFg,
        radius: BorderRadius.circular(shellTheme.innerRadius),
        iconSize: vertical ? shellTheme.iconSize : shellTheme.iconSize - 2,
        horizontalVPadding: shellTheme.horizontalItemVPadding,
        showDotIndicator: shellTheme.showDotIndicator,
        onTap: onTap,
        onLongPress: onLongPress,
      );
    }

    Widget buildNavItems({required bool vertical}) {
      final children = [
        for (var i = 0; i < destinations.length; i++)
          if (i == 0)
            _HomeNavPill(
              previewMode: previewMode,
              childBuilder: (onLongPress) => buildPill(
                icon: destinations[i].icon,
                label: destinations[i].label,
                active: activeIndex == i,
                badgeCount: 0,
                vertical: vertical,
                onTap: () => onDestinationTap(i),
                onLongPress: onLongPress,
              ),
            )
          else
            buildPill(
              icon: destinations[i].icon,
              label: destinations[i].label,
              active: activeIndex == i,
              badgeCount: i == 3 ? activeDownloads : 0,
              vertical: vertical,
              onTap: () => onDestinationTap(i),
            ),
      ];
      return vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: children)
          : Row(mainAxisSize: MainAxisSize.min, children: children);
    }

    Widget? buildSelectables({required bool vertical}) {
      if (selectables == null || selectables.items.isEmpty) return null;
      final children = [
        for (final item in selectables.items)
          buildPill(
            icon: item.icon,
            label: item.label,
            active: item.id == selectables.selectedId,
            vertical: vertical,
            alwaysShowLabel: !vertical,
            onTap: () => selectables.onSelected(item.id),
          ),
      ];
      if (vertical) {
        return Column(mainAxisSize: MainAxisSize.min, children: children);
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      );
    }

    Widget? renderModule(
      ShellModule m, {
      required bool vertical,
      required bool collapseActions,
      required bool hideGreeting,
    }) {
      switch (m) {
        case ShellModule.logo:
          return SvgIcon(_logoSvg, size: 22, color: cs.primary);
        case ShellModule.profile:
          return buildProfile();
        case ShellModule.greeting:
          if (vertical || hideGreeting) return null;
          return buildGreetingText();
        case ShellModule.destinations:
          return buildNavItems(vertical: vertical);
        case ShellModule.downloads:
          return buildPill(
            icon: activeIndex == 3
                ? Icons.download_rounded
                : Icons.download_outlined,
            label: context.l10n.navDownloads,
            active: activeIndex == 3,
            badgeCount: activeDownloads,
            vertical: vertical,
            onTap: () => onDestinationTap(3),
          );
        case ShellModule.selectables:
          return buildSelectables(vertical: vertical);
        case ShellModule.actions:
          return buildActions(compactMenu: collapseActions);
        case ShellModule.spacer:
          return null;
      }
    }

    // Build ordered segments: widget list (one island) or null (Spacer).
    List<List<Widget>?> buildSegments({
      required bool vertical,
      required bool collapseActions,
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
        final w = renderModule(
          m,
          vertical: vertical,
          collapseActions: collapseActions,
          hideGreeting: hideGreeting,
        );
        if (w != null) current.add(w);
      }
      if (current.isNotEmpty) segments.add(current);
      return segments;
    }

    if (effectiveEdge.isVertical) {
      final segments = buildSegments(
        vertical: true,
        collapseActions: true,
        hideGreeting: true,
      );
      final groups = segments.whereType<List<Widget>>().toList();
      if (groups.isEmpty) return const SizedBox.shrink();
      final hasSpacer = segments.contains(null);

      Widget buildVerticalIsland(List<Widget> items) {
        return ShellIsland(
          theme: shellTheme,
          layoutMode: layoutMode,
          edge: effectiveEdge,
          hugCurveRadius: shellPrefs.hugCurveRadius,
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            width: shellTheme.sideRailWidth - 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var j = 0; j < items.length; j++) ...[
                  if (j > 0) const SizedBox(height: 8),
                  items[j],
                ],
              ],
            ),
          ),
        );
      }

      final Widget verticalContent;
      if (!hasSpacer) {
        final island = SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: buildVerticalIsland(groups.first),
        );
        if (isDocked) {
          return Container(
            width: shellTheme.sideRailWidth,
            color: shellTheme.barColor,
            child: Center(child: island),
          );
        }
        if (isHug) {
          return Center(widthFactor: 1.0, child: island);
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
        verticalContent = Align(alignment: singleAlign, child: island);
      } else {
        final mainAlign = switch (config.alignment) {
          ShellBarAlignment.start => MainAxisAlignment.start,
          ShellBarAlignment.center => MainAxisAlignment.center,
          ShellBarAlignment.end => MainAxisAlignment.end,
          ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
        };
        final useFlexSpacers =
            config.alignment == ShellBarAlignment.spaceBetween;
        verticalContent = LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: mainAlign,
                    children: useFlexSpacers
                        ? [
                            for (final seg in segments)
                              if (seg == null)
                                const Spacer()
                              else
                                buildVerticalIsland(seg),
                          ]
                        : [
                            for (var i = 0; i < groups.length; i++) ...[
                              if (i > 0) const SizedBox(height: 12),
                              buildVerticalIsland(groups[i]),
                            ],
                          ],
                  ),
                ),
              ),
            );
          },
        );
        if (isDocked) {
          return Container(
            width: shellTheme.sideRailWidth,
            color: shellTheme.barColor,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: verticalContent,
          );
        }
        if (isHug) {
          return Center(widthFactor: 1.0, child: verticalContent);
        }
      }

      return SafeArea(
        left: effectiveEdge == ShellEdge.left,
        right: effectiveEdge == ShellEdge.right,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: shellTheme.floatingEdgeMargin,
            vertical: shellTheme.floatingEdgeMargin,
          ),
          child: verticalContent,
        ),
      );
    }

    // Horizontal bar (Top or Bottom) — honors module order + spacers!
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final tight = w < 320;
        final mergeIslands = w < (isHug ? 410 : 320);
        final segments = buildSegments(
          vertical: false,
          collapseActions: tight,
          hideGreeting: tight,
        );
        final groups = segments.whereType<List<Widget>>().toList();
        final hasSpacer = segments.contains(null);

        if (groups.isEmpty) return const SizedBox.shrink();

        final horizontalPad = isDocked ? 24.0 : (isHug ? 20.0 : 24.0);
        final availWidth = (w - horizontalPad).clamp(0.0, double.infinity);

        Widget buildFloatingIsland(List<Widget> items) => ShellIsland(
          theme: shellTheme,
          layoutMode: layoutMode,
          edge: effectiveEdge,
          hugCurveRadius: shellPrefs.hugCurveRadius,
          padding: const EdgeInsets.all(5),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var j = 0; j < items.length; j++) ...[
                  if (j > 0) const SizedBox(width: 8),
                  items[j],
                ],
              ],
            ),
          ),
        );

        if (!isDocked &&
            !isHug &&
            hasSpacer &&
            groups.length > 1 &&
            config.stackMode != ShellStackMode.row) {
          final overflowDir = effectiveEdge == ShellEdge.bottom
              ? VerticalDirection.up
              : VerticalDirection.down;

          if (config.stackMode == ShellStackMode.stack) {
            final ordered = effectiveEdge == ShellEdge.bottom
                ? groups.reversed.toList()
                : groups;
            return SafeArea(
              top: effectiveEdge == ShellEdge.top,
              bottom: effectiveEdge == ShellEdge.bottom,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: shellTheme.floatingEdgeMargin + 2,
                  vertical: shellTheme.floatingEdgeMargin,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 0; i < ordered.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      buildFloatingIsland(ordered[i]),
                    ],
                  ],
                ),
              ),
            );
          }

          // Auto: packs as many islands per row as fit, wrapping only the overflow.
          final wrapAlign = switch (config.alignment) {
            ShellBarAlignment.start => WrapAlignment.start,
            ShellBarAlignment.center => WrapAlignment.center,
            ShellBarAlignment.end => WrapAlignment.end,
            ShellBarAlignment.spaceBetween => WrapAlignment.spaceBetween,
          };
          return SafeArea(
            top: effectiveEdge == ShellEdge.top,
            bottom: effectiveEdge == ShellEdge.bottom,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: shellTheme.floatingEdgeMargin + 2,
                vertical: shellTheme.floatingEdgeMargin,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: wrapAlign,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  verticalDirection: overflowDir,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < groups.length; i++)
                      if (i > 0 && groups[i].length > 1 && w < 540)
                        for (final item in groups[i])
                          buildFloatingIsland([item])
                      else
                        buildFloatingIsland(groups[i]),
                  ],
                ),
              ),
            ),
          );
        }

        if (!hasSpacer || mergeIslands) {
          final all = [for (final g in groups) ...g];
          final merged = ShellIsland(
            theme: shellTheme,
            layoutMode: layoutMode,
            edge: effectiveEdge,
            hugCurveRadius: shellPrefs.hugCurveRadius,
            padding: const EdgeInsets.all(5),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < all.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    all[i],
                  ],
                ],
              ),
            ),
          );
          final hAlign = switch (config.alignment) {
            ShellBarAlignment.start => Alignment.centerLeft,
            ShellBarAlignment.end => Alignment.centerRight,
            ShellBarAlignment.center || ShellBarAlignment.spaceBetween =>
              isDocked ? Alignment.centerLeft : Alignment.center,
          };
          if (isDocked) {
            return shellTheme.wrapBlur(
              radius: BorderRadius.zero,
              child: Container(
                color: shellTheme.barColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Align(alignment: hAlign, child: merged),
              ),
            );
          }
          if (isHug) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Align(
                alignment: switch (config.alignment) {
                  ShellBarAlignment.start => Alignment.topLeft,
                  ShellBarAlignment.end => Alignment.topRight,
                  ShellBarAlignment.center ||
                  ShellBarAlignment.spaceBetween => Alignment.topCenter,
                },
                child: merged,
              ),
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
              child: Align(alignment: hAlign, heightFactor: 1.0, child: merged),
            ),
          );
        }

        final hMainAlign = switch (config.alignment) {
          ShellBarAlignment.start => MainAxisAlignment.start,
          ShellBarAlignment.center => MainAxisAlignment.center,
          ShellBarAlignment.end => MainAxisAlignment.end,
          ShellBarAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
        };
        final useHorizontalFlex =
            config.alignment == ShellBarAlignment.spaceBetween;

        Widget buildHorizontalIsland(List<Widget> seg) => ShellIsland(
          theme: shellTheme,
          layoutMode: layoutMode,
          edge: effectiveEdge,
          hugCurveRadius: shellPrefs.hugCurveRadius,
          padding: const EdgeInsets.all(5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var j = 0; j < seg.length; j++) ...[
                if (j > 0) const SizedBox(width: 10),
                seg[j],
              ],
            ],
          ),
        );

        final row = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: availWidth),
            child: IntrinsicWidth(
              child: Row(
                mainAxisAlignment: hMainAlign,
                crossAxisAlignment: isHug
                    ? (effectiveEdge == ShellEdge.top
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end)
                    : CrossAxisAlignment.center,
                children: useHorizontalFlex
                    ? [
                        for (final seg in segments)
                          if (seg == null)
                            const Spacer()
                          else
                            buildHorizontalIsland(seg),
                      ]
                    : [
                        for (var i = 0; i < groups.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          buildHorizontalIsland(groups[i]),
                        ],
                      ],
              ),
            ),
          ),
        );

        if (isDocked) {
          return shellTheme.wrapBlur(
            radius: BorderRadius.zero,
            child: Container(
              color: shellTheme.barColor,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: row,
            ),
          );
        }
        if (isHug) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: row,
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
            child: row,
          ),
        );
      },
    );
  }
}

class _ActionsMenuButton extends ConsumerWidget {
  final Color color;
  final bool previewMode;

  const _ActionsMenuButton({required this.color, required this.previewMode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final discoveryPrefs = ref.watch(discoveryPrefsProvider);
    final trackerTypeMeta = ref.watch(metadataSourceProvider).type;
    final isTrackerMode = discoveryPrefs.mode == MetadataMode.tracker;
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);

    return AppDropdown<int>(
      value: null,
      isExpanded: false,
      customTrigger: Padding(
        padding: const EdgeInsets.all(6),
        child: Badge(
          isLabelVisible: unreadNotifs > 0,
          label: Text('$unreadNotifs'),
          child: Icon(Icons.menu_rounded, color: color, size: 22),
        ),
      ),
      onChanged: previewMode
          ? null
          : (value) {
              switch (value) {
                case 0:
                  DiscoveryModeSheet.show(context);
                case 1:
                  context.pushCalendar();
                case 2:
                  context.pushSettingsNotifications();
                case 3:
                  context.pushSettings();
              }
            },
      items: [
        DropdownMenuItem(
          value: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              isTrackerMode
                  ? trackerTypeMeta.getIconWidget(size: 18, color: cs.primary)
                  : Icon(Icons.extension_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  isTrackerMode
                      ? 'Discovery (${trackerTypeMeta.displayName})'
                      : 'Discovery (Source)',
                ),
              ),
            ],
          ),
        ),
        const DropdownMenuItem(
          value: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_month_outlined, size: 18),
              SizedBox(width: 10),
              Text('Calendar'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 2,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: unreadNotifs > 0,
                label: Text('$unreadNotifs'),
                child: const Icon(Icons.notifications_outlined, size: 18),
              ),
              const SizedBox(width: 10),
              Flexible(child: Text(context.l10n.settingsNotifications)),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 3,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.settings_outlined, size: 18),
              const SizedBox(width: 10),
              Text(context.l10n.settingsTitle),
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
              Flexible(child: Text(context.l10n.settingsHome)),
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
              Flexible(child: Text(context.l10n.settingsUi)),
            ],
          ),
        ),
      ],
    );
  }
}
