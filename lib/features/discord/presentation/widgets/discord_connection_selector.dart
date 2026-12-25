import 'package:discord_social_rpc/discord_social_rpc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discord/models/discord_rpc_mode.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/discord/providers/discord_social_sdk_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class DiscordConnectionSelector extends ConsumerWidget {
  final DiscordRpcMode selectedMode;
  final bool isConnected;
  final ValueChanged<DiscordRpcMode> onModeChanged;

  const DiscordConnectionSelector({
    super.key,
    required this.selectedMode,
    required this.isConnected,
    required this.onModeChanged,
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
          icon: Icons.verified_rounded,
          iconColor: _discordBlurple,
          title: 'Official (Social SDK)',
          badge: 'Recommended',
          badgeColor: _discordGreen,
          subtitle: 'Works with the Discord app or optional OAuth2 sign-in.',
          onTap: () => onModeChanged(DiscordRpcMode.socialSdk),
          footer: selectedMode == DiscordRpcMode.socialSdk
              ? _SocialSdkFooter(
                  state: sdkState,
                  isConnected: isConnected,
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
                  onLinkOAuth: () async {
                    final ok = await sdkNotifier.linkAccount();
                    if (ok) {
                      await rpcNotifier.reconnect();
                    }
                  },
                  onUnlinkOAuth: () async {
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
          title: 'Account Sign-In (WebView)',
          badge: 'Legacy',
          badgeColor: cs.onSurfaceVariant,
          subtitle:
              'Works without the Discord app installed (uses your account token).',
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
  final String Function(int?) formatSize;
  final Future<void> Function() onDownload;
  final Future<void> Function() onDelete;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLinkOAuth;
  final Future<void> Function() onUnlinkOAuth;

  const _SocialSdkFooter({
    required this.state,
    required this.isConnected,
    required this.formatSize,
    required this.onDownload,
    required this.onDelete,
    required this.onRefresh,
    required this.onLinkOAuth,
    required this.onUnlinkOAuth,
  });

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
            'Checking module status…',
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
                  ? 'Extracting module…'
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
        'Optional module bundle is not configured in this build yet. Use WebView sign-in for now.',
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 11.5,
          color: cs.onSurfaceVariant,
        ),
      ),
      DiscordRuntimeStatus.notDownloaded => Row(
        children: [
          Expanded(
            child: Text(
              state.isDiscordAppInstalled
                  ? 'Download once to enable official RPC.'
                  : 'Download once to use OAuth2 or Discord app RPC.',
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
              runtime.errorMessage ?? 'Download failed.',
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
      DiscordRuntimeStatus.ready => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (!state.isDiscordAppInstalled && !state.isOAuthLinked)
                      ? Colors.orange
                      : (isConnected
                            ? DiscordConnectionSelector._discordGreen
                            : Colors.orange),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  (!state.isDiscordAppInstalled && !state.isOAuthLinked)
                      ? 'Installed · Link OAuth or install Discord'
                      : (isConnected ? 'Ready & connected' : 'Module ready') +
                            (runtime.sizeBytes != null
                                ? ' (${formatSize(runtime.sizeBytes)})'
                                : ''),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isConnected
                        ? DiscordConnectionSelector._discordGreen
                        : cs.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                tooltip: 'Refresh status',
                visualDensity: VisualDensity.compact,
                onPressed: onRefresh,
              ),
              if (!runtime.isBundled)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: cs.error,
                  ),
                  tooltip: 'Remove module',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  state.isOAuthLinked
                      ? 'OAuth linked${state.linkedUser != null ? ' · @${state.linkedUser!.username}' : ''}'
                      : 'Optional: link account to work without the Discord app.',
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
                label: state.isAuthenticating
                    ? 'Linking…'
                    : (state.isOAuthLinked ? 'Unlink' : 'Link OAuth'),
                variant: state.isOAuthLinked
                    ? AppButtonVariant.tonal
                    : AppButtonVariant.primary,
                size: AppButtonSize.small,
                onPressed: state.isAuthenticating
                    ? null
                    : (state.isOAuthLinked ? onUnlinkOAuth : onLinkOAuth),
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
      ),
    };
  }
}
