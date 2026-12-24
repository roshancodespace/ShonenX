import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/core/router/notification_destination.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/manual_tracker_match_sheet.dart';
import 'package:shonenx/features/notifications/domain/airing_reminders.dart';
import 'package:shonenx/features/notifications/domain/models/airing_schedule.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/features/notifications/providers/notification_subscriptions_provider.dart';
import 'package:shonenx/features/notifications/providers/upcoming_airing_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class NotificationSubscriptionSheet extends ConsumerStatefulWidget {
  final UnifiedMedia media;

  const NotificationSubscriptionSheet({super.key, required this.media});

  static Future<void> show(BuildContext context, UnifiedMedia media) {
    return AppSheet.showContent<void>(
      context: context,
      builder: (_) => NotificationSubscriptionSheet(media: media),
    );
  }

  @override
  ConsumerState<NotificationSubscriptionSheet> createState() =>
      _NotificationSubscriptionSheetState();
}

class _NotificationSubscriptionSheetState
    extends ConsumerState<NotificationSubscriptionSheet> {
  late final NotificationSubscription? _existing;
  late SubscriptionMode _mode;
  late int _offset;
  int? _target;
  bool _busy = false;
  String? _error;

  SubscriptionType get _type => airingSubscriptionType(widget.media.type);

  @override
  void initState() {
    super.initState();
    _existing = ref
        .read(notificationSubscriptionsProvider.notifier)
        .getSubscription(_type, widget.media.id);
    _mode = _existing?.mode ?? SubscriptionMode.nextOnly;
    _offset = _existing?.offsetMinutes ?? 0;
    _target = _mode == SubscriptionMode.targetEpisode
        ? _existing?.upcomingEpisode
        : null;
  }

  Future<void> _save(List<AiringSchedule> releases) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (NotificationService.supportsScheduledReminders &&
          !await NotificationService.instance.requestPermissions()) {
        if (mounted) {
          setState(
            () => _error =
                'Allow notifications in system settings to save reminders.',
          );
        }
        return;
      }
      if (!mounted) return;
      final media = widget.media;
      final target = selectAiringReleases(
        mode: _mode,
        schedules: releases,
        now: DateTime.now(),
        targetEpisode: _target,
      ).firstOrNull;
      final sub = NotificationSubscription()
        ..type = _type
        ..referenceId = media.id
        ..title = media.title.getPreferedTitle
        ..image = media.cover ?? media.banner ?? ''
        ..mode = _mode
        ..offsetMinutes = _offset
        ..upcomingIdentifier = target == null ? null : 'ep_${target.episode}'
        ..upcomingTime = target?.airingAt;
      final saved = await ref
          .read(notificationSubscriptionsProvider.notifier)
          .saveSubscription(
            sub,
            schedules: releases,
            route: notificationMediaRoute(media),
          );
      if (!mounted) return;
      if (saved) {
        Navigator.of(context).pop();
      } else {
        setState(
          () => _error = 'Couldn’t schedule a reminder for this release.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Couldn’t save your reminders. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(notificationSubscriptionsProvider.notifier)
          .deleteSubscription(_existing!.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Couldn’t remove the reminders. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _formatDate(BuildContext context, DateTime timestamp) {
    final local = timestamp.toLocal();
    final material = MaterialLocalizations.of(context);
    return '${material.formatShortDate(local)} · ${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  Future<void> _matchAiring(AiringQuery query) async {
    final matched = await AppSheet.showContent<bool>(
      context: context,
      builder: (_) => ManualTrackerMatchSheet(
        mediaTitle: query.title,
        type: query.type,
        targetTracker: TrackerType.anilist,
      ),
    );
    if (mounted && matched == true) {
      ref.invalidate(upcomingAiringProvider(query));
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    final query = airingQueryFor(media);
    final episode = media.nextEpisode;
    final airingAt = media.airingAt;
    final stored = _existing?.upcomingRelease;
    final now = DateTime.now();
    final canFetch = media.type == MediaType.ANIME;
    final known = [
      if (stored != null &&
          (_existing?.mode != SubscriptionMode.targetEpisode ||
              _mode == SubscriptionMode.targetEpisode))
        stored,
      if (episode != null && airingAt != null)
        AiringSchedule(episode: episode, airingAt: airingAt),
    ];
    final loadSchedule =
        canFetch &&
        (_mode != SubscriptionMode.nextOnly ||
            upcomingAiringReleases(known, now).isEmpty);
    final schedule = loadSchedule
        ? ref.watch(upcomingAiringProvider(query))
        : null;
    final releases = upcomingAiringReleases([
      ...known,
      ...?schedule?.value,
    ], now);
    final selected = selectAiringReleases(
      mode: _mode,
      schedules: releases,
      now: now,
      targetEpisode: _target,
    ).firstOrNull;
    final waitingForSeason = _mode == SubscriptionMode.entireSeason;
    final canSave =
        !_busy &&
        (selected != null || (waitingForSeason && schedule?.isLoading != true));
    final theme = Theme.of(context);
    final unit = _type == SubscriptionType.mangaChapter ? 'chapter' : 'episode';
    final choices = [
      (
        SubscriptionMode.nextOnly,
        'Next $unit',
        'One reminder for the upcoming release.',
      ),
      if (canFetch || _mode == SubscriptionMode.targetEpisode)
        (
          SubscriptionMode.targetEpisode,
          'Specific $unit',
          'Choose a release from the schedule.',
        ),
      if (canFetch || waitingForSeason)
        (
          SubscriptionMode.entireSeason,
          'Every episode',
          'Follow this season’s announced releases.',
        ),
    ];

    return AppSheet(
      title: context.t.notifications.airingReminders,
      subtitle: query.title,
      footer: OverflowBar(
        alignment: MainAxisAlignment.end,
        spacing: 8,
        overflowSpacing: 8,
        children: [
          if (_existing != null)
            AppButton(
              label: context.t.notifications.removeReminders,
              variant: AppButtonVariant.text,
              onPressed: _busy ? null : _remove,
            ),
          AppButton(
            label: context.t.notifications.saveReminders,
            isLoading: _busy,
            onPressed: canSave ? () => _save(releases) : null,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!NotificationService.supportsScheduledReminders)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  context.t.notifications.desktopPreviewRemindersSavedHere,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            AppCardGroup(
              children: [
                for (final (mode, label, description) in choices)
                  AppCardSurface(
                    onTap: _busy
                        ? null
                        : () => setState(() {
                            _mode = mode;
                            _error = null;
                          }),
                    selected: _mode == mode,
                    semanticLabel: '$label. $description',
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _mode == mode
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: theme.textTheme.titleSmall),
                              Text(
                                description,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (_mode == SubscriptionMode.targetEpisode &&
                releases.isNotEmpty) ...[
              const SizedBox(height: 16),
              AppDropdown<int>(
                value: selected?.episode,
                hint: 'Choose an $unit',
                isExpanded: true,
                items: [
                  for (final release in releases)
                    DropdownMenuItem(
                      value: release.episode,
                      child: Text(
                        'Episode ${release.episode} · ${_formatDate(context, release.airingAt)}',
                      ),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _target = value),
              ),
            ],
            if (schedule?.isLoading == true && releases.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: AppProgressIndicator(type: AppProgressType.circular),
                ),
              )
            else if (releases.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                waitingForSeason
                    ? 'Reminders will be scheduled when release dates become available.'
                    : 'There’s no upcoming release date yet.',
              ),
              if (canFetch)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    label: context.t.notifications.matchOnAniList,
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: _busy ? null : () => _matchAiring(query),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            Text(
              context.t.notifications.remindMe,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final offset in {0, 15, 60, _offset})
                  AppChip(
                    label: switch (offset) {
                      0 => 'At release',
                      60 => '1 hour before',
                      _ => '$offset min before',
                    },
                    selected: _offset == offset,
                    showBorder: false,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _offset = offset),
                  ),
              ],
            ),
            if (selected != null) ...[
              const SizedBox(height: 12),
              Text(
                'Next reminder · ${_formatDate(context, airingReminderTime(selected, _offset, now))}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}
