import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_edit_form.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_header.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_stats.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_logout_dialog.dart';
import 'package:shonenx/features/insights/local_metrics_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:url_launcher/url_launcher.dart';

import 'profile_panel.dart';

import 'package:shonenx/shared/widgets/app_page_insets.dart';

part 'local_profile_editor.dart';
part 'profile_overview.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.initialTracker, this.userId});

  final TrackerType? initialTracker;
  final String? userId;

  static Future<void> open(
    BuildContext context, {
    required TrackerType trackerType,
  }) => context.push<void>(profileLocation(trackerType));

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  TrackerType? _selected;
  bool _editing = false;
  bool _busy = false;
  int _revision = 0;
  ProfileSection _section = ProfileSection.overview;

  void _select(TrackerType type) {
    if (widget.userId == null) {
      ref.read(trackingPrefsProvider.notifier).setProfileTracker(type);
    }
    setState(() {
      _selected = type;
      _editing = false;
      _section = ProfileSection.overview;
    });
  }

  Future<void> _accountAction(Future<void> Function() run) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await run();
    } catch (error) {
      if (mounted) {
        AppSnackbar.error(context, profileError(error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(trackingPrefsProvider);
    final tokens = ref.watch(authTokensProvider);
    final profiles = ref.watch(trackerProfileProvider);
    final primary = ref.watch(
      profileTrackerProvider,
    );
    final available = [
      TrackerType.local,
      for (final type in TrackerType.values)
        if (type != TrackerType.local &&
            prefs.isTrackerEnabled(type) &&
            (tokens.value?.containsKey(type) ?? false))
          type,
    ];
    final ownRoute = widget.userId == null;
    final requested =
        _selected ??
        widget.initialTracker ??
        (available.contains(primary) ? primary : available.last);
    final tracker = ref
        .watch(availableTrackersProvider)
        .firstWhere((entry) => entry.type == requested);
    final type = tracker.type;
    final remote = tracker is RemoteTracker ? tracker : null;
    final local = type == TrackerType.local;
    final adapter = tracker.profileAdapter;
    final viewer = profiles[type];
    final viewingSelf =
        ownRoute || (viewer != null && viewer.id == widget.userId);
    final canAccess = available.contains(type);
    final wide = MediaQuery.sizeOf(context).width >= 840;
    void manage() => context.push('/settings/tracking');

    final cs = Theme.of(context).colorScheme;

    return AppScaffold(
      title: _editing ? 'Edit profile' : 'Profile',
      actions: [
        if (ownRoute && available.length > 1)
          AppDropdown<TrackerType>(
            value: canAccess ? type : null,
            isExpanded: false,
            compact: true,
            items: [
              for (final entry in available)
                DropdownMenuItem(
                  value: entry,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      entry.getIconWidget(size: 15, color: cs.onSurface),
                      const SizedBox(width: 7),
                      Text(entry.displayName),
                    ],
                  ),
                ),
            ],
            onChanged: _busy
                ? null
                : (value) {
                    if (value != null) _select(value);
                  },
          ),
        if (ownRoute) ...[
          if (available.length > 1) const SizedBox(width: 8),
          AppIconButton(
            size: 36,
            radius: 18,
            backgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.72),
            tooltip: 'Insights',
            onPressed: () => context.push('/insights'),
            icon: const Icon(Icons.insights_rounded, size: 20),
          ),
          const SizedBox(width: 8),
          AppIconButton(
            size: 36,
            radius: 18,
            backgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.72),
            tooltip: context.t.tracking.manageTrackers,
            onPressed: manage,
            icon: const Icon(Icons.settings_outlined, size: 18),
          ),
        ],
        const SizedBox(width: 12),
      ],
      body: Padding(
        padding: AppPageInsets.sides,
        child: Builder(
          builder: (_) {
            if (!canAccess) {
              return tokens.isLoading
                  ? const Center(
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    )
                  : AppEmptyState(
                      icon: Icons.person_off_outlined,
                      title: '${type.displayName} is unavailable',
                      subtitle: context
                          .t
                          .tracking
                          .enableConnectTrackerTrackingSettings,
                      action: AppButton(
                        label: context.t.tracking.manageTrackers,
                        onPressed: manage,
                      ),
                    );
            }
            if (!viewingSelf && !adapter.supportsPeople) {
              return AppEmptyState(
                icon: Icons.person_off_outlined,
                title: context.t.tracking.profileUnavailable,
                subtitle: context.t.tracking.trackerDoesNotExposeOther,
              );
            }
            if (remote != null && viewingSelf && viewer == null) {
              return AppEmptyState(
                icon: Icons.sync_rounded,
                title: context.t.tracking.loadYourProfile,
                subtitle:
                    'Retrieve your account information from ${type.displayName}.',
                action: AppButton(
                  label: context.t.tracking.refreshProfile,
                  isLoading: _busy,
                  onPressed: () => _accountAction(() => _refresh(remote)),
                ),
              );
            }
            if (local && _editing) {
              return _LocalProfileEditor(
                profile: viewer,
                onCancel: () => setState(() => _editing = false),
                onSave: (profile) {
                  ref
                      .read(trackerProfileProvider.notifier)
                      .saveProfile(type, profile);
                  setState(() => _editing = false);
                },
              );
            }
            return _ProfileSubjectView(
              key: ValueKey((type, widget.userId, viewingSelf)),
              adapter: adapter,
              type: type,
              viewer: viewer,
              userId: viewingSelf ? null : widget.userId,
              wide: wide,
              primary: primary == type,
              revision: _revision,
              section: _section,
              onSection: (section) => setState(() => _section = section),
              primaryActionLabel: viewingSelf
                  ? (local ? 'Edit' : 'Refresh')
                  : null,
              primaryActionIcon: viewingSelf
                  ? (local ? Icons.edit_outlined : Icons.refresh_rounded)
                  : null,
              onPrimaryAction: !viewingSelf || _busy
                  ? null
                  : (local
                        ? () => setState(() => _editing = true)
                        : () => _accountAction(() => _refresh(remote!))),
              actionItems: [
                if (viewingSelf && primary != type)
                  AppActionItem(
                    icon: Icons.star_outline_rounded,
                    label: 'Set as default profile',
                    enabled: !_busy,
                    onTap: () => ref
                        .read(trackingPrefsProvider.notifier)
                        .setProfileTracker(type),
                  ),
                if (viewingSelf && remote != null)
                  AppActionItem(
                    icon: Icons.logout_rounded,
                    tooltip: context.t.common.logOut,
                    isDestructive: true,
                    enabled: !_busy,
                    onTap: () => confirmTrackerLogout(
                      context,
                      ref,
                      remote,
                      onLoggedOut: () {
                        if (!mounted) return;
                        setState(() {
                          _selected = available.lastWhere(
                            (entry) => entry != remote.type,
                            orElse: () => TrackerType.local,
                          );
                          _editing = false;
                          _section = ProfileSection.overview;
                        });
                      },
                    ),
                  ),
              ],
              onSettingsSaved: remote == null || !viewingSelf
                  ? null
                  : () => _accountAction(() => _refresh(remote)),
            );
          },
        ),
      ),
    );
  }

  Future<void> _refresh(RemoteTracker remote) async {
    final account = ref.read(authTokensProvider).value?[remote.type];
    final profile = await remote.fetchProfile();
    if (!mounted ||
        ref.read(authTokensProvider).value?[remote.type] != account) {
      return;
    }
    ref.read(trackerProfileProvider.notifier).saveProfile(remote.type, profile);
    setState(() => _revision++);
  }
}

