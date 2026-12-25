import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/models/discord_rpc_mode.dart';
import 'package:shonenx/features/discord/presentation/discord_login_page.dart';
import 'package:shonenx/features/discord/presentation/widgets/discord_connection_selector.dart';
import 'package:shonenx/features/discord/presentation/widgets/discord_rpc_preview_card.dart';
import 'package:shonenx/features/discord/providers/discord_provider.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/discord/providers/discord_social_sdk_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class DiscordSettingsScreen extends ConsumerWidget {
  const DiscordSettingsScreen({super.key});

  static const _discordBlurple = Color(0xFF5865F2);
  static const _discordGreen = Color(0xFF23A55A);

  void _showEditIdleSheet(
    BuildContext context,
    WidgetRef ref,
    DiscordRpcCustomSettings settings,
  ) {
    final activityController = TextEditingController(
      text: settings.idleActivity,
    );
    final detailsController = TextEditingController(text: settings.idleDetails);
    final t = context.t;

    AppSheet.show(
      context: context,
      title: t.discord.editIdleTitle,
      titleIcon: Icons.edit_note_rounded,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: activityController,
            decoration: InputDecoration(
              labelText: t.discord.activityName,
              hintText: 'e.g. Glazing ShonenX',
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: detailsController,
            decoration: InputDecoration(
              labelText: t.discord.detailsSubtitle,
              hintText: 'e.g. Browsing Catalog',
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: t.discord.saveChanges,
            onPressed: () {
              final newActivity = activityController.text.trim();
              final newDetails = detailsController.text.trim();
              ref
                  .read(discordRpcProvider.notifier)
                  .updateCustomSettings(
                    settings.copyWith(
                      idleActivity: newActivity.isNotEmpty
                          ? newActivity
                          : 'Browsing Catalog',
                      idleDetails: newDetails.isNotEmpty
                          ? newDetails
                          : 'Exploring Anime & Manga',
                    ),
                  );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _confirmDisconnect(
    BuildContext context,
    WidgetRef ref, {
    VoidCallback? onConfirm,
  }) {
    final t = context.t;
    AppDialog.show(
      context: context,
      title: t.discord.disconnectTitle,
      icon: Icon(
        Icons.logout_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      child: Text(t.discord.disconnectMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.common.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () {
            if (onConfirm != null) {
              onConfirm();
            } else {
              ref.read(discordProvider.notifier).logout();
            }
            Navigator.of(context).pop();
          },
          child: Text(t.discord.disconnectAction),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discordState = ref.watch(discordProvider);
    final socialState = ref.watch(discordSocialSdkProvider);
    final socialNotifier = ref.read(discordSocialSdkProvider.notifier);
    final rpcState = ref.watch(discordRpcProvider);
    final settings = rpcState.customSettings;
    final notifier = ref.read(discordRpcProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = context.t;
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    if (discordState.isLoading) {
      return AppScaffold(
        title: t.settings.discordRpc,
        subtitle: t.settings.discordRpcSubtitle,
        body: const Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
      );
    }

    final isAndroid = !kIsWeb && Platform.isAndroid;
    final usingSocialSdk =
        isAndroid && rpcState.mode == DiscordRpcMode.socialSdk;
    final activeError = usingSocialSdk
        ? socialState.authError
        : discordState.error;

    final errorBanner = activeError == null
        ? null
        : Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: cs.onErrorContainer, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    activeError,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          );

    final socialUser = socialState.linkedUser;
    final socialAvatarUrl =
        socialState.linkedDiscordUser?.avatarUrl ?? socialUser?.avatarUrl;
    final socialSignedOutSubtitle = socialState.isOfficialRpcAvailable
        ? 'Using Discord app · Sign in optional'
        : socialState.capability.hasThirdPartyRpcOnly
        ? 'Sign in to sync with your Discord client'
        : 'Sign in to show your status on Discord';

    final accountCard = usingSocialSdk
        ? _AccountCard(
            isLoggedIn: socialState.isOAuthLinked,
            displayName: socialUser?.displayName,
            username: socialUser?.username,
            avatarUrl: socialAvatarUrl,
            isConnected: rpcState.isConnected,
            isAuthenticating: socialState.isAuthenticating,
            signedOutTitle: 'Discord Account',
            signedOutSubtitle: socialSignedOutSubtitle,
            onRefresh: () async {
              await socialNotifier.refreshStatus();
              await notifier.reconnect();
            },
            onDisconnect: () => _confirmDisconnect(
              context,
              ref,
              onConfirm: () async {
                await socialNotifier.unlinkAccount();
                await notifier.reconnect();
              },
            ),
            onSignIn: () async {
              final ok = await socialNotifier.linkAccount();
              if (ok) {
                await notifier.reconnect();
              }
            },
          )
        : _AccountCard(
            isLoggedIn: discordState.isLoggedIn,
            displayName: discordState.user?.displayName,
            username: discordState.user?.username,
            avatarUrl: discordState.user?.avatarUrl,
            isConnected: rpcState.isConnected,
            onRefresh: () {
              if (discordState.token != null) {
                ref
                    .read(discordProvider.notifier)
                    .loginWithToken(discordState.token!);
              }
            },
            onDisconnect: () => _confirmDisconnect(context, ref),
            onSignIn: () {
              context.showDiscordLogin((token) async {
                await ref.read(discordProvider.notifier).loginWithToken(token);
              });
            },
          );

    final connectionSelector = isAndroid
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _MicroLabel('CONNECTION METHOD'),
              const SizedBox(height: 8),
              DiscordConnectionSelector(
                selectedMode: rpcState.mode,
                isConnected: rpcState.isConnected,
                onModeChanged: notifier.setMode,
                showAccountControls: false,
              ),
              const SizedBox(height: 12),
            ],
          )
        : null;

    final enableTile = SettingsSwitchTile(
      icon: Icons.discord,
      title: t.discord.enableRpc,
      subtitle: t.discord.enableRpcSubtitle,
      value: rpcState.isEnabled,
      onChanged: notifier.toggleEnabled,
    );

    final preview = DiscordRpcPreviewCard(
      user: usingSocialSdk ? socialState.linkedDiscordUser : discordState.user,
      settings: settings,
    );

    final policyGrid = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MicroLabel('UPDATE POLICY'),
        const SizedBox(height: 8),
        AppCardGrid.count(
          crossAxisCount: 2,
          gap: 3,
          items: [
            for (final policy in DiscordRpcUpdatePolicy.values)
              AppCardGridItem(
                color: settings.updatePolicy == policy
                    ? cs.primaryContainer
                    : cs.surfaceContainerLow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                onTap: () => notifier.updateCustomSettings(
                  settings.copyWith(updatePolicy: policy),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            policy.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: settings.updatePolicy == policy
                                  ? cs.onPrimaryContainer
                                  : cs.onSurface,
                            ),
                          ),
                        ),
                        if (settings.updatePolicy == policy)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: cs.onPrimaryContainer,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      policy.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: settings.updatePolicy == policy
                            ? cs.onPrimaryContainer.withValues(alpha: 0.78)
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );

    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        policyGrid,
        const SizedBox(height: 20),
        const _MicroLabel('ACTIVITY BROADCASTING'),
        const SizedBox(height: 8),
        AppCardGroup(
          padding: EdgeInsets.zero,
          children: [
            SettingsSwitchTile(
              icon: Icons.art_track_rounded,
              title: t.discord.showDetailsActivity,
              subtitle: t.discord.showDetailsActivitySubtitle(title: '{Title}'),
              value: settings.enableDetailsPresence,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(enableDetailsPresence: val),
              ),
            ),
            SettingsSwitchTile(
              icon: Icons.play_circle_outline_rounded,
              title: t.discord.showPlayerActivity,
              subtitle: t.discord.showPlayerActivitySubtitle,
              value: settings.enablePlayerPresence,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(enablePlayerPresence: val),
              ),
            ),
            SettingsSwitchTile(
              icon: Icons.menu_book_rounded,
              title: t.discord.showReaderActivity,
              subtitle: t.discord.showReaderActivitySubtitle,
              value: settings.enableReaderPresence,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(enableReaderPresence: val),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _MicroLabel('PRESENCE CUSTOMIZATION'),
        const SizedBox(height: 8),
        AppCardGroup(
          padding: EdgeInsets.zero,
          children: [
            SettingsActionTile(
              icon: Icons.edit_note_rounded,
              title: t.discord.idleActivityStatus,
              subtitle: '${settings.idleActivity} · ${settings.idleDetails}',
              onTap: () => _showEditIdleSheet(context, ref, settings),
            ),
            SettingsSwitchTile(
              icon: Icons.numbers_rounded,
              title: t.discord.showEpisodeNumbers,
              subtitle: t.discord.showEpisodeNumbersSubtitle,
              value: settings.showEpisodeNumber,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(showEpisodeNumber: val),
              ),
            ),
            SettingsSwitchTile(
              icon: Icons.timer_outlined,
              title: t.discord.showProgress,
              subtitle: t.discord.showProgressSubtitle,
              value: settings.showProgress,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(showProgress: val),
              ),
            ),
            SettingsSwitchTile(
              icon: Icons.image_outlined,
              title: t.discord.showMediaImages,
              subtitle: t.discord.showMediaImagesSubtitle,
              value: settings.showMediaImage,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(showMediaImage: val),
              ),
            ),
            SettingsSwitchTile(
              icon: Icons.smart_button_rounded,
              title: t.discord.showViewButtons,
              subtitle: t.discord.showViewButtonsSubtitle,
              value: settings.showButtons,
              onChanged: (val) => notifier.updateCustomSettings(
                settings.copyWith(showButtons: val),
              ),
            ),
          ],
        ),
      ],
    );

    return AppScaffold(
      title: t.settings.discordRpc,
      subtitle: t.settings.discordRpcSubtitle,
      body: isWide
          ? Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 320,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (errorBanner != null) ...[
                            errorBanner,
                            const SizedBox(height: 12),
                          ],
                          AppCardGroup(
                            padding: EdgeInsets.zero,
                            children: [
                              accountCard,
                              enableTile,
                            ],
                          ),
                          if (connectionSelector != null) ...[
                            const SizedBox(height: 16),
                            connectionSelector,
                          ],
                          if (rpcState.isEnabled) ...[
                            const SizedBox(height: 16),
                            const _MicroLabel('LIVE PREVIEW'),
                            const SizedBox(height: 8),
                            preview,
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: rpcState.isEnabled
                        ? SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 40),
                            child: controls,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 56),
              children: [
                if (errorBanner != null) ...[
                  errorBanner,
                  const SizedBox(height: 12),
                ],
                AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: [
                    accountCard,
                    enableTile,
                  ],
                ),
                if (connectionSelector != null) ...[
                  const SizedBox(height: 16),
                  connectionSelector,
                ],
                if (rpcState.isEnabled) ...[
                  const SizedBox(height: 16),
                  const _MicroLabel('LIVE PREVIEW'),
                  const SizedBox(height: 8),
                  preview,
                  const SizedBox(height: 20),
                  controls,
                ],
              ],
            ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final bool isLoggedIn;
  final String? displayName;
  final String? username;
  final String? avatarUrl;
  final bool isConnected;
  final bool isAuthenticating;
  final String? signedOutTitle;
  final String? signedOutSubtitle;
  final VoidCallback onRefresh;
  final VoidCallback onDisconnect;
  final VoidCallback onSignIn;

  const _AccountCard({
    required this.isLoggedIn,
    this.displayName,
    this.username,
    this.avatarUrl,
    required this.isConnected,
    this.isAuthenticating = false,
    this.signedOutTitle,
    this.signedOutSubtitle,
    required this.onRefresh,
    required this.onDisconnect,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = context.t;
    final isDesktop =
        !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

    return AppCardSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: isLoggedIn
          ? Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: DiscordSettingsScreen._discordBlurple,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignInside,
                    ),
                  ),
                  child: ClipOval(
                    child: avatarUrl != null && avatarUrl!.isNotEmpty
                        ? SmartImage(
                            imageUrl: avatarUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const AppProgressIndicator(
                              type: AppProgressType.circular,
                              strokeWidth: 2,
                            ),
                            errorWidget: (_, __, ___) =>
                                const Icon(Icons.person),
                          )
                        : const Icon(Icons.person),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName ?? t.discord.userFallback,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isConnected
                                  ? DiscordSettingsScreen._discordGreen
                                  : Colors.orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              (username != null && username!.isNotEmpty)
                                  ? '@$username · ${isConnected ? t.discord.activeSynced : t.discord.connected}'
                                  : (isConnected
                                        ? t.discord.activeSynced
                                        : t.discord.connected),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isConnected
                                    ? DiscordSettingsScreen._discordGreen
                                    : Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppActionButtonGroup(
                  variant: AppActionGroupVariant.tonal,
                  height: 34,
                  items: [
                    AppActionItem(
                      icon: Icons.refresh_rounded,
                      tooltip: t.discord.refreshProfile,
                      onTap: onRefresh,
                    ),
                    AppActionItem(
                      icon: Icons.logout_rounded,
                      tooltip: t.discord.disconnectAction,
                      isDestructive: true,
                      onTap: onDisconnect,
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: DiscordSettingsScreen._discordBlurple.withValues(
                      alpha: 0.14,
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.discord,
                    color: DiscordSettingsScreen._discordBlurple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signedOutTitle ??
                            (isDesktop
                                ? (isConnected
                                      ? 'Connected locally'
                                      : 'Desktop RPC')
                                : 'Discord Account'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        signedOutSubtitle ??
                            (isDesktop
                                ? 'Sign in optional'
                                : 'Required for mobile RPC'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                isDesktop
                    ? AppButton(
                        label: isAuthenticating
                            ? 'Signing in…'
                            : context.t.common.signIn,
                        variant: AppButtonVariant.tonal,
                        size: AppButtonSize.small,
                        onPressed: isAuthenticating ? null : onSignIn,
                      )
                    : FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              DiscordSettingsScreen._discordBlurple,
                          foregroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: isAuthenticating ? null : onSignIn,
                        child: Text(
                          isAuthenticating
                              ? 'Signing in…'
                              : context.t.common.signIn,
                        ),
                      ),
              ],
            ),
    );
  }
}

class _MicroLabel extends StatelessWidget {
  final String text;

  const _MicroLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
      ),
    );
  }
}
