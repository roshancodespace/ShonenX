import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/reader/domain/manga_translation.dart';

/// Persistent disk cache for translated manga pages.
class MangaTranslationCacheService {
  static final _log = AppLogger.scope('MangaTranslationCacheService');
  static Directory? _cacheDir;

  static Future<Directory> _getCacheDirectory() async {
    final existing = _cacheDir;
    if (existing != null) return existing;
    final docDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${docDir.path}/manga_translations');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  static String generateKey({
    required String pageIdentity,
    required String targetLang,
  }) {
    final raw = '$pageIdentity|$targetLang';
    return md5.convert(utf8.encode(raw)).toString();
  }

  static Future<MangaPageTranslation?> get(String cacheKey) async {
    try {
      final dir = await _getCacheDirectory();
      final file = File('${dir.path}/$cacheKey.json');
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return null;
      return MangaPageTranslation.fromJson(Map<String, dynamic>.from(decoded));
    } catch (e) {
      _log.w('Failed to read cached manga translation: $e');
      return null;
    }
  }

  static Future<void> save(
    String cacheKey,
    MangaPageTranslation translation,
  ) async {
    try {
      final dir = await _getCacheDirectory();
      final file = File('${dir.path}/$cacheKey.json');
      await file.writeAsString(jsonEncode(translation.toJson()), flush: true);
    } catch (e) {
      _log.w('Failed to save manga translation to cache: $e');
    }
  }
}
