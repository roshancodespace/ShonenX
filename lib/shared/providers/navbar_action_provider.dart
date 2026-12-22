import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NavBarSelectableItem {
  final int badgeCount;
  final String id;
  final String label;
  final IconData icon;

  const NavBarSelectableItem({
    this.badgeCount = 0,
    required this.id,
    required this.label,
    required this.icon,
  });
}

class NavBarSelectables {
  final List<NavBarSelectableItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const NavBarSelectables({
    required this.items,
    required this.selectedId,
    required this.onSelected,
  });
}

class NavBarState {
  final Widget? customBar;
  final NavBarSelectables? globalSelectables;
  final Map<int, NavBarSelectables> branchSelectables;

  const NavBarState({
    this.customBar,
    this.globalSelectables,
    this.branchSelectables = const {},
  });

  NavBarSelectables? selectablesForBranch(int currentIndex) =>
      globalSelectables ?? branchSelectables[currentIndex];
}

class NavBarNotifier extends Notifier<NavBarState> {
  @override
  NavBarState build() => const NavBarState();

  void replace(Widget customBar) => state = NavBarState(
    customBar: customBar,
    globalSelectables: state.globalSelectables,
    branchSelectables: state.branchSelectables,
  );

  void hide() => replace(const SizedBox.shrink());

  void restore() => state = const NavBarState();

  void setSelectables(NavBarSelectables selectables, {int? branchIndex}) {
    if (branchIndex != null) {
      state = NavBarState(
        customBar: state.customBar,
        globalSelectables: state.globalSelectables,
        branchSelectables: {...state.branchSelectables, branchIndex: selectables},
      );
    } else {
      state = NavBarState(
        customBar: state.customBar,
        globalSelectables: selectables,
        branchSelectables: state.branchSelectables,
      );
    }
  }

  void clearSelectables({int? branchIndex}) {
    if (branchIndex != null) {
      if (!state.branchSelectables.containsKey(branchIndex)) return;
      final next = Map<int, NavBarSelectables>.from(state.branchSelectables)
        ..remove(branchIndex);
      state = NavBarState(
        customBar: state.customBar,
        globalSelectables: state.globalSelectables,
        branchSelectables: next,
      );
    } else if (state.globalSelectables != null) {
      state = NavBarState(
        customBar: state.customBar,
        globalSelectables: null,
        branchSelectables: state.branchSelectables,
      );
    }
  }
}

final navBarProvider = NotifierProvider.autoDispose<NavBarNotifier, NavBarState>(
  NavBarNotifier.new,
);
