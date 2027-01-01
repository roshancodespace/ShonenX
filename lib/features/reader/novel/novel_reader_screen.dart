import 'package:shonenx/features/insights/activity_recorder.dart';
import 'package:shonenx/features/insights/insights_repository.dart';
import 'package:shonenx/features/insights/reading_activity.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/downloads/services/novel_download_store.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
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
  final ReaderMode mode;

  const NovelReaderScreen({super.key, required this.mode});

  @override
  ConsumerState<NovelReaderScreen> createState() => _NovelReaderScreenState();
}

class _NovelReaderScreenState extends ConsumerState<NovelReaderScreen> {
  final _positions = ItemPositionsListener.create();
  int? _savedPosition;
  late final ReadingActivity _activity;
  ModalRoute<dynamic>? _activityRoute;

  ReadingSample? _readingSample() {
    final total = ref.read(novelChapterProvider(mode)).value?.length;
    if (total == null || total == 0) return null;
    final visible = _positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0 && p.itemLeadingEdge < 1)
        .toList();
    final currentMedia = media;
    final currentEpisode = episode;
    final currentOffline = offline;
    final item = currentMedia != null && currentEpisode != null
        ? ActivityItem.media(currentMedia, currentEpisode)
        : currentOffline != null
        ? ActivityItem.local(
            path: currentOffline.filePath,
            mediaType: MediaType.NOVEL.id,
            title: currentOffline.title ?? 'Offline novel',
            episode: currentEpisode,
          )
        : null;
    if (item == null || visible.isEmpty) return null;
    return (
      item: item,
      visible: visible.map((p) => p.index),
      total: total,
      manga: false,
      atEnd: visible.any(
        (p) => p.index == total - 1 && p.itemTrailingEdge <= 1,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _activityRoute = ModalRoute.of(context);
  }

  ReaderMode get mode => widget.mode;
  ReaderModeOnline? get online =>
      mode is ReaderModeOnline ? mode as ReaderModeOnline : null;
  ReaderModeOffline? get offline =>
      mode is ReaderModeOffline ? mode as ReaderModeOffline : null;
  UnifiedMedia? get media => online?.media ?? offline?.media;
  UnifiedEpisode? get episode => online?.episode ?? offline?.episode;
  int get startPosition => online?.startPosition ?? offline?.startPosition ?? 1;
  bool _downloading = false;
  bool _downloaded = false;

  @override
  void initState() {
    super.initState();
    _activity = ReadingActivity(
      repository: ref.read(insightsRepositoryProvider),
      sample: _readingSample,
      visible: () => mounted && (_activityRoute?.isCurrent ?? false),
    );
    _positions.itemPositions.addListener(_activity.observe);
    _positions.itemPositions.addListener(_saveInitialProgress);
  }

  void _saveInitialProgress() {
    if (_savedPosition != null || !mounted) return;
    final total = ref.read(novelChapterProvider(mode)).value?.length;
    if (total != null) _saveProgress(total);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_activity.observe);
    _activity.dispose();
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
    final currentMedia = media;
    final currentEpisode = episode;
    if (currentMedia == null || currentEpisode == null) return;
    final entry = HistoryEntry()
      ..mediaType = MediaType.NOVEL.id
      ..mediaId = currentMedia.storageKey
      ..originJson = currentMedia.detailsRef?.encode()
      ..externalIds = currentMedia.externalIds
      ..mediaTitle = currentMedia.title.getPreferedTitle
      ..cover = currentMedia.cover
      ..banner = currentMedia.banner
      ..itemNumber = currentEpisode.number
      ..itemId = currentEpisode.id
      ..itemTitle = currentEpisode.title
      ..progress = position
      ..total = total
      ..sourceId = online?.sourceInfo.id ?? offline?.sourceId
      ..sourceName = online?.sourceInfo.name
      ..providerId = currentMedia.providerId != currentMedia.id
          ? currentMedia.providerId
          : null
      ..lastUpdated = DateTime.now();
    ref.read(historyRepositoryProvider).saveProgress(entry);
    ref.read(syncEngineProvider).processReading(
      media: currentMedia,
      chapterNumber: currentEpisode.number,
      positionPage: position,
      totalPages: total,
    );
  }

  void _openChapter(UnifiedEpisode episode) {
    final current = online;
    if (current == null) return;
    final total = ref.read(novelChapterProvider(mode)).value?.length;
    if (total != null) _saveProgress(total);
    context.pushReplacement(
      '/reader',
      extra: ReaderModeOnline(
        media: current.media,
        episode: episode,
        sourceInfo: current.sourceInfo,
      ),
    );
  }

