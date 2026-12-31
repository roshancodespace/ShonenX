import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/player/domain/subtitle_translation_models.dart';
import 'package:shonenx/features/reader/data/translation/manga_translation_cache_service.dart';
import 'package:shonenx/features/reader/domain/manga_translation.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

class MangaPageTranslationException implements Exception {
  final String message;

  const MangaPageTranslationException(this.message);

  @override
  String toString() => message;
}

/// Translates a manga page image using the user's configured vision-capable
/// translation providers (Google Gemini or an OpenAI-compatible LLM).
class MangaPageTranslationService {
  static final _log = AppLogger.scope('MangaPageTranslationService');
  static const int _maxInlineImageBytes = 5 * 1024 * 1024;
  static const int _maxImageDimension = 2048;

  final HTTP _httpClient;

  MangaPageTranslationService(this._httpClient);

  Future<MangaPageTranslation> translatePage({
    required ChapterPage page,
    required String pageKey,
    required String targetLanguage,
    required SubtitleTranslationConfig config,
    void Function(double progress)? onProgress,
  }) async {
    final language = targetLanguage.trim().isEmpty
        ? 'en'
        : targetLanguage.trim().toLowerCase();

    final bytes = await _loadPageBytes(page);
    if (bytes.isEmpty) {
      throw const MangaPageTranslationException('Manga page image is empty.');
    }

    final cacheKey = MangaTranslationCacheService.generateKey(
      pageIdentity: _pageIdentity(pageKey, page, bytes),
      targetLang: language,
    );
    final cached = await MangaTranslationCacheService.get(cacheKey);
    if (cached != null) {
      onProgress?.call(1.0);
      return cached;
    }

    final providers = _visionProviderOrder(config);
    if (providers.isEmpty) {
      throw const MangaPageTranslationException(
        'Page translation needs Google Gemini or an OpenAI-compatible '
        'provider. Enable one and add its API key in translation settings.',
      );
    }

    onProgress?.call(0.1);
    final image = await _prepareImage(bytes);
    Object? lastError;

    for (var i = 0; i < providers.length; i++) {
      final type = providers[i];
      try {
        final regions = switch (type) {
          TranslationProviderType.gemini => await _translateWithGemini(
            image: image,
            language: language,
            config: config,
          ),
          TranslationProviderType.openai => await _translateWithOpenAi(
            image: image,
            language: language,
            config: config,
          ),
          _ => throw StateError('Unsupported manga translation provider'),
        };

        final translation = MangaPageTranslation(
          regions: List.unmodifiable(regions),
          providerName: type.displayName,
        );
        await MangaTranslationCacheService.save(cacheKey, translation);
        onProgress?.call(1.0);
        return translation;
      } catch (e, st) {
        lastError = e;
        _log.w(
          'Manga page translation with ${type.displayName} failed: $e',
          e,
          st,
        );
        onProgress?.call(0.1 + (0.8 * (i + 1) / providers.length));
      }
    }

    throw MangaPageTranslationException(
      'Page translation failed: ${lastError ?? 'all providers failed'}',
    );
  }

  List<TranslationProviderType> _visionProviderOrder(
    SubtitleTranslationConfig config,
  ) {
    final result = <TranslationProviderType>[];
    for (final type in config.providerPriority) {
      if (type != TranslationProviderType.gemini &&
          type != TranslationProviderType.openai) {
        continue;
      }
      if (!(config.providerEnabled[type] ?? false)) continue;
      if (type == TranslationProviderType.gemini &&
          config.geminiApiKey.trim().isEmpty) {
        continue;
      }
      if (type == TranslationProviderType.openai &&
          config.openaiApiKey.trim().isEmpty) {
        continue;
      }
      if (!result.contains(type)) result.add(type);
    }
    return result;
  }

  String _pageIdentity(String pageKey, ChapterPage page, Uint8List bytes) {
    if (page.bytes != null && page.bytes!.isNotEmpty) {
      return '$pageKey|${md5.convert(bytes)}';
    }
    return '$pageKey|${page.url}';
  }

  Future<Uint8List> _loadPageBytes(ChapterPage page) async {
    final inline = page.bytes;
    if (inline != null && inline.isNotEmpty) return inline;

    final raw = page.url.trim();
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final response = await _httpClient.get(
        raw,
        headers: page.headers,
        suppressLogs: true,
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw MangaPageTranslationException(
          'Could not download page image (HTTP ${response.statusCode}).',
        );
      }
      return response.bodyBytes;
    }

