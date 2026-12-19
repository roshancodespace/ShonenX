import 'package:material_ui/material_ui.dart';

class ShellFloatingInsets extends InheritedWidget {
  final EdgeInsets insets;

  const ShellFloatingInsets({
    super.key,
    required this.insets,
    required super.child,
  });

  static EdgeInsets of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShellFloatingInsets>()
          ?.insets ??
      EdgeInsets.zero;

  @override
  bool updateShouldNotify(ShellFloatingInsets oldWidget) =>
      insets != oldWidget.insets;
}
