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
    expect(() => PlayerLayout.fromJson({'version': 2}), throwsFormatException);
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
