import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_server.dart';

void main() {
  test('media profiles inherit unset fields and round trip', () {
    const global = PlayerPrefsState(
      defaultQuality: '720p',
      defaultAudioLang: 'eng',
      profiles: {
        MediaType.ANIME: PlaybackProfile(audio: 'jpn', autoNext: false),
        MediaType.TV: PlaybackProfile(serverType: ServerType.unknown),
      },
    );
    final restored = PlayerPrefsState.fromMap(global.toMap());
    expect(restored.effectiveFor(MediaType.ANIME).defaultAudioLang, 'jpn');
    expect(restored.effectiveFor(MediaType.ANIME).defaultQuality, '720p');
    expect(restored.effectiveFor(MediaType.ANIME).autoNext, false);
    expect(
      restored.effectiveFor(MediaType.TV).defaultServerType,
      ServerType.unknown,
    );
    expect(restored.effectiveFor(MediaType.MOVIE).defaultAudioLang, 'eng');
    expect(restored.effectiveFor(null).defaultAudioLang, 'eng');
    expect(
      restored
          .copyWith(defaultQuality: '1080p')
          .effectiveFor(MediaType.ANIME)
          .defaultQuality,
      '1080p',
    );
  });

  test('existing settings retain defaults with no overrides', () {
    final prefs = PlayerPrefsState.fromMap({'defaultQuality': '480p'});
    expect(prefs.profiles, isEmpty);
    expect(prefs.effectiveFor(MediaType.ANIME).defaultQuality, '480p');
  });
}
