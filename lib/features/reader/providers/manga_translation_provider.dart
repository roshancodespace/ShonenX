import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_prefs_provider.dart';
import 'package:shonenx/features/reader/data/translation/manga_page_translation_service.dart';
import 'package:shonenx/features/reader/domain/manga_translation.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

final mangaPageTranslationServiceProvider =
    Provider.autoDispose<MangaPageTranslationService>((ref) {
      return MangaPageTranslationService(ref.watch(httpClientProvider));
    });

/// Identifies one page translation request.
///
/// Equality is intentional: the page bytes are compared by identity so cached
/// provider results are reused across rebuilds unless the page changes.
class MangaPageTranslationRequest {
  final String pageKey;
  final String url;
  final Map<String, String>? headers;
  final Uint8List? bytes;
  final String targetLanguage;

  const MangaPageTranslationRequest({
    required this.pageKey,
    required this.url,
    required this.targetLanguage,
    this.headers,
    this.bytes,
  });

  @override
  bool operator ==(Object other) {
    return other is MangaPageTranslationRequest &&
        pageKey == other.pageKey &&
        url == other.url &&
        targetLanguage == other.targetLanguage &&
        identical(bytes, other.bytes);
  }

  @override
  int get hashCode =>
      Object.hash(pageKey, url, targetLanguage, identityHashCode(bytes));
}

final mangaPageTranslationProvider = FutureProvider.autoDispose
    .family<MangaPageTranslation, MangaPageTranslationRequest>((ref, request) {
      final config = ref.watch(subtitleTranslationPrefsProvider);
      final service = ref.watch(mangaPageTranslationServiceProvider);
      final page = ChapterPage(
        url: request.url,
        headers: request.headers,
        bytes: request.bytes,
      );
      return service.translatePage(
        page: page,
        pageKey: request.pageKey,
        targetLanguage: request.targetLanguage,
        config: config,
      );
    });
