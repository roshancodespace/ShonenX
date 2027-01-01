import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'dart:io';

import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_auth_mode.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/tracking/presentation/profile/profile_screen.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_logout_dialog.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/tracker_avatar.dart';
import 'package:shonenx/core/utils/env.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class TrackingSettingsScreen extends ConsumerStatefulWidget {
  const TrackingSettingsScreen({super.key});

  @override
  ConsumerState<TrackingSettingsScreen> createState() =>
      _TrackingSettingsScreenState();
}

class _TrackingSettingsScreenState
    extends ConsumerState<TrackingSettingsScreen> {
  bool _hasCredentials(TrackerType type) {
    final prefs = ref.read(trackingPrefsProvider);
    final custom = prefs.customCredentials[type];
    if (custom != null && custom.clientId.trim().isNotEmpty) {
      return true;
    }
    switch (type) {
      case TrackerType.anilist:
        return Env.ANILIST_CLIENT_ID.isNotEmpty;
      case TrackerType.myanimelist:
        return Env.MAL_CLIENT_ID.isNotEmpty;
      case TrackerType.simkl:
        return Env.SIMKL_CLIENT_ID.isNotEmpty;
      case TrackerType.mangabaka:
        return Env.MANGABAKA_CLIENT_ID.isNotEmpty;
      case TrackerType.trakt:
        return Env.TRAKT_CLIENT_ID.isNotEmpty;
      default:
        return true;
    }
  }

  void _showCredentialsDialog(TrackerType type) {
    final prefs = ref.read(trackingPrefsProvider);
    final custom = prefs.customCredentials[type];
    final hasCustom =
        custom != null &&
        (custom.clientId.trim().isNotEmpty ||
            custom.clientSecret.trim().isNotEmpty);

    final idController = TextEditingController(text: custom?.clientId ?? '');
    final secretController = TextEditingController(
      text: custom?.clientSecret ?? '',
    );

    final t = context.t;
    AppDialog.show(
      context: context,
      title: t.tracking.credentialsTitle(tracker: type.displayName),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.tracking.credentialsBody,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.tracking.activeRedirectUri(
                    mode: prefs.authMode.displayName,
                  ),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  (type == TrackerType.trakt || type == TrackerType.mangabaka)
                      ? 'https://roshancodespace.github.io/ShonenX/oauth/trakt/callback'
                      : (prefs.authMode == TrackerAuthMode.browser ||
                                (prefs.authMode == TrackerAuthMode.auto &&
                                    (Platform.isWindows || Platform.isLinux))
                            ? 'http://localhost:43824/success?code=1337'
                            : 'shonenx://callback'),
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: idController,
            decoration: InputDecoration(
              labelText: t.tracking.clientId,
              hintText: t.tracking.leaveEmptyDefault,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: secretController,
            decoration: InputDecoration(
              labelText: t.tracking.clientSecret,
              hintText: t.tracking.leaveEmptyDefault,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        if (hasCustom)
          TextButton.icon(
            onPressed: () {
              ref
                  .read(trackingPrefsProvider.notifier)
                  .clearCustomCredentials(type);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    t.tracking.credentialsResetSnack(tracker: type.displayName),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.restore, size: 18),
            label: Text(t.common.reset),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        FilledButton(
          onPressed: () {
            final id = idController.text.trim();
            final secret = secretController.text.trim();
            if (id.isEmpty && secret.isEmpty) {
              ref
                  .read(trackingPrefsProvider.notifier)
                  .clearCustomCredentials(type);
            } else {
              ref
                  .read(trackingPrefsProvider.notifier)
                  .setCustomCredentials(type, id, secret);
            }
            Navigator.pop(context);
          },
          child: Text(t.common.save),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;

    final prefs = ref.watch(trackingPrefsProvider);
    final authTokens = ref.watch(authTokensProvider).value ?? {};
    final allTrackers = ref.watch(availableTrackersProvider);
    final pending = ref.watch(trackingQueueProvider).values.toList();
    final failures = ref.watch(syncErrorsProvider);

    return AppScaffold(
      title: t.tracking.syncTitle,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          if (pending.isNotEmpty)
            SettingsSection(
              title: t.settings.dataSync,
              children: [
                SettingsActionTile(
                  icon: Icons.sync_rounded,
                  title: '${pending.length} pending updates',
                  subtitle: '${pending.where((update) => failures.containsKey(update.key)).length} failed',
                  onTap: () => AppSheet.show(
                    context: context,
                    title: t.settings.dataSync,
                    child: Consumer(
                      builder: (context, ref, _) {
                        final updates = ref.watch(trackingQueueProvider).values;
                        final errors = ref.watch(syncErrorsProvider);
                        final accounts = ref.watch(trackerProfileProvider);
                        final preferences = ref.watch(trackingPrefsProvider);
                        String status(TrackingUpdate update) {
                          if (accounts[update.tracker]?.id != update.accountId) {
                            return 'Account unavailable';
                          }
                          if (!preferences.isTrackerEnabled(update.tracker)) {
                            return 'Tracker disabled';
                          }
                          return errors[update.key] ?? 'Pending';
                        }
                        return ListView(
                          shrinkWrap: true,
                          children: [
                            if (updates.isEmpty)
                              ListTile(title: Text(t.common.done)),
                            for (final update in updates)
                              ListTile(
                                title: Text(update.media.title.getPreferedTitle),
                                subtitle: Text(
                                  '${update.tracker.displayName} · ${status(update)}',
                                ),
                              ),
                            if (updates.isNotEmpty)
                              SettingsActionTile(
                                icon: Icons.refresh,
                                title: t.common.retry,
                                onTap: () => ref.read(syncEngineProvider).retryPending(),
                              ),
                          ],
                        );
                      },

                    ),
                  ),
                ),
              ],
            ),
          SettingsSection(
            title: t.settings.general,
            children: [
              SettingsChoiceTile<TrackerAuthMode>(
                title: t.tracking.oAuthMethod,
                value: prefs.authMode,
                segments: [
                  ButtonSegment(
                    value: TrackerAuthMode.auto,
                    label: Text(t.tracking.authAuto),
                    icon: const Icon(Icons.auto_mode_outlined),
                  ),
                  ButtonSegment(
                    value: TrackerAuthMode.browser,
                    label: Text(t.tracking.authBrowser),
                    icon: const Icon(Icons.open_in_browser_outlined),
                  ),
                  ButtonSegment(
                    value: TrackerAuthMode.webview,
                    label: Text(t.tracking.authWebview),
                    icon: const Icon(Icons.web_outlined),
                  ),
                ],
                onChanged: (mode) =>
                    ref.read(trackingPrefsProvider.notifier).setAuthMode(mode),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  prefs.authMode.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SettingsSliderTile(
                icon: Icons.percent,
                title: t.tracking.syncThreshold,
                subtitle: t.tracking.syncThresholdSubtitle(
                  percent: (prefs.syncThreshold * 100).toInt().toString(),
                ),
                value: prefs.syncThreshold,
                min: 0.1,
                max: 1.0,
                divisions: 9,
                label: '${(prefs.syncThreshold * 100).toInt()}%',
                onChanged: (val) {
                  ref
                      .read(trackingPrefsProvider.notifier)
                      .updateSyncThreshold(val);
                },
              ),
            ],
          ),
          SettingsSection(
            title: t.tracking.automationSection,
            children: [
              SettingsSwitchTile(
                icon: Icons.auto_awesome_outlined,
                title: t.tracking.autoLink,
                subtitle: t.tracking.autoLinkSubtitle,
                value: prefs.autoLink,
                onInfoCallback: () {
                  final theme = Theme.of(context);
                  final cs = theme.colorScheme;
                  final textTheme = theme.textTheme;

                  AppSheet.show(
                    context: context,
                    title: t.tracking.autoLink,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_outlined,
                                color: cs.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  t.tracking.autoLinkSheetHeading,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          Text(
                            t.tracking.autoLinkSheetBody,
                            style: textTheme.bodyMedium,
                          ),

                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  size: 24,
                                  color: cs.onPrimaryContainer,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    t.tracking.autoLinkSheetHighlight,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: cs.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          RichText(
                            text: TextSpan(
                              style: textTheme.bodyMedium?.copyWith(
                                color: cs.onSurface,
                              ),
                              children: [
                                TextSpan(
                                  text: t.tracking.bestResultsPrefix,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: t.tracking.bestResultsBody,
                                  style: TextStyle(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            t.tracking.autoLinkFooter,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                onChanged: (_) {
                  ref
                      .read(trackingPrefsProvider.notifier)
                      .toggleAutoLink();
                },
              ),
            ],
          ),
          SettingsSection(
            title: 'Primary trackers',
            children: [
              for (final type in MediaType.values.where(
                ref.watch(contentPrefsProvider).enabledMediaTypes.contains,
              ))
                SettingsDropdownTile<String>(
                  title: type.displayName,
                  subtitle: prefs.primaryFor(type) == ref.watch(primaryTrackerTypeProvider(type))
                      ? null
                      : 'Using ${ref.watch(primaryTrackerTypeProvider(type)).displayName}',
                  icon: switch (type) {
                    MediaType.ANIME => Icons.play_circle_outline_rounded,
                    MediaType.MANGA || MediaType.NOVEL => Icons.menu_book_rounded,
                    MediaType.TV => Icons.tv_rounded,
                    MediaType.MOVIE => Icons.movie_outlined,
                  },
                  value: prefs.primaryFor(type)?.id ?? 'auto',
                  items: [
                    const DropdownMenuItem(value: 'auto', child: Text('Automatic')),
                    for (final tracker in TrackerType.values.where(
                      (tracker) => tracker.mediaTypes.contains(type),
                    ))
                      DropdownMenuItem(
                        value: tracker.id,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            tracker.getIconWidget(size: 18),
                            const SizedBox(width: 8),
                            Text(tracker.displayName),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    if (id == null) return;
                    ref.read(trackingPrefsProvider.notifier).setPrimaryTracker(
                      type, TrackerType.tryFromId(id),
                    );
                  },
                ),
            ],
          ),
          SettingsSection(
            title: t.tracking.trackersSection,
            children: allTrackers.map((tracker) {
              final cs = theme.colorScheme;
              final isRemote = tracker is RemoteTracker;
              final loadingTracker = ref.watch(authLoadingTrackerProvider);
              final isLoggingIn = isRemote && loadingTracker == tracker.type;

              final localProfile = tracker.type.getProfile(ref);
              final isLoggedIn = isRemote
                  ? (authTokens.containsKey(tracker.type) &&
                        localProfile != null)
                  : true;
              final isPrimary =
                  prefs.primaryTrackers.containsValue(tracker.type);

              final profileName = isRemote
                  ? localProfile?.username
                  : (localProfile?.username != null &&
                            localProfile!.username != 'Guest'
                        ? localProfile.username
                        : t.tracking.guest);

              final badgeRadius = (GlobalUI.uiRoundness * 0.75).clamp(
                8.0,
                12.0,
              );
              final hasCreds = _hasCredentials(tracker.type);

              Widget leadingWidget;
              if (isLoggingIn) {
                leadingWidget = Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(badgeRadius),
                  ),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: AppProgressIndicator(
                      type: AppProgressType.circular,
                      strokeWidth: 2.2,
                      color: cs.primary,
                    ),
                  ),
                );
              } else if (isRemote && isLoggedIn) {
                leadingWidget = Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(badgeRadius),
                    border: Border.all(
                      color: isPrimary ? cs.primary : cs.outlineVariant,
                      width: isPrimary ? 2 : 1,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(badgeRadius),
                    child: SmartImage(
                      imageUrl: localProfile?.avatarUrl ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: AppProgressIndicator(
                            type: AppProgressType.circular,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                );
              } else if (!isRemote && localProfile?.avatarUrl != null) {
                leadingWidget = ClipRRect(
                  borderRadius: BorderRadius.circular(badgeRadius),
                  child: TrackerAvatarWidget(
                    imageUrl: localProfile!.avatarUrl,
                    size: 40,
                  ),
                );
              } else {
                leadingWidget = Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? cs.primaryContainer
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(badgeRadius),
                  ),
                  child: isRemote
                      ? tracker.type.getIconWidget(
                          size: 21,
                          color: isPrimary
                              ? cs.onPrimaryContainer
                              : cs.onSurfaceVariant,
                        )
                      : Icon(
                          Icons.cloud_off_rounded,
                          size: 20,
                          color: isPrimary
                              ? cs.onPrimaryContainer
                              : cs.onSurfaceVariant,
                        ),
                );
              }

              Widget trailingWidget;
              if (isLoggingIn) {
                trailingWidget = FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(badgeRadius),
                    ),
                  ),
                  onPressed: null,
                  icon: SizedBox(
                    width: 14,
                    height: 14,
                    child: AppProgressIndicator(
                      type: AppProgressType.circular,
                      strokeWidth: 2,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  label: Text(t.tracking.loggingIn),
                );
              } else if (!isRemote || isLoggedIn) {
                trailingWidget = AppActionButtonGroup(
                  height: 36,
                  variant: AppActionGroupVariant.surface,
                  outlined: false,
                  items: [
                    if (isRemote)
                      AppActionItem(
                        icon: Icons.key_rounded,
                        tooltip: t.tracking.customApiCredsTooltip,
                        onTap: () => _showCredentialsDialog(tracker.type),
                      ),
                    AppActionItem(
                      icon: Icons.edit_outlined,
                      tooltip: t.settings.customize,
                      onTap: () => ProfileScreen.open(
                        context,
                        trackerType: tracker.type,
                      ),
                    ),
                    if (tracker is RemoteTracker)
                      AppActionItem(
                        icon: Icons.logout_rounded,
                        tooltip: t.common.logOut,
                        isDestructive: true,
                        onTap: () =>
                            confirmTrackerLogout(context, ref, tracker),
                      ),
                  ],
                );
              } else if (!hasCreds) {
                trailingWidget = FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.errorContainer,
                    foregroundColor: cs.onErrorContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(badgeRadius),
                    ),
                  ),
                  onPressed: () => _showCredentialsDialog(tracker.type),
                  icon: const Icon(Icons.key_off_rounded, size: 18),
                  label: Text(t.tracking.addCredentials),
                );
              } else {
                trailingWidget = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.key_rounded, size: 20),
                      onPressed: () => _showCredentialsDialog(tracker.type),
                      tooltip: t.tracking.customApiCredsTooltip,
                    ),
                    const SizedBox(width: 4),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(badgeRadius),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () async {
                        try {
                          await ref
                              .read(authTokensProvider.notifier)
                              .login(tracker);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceAll('Exception: ', ''),
                                ),
                                backgroundColor: cs.error,
                              ),
                            );
                          }
                        }
                      },
                      child: Text(t.tracking.login),
                    ),
                  ],
                );
              }

              return AbsorbPointer(
                absorbing: isLoggingIn,
                child: Opacity(
                  opacity: isLoggingIn ? 0.5 : 1.0,
                  child: SettingsCustomTile(
                    color: isPrimary
                        ? Color.alphaBlend(
                            cs.primary.withValues(alpha: 0.12),
                            cs.surfaceContainerHigh,
                          )
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    onTap: isLoggedIn
                        ? () => ProfileScreen.open(context, trackerType: tracker.type)
                        : null,
                    child: Row(
                      children: [
                        leadingWidget,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      tracker.type.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: isPrimary
                                                ? cs.primary
                                                : cs.onSurface,
                                          ),
                                    ),
                                  ),
                                  if (isPrimary) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: cs.primaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        t.tracking.primaryBadge
                                            .replaceAll('(', '')
                                            .replaceAll(')', '')
                                            .trim(),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: cs.onPrimaryContainer,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 10,
                                              height: 1.1,
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              if (isLoggingIn)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: AppProgressIndicator(
                                        type: AppProgressType.circular,
                                        strokeWidth: 2,
                                        color: cs.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      t.tracking.loggingIn,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: cs.primary,
                                          ),
                                    ),
                                  ],
                                )
                              else
                                Row(
                                  children: [
                                    if (isLoggedIn) ...[
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 13,
                                        color: isPrimary
                                            ? cs.primary
                                            : cs.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    Flexible(
                                      child: Text(
                                        isRemote
                                            ? (isLoggedIn
                                                  ? t.tracking.loggedInAs(
                                                      username:
                                                          profileName ?? '',
                                                    )
                                                  : (!hasCreds
                                                        ? t
                                                              .tracking
                                                              .missingApiCreds
                                                        : t
                                                              .tracking
                                                              .notLoggedIn))
                                            : t.tracking.loggedInAs(
                                                username: profileName ?? '',
                                              ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              fontWeight: isLoggedIn
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                              color: !hasCreds
                                                  ? cs.error
                                                  : (isPrimary
                                                        ? cs.onPrimaryContainer
                                                        : cs.onSurfaceVariant),
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        trailingWidget,
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.settings.thisProductUsesTheTraktApiButIsNot,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => launchUrl(
                    Uri.parse(
                      'https://github.com/roshancodespace/ShonenX/blob/main/docs/privacy-policy.md',
                    ),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      context.t.common.privacyPolicy,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
