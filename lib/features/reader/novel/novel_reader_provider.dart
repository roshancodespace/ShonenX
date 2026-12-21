import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'novel_document.dart';

final novelChapterProvider = FutureProvider.autoDispose
    .family<List<String>, ReaderModeOnline>((ref, mode) async {
  final source = ref.watch(novelSourceProvider(mode.sourceInfo));
  final content = await source.getChapterText(mode.episode);
  final paragraphs = parseNovelParagraphs(content);
  if (paragraphs.isEmpty) {
    throw StateError('No readable text found in this chapter.');
  }
  return paragraphs;
});
