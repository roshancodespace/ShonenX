import 'package:shonenx/shared/models/unified_chapter.dart';
import 'package:shonenx/source_engine/providers/reading_source.dart';
import 'base_source_adapter.dart';

abstract class ReadingSourceAdapter extends BaseSourceAdapter implements ReadingSource {
  ReadingSourceAdapter({
    required super.sourceInfo,
    required super.source,
    required super.session,
    super.onRequest,
  });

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
      rethrow;
    }
  }

}
