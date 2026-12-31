import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/reader/domain/manga_translation.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';

void main() {
  group('parseMangaTranslationRegions', () {
    test('parses Gemini box_2d coordinates and strips code fences', () {
      const raw = '''
```json
{
  "regions": [
    {"box_2d": [100, 200, 300, 500], "text": "Hello"},
    {"box_2d": [0, 0, 1000, 1000], "text": "Full page"}
  ]
}
```''';

      final regions = parseMangaTranslationRegions(raw);

      expect(regions, hasLength(2));
      expect(regions[0].x, closeTo(0.2, 1e-9));
      expect(regions[0].y, closeTo(0.1, 1e-9));
      expect(regions[0].width, closeTo(0.3, 1e-9));
      expect(regions[0].height, closeTo(0.2, 1e-9));
      expect(regions[0].text, 'Hello');
      expect(regions[1].width, closeTo(1.0, 1e-9));
      expect(regions[1].height, closeTo(1.0, 1e-9));
    });

    test('parses normalized box rectangles and clamps to page bounds', () {
      const raw =
          '{"regions":[{"box":[0.1,0.2,0.3,0.4],"text":"Test"},'
          '{"box":[0.9,0.9,0.5,0.5],"text":"Edge"}]}';

      final regions = parseMangaTranslationRegions(raw);

      expect(regions, hasLength(2));
      expect(regions[0].x, closeTo(0.1, 1e-9));
      expect(regions[0].width, closeTo(0.3, 1e-9));
      expect(regions[1].width, closeTo(0.1, 1e-9));
      expect(regions[1].height, closeTo(0.1, 1e-9));
    });

    test('accepts a bare list response and drops empty or invalid entries', () {
      const raw =
          '[{"box_2d":[0,0,100,100],"text":"Kept"},'
          '{"box_2d":[0,0,100,100],"text":"  "},'
          '{"text":"No box"},'
          '{"box_2d":[0,0,0,0],"text":"Tiny"}]';

      final regions = parseMangaTranslationRegions(raw);

      expect(regions, hasLength(1));
      expect(regions.single.text, 'Kept');
    });

    test('returns empty regions for an empty page', () {
      expect(parseMangaTranslationRegions('{"regions":[]}'), isEmpty);
    });

    test('throws on invalid JSON', () {
      expect(
        () => parseMangaTranslationRegions('not json at all'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('ReaderPrefState manga translation preferences', () {
    test('defaults translation off and round-trips settings', () {
      final defaults = ReaderPrefState.fromJson(const {});
      expect(defaults.mangaTranslationEnabled, isFalse);
      expect(defaults.mangaTranslationTargetLanguage, 'en');

      final updated = defaults.copyWith(
        mangaTranslationEnabled: true,
        mangaTranslationTargetLanguage: 'fr',
      );
      final restored = ReaderPrefState.fromJson(updated.toJson());

      expect(restored.mangaTranslationEnabled, isTrue);
      expect(restored.mangaTranslationTargetLanguage, 'fr');
    });
  });
}
