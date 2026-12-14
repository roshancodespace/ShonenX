import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/engine/trackers/anilist/anilist_tracker.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_edit_form.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_header.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_stats.dart';
import 'package:shonenx/features/tracking/providers/shonenx_metrics_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:url_launcher/url_launcher.dart';

class TrackerProfileSheet extends ConsumerStatefulWidget {
  final TrackerType trackerType;
  final bool embeddedInAppSheet;

  const TrackerProfileSheet({
    super.key,
    required this.trackerType,
    this.embeddedInAppSheet = false,
  });

  static Future<void> show(
    BuildContext context, {
    required TrackerType trackerType,
  }) {
    final cs = Theme.of(context).colorScheme;
    final selected = ValueNotifier<TrackerType>(trackerType);

    return AppBottomSheet.show<void>(
      context: context,
      title: 'Profile',
      useRootNavigator: true,
      actions: [
        ValueListenableBuilder<TrackerType>(
          valueListenable: selected,
          builder: (ctx, active, _) => Consumer(
            builder: (_, ref, __) {
              final tokens = ref.watch(authTokensProvider).value ?? const {};
              return AppDropdown<TrackerType>(
                value: active,
                isExpanded: false,
                customTrigger: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      active.getIconWidget(size: 14, color: cs.primary),
                      const SizedBox(width: 6),
                      Text(
                        active.displayName,
                        style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                onChanged: (t) {
                  if (t != null) selected.value = t;
                },
                items: [
                  for (final t in TrackerType.values)
                    DropdownMenuItem(
                      value: t,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          t.getIconWidget(
                            size: 16,
                            color:
                                (t == TrackerType.local ||
                                    tokens.containsKey(t))
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Flexible(child: Text(t.displayName)),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 6),
        AppIconButton(
          icon: Icon(Icons.info_outline_rounded, color: cs.primary, size: 22),
          tooltip: 'Rankings & Telemetry Info',
          onPressed: () => showRankInfoDialog(context),
        ),
      ],
      child: ValueListenableBuilder<TrackerType>(
        valueListenable: selected,
        builder: (_, active, __) =>
            TrackerProfileSheet(trackerType: active, embeddedInAppSheet: true),
      ),
    ).whenComplete(selected.dispose);
  }

  static void showRankInfoDialog(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    AppDialog.show(
      context: context,
      title: 'Rankings & Telemetry',
      icon: Icon(Icons.info_outline_rounded, color: cs.primary),
      maxWidth: 520,
      actions: [
        AppButton(
          label: 'Got it',
          size: AppButtonSize.small,
          onPressed: () => context.pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Titles unlock as your watched episode count grows across any tracker:',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (final tier in TrackerProfileCapabilities.rankTiers)
                AppCardSurface(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          tier.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        tier.requirement,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  ConsumerState<TrackerProfileSheet> createState() =>
      _TrackerProfileSheetState();
}

class _TrackerProfileSheetState extends ConsumerState<TrackerProfileSheet> {
  late TrackerType _activeTracker;
  bool _isEditing = false;
  bool _isSyncing = false;
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  String? _avatarPath;
  String? _bannerPath;

  @override
  void initState() {
    super.initState();
    _activeTracker = widget.trackerType;
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant TrackerProfileSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trackerType != widget.trackerType) {
      _selectTracker(widget.trackerType);
    }
  }

  void _syncControllers() {
    final profile = ref.read(trackerProfileProvider)[_activeTracker];
    _nameController.text =
        profile?.username != null && profile!.username != 'Guest'
        ? profile.username
        : '';
    _bioController.text = profile?.bio ?? '';
    _avatarPath = profile?.avatarUrl;
    _bannerPath = profile?.bannerUrl;
  }

  void _selectTracker(TrackerType type) {
    if (_activeTracker == type) return;
    setState(() {
      _activeTracker = type;
      _isEditing = false;
      _syncControllers();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _syncRemote() async {
    final tracker = ref
        .read(availableTrackersProvider)
        .firstWhere((t) => t.type == _activeTracker);
    if (tracker is! RemoteTracker) return;
    setState(() => _isSyncing = true);
    try {
      final freshProfile = await tracker.fetchProfile();
      ref
          .read(trackerProfileProvider.notifier)
          .saveProfile(_activeTracker, freshProfile);
      _syncControllers();
    } catch (_) {}
    if (mounted) setState(() => _isSyncing = false);
  }

  Future<void> _pickImage({required bool isBanner}) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = res?.files.single.path;
    if (path != null) {
      setState(() {
        if (isBanner) {
          _bannerPath = path;
        } else {
          _avatarPath = path;
        }
      });
    }
  }

  void _pasteImageUrl({required bool isBanner}) {
    final controller = TextEditingController(
      text: (isBanner ? _bannerPath : _avatarPath) ?? '',
    );
    AppDialog.show(
      context: context,
      title: isBanner ? 'Banner Image URL' : 'Avatar Image URL',
      icon: Icon(
        Icons.link_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => context.pop(),
        ),
        AppButton(
          label: 'Set',
          size: AppButtonSize.small,
          onPressed: () {
            final url = controller.text.trim();
            setState(() {
              if (isBanner) {
                _bannerPath = url.isEmpty ? null : url;
              } else {
                _avatarPath = url.isEmpty ? null : url;
              }
            });
            context.pop();
          },
        ),
      ],
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: isBanner
              ? 'https://example.com/banner.png'
              : 'https://example.com/avatar.png',
        ),
      ),
    );
  }

  void _save() {
    final username = _nameController.text.trim().isEmpty
        ? (_activeTracker == TrackerType.local
              ? 'Guest'
              : _activeTracker.displayName)
        : _nameController.text.trim();
    final bio = _bioController.text.trim();

    final current = ref.read(trackerProfileProvider)[_activeTracker];
    final profile =
        (current ?? TrackerProfile(id: _activeTracker.id, username: username))
            .copyWith(
              username: username,
              avatarUrl: _avatarPath,
              bannerUrl: _bannerPath,
              bio: bio.isEmpty ? null : bio,
            );

    ref
        .read(trackerProfileProvider.notifier)
        .saveProfile(_activeTracker, profile);

    final tracker = ref
        .read(availableTrackersProvider)
        .firstWhere((t) => t.type == _activeTracker);
    if (tracker is AnilistTracker && bio.isNotEmpty) {
      tracker.updateBio(bio);
    }

    setState(() => _isEditing = false);
  }

  Future<void> _login() async {
    final tracker = ref
        .read(availableTrackersProvider)
        .firstWhere((t) => t.type == _activeTracker);
    if (tracker is! RemoteTracker) return;
    try {
      await ref.read(authTokensProvider.notifier).login(tracker);
      if (mounted) _syncControllers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _logout() {
    final tracker = ref
        .read(availableTrackersProvider)
        .firstWhere((t) => t.type == _activeTracker);
    if (tracker is RemoteTracker) {
      ref.read(authTokensProvider.notifier).logout(tracker);
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(trackingPrefsProvider);
    final profiles = ref.watch(trackerProfileProvider);
    final tokens = ref.watch(authTokensProvider).value ?? const {};
    final localMetricsAsync = ref.watch(shonenxLocalMetricsProvider);

    final isPrimary = prefs.primaryTracker == _activeTracker;
    final isRemote = _activeTracker != TrackerType.local;
    final profile = profiles[_activeTracker];
    final isLoggingIn =
        isRemote && ref.watch(authLoadingTrackerProvider) == _activeTracker;
    final isLoggedIn =
        isRemote && tokens.containsKey(_activeTracker) && profile != null;

    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: SingleChildScrollView(
        key: ValueKey('${_activeTracker.id}_$_isEditing'),
        physics: const BouncingScrollPhysics(),
        child: _isEditing
            ? TrackerProfileEditForm(
                trackerType: _activeTracker,
                nameController: _nameController,
                bioController: _bioController,
                avatarPath: _avatarPath,
                bannerPath: _bannerPath,
                onPickAvatarFile: () => _pickImage(isBanner: false),
                onPasteAvatarUrl: () => _pasteImageUrl(isBanner: false),
                onRemoveAvatar: () => setState(() => _avatarPath = null),
                onPickBannerFile: () => _pickImage(isBanner: true),
                onPasteBannerUrl: () => _pasteImageUrl(isBanner: true),
                onRemoveBanner: () => setState(() => _bannerPath = null),
                onCancel: () => setState(() {
                  _syncControllers();
                  _isEditing = false;
                }),
                onSave: _save,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TrackerProfileHeader(
                    trackerType: _activeTracker,
                    profile: profile,
                    isPrimary: isPrimary,
                    isRemote: isRemote,
                    onOpenWeb: profile?.profileUrl == null
                        ? null
                        : () => launchUrl(
                            Uri.parse(profile!.profileUrl!),
                            mode: LaunchMode.externalApplication,
                          ),
                  ),
                  if (profile != null)
                    TrackerProfileStatsSection(
                      trackerType: _activeTracker,
                      profile: profile,
                    ),
                  localMetricsAsync.when(
                    data: (m) => TrackerLocalTelemetryCard(metrics: m),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Customize',
                          icon: Icons.edit_outlined,
                          variant: AppButtonVariant.tonal,
                          isExpanded: true,
                          onPressed: () => setState(() => _isEditing = true),
                        ),
                      ),
                      if (isRemote && isLoggedIn) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            label: 'Sync Profile',
                            icon: Icons.sync_rounded,
                            variant: AppButtonVariant.primary,
                            isExpanded: true,
                            isLoading: _isSyncing,
                            onPressed: _syncRemote,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!isPrimary) ...[
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Set as Primary Tracker',
                      icon: Icons.star_outline_rounded,
                      variant: AppButtonVariant.text,
                      isExpanded: true,
                      onPressed: () {
                        ref
                            .read(trackingPrefsProvider.notifier)
                            .setPrimaryTracker(_activeTracker);
                        context.pop();
                      },
                    ),
                  ],
                  if (isRemote) ...[
                    const SizedBox(height: 8),
                    if (isLoggedIn)
                      AppButton(
                        label: 'Log Out',
                        icon: Icons.logout_rounded,
                        variant: AppButtonVariant.destructive,
                        isExpanded: true,
                        onPressed: _logout,
                      )
                    else
                      AppButton(
                        label: isLoggingIn
                            ? 'Connecting to ${_activeTracker.displayName}...'
                            : 'Connect ${_activeTracker.displayName}',
                        icon: Icons.login_rounded,
                        variant: AppButtonVariant.primary,
                        isExpanded: true,
                        isLoading: isLoggingIn,
                        onPressed: _login,
                      ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
      ),
    );

    if (widget.embeddedInAppSheet) return content;

    return AppBottomSheet(
      title: _activeTracker.displayName,
      actionItems: [
        AppActionItem(
          icon: Icons.info_outline_rounded,
          foregroundColor: cs.primary,
          tooltip: 'Rankings & Telemetry Info',
          onTap: () => TrackerProfileSheet.showRankInfoDialog(context),
        ),
      ],
      child: content,
    );
  }
}
