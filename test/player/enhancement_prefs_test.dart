import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';

void main() {
  test('enhancement preferences preserve existing shader configuration', () {
    final prefs = MediaKitPrefs.fromMap({
      'shaders': ['/custom.glsl'],
      'disabledShaders': ['/custom.glsl'],
    });
    expect(prefs.enhancement, VideoEnhancementPreset.off);
    final selected = prefs.copyWith(
      enhancement: VideoEnhancementPreset.animeLite,
    );
    final restored = MediaKitPrefs.fromJson(selected.toJson());
    expect(restored.enhancement, VideoEnhancementPreset.animeLite);
    expect(restored.shaders, prefs.shaders);
    expect(restored.disabledShaders, prefs.disabledShaders);
    expect(restored, selected);
  });

  test('original mode has no managed scaler or shader', () {
    expect(VideoEnhancementPreset.off.options, isEmpty);
    expect(VideoEnhancementPreset.off.shader, isNull);
    expect(VideoEnhancementPreset.animeQuality.shader, isNotNull);
  });
}
