import 'package:material_ui/material_ui.dart';

/// Scales controls inside the actual player viewport.
class PlayerControlsViewport extends StatelessWidget {
  const PlayerControlsViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mediaQuery = MediaQuery.of(context);
        final size = constraints.biggest;
        final scale = size.width > 1200
            ? 1.2
            : size.width > 800
            ? 1.1
            : 1.0;
        final controlSize = size / scale;

        return SizedBox.fromSize(
          size: size,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox.fromSize(
              size: controlSize,
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  size: controlSize,
                  padding: mediaQuery.padding / scale,
                  viewPadding: mediaQuery.viewPadding / scale,
                  viewInsets: mediaQuery.viewInsets / scale,
                  systemGestureInsets: mediaQuery.systemGestureInsets / scale,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
