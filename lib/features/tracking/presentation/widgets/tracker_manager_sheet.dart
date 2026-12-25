import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/tracking/domain/isar_tracker_link.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/tracking/presentation/widgets/edit_tracker_sheet.dart';
import 'package:shonenx/features/tracking/presentation/widgets/link_tracker_dialog.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_link_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class TrackerManagerSheet extends ConsumerWidget {
  final UnifiedMedia media;

  const TrackerManagerSheet({super.key, required this.media});

  static String _fmt(double value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final trackerLinks =
        ref.watch(trackerLinkProvider(media.storageKey)).value ?? {};
    final activeTrackers = ref.watch(activeTrackersProvider(media.type));
    final key = trackingMediaKey(media);
    final completion = ref.watch(episodeTrackingForMediaProvider(key));
    final pending = ref.watch(trackingQueueProvider).values
        .where((update) => trackingMediaKey(update.media) == key)
        .toList();
    final syncErrors = ref.watch(syncErrorsProvider);
    final prefs = ref.watch(trackingPrefsProvider);
    final isReading =
        media.type == MediaType.MANGA || media.type == MediaType.NOVEL;
    final unitLabel = isReading ? 'Ch' : 'Ep';

    final linearEntries = <({TrackingService tracker, double progress})>[];
    for (final tracker in activeTrackers) {
      if (!linearTrackingTypes.contains(tracker.type) ||
          !prefs.isTrackerEnabled(tracker.type) ||
          !trackerLinks.containsKey(tracker.type)) {
        continue;
      }
      final progress = ref
          .watch(mediaTrackingProvider(TrackingQuery(tracker.type, media)))
          .value
          ?.progress;
      if (progress != null) {
        linearEntries.add((tracker: tracker, progress: progress));
      }
    }
    final target = linearEntries.fold<double>(
      0,
      (max, entry) => entry.progress > max ? entry.progress : max,
    );
    final leadingNames = linearEntries
        .where((entry) => entry.progress == target && target > 0)
        .map((entry) => entry.tracker.type.displayName)
        .toList();
    final laggingEntries = linearEntries
        .where((entry) => entry.progress < target)
        .toList();
    final showSync =
        media.type != MediaType.TV &&
        linearEntries.length > 1 &&
        laggingEntries.isNotEmpty;
    final failedMessages = <String>[
      for (final update in pending)
        if (syncErrors[update.key] case final message?)
          '${update.tracker.displayName}: $message',
    ];
    final hasSyncErrors = failedMessages.isNotEmpty;
    final showTools = showSync || completion != null;

    return AppSheet(
      title: context.t.details.manageTrackers,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pending.isNotEmpty) ...[
              AppCardGroup(
                padding: EdgeInsets.zero,
                children: [
                  AppCardSurface(
                    padding: EdgeInsets.zero,
                    color: hasSyncErrors
                        ? cs.errorContainer.withValues(alpha: 0.65)
                        : null,
                    child: ListTile(
                      minTileHeight: 40,
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasSyncErrors
                              ? cs.errorContainer
                              : cs.surfaceContainerHighest,
                        ),
                        child: Icon(
                          hasSyncErrors
                              ? Icons.sync_problem_rounded
                              : Icons.sync_rounded,
                          size: 20,
                          color: hasSyncErrors
                              ? cs.onErrorContainer
                              : cs.onSurfaceVariant,
                        ),
                      ),
                      title: Text(
                        hasSyncErrors
                            ? '${failedMessages.length} sync ${failedMessages.length == 1 ? 'update failed' : 'updates failed'}'
                            : '${pending.length} pending ${pending.length == 1 ? 'update' : 'updates'}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: hasSyncErrors ? cs.onErrorContainer : null,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          hasSyncErrors
                              ? failedMessages.join('\n')
                              : pending
                                    .map((update) => update.tracker.displayName)
                                    .toSet()
                                    .join(', '),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: hasSyncErrors
                                ? cs.onErrorContainer.withValues(alpha: 0.88)
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      trailing: AppButton(
                        label: context.t.common.retry,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.tonal,
                        onPressed: () =>
                            ref.read(syncEngineProvider).retryPending(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            AppCardGroup(
              padding: EdgeInsets.zero,
              children: activeTrackers.map((tracker) {
                final type = tracker.type;
                final isRemote = tracker is RemoteTracker;
                final isLinked = isRemote
                    ? trackerLinks.containsKey(type)
                    : true;
                final isAuthenticated = type.isAuthenticated(ref) || !isRemote;

                if (isLinked) {
                  return _LinkedTrackerRow(
                    media: media,
                    trackerMapping: isRemote ? trackerLinks[type] : null,
                    tracker: tracker,
                  );
                }

                if (isAuthenticated) {
                  return _AvailableTrackerRow(media: media, tracker: tracker);
                }

                return _LoginTrackerRow(tracker: tracker);
              }).toList(),
            ),
            if (showTools) ...[
              const SizedBox(height: 16),
              AppCardGroup(
                padding: EdgeInsets.zero,
                header: Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'SYNC & LOCAL HISTORY',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.primary,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                children: [
                  if (showSync)
                    AppCardSurface(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        minTileHeight: 40,
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.secondaryContainer,
                          ),
                          child: Icon(
                            Icons.sync_rounded,
                            size: 20,
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                        title: Text(
                          'Sync progress to $unitLabel ${_fmt(target)}',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'From ${leadingNames.join(', ')} · updates ${laggingEntries.map((e) => '${e.tracker.type.displayName} (${_fmt(e.progress)} → ${_fmt(target)})').join(', ')}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        trailing: AppButton(
                          label: 'Sync',
                          size: AppButtonSize.small,
                          onPressed: () async {
                            final confirmed = await AppSheet.showContent<bool>(
                              context: context,
                              useRootNavigator: false,
                              builder: (sheetContext) => AppSheet(
                                title:
                                    'Sync progress to $unitLabel ${_fmt(target)}?',
                                subtitle:
                                    'Only trackers behind will advance. Ratings and status stay unchanged.',
                                footer: Row(
                                  children: [
                                    Expanded(
                                      child: AppButton(
                                        label: context.t.common.cancel,
                                        variant: AppButtonVariant.tonal,
                                        isExpanded: true,
                                        onPressed: () => Navigator.of(
                                          sheetContext,
                                        ).pop(false),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: AppButton(
                                        label: 'Sync now',
                                        isExpanded: true,
                                        onPressed: () => Navigator.of(
                                          sheetContext,
                                        ).pop(true),
                                      ),
                                    ),
                                  ],
                                ),
                                child: AppCardGroup(
                                  padding: EdgeInsets.zero,
                                  children: [
                                    for (final entry in laggingEntries)
                                      AppCardSurface(
                                        padding: EdgeInsets.zero,
                                        child: ListTile(
                                          dense: true,
                                          leading: entry.tracker.type
                                              .getIconWidget(
                                                size: 18,
                                                color: cs.onSurfaceVariant,
                                              ),
                                          title: Text(
                                            entry.tracker.type.displayName,
                                          ),
                                          trailing: Text(
                                            '$unitLabel ${_fmt(entry.progress)} → ${_fmt(target)}',
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: cs.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                            if (confirmed == true && context.mounted) {
                              await ref
                                  .read(syncEngineProvider)
                                  .synchronizeProgress(media, target);
                            }
                          },
                        ),
                      ),
                    ),
                  if (completion != null)
                    AppCardSurface(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        minTileHeight: 40,
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.surfaceContainerHighest,
                          ),
                          child: Icon(
                            Icons.replay_rounded,
                            size: 20,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        title: Text(
                          isReading ? 'Local reading log' : 'Local watch log',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            completion.session > 1
                                ? 'Run ${completion.session} · ${completion.completed.length} marked (${completion.totalCompleted} total on this device)'
                                : '${completion.completed.length} marked · reset checkmarks on this device only',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        trailing: AppButton(
                          label: isReading ? 'Reread' : 'Rewatch',
                          size: AppButtonSize.small,
                          variant: AppButtonVariant.tonal,
                          onPressed: completion.completed.isEmpty
                              ? null
                              : () async {
                                  final confirmed =
                                      await AppSheet.showContent<bool>(
                                        context: context,
                                        useRootNavigator: false,
                                        builder: (sheetContext) => AppSheet(
                                          title: isReading
                                              ? 'Start a local reread?'
                                              : 'Start a local rewatch?',
                                          subtitle:
                                              'Resets checkmarks on this device only.',
                                          footer: Row(
                                            children: [
                                              Expanded(
                                                child: AppButton(
                                                  label:
                                                      context.t.common.cancel,
                                                  variant:
                                                      AppButtonVariant.tonal,
                                                  isExpanded: true,
                                                  onPressed: () => Navigator.of(
                                                    sheetContext,
                                                  ).pop(false),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: AppButton(
                                                  label: isReading
                                                      ? 'Start reread'
                                                      : 'Start rewatch',
                                                  isExpanded: true,
                                                  onPressed: () => Navigator.of(
                                                    sheetContext,
                                                  ).pop(true),
                                                ),
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            'Your previous run (${completion.completed.length} marked) stays saved on this device. Linked trackers such as AniList, MyAnimeList, Simkl, and Trakt are not changed.',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                      );
                                  if (confirmed == true && context.mounted) {
                                    await ref
                                        .read(syncEngineProvider)
                                        .startRewatch(media);
                                  }
                                },
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AvailableTrackerRow extends StatelessWidget {
  final UnifiedMedia media;
  final TrackingService tracker;

  const _AvailableTrackerRow({required this.media, required this.tracker});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AppCardSurface(
      padding: EdgeInsets.zero,
      onTap: () {
        if (tracker is RemoteTracker) {
          AppSheet.showContent(
            context: context,
            useRootNavigator: false,
            builder: (_) => LinkTrackerSheet(
              primaryMediaId: media.storageKey,
              mediaType: media.type,
              initialSearchQuery: media.title.getPreferedTitle,
              tracker: tracker as RemoteTracker,
            ),
          );
        }
      },
      child: ListTile(
        minTileHeight: 40,
        leading: Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cs.surfaceContainerHighest,
          ),
          child: tracker.type.getIconWidget(
            size: 20,
            color: cs.onSurfaceVariant,
          ),
        ),
        title: Text(
          tracker.type.displayName,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Tap to link ${media.type == MediaType.MANGA ? 'manga' : 'anime'}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant.withValues(alpha: 0.78),
            ),
          ),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
      ),
    );
  }
}

class _LoginTrackerRow extends ConsumerWidget {
  final TrackingService tracker;

  const _LoginTrackerRow({required this.tracker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AppCardSurface(
      padding: EdgeInsets.zero,
      child: ListTile(
        minTileHeight: 40,
        leading: Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cs.surfaceContainerHighest,
          ),
          child: tracker.type.getIconWidget(
            size: 20,
            color: cs.onSurfaceVariant,
          ),
        ),
        title: Text(
          tracker.type.displayName,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            context.t.tracking.loginRequired,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant.withValues(alpha: 0.78),
            ),
          ),
        ),
        trailing: AppButton(
          label: context.t.tracking.login,
          variant: AppButtonVariant.tonal,
          size: AppButtonSize.small,
          onPressed: () {
            if (tracker is RemoteTracker) {
              ref
                  .read(authTokensProvider.notifier)
                  .login(tracker as RemoteTracker);
            }
          },
        ),
      ),
    );
  }
}

class _LinkedTrackerRow extends ConsumerWidget {
  final UnifiedMedia media;
  final TrackerMapping? trackerMapping;
  final TrackingService tracker;

  const _LinkedTrackerRow({
    required this.media,
    required this.trackerMapping,
    required this.tracker,
  });

  Future<void> _removeTracker(BuildContext context, WidgetRef ref) async {
    await AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (context) {
        bool isLocal = tracker.type == TrackerType.local;
        bool deleteRemote = isLocal;
        bool isDeleting = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AppSheet(
              title: context.t.tracking.removeConnection,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Remove link with ${tracker.type.displayName}?',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  CheckboxListTile(
                    value: deleteRemote,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(context.t.tracking.alsoRemoveRemoteEntry),
                    subtitle: Text(
                      context.t.tracking.deletesTrackedProgressRemoteService,
                    ),
                    onChanged: isLocal || isDeleting
                        ? null
                        : (value) {
                            setState(() {
                              deleteRemote = value ?? false;
                            });
                          },
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: context.t.tracking.removeConnection,
                    variant: AppButtonVariant.destructive,
                    size: AppButtonSize.large,
                    isExpanded: true,
                    isLoading: isDeleting,
                    onPressed: () async {
                      setState(() {
                        isDeleting = true;
                      });

                      if (deleteRemote) {
                        try {
                          await tracker.removeEntry(
                            trackingId:
                                trackerMapping?.trackingId ?? media.storageKey,
                            mediaType: media.type,
                          );
                        } catch (_) {}
                      }

                      ref
                          .read(trackerLinkProvider(media.storageKey).notifier)
                          .removeLink(tracker.type);

                      if (isLocal) {
                        ref.invalidate(
                          mediaTrackingProvider(
                            TrackingQuery(tracker.type, media),
                          ),
                        );
                      }

                      ref.invalidate(cloudLibraryProvider);

                      if (context.mounted) {
                        context.pop();
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackingState = ref.watch(
      mediaTrackingProvider(TrackingQuery(tracker.type, media)),
    );

    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return trackingState.when(
      loading: () {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: AppProgressIndicator(type: AppProgressType.circular),
          ),
        );
      },
      error: (_, __) {
        return AppCardSurface(
          padding: EdgeInsets.zero,
          child: ListTile(
            minTileHeight: 40,
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.errorContainer,
              ),
              child: Center(
                child: tracker.type.getIconWidget(
                  size: 20,
                  color: cs.onErrorContainer,
                ),
              ),
            ),
            title: Text(
              tracker.type.displayName,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(context.t.tracking.failedToLoad),
            trailing: AppActionButtonGroup(
              height: 36,
              items: [
                AppActionItem(
                  icon: Icons.refresh_rounded,
                  tooltip: context.t.common.retry,
                  onTap: () {
                    ref.invalidate(
                      mediaTrackingProvider(TrackingQuery(tracker.type, media)),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
      data: (listItem) {
        final isRemote = tracker is RemoteTracker;

        if (listItem == null) {
          return AppCardSurface(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: 40,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surfaceContainerHighest,
                ),
                child: Icon(
                  Icons.cloud_off_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ),
              title: Text(
                tracker.type.displayName,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  context.t.tracking.notInList,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.78),
                  ),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isRemote) ...[
                    AppActionButtonGroup(
                      height: 36,
                      items: [
                        AppActionItem(
                          icon: Icons.swap_horiz_rounded,
                          tooltip: context.t.tracking.relink,
                          onTap: () {
                            AppSheet.showContent(
                              context: context,
                              useRootNavigator: false,
                              builder: (_) => LinkTrackerSheet(
                                primaryMediaId: media.storageKey,
                                mediaType: media.type,
                                initialSearchQuery:
                                    media.title.getPreferedTitle,
                                tracker: tracker as RemoteTracker,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                  ],
                  AppButton(
                    label: context.t.common.add,
                    variant: AppButtonVariant.tonal,
                    size: AppButtonSize.small,
                    onPressed: () {
                      final blankItem = TrackedListItem(
                        status: TrackedStatus.unknown,
                        progress: 0,
                        score: 0,
                      );

                      AppSheet.showContent(
                        context: context,
                        useRootNavigator: false,
                        builder: (_) => EditTrackerSheet(
                          media: media,
                          initialItem: blankItem,
                          tracker: tracker,
                          trackingId: trackerMapping?.trackingId,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }

        return AppCardSurface(
          padding: EdgeInsets.zero,
          child: ListTile(
            minTileHeight: 40,
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primaryContainer,
              ),
              child: Center(
                child: tracker.type.getIconWidget(
                  size: 20,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
            title: Text(
              tracker.type.displayName,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${media.type == MediaType.MANGA ? "Ch" : "Ep"} ${listItem.progress.toInt()} • ${listItem.status.getLabelForMedia(media.type)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.78),
                ),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppActionButtonGroup(
                  height: 36,
                  items: [
                    AppActionItem(
                      icon: Icons.link_off_rounded,
                      tooltip: context.t.tracking.unlink,
                      onTap: () => _removeTracker(context, ref),
                    ),
                    if (isRemote)
                      AppActionItem(
                        icon: Icons.swap_horiz_rounded,
                        tooltip: context.t.tracking.relink,
                        onTap: () {
                          AppSheet.showContent(
                            context: context,
                            useRootNavigator: false,
                            builder: (_) => LinkTrackerSheet(
                              primaryMediaId: media.storageKey,
                              mediaType: media.type,
                              initialSearchQuery: media.title.getPreferedTitle,
                              tracker: tracker as RemoteTracker,
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: context.t.common.edit,
                  variant: AppButtonVariant.tonal,
                  size: AppButtonSize.small,
                  onPressed: () {
                    AppSheet.showContent(
                      context: context,
                      useRootNavigator: false,
                      builder: (_) => EditTrackerSheet(
                        media: media,
                        initialItem: listItem,
                        tracker: tracker,
                        trackingId: trackerMapping?.trackingId,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
