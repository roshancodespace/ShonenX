import 'package:shonenx/features/settings/presentation/definitions/cache_settings.dart';
import 'package:shonenx/features/settings/presentation/definitions/download_settings.dart';
import 'package:shonenx/features/settings/presentation/definitions/player_settings.dart';
import 'package:shonenx/features/settings/presentation/definitions/content_settings.dart';
import 'package:shonenx/features/settings/presentation/definitions/reader_settings.dart';
import 'package:shonenx/features/settings/presentation/definitions/ui_settings.dart';

final settingsPages = {
  'content': contentSettings,
  'cache': cacheSettings,
  'downloads': downloadSettings,
  'reader': readerSettings,
  'player': playerSettings,
  'ui': uiSettings,
};
