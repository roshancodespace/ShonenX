import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/models/unified_media.dart';

String _key(String sourceId, String mediaId) =>
    'source_media_type_${jsonEncode([sourceId, mediaId])}';

MediaType? readSourceMediaType(
  SharedPreferences prefs,
  String sourceId,
  String mediaId,
) {
  final id = prefs.getString(_key(sourceId, mediaId));
  return MediaType.values.where((type) => type.id == id).firstOrNull;
}

Future<bool> saveSourceMediaType(
  SharedPreferences prefs,
  String sourceId,
  String mediaId,
  MediaType type,
) => prefs.setString(_key(sourceId, mediaId), type.id);
