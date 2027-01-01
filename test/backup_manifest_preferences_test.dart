import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/services/backup_service.dart';

void main() {
  test('legacy settings are split without importing private keys', () {
    final manifest = BackupManifest.fromJson(jsonEncode({
      'categories': ['appPreferences'],
      'data': {
        'appPreferences': {
          'app_theme_data': '{}',
          'player_prefs': '{}',
          'reader_preferences:title': '{}',
          'novel.theme': 'dark',
          'content_prefs': '{}',
          'security_prefs': '{}',
          'subtitle_translation_config': '{}',
        },
      },
    }));

    expect(manifest.countFor(BackupCategory.appearance), 1);
    expect(manifest.countFor(BackupCategory.playerPreferences), 1);
    expect(manifest.countFor(BackupCategory.readerPreferences), 2);
    expect(manifest.countFor(BackupCategory.appPreferences), 1);
    expect(manifest.toJson(), isNot(contains('security_prefs')));
    expect(manifest.toJson(), isNot(contains('subtitle_translation_config')));
  });
}
