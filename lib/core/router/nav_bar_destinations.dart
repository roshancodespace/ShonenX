import 'package:flutter/cupertino.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';

class NavBarDestination {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavBarDestination(
    this.icon,
    this.label, {
    IconData? activeIcon,
  }) : activeIcon = activeIcon ?? icon;
}

List<NavBarDestination> navBarDestinations(BuildContext context) {
  final l10n = context.l10n;
  return [
    NavBarDestination(
      CupertinoIcons.house,
      l10n.navHome,
      activeIcon: CupertinoIcons.house_fill,
    ),
    NavBarDestination(CupertinoIcons.search, l10n.navSearch),
    NavBarDestination(
      CupertinoIcons.collections,
      l10n.navLibrary,
      activeIcon: CupertinoIcons.collections_solid,
    ),
  ];
}
