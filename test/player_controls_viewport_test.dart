import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls_viewport.dart';
import 'package:shonenx/shared/widgets/app_title_bar.dart';

void main() {
  testWidgets('Scaled controls stay inside the window content viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1536, 864);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final showTitleBar = ValueNotifier(true);
    addTearDown(showTitleBar.dispose);
    var taps = 0;
    Size? contentSize;
    Size? controlsSize;
    const topKey = ValueKey('top');
    const bottomKey = ValueKey('bottom');

    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<bool>(
          valueListenable: showTitleBar,
          builder: (context, showBar, _) => Column(
            children: [
              if (showBar) const SizedBox(height: 36),
              Expanded(
                child: WindowContentViewport(
                  child: Builder(
                    builder: (context) {
                      contentSize = MediaQuery.sizeOf(context);
                      return PlayerControlsViewport(
                        child: Builder(
                          builder: (context) {
                            controlsSize = MediaQuery.sizeOf(context);
                            return Stack(
                              children: [
                                const Positioned(
                                  top: 0,
                                  left: 0,
                                  child: SizedBox(
                                    key: topKey,
                                    width: 40,
                                    height: 20,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    key: bottomKey,
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => taps++,
                                    child: const SizedBox(width: 40, height: 20),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(contentSize, const Size(1536, 828));
    expect(controlsSize!.height, closeTo(828 / 1.2, 0.01));
    expect(tester.getRect(find.byKey(topKey)).top, closeTo(36, 0.01));
    expect(tester.getRect(find.byKey(bottomKey)).bottom, closeTo(864, 0.01));
    await tester.tap(find.byKey(bottomKey));
    expect(taps, 1);

    showTitleBar.value = false;
    await tester.pumpAndSettle();
    expect(contentSize, const Size(1536, 864));
    expect(tester.getRect(find.byKey(topKey)).top, closeTo(0, 0.01));
    expect(tester.getRect(find.byKey(bottomKey)).bottom, closeTo(864, 0.01));

    showTitleBar.value = true;
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(topKey)).top, closeTo(36, 0.01));
    await tester.tap(find.byKey(bottomKey));
    expect(taps, 2);
  });
}
