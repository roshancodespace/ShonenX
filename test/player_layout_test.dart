import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

void main() {
  test('original layout retains the existing order and sizes', () {
    final layout = PlayerLayout.decode(PlayerLayout.original.encode());
    expect(layout.center, PlayerLayout.centerControls);
    expect(layout.left, PlayerLayout.leftControls);
    expect(layout.right, PlayerLayout.rightControls);
    expect(layout.centerScale, 1);
    expect(layout.overlayStrength, 1);
    expect(layout.seekHeight, 8);
    expect(layout.showTitle, isTrue);
  });

  test('import validates controls, required actions and style bounds', () {
    final layout = PlayerLayout.fromJson({
      'version': 1,
      'center': ['next', 'next', 'unknown'],
      'left': ['audio', 'fullscreen', 'audio'],
      'right': ['fullscreen', 'audio'],
      'hidden': ['fullscreen', 'lock', 'audio'],
      'seekHeight': 99,
      'centerScale': 0,
    });
    expect(layout.center, [PlayerControl.next, PlayerControl.playPause]);
    expect(layout.left, contains(PlayerControl.audio));
    expect(layout.right, isNot(contains(PlayerControl.audio)));
    expect(layout.hidden, [PlayerControl.audio]);
    expect(layout.seekHeight, 12);
    expect(layout.centerScale, 0.65);
    expect(() => PlayerLayout.fromJson({'version': 3}), throwsFormatException);
  });

  test('v2 presets differ by placement and survive round trip', () {
    expect(PlayerLayout.cinema.regionOf(PlayerControl.title), PlayerRegion.aboveStart);
    expect(PlayerLayout.anime.regionOf(PlayerControl.title), PlayerRegion.topStart);
    expect(PlayerLayout.studio.regionOf(PlayerControl.playPause), PlayerRegion.bottomStart);
    for (final preset in [PlayerLayout.cinema, PlayerLayout.anime, PlayerLayout.studio]) {
      final decoded = PlayerLayout.decode(preset.encode());
      expect(decoded.toJson(), preset.toJson());
      expect(decoded.regions!.values.expand((v) => v).toSet(), containsAll(PlayerLayout.requiredControls));
    }
  });

  test('moving, styling and removing preserve unique controls and required actions', () {
    final layout = PlayerLayout.original.editable()
        .move(PlayerControl.playPause, PlayerRegion.bottomStart, before: PlayerControl.time)
        .move(PlayerControl.rewind, PlayerRegion.center)
        .remove(PlayerControl.audio)
        .remove(PlayerControl.lock)
        .copyWith(styles: {PlayerControl.playPause: const PlayerControlStyle(
          size: 36, shape: PlayerControlShape.circle, label: true, color: 0xff80bfff)});
    final decoded = PlayerLayout.decode(layout.encode());
    final controls = decoded.regions!.values.expand((v) => v).toList();
    expect(controls.length, controls.toSet().length);
    expect(decoded.inRegion(PlayerRegion.bottomStart).first, PlayerControl.playPause);
    expect(decoded.regionOf(PlayerControl.rewind), PlayerRegion.center);
    expect(decoded.regionOf(PlayerControl.audio), isNull);
    expect(decoded.regionOf(PlayerControl.lock), isNotNull);
    expect(decoded.styleFor(PlayerControl.playPause).toJson(), layout.styleFor(PlayerControl.playPause).toJson());
  });

  test('v2 import ignores unknown controls, deduplicates and restores required actions', () {
    final decoded = PlayerLayout.fromJson({
      'version': 2, 'regions': {
        'center': ['playPause', 'unknown', 'playPause'],
        'topStart': ['playPause'],
      },
      'styles': {'playPause': {'size': 999, 'shape': 'unknown', 'color': -1}},
    });
    expect(decoded.inRegion(PlayerRegion.center), isEmpty);
    expect(decoded.inRegion(PlayerRegion.topStart), contains(PlayerControl.playPause));
    expect(decoded.regions!.values.expand((v) => v), containsAll(PlayerLayout.requiredControls));
    expect(decoded.styleFor(PlayerControl.playPause).size, 48);
    expect(decoded.styleFor(PlayerControl.playPause).color, isNull);
    expect(PlayerLayout.decode(PlayerLayout.original.encode()).regions, isNull);
  });

  test('saved layouts and active layout survive provider recreation', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    ProviderContainer container() => ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(storage)],
    );
    final first = container();
    final layout = PlayerLayout.cinema.copyWith(name: 'My layout');
    await first.read(playerLayoutProvider.notifier).select(layout, save: true);
    first.dispose();
    final second = container();
    addTearDown(second.dispose);
    expect(second.read(playerLayoutProvider).name, 'My layout');
    expect(second.read(playerLayoutProvider.notifier).saved.single.name, 'My layout');
  });
}
