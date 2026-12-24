import 'package:cached_network_image/cached_network_image.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:commentum_client/commentum_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/features/comments/api/commentum_auth_service.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/comments/providers/comments_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/comments/presentation/widgets/comment_composer.dart';
import 'package:shonenx/features/comments/presentation/widgets/comment_item.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class CommentsTabWidget extends ConsumerStatefulWidget {
  final UnifiedMedia media;
  final int? initialEpisodeNumber;
  final bool forceEpisodeFilter;

  const CommentsTabWidget({
    super.key,
    required this.media,
    this.initialEpisodeNumber,
    this.forceEpisodeFilter = false,
  });

  @override
  ConsumerState<CommentsTabWidget> createState() => _CommentsTabWidgetState();
}

class _CommentsTabWidgetState extends ConsumerState<CommentsTabWidget> {
  final TextEditingController _contentController = TextEditingController();
  Comment? _replyingTo;
  bool _isSubmitting = false;
  int? _selectedEpisodeNumber;

  @override
  void initState() {
    super.initState();
    _selectedEpisodeNumber = widget.initialEpisodeNumber;
  }

  String get _mediaProvider {
    final active = ref.read(commentumAuthServiceProvider).activeProvider;
    if (active == CommentumProvider.myanimelist && widget.media.idMal != null) {
      return 'mal';
    }
    if (active == CommentumProvider.anilist) {
      return 'anilist';
    }
    if (widget.media.idMal != null && widget.media.id == widget.media.idMal) {
      return 'mal';
    }
    return 'anilist';
  }

  String get _mediaId {
    if (_mediaProvider == 'mal' && widget.media.idMal != null) {
      return widget.media.idMal!;
    }
    return widget.media.id;
  }

  CommentsArgs get _args => CommentsArgs(
    mediaId: _mediaId,
    mediaProvider: _mediaProvider,
    episodeNumber: _selectedEpisodeNumber,
  );

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _handleConnect(CommentumProvider provider) async {
    final authService = ref.read(commentumAuthServiceProvider);
    final trackerTokens = ref.read(authTokensProvider).value ?? {};
    final trackerType = _mapProviderToTrackerType(provider);

    try {
      String? token = trackerType != null ? trackerTokens[trackerType] : null;

      if (token == null && trackerType != null) {
        final service = ref
            .read(availableTrackersProvider)
            .firstWhere((t) => t.type == trackerType);
        if (service is RemoteTracker) {
          await ref.read(authTokensProvider.notifier).login(service);
          final updatedTokens = ref.read(authTokensProvider).value ?? {};
          token = updatedTokens[trackerType];
        }
      }

      if (token != null) {
        await authService.signIn(provider, token);
        ref.invalidate(commentsProvider(_args));
        setState(() {});
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Could not obtain access token for ${provider.displayName}.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Login failed: $e')));
      }
    }
  }

  TrackerType? _mapProviderToTrackerType(CommentumProvider p) {
    switch (p) {
      case CommentumProvider.anilist:
        return TrackerType.anilist;
      case CommentumProvider.myanimelist:
        return TrackerType.myanimelist;
      case CommentumProvider.simkl:
        return null;
    }
  }

