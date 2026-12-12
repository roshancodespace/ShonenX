import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/player/presentation/widgets/gesture_overlay.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

void main() {
  testWidgets(
    'single taps show controls immediately and center double taps play',
    (tester) async {
      final gestures = await _mountOverlay(tester);

      await tester.tapAt(const Offset(400, 300));
      expect(gestures.controlsVisible, isTrue);
      expect(gestures.pendingTap, isTrue);
      expect(gestures.playPauseCount, 0);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(const Offset(400, 300));
      expect(gestures.controlsVisible, isFalse);
      expect(gestures.pendingTap, isFalse);
      expect(gestures.playPauseCount, 1);

      await tester.tapAt(const Offset(400, 300));
      await tester.pump(const Duration(milliseconds: 250));
      expect(gestures.controlsVisible, isTrue);
      expect(gestures.pendingTap, isFalse);
    },
  );

  testWidgets('edge double taps seek and rapid taps continue the seek', (
    tester,
  ) async {
    final gestures = await _mountOverlay(tester);
    const edge = Offset(700, 300);

    await tester.tapAt(edge);
    expect(gestures.controlsVisible, isTrue);
    expect(gestures.seeks, isEmpty);
    await tester.tapAt(edge);
    expect(gestures.controlsVisible, isFalse);
    await tester.tapAt(edge);
    expect(gestures.seeks, List.filled(2, const Duration(seconds: 10)));

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _GestureState {
  bool controlsVisible = false;
  bool pendingTap = false;
  int playPauseCount = 0;
  final seeks = <Duration>[];
}

Future<_GestureState> _mountOverlay(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final state = _GestureState();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: MaterialApp(
        home: SizedBox.expand(
          child: PlayerGestureOverlay(
            controlsVisible: () => state.controlsVisible,
            onToggleControls: () =>
                state.controlsVisible = !state.controlsVisible,
            onShowControls: () => state.controlsVisible = true,
            onHideControls: () => state.controlsVisible = false,
            onTapSequenceChanged: (active) => state.pendingTap = active,
            onTogglePlayPause: () => state.playPauseCount++,
            onSeek: state.seeks.add,
            onSetSpeed: (_) {},
          ),
        ),
      ),
    ),
  );
  return state;
}
