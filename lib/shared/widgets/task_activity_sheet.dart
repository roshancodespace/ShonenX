import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

bool _activeDownload(DownloadTask task) =>
    task.status == DownloadStatus.pending ||
    task.status == DownloadStatus.downloading ||
    task.status == DownloadStatus.failed;

final taskActivityCountProvider = Provider.autoDispose<int>((ref) {
  final downloads = ref.watch(
    downloadTasksProvider.select<int>(
      (state) => state.value?.where(_activeDownload).length ?? 0,
    ),
  );
  final updates = ref.watch(
    trackingQueueProvider.select<int>((updates) => updates.length),
  );
  final operations = ref.watch(extensionOperationCountProvider);
  return downloads + updates + operations;
});

class TaskActivityButton extends ConsumerWidget {
  const TaskActivityButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(taskActivityCountProvider);
    return AppIconButton(
      tooltip: 'Activity',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.pending_actions_outlined),
      ),
      onPressed: () => TaskActivitySheet.show(context),
    );
  }
}

class TaskActivitySheet extends ConsumerWidget {
  const TaskActivitySheet({super.key});

  static Future<void> show(BuildContext context) async {
    await AppSheet.showContent(
      context: context,
      builder: (_) => const TaskActivitySheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final tasksState = ref.watch(downloadTasksProvider);
    final downloads = (tasksState.value ?? const <DownloadTask>[])
        .where((task) => _activeDownload(task) || task.status == DownloadStatus.paused)
        .toList();
    final pending = ref.watch(trackingQueueProvider).length;
    final failed = ref.watch(syncErrorsProvider);
    final operations = ref.watch(extensionOperationCountProvider);
    final hasTasks = downloads.isNotEmpty || pending > 0 || operations > 0;

    return AppSheet(
      title: 'Activity',
      child: ListView(
        shrinkWrap: true,
        children: [
          if (tasksState.isLoading)
            const AppProgressIndicator(type: AppProgressType.linear),
          if (!hasTasks && !tasksState.isLoading && !tasksState.hasError)
            const AppEmptyState(
              icon: Icons.check_circle_outline,
              title: 'No active tasks',
            ),
          if (tasksState.hasError)
            ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(t.downloads.title),
              subtitle: Text(t.common.failed),
              onTap: () => ref.invalidate(downloadTasksProvider),
            ),
          if (downloads.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.download_outlined),
              title: Text(t.downloads.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pop();
                context.goDownloads();
              },
            ),
            for (final task in downloads)
              ListTile(
                title: Text(task.mediaTitle.isEmpty ? task.fileName : task.mediaTitle,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.errorReason ??
                        '${task.fileName} · ${task.status.name}',
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (task.status == DownloadStatus.downloading)
                      AppProgressIndicator(
                        type: AppProgressType.linear,
                        value: task.progress >= 0 ? task.progress : null,
                      ),
                  ],
                ),
                trailing: task.status == DownloadStatus.downloading ||
                        task.status == DownloadStatus.pending
                    ? AppIconButton(
                        tooltip: 'Pause',
                        icon: const Icon(Icons.pause_rounded),
                        onPressed: () => ref.read(downloadManagerProvider.notifier).pauseDownload(task.id),
                      )
                    : AppIconButton(
                        tooltip: t.common.resume,
                        icon: const Icon(Icons.play_arrow_rounded),
                        onPressed: () => ref.read(downloadManagerProvider.notifier).startDownload(task),
                      ),
              ),
          ],
          if (pending > 0)
            ListTile(
              leading: const Icon(Icons.sync_rounded),
              title: Text(t.settings.tracking),
              subtitle: Text('$pending pending · ${failed.length} failed'),
              trailing: AppIconButton(
                tooltip: t.common.retry,
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.read(syncEngineProvider).retryPending(),
              ),
              onTap: () {
                Navigator.of(context).pop();
                context.pushSettingsTracking();
              },
            ),
          if (operations > 0)
            ListTile(
              leading: const Icon(Icons.extension_outlined),
              title: Text(t.settings.extensions),
              subtitle: Text('$operations operation(s) running'),
              trailing: const SizedBox(
                width: 24,
                height: 24,
                child: AppProgressIndicator(type: AppProgressType.circular),
              ),
              onTap: () {
                Navigator.of(context).pop();
                context.pushSettingsExtensions();
              },
            ),
        ],
      ),
    );
  }
}