    final path = raw.startsWith('file://') ? Uri.parse(raw).toFilePath() : raw;
    final file = File(path);
    if (!await file.exists()) {
      throw const MangaPageTranslationException('Manga page image not found.');
    }
    return file.readAsBytes();
  }

  Future<_PreparedImage> _prepareImage(Uint8List bytes) async {
    final original = _PreparedImage(bytes, _detectMimeType(bytes));
    if (bytes.length <= _maxInlineImageBytes) return original;

    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final width = frame.image.width;
      final height = frame.image.height;
      frame.image.dispose();

      final longestSide = math.max(width, height);
      if (longestSide <= _maxImageDimension) {
        codec.dispose();
        return original;
      }

      final scale = _maxImageDimension / longestSide;
      final targetWidth = math.max(1, (width * scale).round());
      final targetHeight = math.max(1, (height * scale).round());
      codec.dispose();

      final resizedCodec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
      );
      final resizedFrame = await resizedCodec.getNextFrame();
      final byteData = await resizedFrame.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      resizedFrame.image.dispose();
      resizedCodec.dispose();
      if (byteData == null) return original;
      return _PreparedImage(byteData.buffer.asUint8List(), 'image/png');
    } catch (e) {
      _log.w('Could not resize large manga page, using original: $e');
      return original;
    }
  }

  String _detectMimeType(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46) {
      return 'image/gif';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  String _buildPrompt(String language) {
    final displayName = kSupportedSubtitleLanguages[language] ?? language;
    return 'You are an expert manga translator. Read every text block on this '
        'manga page: speech bubbles, narration boxes, captions, signs, and '
        'important sound effects. Translate all text into $displayName '
        '($language). Keep translations short and natural so they fit the '
        'original text box. Keep character names and honorifics accurate. If '
        'text is already in $displayName, omit it. Ignore artwork and '
        'background noise.\n'
        'Return ONLY valid JSON with this exact shape:\n'
        '{"regions":[{"box_2d":[ymin,xmin,ymax,xmax],"text":"translated text"}]}\n'
        'Use integers from 0 to 1000 for box_2d coordinates, normalized to the '
        'full image, with the origin at the top-left. Return '
        '{"regions":[]} when the page has no text.';
  }

  Future<List<TranslatedTextRegion>> _translateWithGemini({
    required _PreparedImage image,
    required String language,
    required SubtitleTranslationConfig config,
  }) async {
    final apiKey = config.geminiApiKey.trim();
    if (apiKey.isEmpty) {
      throw const MangaPageTranslationException('Gemini API key is missing.');
    }
    final model = config.geminiModel.trim().isNotEmpty
        ? config.geminiModel.trim()
        : 'gemini-2.5-flash';
    final url = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/${Uri.encodeComponent(model)}:generateContent',
      {'key': apiKey},
    ).toString();

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': _buildPrompt(language)},
            {
              'inline_data': {
                'mime_type': image.mimeType,
                'data': base64Encode(image.bytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.1,
        'responseMimeType': 'application/json',
      },
    });

    final response = await _httpClient.post(
      url,
      headers: const {'Content-Type': 'application/json'},
      body: body,
      suppressLogs: true,
    );
    if (response.statusCode != 200) {
      throw MangaPageTranslationException(
        'Gemini API error ${response.statusCode}.',
      );
    }
    final text = _extractGeminiText(jsonDecode(response.body));
    return parseMangaTranslationRegions(text);
  }

  Future<List<TranslatedTextRegion>> _translateWithOpenAi({
    required _PreparedImage image,
    required String language,
    required SubtitleTranslationConfig config,
  }) async {
    final apiKey = config.openaiApiKey.trim();
    if (apiKey.isEmpty) {
      throw const MangaPageTranslationException('OpenAI API key is missing.');
    }
    var baseUrl = config.openaiBaseUrl.trim();
    if (baseUrl.isEmpty) baseUrl = 'https://api.openai.com/v1';
    while (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    final model = config.openaiModel.trim().isNotEmpty
        ? config.openaiModel.trim()
        : 'gpt-4o-mini';
    final dataUrl =
        'data:${image.mimeType};base64,${base64Encode(image.bytes)}';

    final body = jsonEncode({
      'model': model,
      'messages': [
        {
          'role': 'system',
          'content':
              'You are a manga page translator. Reply only with valid JSON.',
        },
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': _buildPrompt(language)},
            {
              'type': 'image_url',
              'image_url': {'url': dataUrl},
            },
          ],
        },
      ],
      'temperature': 0.1,
    });

    final response = await _httpClient.post(
      '$baseUrl/chat/completions',
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: body,
      suppressLogs: true,
    );
    if (response.statusCode != 200) {
      throw MangaPageTranslationException(
        'OpenAI-compatible API error ${response.statusCode}.',
      );
    }
    final text = _extractOpenAiText(jsonDecode(response.body));
    return parseMangaTranslationRegions(text);
  }

  String _extractGeminiText(dynamic data) {
    final candidates = data is Map ? data['candidates'] : null;
    if (candidates is! List || candidates.isEmpty) {
      throw const FormatException('Gemini returned no candidates.');
    }
    final content = candidates.first is Map
        ? (candidates.first as Map)['content']
        : null;
    final parts = content is Map ? content['parts'] : null;
    if (parts is! List || parts.isEmpty) {
      throw const FormatException('Gemini returned empty parts.');
    }
    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map && part['text'] is String) {
        buffer.write(part['text'] as String);
      }
    }
    final text = buffer.toString().trim();
    if (text.isEmpty) {
      throw const FormatException('Gemini returned no text.');
    }
    return text;
  }

  String _extractOpenAiText(dynamic data) {
    final choices = data is Map ? data['choices'] : null;
    if (choices is! List || choices.isEmpty) {
      throw const FormatException('OpenAI-compatible response has no choices.');
    }
    final first = choices.first;
    final message = first is Map ? first['message'] : null;
    final content = message is Map ? message['content'] : null;
    if (content is String && content.trim().isNotEmpty) {
      return content.trim();
    }
    if (content is List) {
      final buffer = StringBuffer();
      for (final part in content) {
        if (part is Map) {
          final text = part['text'];
          if (text is String) buffer.write(text);
        }
      }
      final text = buffer.toString().trim();
      if (text.isNotEmpty) return text;
    }
    throw const FormatException('OpenAI-compatible response has no content.');
  }
}

class _PreparedImage {
  final Uint8List bytes;
  final String mimeType;

  const _PreparedImage(this.bytes, this.mimeType);
}
