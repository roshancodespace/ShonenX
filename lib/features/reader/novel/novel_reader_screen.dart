import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'novel_reader_provider.dart';
import 'novel_reader_prefs.dart';
import 'package:shonenx/features/settings/presentation/reader_settings_screen.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class NovelReaderScreen extends ConsumerStatefulWidget {
  final ReaderModeOnline mode;

  const NovelReaderScreen({super.key, required this.mode});

  @override
  ConsumerState<NovelReaderScreen> createState() => _NovelReaderScreenState();
}

class _NovelReaderScreenState extends ConsumerState<NovelReaderScreen> {
  final _positions = ItemPositionsListener.create();
  int? _savedPosition;

  ReaderModeOnline get mode => widget.mode;

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_saveInitialProgress);
  }

  void _saveInitialProgress() {
    if (_savedPosition != null || !mounted) return;
    final total = ref.read(novelChapterProvider(mode)).value?.length;
    if (total != null) _saveProgress(total);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_saveInitialProgress);
    super.dispose();
  }

  void _saveProgress(int total) {
    if (!mounted || ref.read(securityPrefsProvider).incognitoMode) return;
    final visible = _positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0 && p.itemLeadingEdge < 1)
        .toList();
    if (visible.isEmpty) return;
    visible.sort((a, b) => a.index.compareTo(b.index));
    final last = visible.last;
    final position = last.index == total - 1 && last.itemTrailingEdge <= 1
        ? total
        : visible.first.index + 1;
    if (position == _savedPosition) return;
    _savedPosition = position;
    final entry = HistoryEntry()
      ..mediaType = MediaType.NOVEL.id
      ..mediaId = mode.media.storageKey
      ..originJson = mode.media.detailsRef?.encode()
      ..externalIds = mode.media.externalIds
      ..mediaTitle = mode.media.title.getPreferedTitle
      ..cover = mode.media.cover
      ..banner = mode.media.banner
      ..itemNumber = mode.episode.number
      ..itemId = mode.episode.id
      ..itemTitle = mode.episode.title
      ..progress = position
      ..total = total
      ..sourceId = mode.sourceInfo.id
      ..sourceName = mode.sourceInfo.name
      ..providerId = mode.media.providerId != mode.media.id
          ? mode.media.providerId
          : null
      ..lastUpdated = DateTime.now();
    ref.read(historyRepositoryProvider).saveProgress(entry);
  }

  void _openChapter(UnifiedEpisode episode) {
    final total = ref.read(novelChapterProvider(mode)).value?.length;
    if (total != null) _saveProgress(total);
    context.pushReplacement(
      '/reader',
      extra: ReaderModeOnline(
        media: mode.media,
        episode: episode,
        sourceInfo: mode.sourceInfo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(novelReaderPrefsProvider);
    final theme = Theme.of(context);
    final (background, foreground) = switch (prefs.theme) {
      NovelTheme.system => (theme.colorScheme.surface, theme.colorScheme.onSurface),
      NovelTheme.paper => (const Color(0xfff4ecd8), const Color(0xff392f23)),
      NovelTheme.dark => (const Color(0xff181818), const Color(0xffe8e8e8)),
    };
    final chapter = ref.watch(novelChapterProvider(mode));
    final episodes = ref.watch(episodesListProvider(MediaArgs.fromMedia(mode.media))).value;
    final chapters = episodes?.source == mode.sourceInfo
        ? episodes!.episodes
        : const <UnifiedEpisode>[];
    final index = chapters.indexWhere((e) => e.id == mode.episode.id);
    final previous = index > 0 ? chapters[index - 1] : null;
    final next = index >= 0 && index + 1 < chapters.length ? chapters[index + 1] : null;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        final total = chapter.value?.length;
        if (didPop && total != null) _saveProgress(total);
      },
      child: AppScaffold(
      title: mode.media.title.getPreferedTitle,
      subtitle: mode.episode.title ?? 'Chapter ${mode.episode.number}',
      actions: [
        AppIconButton(
          tooltip: 'Reading settings',
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => AppSheet.show(
            context: context,
            title: 'Reading settings',
            child: const SingleChildScrollView(child: NovelReaderSettings()),
          ),
        ),
        const SizedBox(width: 8),
      ],
      body: chapter.when(
        loading: () => const Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
        error: (error, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Unable to load chapter',
          subtitle: error.toString(),
          action: AppButton(
            label: 'Retry',
            onPressed: () => ref.invalidate(novelChapterProvider(mode)),
          ),
        ),
        data: (paragraphs) => paragraphs.isEmpty
            ? const AppEmptyState(icon: Icons.menu_book_outlined, title: 'Empty chapter', subtitle: 'No readable text found.')
            : ColoredBox(color: background, child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: prefs.maxWidth),
                  child: NotificationListener<ScrollEndNotification>(
                    onNotification: (_) {
                      _saveProgress(paragraphs.length);
                      return false;
                    },
                    child: ScrollablePositionedList.builder(
                      initialScrollIndex: mode.startPosition == -1
                          ? paragraphs.length - 1
                          : (mode.startPosition - 1).clamp(0, paragraphs.length - 1),
                      itemPositionsListener: _positions,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                      itemCount: paragraphs.length,
                      itemBuilder: (context, index) => Padding(
                        padding: EdgeInsets.only(bottom: prefs.paragraphGap),
                        child: Text(
                          paragraphs[index],
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: prefs.fontSize,
                            height: prefs.lineHeight,
                            fontFamily: prefs.serif ? 'serif' : null,
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppButton(
                    label: 'Previous',
                    icon: Icons.chevron_left_rounded,
                    variant: AppButtonVariant.tonal,
                    onPressed: previous == null ? null : () => _openChapter(previous),
                  ),
                  AppButton(
                    label: 'Next',
                    icon: Icons.chevron_right_rounded,
                    variant: AppButtonVariant.tonal,
                    onPressed: next == null ? null : () => _openChapter(next),
                  ),
                ],
              ),
            ),
          ],
        )),
      ),
      ),
    );
  }
}
