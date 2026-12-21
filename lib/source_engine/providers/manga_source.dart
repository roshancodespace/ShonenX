import 'package:shonenx/source_engine/models/chapter_page.dart';
import 'reading_source.dart';

abstract class MangaSource extends ReadingSource {
  Future<List<ChapterPage>> getPages(String chapterId);
}
