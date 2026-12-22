import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/calendar/domain/models/calendar_source.dart';
import 'package:shonenx/features/calendar/providers/calendar_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';

void main() {
  test('calendar choices intersect provider support and enabled media', () {
    for (final source in CalendarSource.values) {
      final enabled = {MediaType.ANIME, MediaType.NOVEL};
      final actual = calendarMediaTypes(source, enabled);
      expect(actual, source.supportedMediaTypes.where(enabled.contains).toList());
      expect(calendarMediaTypes(source, {}), isEmpty);
    }
  });
}
