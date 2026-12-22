import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'novel_document.dart';
import 'package:shonenx/features/downloads/services/novel_download_store.dart';

final novelChapterProvider = FutureProvider.autoDispose
    .family<List<String>, ReaderMode>((ref, mode) async {
  if (mode is ReaderModeOffline) return NovelDownloadStore.read(mode.filePath);
  final online = mode as ReaderModeOnline;
  final source = ref.watch(novelSourceProvider(online.sourceInfo));
  final content = await source.getChapterText(online.episode);
  final paragraphs = parseNovelParagraphs(content);
  if (paragraphs.isEmpty) {
    throw StateError('No readable text found in this chapter.');
  }
  return paragraphs;
});
