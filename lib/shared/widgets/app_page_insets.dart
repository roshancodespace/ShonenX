import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_floating_insets.dart';

abstract final class AppPageInsets {
  static const horizontal = 12.0;
  static const top = 8.0;
  static const paneGap = 28.0;
  static const sides = EdgeInsets.symmetric(horizontal: horizontal);

  static double bottomOf(BuildContext context) {
    final navigation = ShellFloatingInsets.of(context).bottom;
    return navigation > 0 ? navigation + 24 : 32;
  }

  static EdgeInsets scroll(
    BuildContext context, {
    double top = AppPageInsets.top,
    bool besideSidebar = false,
  }) => EdgeInsetsDirectional.fromSTEB(
    besideSidebar ? 0 : horizontal,
    top,
    horizontal,
    bottomOf(context),
  ).resolve(Directionality.of(context));
}
