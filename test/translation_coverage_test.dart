import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/i18n/generated/translation_coverage.g.dart';

import '../scripts/generate_translation_coverage.dart';

void main() {
  test('coverage counts messages, not metadata or plural forms', () {
    final base = translationMessages({
      'group': {
        'title': 'Title',
        '@title': 'Metadata',
        'items(plural, param=count)': {'one': 'One', 'other': 'Many'},
        'missing': 'Missing',
        'blank': 'Blank',
        'same': 'OK',
      },
    });
    final locale = translationMessages({
      'group': {
        'title': 'Titre',
        'items(plural, param=count)': {'other': 'Plusieurs'},
        'blank': ' ',
        'same': 'OK',
        'extra': 'Extra',
      },
    });
    expect(base.length, 5);
    expect(translatedCount(base, locale), 3);
  });

  test('generated coverage matches source catalogs', () {
    Map<String, Object?> catalog(String code) => translationMessages(
      jsonDecode(File('lib/i18n/$code.i18n.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final base = catalog('en');
    expect(translationMessageCount, base.length);
    for (final entry in translatedMessageCounts.entries) {
      expect(entry.value, translatedCount(base, catalog(entry.key)));
    }
    expect(translatedMessageCounts['en'], translationMessageCount);
  });
}
