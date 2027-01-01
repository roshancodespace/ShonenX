import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/media_queue_provider.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

class MediaQueueSheet extends ConsumerWidget {
  const MediaQueueSheet({super.key});

  static Future<void> show(BuildContext context, WidgetRef ref) async {
    if (ref.read(securityPrefsProvider).incognitoMode) return;
    final selected = await AppSheet.showContent<HistoryEntry>(
      context: context,
      builder: (_) => const MediaQueueSheet(),
    );
    if (!context.mounted || selected == null) return;

    try {
      final media = selected.toUnifiedMedia(playbackId: selected.providerId);
      final sources = await ref.read(media.type.playbackSourcesProvider.future);
      if (!context.mounted) return;
      final source = sources.where((item) => item.key == selected.sourceId).firstOrNull;
      if (source == null) throw StateError('Source unavailable');
      if (ref.read(securityPrefsProvider).incognitoMode) return;
      final episode = UnifiedEpisode(
        id: selected.itemId!,
        number: selected.itemNumber,
        title: selected.itemTitle,
        season: selected.season,
        scanlator: selected.scanlator,
      );
      await ref.read(mediaQueueProvider.notifier).remove(selected);
      if (!context.mounted) return;
      if (media.type.usesAnimeSources) {
        context.pushPlayer(PlayerModeOnline(
          media: media, episode: episode, sourceInfo: source,
        ));
      } else {
        context.pushReader(ReaderModeOnline(
          media: media, episode: episode, sourceInfo: source,
        ));
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open queued item. Check its source.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(mediaQueueProvider);
    final queue = ref.read(mediaQueueProvider.notifier);
    return AppSheet(
      title: 'Up next',
      child: entries.isEmpty
          ? const AppEmptyState(
              icon: Icons.playlist_play_rounded,
              title: 'Nothing queued',
              subtitle: 'Add an episode or chapter from its menu.',
            )
          : ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              itemCount: entries.length,
              onReorder: (from, to) => queue.move(from, to > from ? to - 1 : to),
              itemBuilder: (context, index) {
                final item = entries[index];
                final media = item.toUnifiedMedia();
                final unit = media.type.usesAnimeSources ? 'Episode' : 'Chapter';
                final number = item.itemNumber;
                final displayNumber = number == number.toInt() ? number.toInt() : number;
                return ListTile(
                  key: ObjectKey(item),
                  leading: const Icon(Icons.play_circle_outline),
                  title: Text(item.mediaTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${item.season == null ? '' : 'S${item.season} · '}$unit $displayNumber · ${item.sourceName ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.of(context).pop(item),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIconButton(
                        tooltip: 'Remove',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => queue.remove(item),
                      ),
                      ReorderableDragStartListener(
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.drag_handle_rounded),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
