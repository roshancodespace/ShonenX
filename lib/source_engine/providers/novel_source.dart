import 'package:shonenx/shared/models/unified_episode.dart';
import 'reading_source.dart';

abstract class NovelSource extends ReadingSource {
  Future<String> getChapterText(UnifiedEpisode chapter);
}
