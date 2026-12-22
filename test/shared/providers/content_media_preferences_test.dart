import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';

void main() {
  test('existing preferences keep every media type enabled', () {
    expect(ContentPrefs.fromJson({}).enabledMediaTypes, MediaType.values.toSet());
  });

  test('media preferences survive serialization', () {
    final prefs = const ContentPrefs().copyWith(
      enabledMediaTypes: {MediaType.MANGA, MediaType.NOVEL},
    );
    expect(ContentPrefs.fromJson(prefs.toJson()).enabledMediaTypes,
        {MediaType.MANGA, MediaType.NOVEL});
  });

  test('invalid or empty media preferences restore defaults', () {
    for (final types in [[], ['unknown']]) {
      expect(ContentPrefs.fromJson({'enabledMediaTypes': types}).enabledMediaTypes,
          MediaType.values.toSet());
    }
  });

  test('adult content mode filters known adult entries', () {
    expect(AdultContentMode.safe.allows(true), isFalse);
    expect(AdultContentMode.mixed.allows(true), isTrue);
    expect(AdultContentMode.adultOnly.allows(false), isFalse);
  });
}
