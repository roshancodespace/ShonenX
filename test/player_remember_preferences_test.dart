import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';

void main() {
  test('remembering playback preferences is opt-in and persisted', () {
    final defaults = PlayerPrefsState.fromMap({});
    expect(defaults.rememberPerMedia, isFalse);
    final enabled = defaults.copyWith(rememberPerMedia: true);
    expect(PlayerPrefsState.fromMap(enabled.toMap()).rememberPerMedia, isTrue);
  });
}
