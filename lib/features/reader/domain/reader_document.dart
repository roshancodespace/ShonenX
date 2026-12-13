import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

/// Represents a loaded or loading chapter in the reader's continuous flow.
class ChapterSegment {
  final UnifiedEpisode? episode;
  final String label;
  final List<ChapterPage> pages;
  final bool isLoading;
  final String? error;
  final bool isInitial;

  const ChapterSegment({
    this.episode,
    required this.label,
    this.pages = const [],
    this.isLoading = false,
    this.error,
    this.isInitial = false,
  });

  String get keyId => episode?.id ?? label;

  ChapterSegment copyWith({
    UnifiedEpisode? episode,
    String? label,
    List<ChapterPage>? pages,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool? isInitial,
  }) {
    return ChapterSegment(
      episode: episode ?? this.episode,
      label: label ?? this.label,
      pages: pages ?? this.pages,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isInitial: isInitial ?? this.isInitial,
    );
  }
}

/// A single logical element in the continuous reading document.
sealed class DocumentItem {
  const DocumentItem();

  String get stableId;
}

class PageDocumentItem extends DocumentItem {
  final int chapterIndex;
  final String chapterKeyId;
  final int pageIndex;
  final ChapterPage page;
  final bool hasTrailingGap;

  const PageDocumentItem({
    required this.chapterIndex,
    required this.chapterKeyId,
    required this.pageIndex,
    required this.page,
    required this.hasTrailingGap,
  });

  String get cacheKey => '${chapterKeyId}_${page.url}';

  @override
  String get stableId => 'page_${chapterKeyId}_$pageIndex';
}

class TransitionDocumentItem extends DocumentItem {
  final bool isPrevious;
  final bool isBoundary;
  final String currentLabel;
  final String? targetLabel;
  final String? targetTitle;
  final bool isLoading;
  final bool isLoaded;

  const TransitionDocumentItem({
    required this.isPrevious,
    required this.isBoundary,
    required this.currentLabel,
    this.targetLabel,
    this.targetTitle,
    this.isLoading = false,
    this.isLoaded = false,
  });

  @override
  String get stableId => isBoundary
      ? 'boundary_${isPrevious ? 'top' : 'bottom'}_$currentLabel'
      : 'divider_${currentLabel}_$targetLabel';
}

class LoadingDocumentItem extends DocumentItem {
  final int chapterIndex;
  final String chapterKeyId;
  final String label;

  const LoadingDocumentItem({
    required this.chapterIndex,
    required this.chapterKeyId,
    required this.label,
  });

  @override
  String get stableId => 'loading_$chapterKeyId';
}
