import 'package:discord_social_rpc/discord_social_rpc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discord/models/discord_rpc_mode.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/discord/providers/discord_social_sdk_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class DiscordConnectionSelector extends ConsumerWidget {
  final DiscordRpcMode selectedMode;
  final bool isConnected;
  final ValueChanged<DiscordRpcMode> onModeChanged;
  final bool showAccountControls;

  const DiscordConnectionSelector({
    super.key,
    required this.selectedMode,
    required this.isConnected,
    required this.onModeChanged,
    this.showAccountControls = true,
  });

  static const _discordBlurple = Color(0xFF5865F2);
  static const _discordGreen = Color(0xFF23A55A);

  String _formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    final mb = bytes / (1024 * 1024);
    return mb >= 1
        ? '${mb.toStringAsFixed(1)} MB'
        : '${(bytes / 1024).round()} KB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sdkState = ref.watch(discordSocialSdkProvider);
    final sdkNotifier = ref.read(discordSocialSdkProvider.notifier);
    final rpcNotifier = ref.read(discordRpcProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AppCardGroup(
      padding: EdgeInsets.zero,
      children: [
        _MethodCard(
          selected: selectedMode == DiscordRpcMode.socialSdk,
          icon: Icons.discord,
          iconColor: _discordBlurple,
          title: 'Discord',
          badge: 'Recommended',
          badgeColor: _discordGreen,
          subtitle: 'Sign in with Discord or use the installed app.',
          onTap: () => onModeChanged(DiscordRpcMode.socialSdk),
          footer: selectedMode == DiscordRpcMode.socialSdk
              ? _SocialSdkFooter(
                  state: sdkState,
                  isConnected: isConnected,
                  showAccountControls: showAccountControls,
                  formatSize: _formatSize,
                  onDownload: () async {
                    final ok = await sdkNotifier.download();
                    if (ok) {
                      await rpcNotifier.reconnect();
                    }
                  },
                  onDelete: () async {
                    await sdkNotifier.delete();
                    await rpcNotifier.reconnect();
                  },
                  onRefresh: () async {
                    await sdkNotifier.refreshStatus();
                    await rpcNotifier.reconnect();
                  },
                  onSignIn: () async {
                    final ok = await sdkNotifier.linkAccount();
                    if (ok) {
                      await rpcNotifier.reconnect();
                    }
                  },
                  onSignOut: () async {
                    await sdkNotifier.unlinkAccount();
                    await rpcNotifier.reconnect();
                  },
                )
              : null,
        ),
        _MethodCard(
          selected: selectedMode == DiscordRpcMode.gateway,
          icon: Icons.language_rounded,
          iconColor: cs.onSurfaceVariant,
          title: 'Browser Login',
          badge: 'Legacy',
          badgeColor: cs.onSurfaceVariant,
          subtitle: 'Use the older browser sign-in method.',
          onTap: () => onModeChanged(DiscordRpcMode.gateway),
        ),
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String badge;
  final Color badgeColor;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? footer;

  const _MethodCard({
    required this.selected,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.badge,
    required this.badgeColor,
    required this.subtitle,
    required this.onTap,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AppCardSurface(
      selected: selected,
      selectedColor: cs.primaryContainer.withValues(alpha: 0.42),
      enableHaptics: true,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 18,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: 10),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _SocialSdkFooter extends StatelessWidget {
  final DiscordSocialSdkState state;
  final bool isConnected;
  final bool showAccountControls;
  final String Function(int?) formatSize;
  final Future<void> Function() onDownload;
  final Future<void> Function() onDelete;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onSignIn;
  final Future<void> Function() onSignOut;

  const _SocialSdkFooter({
    required this.state,
    required this.isConnected,
    required this.showAccountControls,
    required this.formatSize,
    required this.onDownload,
    required this.onDelete,
    required this.onRefresh,
    required this.onSignIn,
    required this.onSignOut,
  });

  String _signedOutStatus() {
    if (state.capability.isOfficialRpcAvailable) {
      return isConnected
          ? 'Connected via Discord app'
          : 'Discord app ready · Sign in optional';
    }
    if (state.capability.hasThirdPartyRpcOnly) {
      return 'Other Discord client found · Sign in to connect';
    }
    if (state.capability.isDiscordInstalled) {
      return 'Local sync unavailable · Sign in to connect';
    }
    return 'Sign in to show your Discord activity';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final runtime = state.runtime;

    return switch (runtime.status) {
      DiscordRuntimeStatus.checking => Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Checking Discord status…',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
      DiscordRuntimeStatus.downloading || DiscordRuntimeStatus.extracting =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppProgressIndicator(
              type: AppProgressType.linear,
              value: runtime.status == DiscordRuntimeStatus.extracting
                  ? null
                  : runtime.progress,
              height: 4,
            ),
            const SizedBox(height: 6),
            Text(
              runtime.status == DiscordRuntimeStatus.extracting
                  ? 'Finishing setup…'
                  : 'Downloading ${formatSize(runtime.downloadedBytes)}'
                        '${runtime.totalBytes > 0 ? ' / ${formatSize(runtime.totalBytes)}' : ''}…',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      DiscordRuntimeStatus.notConfigured => Text(
        'Not included in this build. Use Browser Login instead.',
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 11.5,
          color: cs.onSurfaceVariant,
        ),
      ),
      DiscordRuntimeStatus.notDownloaded => Row(
        children: [
          Expanded(
            child: Text(
              'Download once to enable Discord status.',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            label: state.estimatedSizeBytes != null
                ? 'Download (${formatSize(state.estimatedSizeBytes)})'
                : 'Download',
            icon: Icons.download_rounded,
            variant: AppButtonVariant.primary,
            size: AppButtonSize.small,
            onPressed: onDownload,
          ),
        ],
      ),
      DiscordRuntimeStatus.error => Row(
        children: [
          Expanded(
            child: Text(
              runtime.errorMessage ?? 'Setup failed.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: cs.error,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppButton(
            label: 'Retry',
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.small,
            onPressed: onDownload,
          ),
        ],
      ),
      DiscordRuntimeStatus.ready => _buildReadyFooter(context, theme, cs),
    };
  }

  Widget _buildReadyFooter(
    BuildContext context,
    ThemeData theme,
    ColorScheme cs,
  ) {
    if (!showAccountControls) {
      if (state.isOAuthLinked || state.capability.isOfficialRpcAvailable) {
        return const SizedBox.shrink();
      }
      return Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: Colors.orange,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              state.capability.hasThirdPartyRpcOnly
                  ? 'Third-party Discord client detected — sign in above to connect.'
                  : 'Local app sync unavailable — sign in above to connect.',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
    }

    final user = state.linkedUser;
    final avatarUrl = state.linkedDiscordUser?.avatarUrl ?? user?.avatarUrl;

    if (state.isOAuthLinked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: DiscordConnectionSelector._discordBlurple,
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: avatarUrl != null && avatarUrl.isNotEmpty
                      ? SmartImage(
                          imageUrl: avatarUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const AppProgressIndicator(
                            type: AppProgressType.circular,
                            strokeWidth: 2,
                          ),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.person, size: 18),
                        )
                      : const Icon(Icons.person, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? 'Discord Account',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isConnected
                                ? DiscordConnectionSelector._discordGreen
                                : Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            user != null && user.username.isNotEmpty
                                ? '@${user.username}'
                                : (isConnected ? 'Connected' : 'Reconnecting…'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Sign out',
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: onSignOut,
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _signedOutStatus(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: state.authError != null
                      ? cs.error
                      : cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            AppButton(
              label: state.isAuthenticating ? 'Signing in…' : 'Sign in',
              variant: state.capability.isOfficialRpcAvailable
                  ? AppButtonVariant.tonal
                  : AppButtonVariant.primary,
              size: AppButtonSize.small,
              onPressed: state.isAuthenticating ? null : onSignIn,
            ),
          ],
        ),
        if (state.authError != null) ...[
          const SizedBox(height: 4),
          Text(
            state.authError!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: cs.error,
            ),
          ),
        ],
      ],
    );
  }
}