class _ProfileSubjectView extends ConsumerStatefulWidget {
  const _ProfileSubjectView({
    super.key,
    required this.adapter,
    required this.type,
    required this.viewer,
    required this.userId,
    required this.wide,
    required this.primary,
    required this.section,
    required this.onSection,
    required this.actionItems,
    required this.revision,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.onPrimaryAction,
    this.onSettingsSaved,
  });

  final ProfileAdapter adapter;
  final TrackerType type;
  final TrackerProfile? viewer;
  final String? userId;
  final bool wide;
  final bool primary;
  final int revision;
  final ProfileSection section;
  final ValueChanged<ProfileSection> onSection;
  final List<AppActionItem> actionItems;
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final VoidCallback? onPrimaryAction;
  final Future<void> Function()? onSettingsSaved;

  @override
  ConsumerState<_ProfileSubjectView> createState() =>
      _ProfileSubjectViewState();
}

class _ProfileSubjectViewState extends ConsumerState<_ProfileSubjectView> {
  Future<TrackerProfile>? _publicProfile;
  Future<List<ProfileAction>>? _headerActions;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _refreshProfile();
  }

  @override
  void didUpdateWidget(covariant _ProfileSubjectView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision ||
        oldWidget.viewer?.id != widget.viewer?.id) {
      _refreshProfile();
    }
  }

  ProfileSubject _subject(TrackerProfile profile) => (
    profile: profile,
    isViewer: widget.userId == null || profile.id == widget.viewer?.id,
    viewerId: widget.viewer?.id,
  );

  void _refreshProfile() {
    final userId = widget.userId;
    if (userId != null) {
      _publicProfile = widget.adapter.loadPerson(userId);
      _headerActions = null;
    } else {
      final profile = widget.viewer;
      _headerActions = profile == null
          ? null
          : widget.adapter.headerActions(_subject(profile));
    }
  }

  Future<void> _runHeaderAction(
    ProfileAction action,
    ProfileSubject subject,
  ) async {
    setState(() => _working = true);
    try {
      if (!await runProfileAction(context, action) || !mounted) return;
      if (action.kind == ProfileActionKind.settings) {
        await widget.onSettingsSaved?.call();
      }
      if (!mounted) return;
      setState(() => _headerActions = widget.adapter.headerActions(subject));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userId == null) {
      return _buildProfile(
        widget.viewer ?? const TrackerProfile(id: 'local', username: 'Guest'),
      );
    }
    return FutureBuilder(
      future: _publicProfile,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AppEmptyState(
            icon: Icons.person_off_outlined,
            title: context.t.tracking.couldnTLoadProfile,
            subtitle: profileError(snapshot.error!),
            action: AppButton(
              label: context.t.common.retry,
              onPressed: () => setState(_refreshProfile),
            ),
          );
        }
        final profile = snapshot.data;
        if (profile == null) {
          return const Center(
            child: AppProgressIndicator(type: AppProgressType.circular),
          );
        }
        return _buildProfile(profile);
      },
    );
  }

  IconData _sectionIcon(ProfileSection section) => switch (section) {
    ProfileSection.overview => Icons.person_outline_rounded,
    ProfileSection.activity => Icons.timeline_rounded,
    ProfileSection.lists => Icons.list_alt_rounded,
    ProfileSection.favorites => Icons.favorite_outline_rounded,
    ProfileSection.stats => Icons.bar_chart_rounded,
    ProfileSection.people => Icons.group_outlined,
    ProfileSection.reviews => Icons.rate_review_outlined,
    ProfileSection.discussions => Icons.forum_outlined,
    ProfileSection.notifications => Icons.notifications_none_rounded,
    ProfileSection.messages => Icons.mail_outline_rounded,
    ProfileSection.history => Icons.history_rounded,
    ProfileSection.ratings => Icons.star_outline_rounded,
  };

  Widget _buildProfile(TrackerProfile profile) {
    final subject = _subject(profile);
    final sections = widget.adapter.navigationSections(subject);
    final section = sections.contains(widget.section)
        ? widget.section
        : sections.firstOrNull;
    final uri = Uri.tryParse(profile.profileUrl ?? '');
    final canOpenWeb =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
    final local = widget.type == TrackerType.local;
    final primaryActions = [
      ...widget.actionItems,
      if (canOpenWeb)
        AppActionItem(
          icon: Icons.link_rounded,
          label: context.t.tracking.copyLink,
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: uri.toString()));
            if (mounted) {
              AppSnackbar.info(context, 'Profile link copied');
            }
          },
        ),
    ];
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrackerProfileHeader(
          trackerType: widget.type,
          profile: profile,
          isPrimary: subject.isViewer && widget.primary,
          isRemote: !local,
          primaryActionLabel: widget.primaryActionLabel,
          primaryActionIcon: widget.primaryActionIcon,
          onPrimaryAction: widget.onPrimaryAction,
          onOpenWeb: canOpenWeb
              ? () => launchUrl(uri, mode: LaunchMode.externalApplication)
              : null,
        ),
        if (primaryActions.isNotEmpty) ...[
          const SizedBox(height: 16),
          AppActionButtonGroup(
            outlined: false,
            variant: AppActionGroupVariant.surface,
            items: primaryActions,
          ),
        ],
        FutureBuilder(
          future: _headerActions ??= widget.adapter.headerActions(subject),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AppButton(
                  label: context.t.tracking.retryProfileActions,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: () => setState(
                    () =>
                        _headerActions = widget.adapter.headerActions(subject),
                  ),
                ),
              );
            }
            final actions = snapshot.data ?? const <ProfileAction>[];
            if (actions.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final action in actions)
                    AppButton(
                      label: action.label,
                      variant: AppButtonVariant.tonal,
                      size: AppButtonSize.small,
                      onPressed: _working
                          ? null
                          : () => _runHeaderAction(action, subject),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
    final cs = Theme.of(context).colorScheme;
    final tabs = sections.length <= 1
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final entry in sections)
                          Tooltip(
                            key: ValueKey(entry),
                            message: entry.label,
                            child: AppPillNavItem(
                              icon: _sectionIcon(entry),
                              label: entry.label,
                              active: section == entry,
                              activeBg: cs.primaryContainer,
                              activeFg: cs.onPrimaryContainer,
                              iconSize: 18,
                              horizontalVPadding: 10,
                              onTap: () => widget.onSection(entry),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
    Widget content({required bool scrolling}) {
      if (section == null) {
        const empty = SizedBox.shrink();
        return scrolling ? empty : const SliverToBoxAdapter(child: empty);
      }
      if (section == ProfileSection.overview) {
        final overview = _Overview(
          key: ValueKey((widget.type, profile.id, widget.revision)),
          subject: subject,
          type: widget.type,
          sections: sections,
          onSection: widget.onSection,
          adapter: widget.adapter,
        );
        return scrolling
            ? ListView(children: [overview])
            : SliverToBoxAdapter(child: overview);
      }
      final search = widget.adapter.search(section, subject);
      return ProfilePanel(
        key: ValueKey((widget.type, profile.id, section, widget.revision)),
        type: widget.type,
        filters: widget.adapter.filters(section, subject),
        searchLabel: search?.label,
        searchFilter: search?.filter,
        scrollable: scrolling,
        load: (page, filter, query) => widget.adapter.loadSection(
          subject,
          section,
          page: page,
          filter: filter,
          query: query,
        ),
        onChanged: section == ProfileSection.people
            ? () => setState(
                () => _headerActions = widget.adapter.headerActions(subject),
              )
            : null,
      );
    }

    if (widget.wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 310, child: SingleChildScrollView(child: header)),
          const SizedBox(width: 36),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tabs,
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.02),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey((widget.type, profile.id, section)),
                      child: content(scrolling: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: header),
        SliverToBoxAdapter(child: tabs),
        content(scrolling: false),
      ],
    );
  }
}
