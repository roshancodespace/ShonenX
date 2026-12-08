import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/shared/models/unified_chapter.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';
import 'package:shonenx/source_engine/providers/manga_source.dart';
import 'base_source_adapter.dart';

class MangaSourceAdapter extends BaseSourceAdapter implements MangaSource {
  MangaSourceAdapter({
    required super.sourceInfo,
    required super.source,
    required super.session,
  });

  @override
  final log = AppLogger.scope(MangaSourceAdapter);

  @override
  Future<List<UnifiedChapter>> getChapters(
    String mangaId, {
    bool forceRefresh = false,
  }) async {
    final methodLog = log.child('getChapters');
    try {
      final detail = await getRawDetail(mangaId);
      methodLog.d('chapters=${detail.episodes.length}');
      return detail.episodes
          .map(
            (e) => UnifiedChapter(
              id: '${e.url}|${e.number ?? 0}',
              title: e.name,
              number: e.number ?? 0.0,
              scanlator: e.scanlator,
              uploadDate: e.dateUpload?.toString(),
            ),
          )
          .toList();
    } catch (e, st) {
      methodLog.e('getChapters failed', e, st);
      return [];
    }
  }

  @override
  Future<List<ChapterPage>> getPages(String chapterId) async {
    final methodLog = log.child('getPages');
    try {
      methodLog.i('chapterId=$chapterId');
      final parts = chapterId.split('|');
      final url = parts[0];
      final epNum = parts.length > 1 ? double.tryParse(parts[1]) : 1.0;

      final pages = await session.getPageList(
        fw.MediaEpisode(url: url, name: 'Chapter ${epNum ?? ''}', number: epNum),
      );
      methodLog.d('pages=${pages.length}');

      return pages.map((e) {
        final headers = {
          ...e.headers,
          if (sourceInfo.baseUrl != null) 'referer': '${sourceInfo.baseUrl}/',
          'user-agent':
              'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36',
        };
        return ChapterPage(url: e.effectiveUrl, headers: headers);
      }).toList();
    } catch (e, st) {
      methodLog.e('getPages failed', e, st);
      return [];
    }
  }
}
