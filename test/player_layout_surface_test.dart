import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_surface.dart';
import 'package:shonenx/features/player/presentation/widgets/progress_bar.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

void main() {
  testWidgets('shared surface supports playback and editor placement', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    var layout = PlayerLayout.studio;
    var taps = 0;
    PlayerControl? selected;
    PlayerRegion? destination;
    Future<void> mount({required bool editing}) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(storage)],
        child: MaterialApp(home: Scaffold(body: Center(child: SizedBox(
          width: 720, height: 405,
          child: PlayerLayoutSurface(
            layout: layout,
            actions: {for (final c in PlayerControl.values)
              c: AppActionItem(icon: Icons.play_arrow, tooltip: c.label, onTap: () => taps++)},
            specials: const {},
            timeline: PlayerTimeline(value: 0.4, buffer: 0.7, max: 1,
              trackHeight: layout.seekHeight, layout: layout),
            onSelect: editing ? (c) => selected = c : null,
            onMove: editing ? (c, region, before) {
              destination = region;
              layout = layout.move(c, region, before: before);
            } : null,
          ),
        )))),
      ));
      await tester.pumpAndSettle();
    }
    await mount(editing: false);
    final playbackControl = find.byWidgetPredicate(
      (widget) => widget is AppActionButtonGroup &&
          widget.items.length == 1 &&
          widget.items.single.tooltip == PlayerControl.playPause.label,
    );
    expect(playbackControl, findsOneWidget);
    await tester.tap(playbackControl);
    expect(taps, 1);
    await mount(editing: true);
    final control = find.byKey(const ValueKey(PlayerControl.playPause));
    await tester.tap(control);
    expect(selected, PlayerControl.playPause);
    expect(taps, 1);
    final gesture = await tester.startGesture(tester.getCenter(control));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(tester.getCenter(find.byKey(const ValueKey(PlayerRegion.center))));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(destination, PlayerRegion.center);
    expect(layout.regionOf(PlayerControl.playPause), PlayerRegion.center);
    expect(tester.takeException(), isNull);
  });
}
