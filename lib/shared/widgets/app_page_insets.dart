import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_floating_insets.dart';

abstract final class AppPageInsets {
  static const horizontal = 12.0;
  static const top = 8.0;
  static const paneGap = 28.0;
  static const sides = EdgeInsets.symmetric(horizontal: horizontal);

  static EdgeInsets sidesOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<AppPageInsetScope>()?.sides ??
              sides)
          .resolve(Directionality.of(context));

  static double bottomOf(BuildContext context) {
    final navigation = ShellFloatingInsets.of(context).bottom;
    return navigation > 0 ? navigation + 24 : 32;
  }

  static EdgeInsets scroll(
    BuildContext context, {
    double top = AppPageInsets.top,
    bool besideSidebar = false,
  }) {
    final direction = Directionality.of(context);
    var padding = sidesOf(
      context,
    ).copyWith(top: top, bottom: bottomOf(context));
    if (besideSidebar) {
      padding = direction == TextDirection.ltr
          ? padding.copyWith(left: 0)
          : padding.copyWith(right: 0);
    }
    return padding;
  }
}

class AppPageInsetScope extends InheritedWidget {
  const AppPageInsetScope({
    super.key,
    required this.sides,
    required super.child,
  });

  final EdgeInsetsGeometry sides;

  @override
  bool updateShouldNotify(AppPageInsetScope oldWidget) =>
      sides != oldWidget.sides;
}
