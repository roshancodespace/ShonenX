import 'package:shonenx/shared/models/unified_chapter.dart';
import 'media_source.dart';

abstract class ReadingSource extends MediaSource {
  Future<List<UnifiedChapter>> getChapters(
    String mediaId, {
    bool forceRefresh = false,
  });
}
