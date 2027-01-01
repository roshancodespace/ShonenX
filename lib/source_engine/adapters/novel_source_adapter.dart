import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/source_engine/providers/novel_source.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'reading_source_adapter.dart';

class NovelSourceAdapter extends ReadingSourceAdapter implements NovelSource {
  NovelSourceAdapter({
    required super.sourceInfo,
    required super.source,
    required super.session,
    super.onRequest,
  });

  @override
  final log = AppLogger.scope(NovelSourceAdapter);

  @override
  Future<String> getChapterText(UnifiedEpisode chapter) {
    final separator = chapter.id.lastIndexOf('|');
    return observeRequest('Chapter', () => session.getChapterText(
      fw.MediaEpisode(
        url: separator < 0 ? chapter.id : chapter.id.substring(0, separator),
        name: chapter.title ?? 'Chapter ${chapter.number}',
        number: chapter.number,
      ),
    ));
  }
}
