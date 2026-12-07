import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';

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
  final l10n = context.l10n;
  return [
    NavBarDestination(
      Icons.home_outlined,
      l10n.navHome,
      branchIndex: 0,
      activeIcon: Icons.home_rounded,
    ),
    NavBarDestination(
      Icons.search_rounded,
      l10n.navSearch,
      branchIndex: 1,
    ),
    NavBarDestination(
      Icons.library_books_outlined,
      l10n.navLibrary,
      branchIndex: 2,
      activeIcon: Icons.library_books_rounded,
    ),
    NavBarDestination(
      Icons.download_outlined,
      l10n.navDownloads,
      branchIndex: 3,
      activeIcon: Icons.download_rounded,
    ),
  ];
}
