import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/tracking/presentation/profile/profile_screen.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';

class TvNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const TvNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Row(
          children: [
            Text(
              t.tv.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(width: 32),
            _TvTabItem(
              label: t.tv.home,
              isSelected: selectedIndex == 0,
              onTap: () => onTabSelected(0),
            ),
            const SizedBox(width: 12),
            _TvTabItem(
              label: t.tv.discover,
              isSelected: selectedIndex == 1,
              onTap: () => onTabSelected(1),
            ),
            const SizedBox(width: 12),
            _TvTabItem(
              label: t.tv.library,
              isSelected: selectedIndex == 2,
              onTap: () => onTabSelected(2),
            ),
            const SizedBox(width: 12),
            _TvTabItem(
              label: t.tv.settings,
              isSelected: false,
              onTap: () => context.pushSettings(),
            ),
            const Spacer(),
            const _TvDiscoveryModeButton(),
            const SizedBox(width: 12),
            const _TvProfileButton(),
          ],
        ),
      ),
    );
  }
}

class _TvDiscoveryModeButton extends ConsumerWidget {
  const _TvDiscoveryModeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(selectedDiscoverySourcesProvider);
    final unique = {for (final source in sources) source.key: source}.values
        .toList();
    final cs = ColorScheme.of(context);
    final radius = GlobalUI.uiRoundness;
    final display = discoveryDisplaySource(
      unique,
      primaryTrackerId: ref.watch(
        trackingPrefsProvider.select((p) => p.primaryTracker.id),
      ),
    );
    final label = display?.name ?? context.t.extensions.sourcesTitle;

    return AppFocusHover(
      onTap: () => DiscoverySourcesSheet.show(context),
      builder: (context, isFocused, isHovered) {
        final active = isFocused || isHovered;
        final fgColor = isFocused ? cs.surface : cs.onSurface;
        final iconColor = isFocused ? cs.surface : cs.primary;

        return InkWell(
          onTap: () => DiscoverySourcesSheet.show(context),
          borderRadius: BorderRadius.circular(radius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isFocused
                  ? cs.onSurface
                  : (isHovered
                        ? cs.surfaceContainerHighest
                        : cs.surfaceContainerHighest.withValues(alpha: 0.5)),
              borderRadius: BorderRadius.circular(radius),
              border: isFocused
                  ? Border.all(
                      color: cs.primary,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.25),
                      width: 1,
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (display != null)
                  SourceAvatarIcon(source: display, size: 16, color: iconColor)
                else
                  Icon(
                    Icons.travel_explore_rounded,
                    size: 16,
                    color: iconColor,
                  ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: active ? FontWeight.bold : FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TvProfileButton extends ConsumerWidget {
  const _TvProfileButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(trackerProfileProvider);
    final primaryTrackerType = ref.watch(
      primaryTrackerProvider.select((s) => s.type),
    );
    final profile = profiles[primaryTrackerType];
    final cs = ColorScheme.of(context);
    final radius = GlobalUI.uiRoundness;

    final username = profile?.username.isNotEmpty == true
        ? profile!.username
        : 'Guest';
    final avatarUrl = profile?.avatarUrl;

    void openProfile() {
      ProfileScreen.open(context, trackerType: primaryTrackerType);
    }

    return AppFocusHover(
      onTap: openProfile,
      builder: (context, isFocused, isHovered) {
        final active = isFocused || isHovered;
        final fgColor = isFocused ? cs.surface : cs.onSurface;

        return InkWell(
          onTap: openProfile,
          borderRadius: BorderRadius.circular(radius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isFocused
                  ? cs.onSurface
                  : (isHovered
                        ? cs.surfaceContainerHighest
                        : cs.surfaceContainerHighest.withValues(alpha: 0.5)),
              borderRadius: BorderRadius.circular(radius),
              border: isFocused
                  ? Border.all(
                      color: cs.primary,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.25),
                      width: 1,
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    (radius * 0.5).clamp(2.0, 16.0),
                  ),
                  child: TrackerAvatarWidget(imageUrl: avatarUrl, size: 26),
                ),
                const SizedBox(width: 8),
                Text(
                  username,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: active ? FontWeight.bold : FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TvTabItem extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TvTabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_TvTabItem> createState() => _TvTabItemState();
}

class _TvTabItemState extends State<_TvTabItem> {
  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final radius = GlobalUI.uiRoundness;
    return AppFocusHover(
      onTap: widget.onTap,
      builder: (context, isFocused, isHovered) {
        return InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isFocused
                  ? cs.onSurface
                  : widget.isSelected
                  ? cs.primary
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              border: isFocused
                  ? Border.all(
                      color: cs.primary,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : null,
            ),
            child: Text(
              widget.label,
              style: TextStyle(
                color: isFocused
                    ? cs.surface
                    : widget.isSelected
                    ? cs.onPrimary
                    : cs.onSurfaceVariant,
                fontWeight: isFocused ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    );
  }
}
