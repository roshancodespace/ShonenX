import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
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
}) async {
  if (item.mediaType == OfflineMediaType.manga) {
    context.pushReader(
      ReaderModeOffline(
        filePath: item.entity.path,
        title: folderTitle ?? item.parentTitle ?? item.displayTitle,
        chapterTitle: item.displayTitle,
      ),
    );
    return;
  }

  final tasks = await ref
      .read(downloadRepositoryProvider)
      .getCompletedTasks();
  if (!context.mounted) return;
  final taskByPath = {for (final t in tasks) t.savePath: t};
  final matchedTask = taskByPath[item.entity.path];

  final files = siblings ?? [item];
  final episodes = <UnifiedEpisode>[];
  final filePaths = <String, String>{};
  UnifiedEpisode? activeEp;

  for (var i = 0; i < files.length; i++) {
    final f = files[i];
    final t = taskByPath[f.entity.path];
    final epNum =
        t?.episodeNumber ?? f.episodeNumber ?? _parseEpisodeNumber(f.name, i + 1);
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
    id: matchedTask?.mediaId ?? 'local_${title.hashCode}',
    type: item.folderType ?? item.mediaType.defaultType,
    title: MediaTitle(english: title),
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result.message)));
  }
}

Future<bool> confirmDeleteOfflineItem(
  BuildContext context,
  WidgetRef ref,
  OfflineItem item, {
  required String title,
  required String message,
}) async {
  final delete = await AppSheet.show<bool>(
    context: context,
    title: title,
    child: Builder(
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: Theme.of(sheetContext).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.tonal,
                  isExpanded: true,
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Delete',
                  variant: AppButtonVariant.destructive,
                  isExpanded: true,
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || delete != true) return false;

  try {
    await item.entity.delete(recursive: true);
    ref.invalidate(offlineDownloadsProvider);
    await ref.read(offlineDownloadsProvider.future);
    return true;
  } catch (error) {
    if (context.mounted) {
      AppSnackbar.info(context, 'Failed to delete: $error');
    }
    return false;
  }
}
