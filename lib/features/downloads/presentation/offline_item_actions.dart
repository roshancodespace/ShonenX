import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';

double _parseEpisodeNumber(String name, int fallback) {
  final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(name);
  return double.tryParse(match?.group(1) ?? '') ?? fallback.toDouble();
}

Future<void> openOfflineFile(
  BuildContext context,
  WidgetRef ref,
  OfflineFile item, {
  List<OfflineFile>? siblings,
  String? folderTitle,
  bool Function()? canOpen,
}) async {
  final tasks = await ref.read(downloadRepositoryProvider).getCompletedTasks();
  if (!context.mounted || canOpen?.call() == false) return;
  final taskByPath = {
    for (final t in tasks)
      if (t.savePath.isNotEmpty) p.normalize(p.absolute(t.savePath)): t,
  };
  final normalizedPath = p.normalize(p.absolute(item.entity.path));
  final matchedTask = taskByPath[normalizedPath];

  FolderMetadata? metadata;
  try {
    metadata = await DownloadMetadataStore.readFolderMetadata(
      Directory(p.dirname(item.entity.path)),
    );
  } catch (_) {}
  if (!context.mounted || canOpen?.call() == false) return;

  if (item.mediaType.isReading) {
    final metaTitle = metadata?.title;
    final metaCover = metadata?.cover;
    final metaBanner = metadata?.banner;
    final metaIds = metadata?.ids;
    final metaMediaId =
        metaIds?['id'] ??
        (metaIds != null && metaIds.isNotEmpty ? metaIds.values.first : null);

    final title = matchedTask?.mediaTitle.isNotEmpty == true
        ? matchedTask!.mediaTitle
        : (metaTitle?.isNotEmpty == true
              ? metaTitle!
              : (folderTitle ?? item.parentTitle ?? item.displayTitle));
    final chapterTitle = matchedTask?.chapterTitle.isNotEmpty == true
        ? matchedTask!.chapterTitle
        : item.displayTitle;
    final epNum =
        matchedTask?.episodeNumber ??
        item.episodeNumber ??
        _parseEpisodeNumber(item.name, 1);
    final chapterMetadata = metadata?.episodesByFileName[p.basename(item.entity.path)];
    final sourceId = matchedTask?.sourceId.isNotEmpty == true
        ? matchedTask!.sourceId
        : chapterMetadata?.sourceId;
    final resolvedMediaId =
        metadata?.origin?.id ??
        (matchedTask?.mediaId.isNotEmpty == true
            ? matchedTask!.mediaId
            : (metaMediaId?.isNotEmpty == true ? metaMediaId! : null));
    final media = resolvedMediaId != null
        ? UnifiedMedia(
            id: resolvedMediaId,
            origin: metadata?.origin,
            type: item.folderType ?? item.mediaType.defaultType,
            title: MediaTitle(english: title),
            cover: metaCover,
            banner: metaBanner,
            sourceId: metadata?.origin?.origin == MediaOrigin.extension
                ? metadata!.origin!.provider
                : null,
          )
        : null;
    final episode = media != null
        ? UnifiedEpisode(
            id: chapterMetadata?.episodeId ?? item.entity.path,
            number: epNum,
            season: item.season,
            title: chapterTitle,
          )
        : null;

    var startPosition = 1;
    if (item.mediaType == OfflineMediaType.novel && media != null && episode != null) {
      try {
        final entries = await ref.read(historyForMediaProvider(media.storageKey).future);
        final saved = entries.where((entry) => entry.itemNumber == episode.number &&
            entry.mediaType == MediaType.NOVEL.id).firstOrNull;
        if (saved != null && saved.progress > 0) startPosition = saved.progress;
      } catch (_) {}
    }
    if (!context.mounted || canOpen?.call() == false) return;
    context.pushReader(
      ReaderModeOffline(
        filePath: item.entity.path,
        title: title,
        chapterTitle: chapterTitle,
        media: media,
        episode: episode,
        sourceId: sourceId,
        startPosition: startPosition,
      ),
    );
    return;
  }

  final files = siblings ?? [item];
  final episodes = <UnifiedEpisode>[];
  final filePaths = <String, String>{};
  UnifiedEpisode? activeEp;

  for (var i = 0; i < files.length; i++) {
    final f = files[i];
    final t = taskByPath[p.normalize(p.absolute(f.entity.path))];
    final epNum =
        t?.episodeNumber ??
        f.episodeNumber ??
        _parseEpisodeNumber(f.name, i + 1);
    final epTitle = (t?.chapterTitle.isNotEmpty == true)
        ? t!.chapterTitle
        : f.displayTitle;
    final ep = UnifiedEpisode(
      id: f.entity.path,
      number: epNum,
      season: f.season,
      title: epTitle,
    );
    episodes.add(ep);
    filePaths[ep.id] = f.entity.path;
    if (f.entity.path == item.entity.path) activeEp = ep;
  }

  final title =
      matchedTask?.mediaTitle ?? folderTitle ?? item.parentTitle ?? item.name;
  final media = UnifiedMedia(
    id:
        metadata?.origin?.id ??
        matchedTask?.mediaId ??
        'local_${title.hashCode}',
    origin: metadata?.origin,
    cover: metadata?.cover,
    banner: metadata?.banner,
    type: item.folderType ?? item.mediaType.defaultType,
    title: MediaTitle(english: title),
    sourceId: metadata?.origin?.origin == MediaOrigin.extension
        ? metadata!.origin!.provider
        : null,
  );

  context.pushPlayer(
    PlayerModeOffline(
      filePath: item.entity.path,
      title: item.displayTitle,
      media: media,
      episode: activeEp,
      episodes: episodes,
      episodeFilePaths: filePaths,
    ),
  );
}

Future<void> openOfflineExternal(BuildContext context, File file) async {
  final result = await OpenFile.open(file.path);
  if (result.type != ResultType.done && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
  }
}

Future<void> confirmDeleteOfflineItem(
  BuildContext context,
  OfflineItem item,
) async {
  final isFolder = item is OfflineFolder;
  final kind = isFolder
      ? 'Folder'
      : item.mediaType.isReading
      ? 'Chapter'
      : 'Episode';

  final container = ProviderScope.containerOf(context, listen: false);
  Future<void>? deletion;
  await ConfirmationBottomSheet.show(
    context,
    title: 'Delete $kind?',
    message:
        'This will permanently remove ${item.displayTitle}'
        '${isFolder ? ' and all of its files' : ''}.',
    confirmText: 'Delete',
    isDestructive: true,
    onConfirm: () => deletion = _deleteOfflineItem(context, container, item),
  );
  await deletion;
}

Future<void> _deleteOfflineItem(
  BuildContext context,
  ProviderContainer container,
  OfflineItem item,
) async {
  try {
    await item.entity.delete(recursive: true);
  } catch (error) {
    if (context.mounted) AppSnackbar.info(context, 'Failed to delete: $error');
    return;
  }

  if (context.mounted) {
    AppSnackbar.success(context, 'Deleted ${item.displayTitle}');
  }
  try {
    await container.refresh(offlineDownloadsProvider.future);
  } catch (_) {}
}
