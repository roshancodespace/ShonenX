import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/features/player/domain/mpv_config.dart';

void main() {
  test('MPV property overrides preserve values and ignore named profiles', () {
    final parsed = parseMpvConfig('''
# comment
hwdec=auto-safe
cache
no-interpolation
vf="scale=1920:1080"
[high-quality]
hwdec=no
[default]
deband=yes
''');
    expect(parsed, {
      'hwdec': 'auto-safe',
      'cache': 'yes',
      'interpolation': 'no',
      'vf': 'scale=1920:1080',
      'deband': 'yes',
    });
  });

  test('MPV shader preferences preserve ordering and disabled shaders', () {
    const prefs = MediaKitPrefs(
      shaders: ['first.glsl', 'second.glsl'],
      disabledShaders: ['second.glsl'],
    );
    expect(MediaKitPrefs.fromJson(prefs.toJson()), prefs);
    expect(prefs.copyWith(shaders: ['second.glsl', 'first.glsl']), isNot(prefs));
    expect(MediaKitPrefs.fromMap({}).shaders, isEmpty);
  });
}