  Future<void> _submitComment() async {
    final text = _contentController.text.trim();
    if (text.isEmpty || text.length > 500) return;

    setState(() => _isSubmitting = true);
    try {
      final notifier = ref.read(commentsProvider(_args).notifier);
      if (_replyingTo != null) {
        await notifier.postReply(_replyingTo!.id, text);
      } else {
        await notifier.postComment(text);
      }
      _contentController.clear();
      setState(() => _replyingTo = null);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to post: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _confirmLogout(
    BuildContext context,
    CommentumAuthService authService,
    CommentumProvider provider,
  ) {
    AppDialog.show(
      context: context,
      title: context.t.common.logOut,
      child: Text(
        'Are you sure you want to log out of ${provider.displayName}?',
      ),
      actions: [
        AppButton(
          label: context.t.common.cancel,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => context.pop(),
        ),
        AppButton(
          label: context.t.common.logOut,
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.small,
          onPressed: () async {
            context.pop();
            context.pop();
            await authService.signOut(provider);
            setState(() {});
          },
        ),
      ],
    );
  }

  void _showAccountSelectorSheet(CommentumAuthService authService) {
    final loggedIn = authService.loggedInProviders;
    final active = authService.activeProvider;
    final cs = Theme.of(context).colorScheme;
    final allProviders = [
      CommentumProvider.anilist,
      CommentumProvider.myanimelist,
    ];
    final available = allProviders.where((p) => !loggedIn.contains(p)).toList();

    AppSheet.show(
      context: context,
      title: context.t.comments.commentAccounts,
      titleIcon: Icons.account_circle_outlined,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (loggedIn.isNotEmpty)
            SelectionCardGroup(
              title: 'Connected',
              children: [
                for (final p in loggedIn)
                  Builder(
                    builder: (context) {
                      final trackerType = _mapProviderToTrackerType(p);
                      final profile = trackerType?.getProfile(ref);
                      final hasValidProfile =
                          profile != null &&
                          profile.username.isNotEmpty &&
                          profile.username != 'Guest';
                      final isActive = p == active;

                      return SelectionCardTile(
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundImage: profile?.avatarUrl != null
                              ? CachedNetworkImageProvider(profile!.avatarUrl!)
                              : null,
                          backgroundColor: cs.surfaceContainerHighest,
                          child: profile?.avatarUrl == null
                              ? Icon(
                                  Icons.person_rounded,
                                  size: 16,
                                  color: cs.onSurfaceVariant,
                                )
                              : null,
                        ),
                        title: hasValidProfile
                            ? profile.username
                            : p.displayName,
                        subtitle: p.displayName,
                        isSelected: isActive,
                        trailing: AppIconButton(
                          icon: const Icon(Icons.logout_rounded),
                          foregroundColor: cs.onSurfaceVariant.withValues(
                            alpha: 0.7,
                          ),
                          size: 32,
                          tooltip: context.t.common.logOut,
                          onPressed: () =>
                              _confirmLogout(context, authService, p),
                        ),
                        onTap: isActive
                            ? null
                            : () {
                                authService.switchAccount(p);
                                context.pop();
                                setState(() {});
                              },
                      );
                    },
                  ),
              ],
            ),
          if (loggedIn.isNotEmpty && available.isNotEmpty)
            const SizedBox(height: 16),
          if (available.isNotEmpty)
            SelectionCardGroup(
              title: 'Connect More',
              children: [
                for (final provider in available)
                  SelectionCardTile(
                    leading: Icon(
                      Icons.add_link_rounded,
                      size: 18,
                      color: cs.primary,
                    ),
                    title: 'Connect ${provider.displayName}',
                    subtitle: 'Sign in to post & reply',
                    isSelected: false,
                    onTap: () {
                      context.pop();
                      _handleConnect(provider);
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  void _showEpisodePickerSheet(BuildContext context) {
    final maxEps = widget.media.episodes ?? 100;
    final controller = TextEditingController(
      text: _selectedEpisodeNumber?.toString() ?? '',
    );

    AppSheet.show(
      context: context,
      title: context.t.comments.selectEpisodeDiscussion,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter episode number (1 - $maxEps)...',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (val) {
                      final num = int.tryParse(val);
                      if (num != null && num > 0) {
                        context.pop();
                        setState(() => _selectedEpisodeNumber = num);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: 'Go',
                  size: AppButtonSize.small,
                  onPressed: () {
                    final num = int.tryParse(controller.text);
                    if (num != null && num > 0) {
                      context.pop();
                      setState(() => _selectedEpisodeNumber = num);
                    }
                  },
                ),
              ],
            ),
          ),
          SizedBox(
            height: 240,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.5,
              ),
              itemCount: maxEps,
              itemBuilder: (ctx, idx) {
                final epNum = idx + 1;
                final isSelected = _selectedEpisodeNumber == epNum;
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    context.pop();
                    setState(() => _selectedEpisodeNumber = epNum);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$epNum',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = ref.watch(commentumAuthServiceProvider);
    final activeProvider = authService.activeProvider;
    final trackerType = activeProvider != null
        ? _mapProviderToTrackerType(activeProvider)
        : null;
    final currentUsername = trackerType != null
        ? ref.watch(trackerProfileProvider)[trackerType]?.username
        : null;

    final commentsAsync = ref.watch(commentsProvider(_args));
    final uiRoundness = GlobalUI.uiRoundness;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        StaggeredFadeIn(
          index: 0,
          child: !authService.isLoggedIn
              ? _buildLoginHeader(theme, uiRoundness)
              : _buildAccountHeader(theme, authService),
        ),
        Container(
          width: double.maxFinite,
          height: 1,
          color: cs.outlineVariant.withValues(alpha: 0.2),
        ),
        if (!widget.forceEpisodeFilter)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            color: cs.surfaceContainerLow,
            child: Row(
              children: [
                Icon(Icons.filter_list_rounded, size: 16, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  context.t.comments.filter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        AppChip(
                          label: context.t.comments.allSeries,
                          selected: _selectedEpisodeNumber == null,
                          onSelected: (_) {
                            setState(() => _selectedEpisodeNumber = null);
                          },
                        ),
                        const SizedBox(width: 6),
                        AppChip(
                          icon: _selectedEpisodeNumber != null
                              ? Icons.numbers_rounded
                              : Icons.add_rounded,
                          label: _selectedEpisodeNumber != null
                              ? 'Ep $_selectedEpisodeNumber'
                              : 'Select Episode',
                          onTap: () => _showEpisodePickerSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: cs.surfaceContainerLow,
            child: Row(
              children: [
                Icon(Icons.filter_alt_rounded, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Episode ${formatEpisodeNumber(_selectedEpisodeNumber ?? widget.initialEpisodeNumber)} Discussion',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: commentsAsync.when(
            loading: () => _buildCommentsSkeleton(context, cs),
            error: (err, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 36,
                      color: cs.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.t.comments.couldNotLoadDiscussion,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      err.toString(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: context.t.common.retry,
                      variant: AppButtonVariant.tonal,
                      size: AppButtonSize.small,
                      onPressed: () => ref.invalidate(commentsProvider(_args)),
                    ),
                  ],
                ),
              ),
            ),
            data: (state) {
              if (state.comments.isEmpty) {
                return AppEmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: context.t.comments.noCommentsYet,
                  subtitle: context.t.comments.beTheFirstToShareYourThoughts,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount:
                    state.comments.length + (state.nextCursor != null ? 1 : 0),
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  indent: 68,
                  color: cs.outlineVariant.withValues(alpha: 0.15),
                ),
                itemBuilder: (context, index) {
                  if (index == state.comments.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: state.isMoreLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: AppProgressIndicator(
                                  type: AppProgressType.circular,
                                  strokeWidth: 2,
                                ),
                              )
                            : AppButton(
                                label: context.t.comments.loadMore,
                                variant: AppButtonVariant.text,
                                size: AppButtonSize.small,
                                onPressed: () => ref
                                    .read(commentsProvider(_args).notifier)
                                    .loadMore(),
                              ),
                      ),
                    );
                  }
                  final comment = state.comments[index];
                  return StaggeredFadeIn(
                    index: index + 1,
                    child: CommentItem(
                      comment: comment,
                      canDelete:
                          authService.isLoggedIn &&
                          currentUsername != null &&
                          comment.username == currentUsername,
                      onReply: (c) => setState(() => _replyingTo = c),
                      onVote: (c, voteType) => ref
                          .read(commentsProvider(_args).notifier)
                          .vote(c.id, voteType),
                      onDelete: (c) => ref
                          .read(commentsProvider(_args).notifier)
                          .deleteComment(c.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
        if (authService.isLoggedIn)
          CommentComposer(
            controller: _contentController,
            replyingTo: _replyingTo,
            onCancelReply: () => setState(() => _replyingTo = null),
            onSubmit: _submitComment,
            isSubmitting: _isSubmitting,
            uiRoundness: uiRoundness,
          ),
      ],
    );
  }

  Widget _buildLoginHeader(ThemeData theme, double uiRoundness) {
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            Icons.account_circle_outlined,
            size: 22,
            color: cs.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.t.comments.signInToJoinTheDiscussion,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          AppIconButton(
            onPressed: () => ref.invalidate(commentsProvider(_args)),
            icon: const Icon(Icons.refresh_rounded),
            foregroundColor: cs.onSurfaceVariant,
            tooltip: context.t.comments.refreshComments,
          ),
          const SizedBox(width: 4),
          AppButton(
            label: context.t.comments.signIn,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: () => _showAccountSelectorSheet(
              ref.read(commentumAuthServiceProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountHeader(
    ThemeData theme,
    CommentumAuthService authService,
  ) {
    final cs = theme.colorScheme;
    final active = authService.activeProvider;
    final trackerType = active != null
        ? _mapProviderToTrackerType(active)
        : null;
    final profile = trackerType?.getProfile(ref);
    final hasValidProfile =
        profile != null &&
        profile.username.isNotEmpty &&
        profile.username != 'Guest';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage: profile?.avatarUrl != null
                ? CachedNetworkImageProvider(profile!.avatarUrl!)
                : null,
            backgroundColor: cs.primaryContainer,
            child: profile?.avatarUrl == null
                ? Icon(
                    Icons.person_rounded,
                    size: 18,
                    color: cs.onPrimaryContainer,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasValidProfile
                      ? profile.username
                      : (active?.displayName ?? 'Account'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Commenting as ${active?.displayName ?? 'AniList'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            onPressed: () => ref.invalidate(commentsProvider(_args)),
            icon: const Icon(Icons.refresh_rounded),
            foregroundColor: cs.onSurfaceVariant,
            tooltip: context.t.comments.refreshComments,
          ),
          const SizedBox(width: 4),
          AppButton(
            label: context.t.common.switchAction,
            icon: Icons.swap_horiz_rounded,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.small,
            borderRadius: 20,
            onPressed: () => _showAccountSelectorSheet(authService),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSkeleton(BuildContext context, ColorScheme cs) {
    return Skeletonizer(
      enabled: true,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: 6,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          indent: 68,
          color: cs.outlineVariant.withValues(alpha: 0.15),
        ),
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: cs.surfaceContainerHighest,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.t.comments.placeholderUser,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                          ),
                          Text(
                            '2 hours ago',
                            style: TextStyle(
                              color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        index.isEven
                            ? 'This is a sample comment text that spans two lines to represent real discussion content.'
                            : 'Short comment discussion text here.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontSize: 13.5, height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.arrow_upward_rounded, size: 14),
                                SizedBox(width: 4),
                                Text('12', style: TextStyle(fontSize: 11)),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_downward_rounded, size: 14),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chat_bubble_outline_rounded, size: 13),
                              SizedBox(width: 4),
                              Text(
                                context.t.comments.reply,
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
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
