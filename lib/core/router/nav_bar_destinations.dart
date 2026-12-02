import 'package:material_ui/material_ui.dart';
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
      Icons.home_outlined,
      l10n.navHome,
      activeIcon: Icons.home_rounded,
    ),
    NavBarDestination(Icons.search_rounded, l10n.navSearch),
    NavBarDestination(
      Icons.library_books_outlined,
      l10n.navLibrary,
      activeIcon: Icons.library_books_rounded,
    ),
  ];
}