  Future<void> _download(List<String> paragraphs) async {
    final current = online;
    if (current == null || _downloading || _downloaded) return;
    setState(() => _downloading = true);
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final prefs = await ref.read(downloadPrefsProvider.future);
      await NovelDownloadStore.save(
        rootPath: prefs.downloadPath,
        media: current.media,
        episode: current.episode,
        sourceId: current.sourceInfo.id,
        paragraphs: paragraphs,
      );
      container.invalidate(offlineDownloadsProvider);
      container.invalidate(downloadedDiskEpisodesProvider(current.media));
      if (!mounted) return;
      setState(() => _downloaded = true);
      AppSnackbar.success(context, 'Chapter downloaded');
    } catch (error) {
      if (mounted) AppSnackbar.info(context, 'Download failed: $error');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaKey = media?.detailsRef == null ? null : media!.storageKey;
    final prefs = ref.watch(mediaKey == null
        ? novelReaderPrefsProvider
        : titleNovelReaderPrefsProvider(mediaKey));
    final theme = Theme.of(context);
    final (background, foreground) = switch (prefs.theme) {
      NovelTheme.system => (
        theme.colorScheme.surface,
        theme.colorScheme.onSurface,
      ),
      NovelTheme.paper => (const Color(0xfff4ecd8), const Color(0xff392f23)),
      NovelTheme.dark => (const Color(0xff181818), const Color(0xffe8e8e8)),
    };
    final chapter = ref.watch(novelChapterProvider(mode));
    final current = online;
    final episodes = current == null
        ? null
        : ref
              .watch(episodesListProvider(MediaArgs.fromMedia(current.media)))
              .value;
    final chapters = current != null && episodes?.source == current.sourceInfo
        ? episodes!.episodes
        : const <UnifiedEpisode>[];
    final index = chapters.indexWhere((e) => e.id == episode?.id);
    final previous = index > 0 ? chapters[index - 1] : null;
    final next = index >= 0 && index + 1 < chapters.length
        ? chapters[index + 1]
        : null;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        final total = chapter.value?.length;
        if (didPop && total != null) _saveProgress(total);
      },
      child: AppScaffold(
        title: media?.title.getPreferedTitle ?? offline?.title ?? 'Novel',
        subtitle:
            episode?.title ??
            offline?.chapterTitle ??
            'Chapter ${episode?.number ?? ''}',
        actions: [
          if (current != null)
            AppIconButton(
              tooltip: _downloaded ? 'Downloaded' : 'Download chapter',
              icon: Icon(
                _downloaded
                    ? Icons.download_done_rounded
                    : Icons.download_rounded,
              ),
              onPressed: _downloaded || _downloading || chapter.value == null
                  ? null
                  : () => _download(chapter.value!),
            ),
          AppIconButton(
            tooltip: context.t.reader.readingSettings,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => AppSheet.show(
              context: context,
              title: context.t.reader.readingSettings,
              subtitle: mediaKey == null ? null : media?.title.getPreferedTitle,
              child: SingleChildScrollView(
                child: NovelReaderSettings(mediaKey: mediaKey),
              ),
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
            title: context.t.reader.unableToLoadChapter,
            subtitle: error.toString(),
            action: AppButton(
              label: context.t.common.retry,
              onPressed: () => ref.invalidate(novelChapterProvider(mode)),
            ),
          ),
          data: (paragraphs) => paragraphs.isEmpty
              ? AppEmptyState(
                  icon: Icons.menu_book_outlined,
                  title: context.t.reader.emptyChapter,
                  subtitle: context.t.reader.noReadableText,
                )
              : ColoredBox(
                  color: background,
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: prefs.maxWidth,
                            ),
                            child: NotificationListener<ScrollEndNotification>(
                              onNotification: (_) {
                                _activity.touch();
                                _saveProgress(paragraphs.length);
                                return false;
                              },
                              child: ScrollablePositionedList.builder(
                                initialScrollIndex: startPosition == -1
                                    ? paragraphs.length - 1
                                    : (startPosition - 1).clamp(
                                        0,
                                        paragraphs.length - 1,
                                      ),
                                itemPositionsListener: _positions,
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  24,
                                  24,
                                  32,
                                ),
                                itemCount: paragraphs.length,
                                itemBuilder: (context, index) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom: prefs.paragraphGap,
                                  ),
                                  child: Text(
                                    paragraphs[index],
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(
                                          fontSize: prefs.fontSize,
                                          height: prefs.lineHeight,
                                          fontFamily: prefs.serif
                                              ? 'serif'
                                              : null,
                                          color: foreground,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (current != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppButton(
                                label: context.t.common.previous,
                                icon: Icons.chevron_left_rounded,
                                variant: AppButtonVariant.tonal,
                                onPressed: previous == null
                                    ? null
                                    : () => _openChapter(previous),
                              ),
                              AppButton(
                                label: context.t.common.next,
                                icon: Icons.chevron_right_rounded,
                                variant: AppButtonVariant.tonal,
                                onPressed: next == null
                                    ? null
                                    : () => _openChapter(next),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
