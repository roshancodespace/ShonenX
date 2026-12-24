import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';

class NavBarDestination {
  final int branchIndex;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavBarDestination(
    this.icon,
    this.label, {
    required this.branchIndex,
    IconData? activeIcon,
  }) : activeIcon = activeIcon ?? icon;
}

List<NavBarDestination> navBarDestinations(BuildContext context) {
  final t = context.t;
  return [
    NavBarDestination(
      Icons.home_outlined,
      t.nav.home,
      branchIndex: 0,
      activeIcon: Icons.home_rounded,
    ),
    NavBarDestination(Icons.search_rounded, t.nav.search, branchIndex: 1),
    NavBarDestination(
      Icons.library_books_outlined,
      t.nav.library,
      branchIndex: 2,
      activeIcon: Icons.library_books_rounded,
    ),
    NavBarDestination(
      Icons.download_outlined,
      t.nav.downloads,
      branchIndex: 3,
      activeIcon: Icons.download_rounded,
    ),
  ];
}
