import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/engine_settings_x.dart';
import 'package:shonenx/features/player/presentation/widgets/playback_info_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/keyboard_shortcuts_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/video_adjustments.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_editor.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';

class TopControls extends ConsumerWidget {
  final bool showControls;
  final PlayerMode mode;
  final VideoEngine engine;
  final PlayerState playerState;
  final PlayerController controller;
  final VoidCallback onBack;
  final VoidCallback? onComments;
  final VoidCallback? onEnterPip;

  const TopControls({
    super.key,
    required this.showControls,
    required this.mode,
    required this.engine,
    required this.playerState,
    required this.controller,
    required this.onBack,
    this.onComments,
    this.onEnterPip,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(playerLayoutProvider);
    final mediaQuery = MediaQuery.of(context);
    final isCompact = mediaQuery.size.width < 600;

    final animeTitle = mode is PlayerModeOnline
        ? (mode as PlayerModeOnline).media.title.getPreferedTitle
        : (mode as PlayerModeOffline).media?.title.getPreferedTitle ??
              (mode as PlayerModeOffline).title ??
              'Local Media';

    final episodeNumber = playerState.activeEpisode?.number;
    final formattedEp = formatEpisodeNumber(episodeNumber);
    final episodeTitle = playerState.activeEpisode?.title;

    final String subtitleText;
    if (episodeTitle != null && episodeTitle.isNotEmpty) {
      subtitleText = formattedEp != null
          ? 'Episode $formattedEp • $episodeTitle'
          : episodeTitle;
    } else if (formattedEp != null) {
      subtitleText = 'Episode $formattedEp';
    } else {
      subtitleText = mode is PlayerModeOffline ? 'Offline File' : 'Episode 1';
    }

    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          animeTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            shadows: [
              Shadow(
                offset: Offset(0, 1),
                blurRadius: 4.0,
                color: Colors.black87,
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          subtitleText,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            shadows: const [
              Shadow(
                offset: Offset(0, 1),
                blurRadius: 4.0,
                color: Colors.black87,
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    final showQuality =
        mode is PlayerModeOnline && playerState.qualities.length > 1;
    final showComments = mode is PlayerModeOnline && onComments != null;

    final actionButtons = <Widget>[
      if (showQuality) ...[
        PlayerQualityButton(
          qualityText: playerState.activeQuality?.resolution ?? 'Auto',
          onTap: () {
            AppSheet.showSelector<VideoStream>(
              context: context,
              title: context.t.player.selectQuality,
              items: playerState.qualities,
              selectedValue: playerState.activeQuality,
              itemLabel: (s) => s.displayQuality,
              onChanged: (v) {
                controller.changeQuality(v);
              },
            );
          },
        ),
        const SizedBox(width: 8),
      ],
      AppActionButtonGroup(
        outlined: true,
        height: 36,
        foregroundColor: Colors.white,
        borderColor: Colors.white30,
        items: [
          if (showComments && !isCompact)
            AppActionItem(
              icon: Icons.comment_outlined,
              tooltip: context.t.common.comments,
              onTap: onComments!,
            ),
          if (!isCompact) ...[
            AppActionItem(
              icon: switch (ref.watch(
                playerPrefsProvider.select((s) => s.fit),
              )) {
                BoxFit.contain => Icons.fit_screen_rounded,
                BoxFit.cover => Icons.aspect_ratio_rounded,
                _ => Icons.fullscreen_exit_rounded,
              },
              tooltip: context.t.player.aspectRatio,
              onTap: () {
                ref.read(playerPrefsProvider.notifier).cycleFit();
                final newFit = ref.read(playerPrefsProvider).fit;
                final label = switch (newFit) {
                  BoxFit.contain => 'Fit Screen (Contain)',
                  BoxFit.cover => 'Fill Screen (Cover)',
                  _ => 'Stretch (Fill)',
                };
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Video Fit: $label'),
                    duration: const Duration(milliseconds: 1200),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            AppActionItem(
              icon: Icons.camera_alt_outlined,
              tooltip: context.t.common.screenshot,
              onTap: () async {
                final result = await ref
                    .read(playerControllerProvider.notifier)
                    .takeAndShareScreenshot();
                if (context.mounted && result.message != 'Save cancelled') {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result.message),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              },
            ),
          ],
          if (onEnterPip != null)
            AppActionItem(
              icon: Icons.picture_in_picture_alt_rounded,
              tooltip: context.t.player.pipTitle,
              onTap: onEnterPip!,
            ),
          AppActionItem(
            icon: Icons.settings_outlined,
            tooltip: context.t.player.playerSettings,
            onTap: () => _showUnifiedSettingsSheet(context, ref, isCompact),
          ),
        ],
      ),
    ];

    return AnimatedPositioned(
      duration: Durations.medium2,
      curve: Curves.fastEaseInToSlowEaseOut,
      top: showControls ? 0 : -100,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        duration: Durations.short4,
        opacity: showControls ? 1 : 0,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.35 * layout.overlayStrength),
                        Colors.black.withValues(alpha: 0.85 * layout.overlayStrength),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                bottom: 24,
                top: 8,
                left: 14,
                right: 14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PlayerIconButton(
                    icon: Icons.arrow_back_ios_new_outlined,
                    size: 24,
                    padding: const EdgeInsets.all(8.0),
                    tooltip: 'Back',
                    onTap: onBack,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: layout.showTitle ? titleColumn : const SizedBox.shrink()),
                  const SizedBox(width: 12),
                  Row(mainAxisSize: MainAxisSize.min, children: actionButtons),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUnifiedSettingsSheet(
    BuildContext context,
    WidgetRef ref,
    bool isCompact,
  ) {
    final theme = Theme.of(context);
    final currentFit = ref.read(playerPrefsProvider).fit;
    final fitLabel = switch (currentFit) {
      BoxFit.contain => 'Fit Screen (Contain)',
      BoxFit.cover => 'Fill Screen (Cover)',
      _ => 'Stretch (Fill)',
    };

    final currentSpeed = playerState.playbackSpeed;
    final speedLabel = currentSpeed == 1.0
        ? 'Normal (1.0x)'
        : '${currentSpeed}x';

    final activeQualityText = playerState.activeQuality?.resolution ?? 'Auto';
    final hasMultipleQualities =
        mode is PlayerModeOnline && playerState.qualities.length > 1;

    final engineSettingsView = engine.buildSettingsView(context);
    final hasEngineSettings = engineSettingsView != null;

    AppSheet.show(
      context: context,
      title: context.t.player.playerSettings,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsSection(
              title: context.t.player.playback,
              children: [
                SettingsNavTile(
                  icon: Icons.info_outline,
                  title: 'Playback information',
                  onTap: () {
                    Navigator.of(context).pop();
                    PlaybackInfoSheet.show(context, engine);
                  },
                ),

                SettingsActionTile(
                  icon: Icons.speed_rounded,
                  title: context.t.player.playbackSpeed,
                  subtitle: speedLabel,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        speedLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    AppSheet.showSelector<double>(
                      context: context,
                      title: context.t.player.playbackSpeed,
                      items: const [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0],
                      selectedValue: currentSpeed,
                      itemLabel: (speed) =>
                          speed == 1.0 ? 'Normal (1.0x)' : '${speed}x',
                      onChanged: (speed) {
                        controller.changeSpeed(speed);
                      },
                    );
                  },
                ),
                if (hasMultipleQualities)
                  SettingsActionTile(
                    icon: Icons.high_quality_rounded,
                    title: context.t.player.videoQuality,
                    subtitle: activeQualityText,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeQualityText.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      AppSheet.showSelector<VideoStream>(
                        context: context,
                        title: context.t.player.selectQuality,
                        items: playerState.qualities,
                        selectedValue: playerState.activeQuality,
                        itemLabel: (s) => s.displayQuality,
                        onChanged: (v) {
                          controller.changeQuality(v);
                        },
                      );
                    },
                  ),
                SettingsActionTile(
                  icon: Icons.aspect_ratio_rounded,
                  title: context.t.player.videoAspectRatio,
                  subtitle: fitLabel,
                  trailing: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    ref.read(playerPrefsProvider.notifier).cycleFit();
                    final newFit = ref.read(playerPrefsProvider).fit;
                    final label = switch (newFit) {
                      BoxFit.contain => 'Fit Screen (Contain)',
                      BoxFit.cover => 'Fill Screen (Cover)',
                      _ => 'Stretch (Fill)',
                    };
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Video Fit: $label'),
                        duration: const Duration(milliseconds: 1200),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
            SettingsSection(
              title: context.t.player.customization,
              children: [
                SettingsNavTile(
                  icon: Icons.dashboard_customize_outlined,
                  title: 'Player layout',
                  subtitle: ref.read(playerLayoutProvider).name,
                  onTap: () {
                    Navigator.of(context).pop();
                    PlayerLayoutEditor.show(context);
                  },
                ),
                if (hasEngineSettings)
                  SettingsNavTile(
                    icon: Icons.tune_rounded,
                    title: context.t.player.colorAdjustments,
                    subtitle: context.t.player.brightnessContrastSaturationHue,
                    onTap: () {
                      Navigator.of(context).pop();
                      VideoAdjustmentsOverlay.show(context);
                    },
                  ),
                SettingsNavTile(
                  icon: Icons.subtitles_outlined,
                  title: context.t.player.subtitleCustomization,
                  subtitle: context.t.player.fontColorsSizeAndBackground,
                  onTap: () {
                    Navigator.of(context).pop();
                    AppSheet.showContent(
                      context: context,
                      useRootNavigator: false,
                      maxWidth: double.infinity,
                      builder: (context) => const SubtitleSettingsSheet(),
                    );
                  },
                ),
                SettingsNavTile(
                  icon: Icons.translate_rounded,
                  title: context.t.player.subtitleTranslation,
                  subtitle:
                      context.t.player.configureTranslationProvidersApiKeys,
                  onTap: () {
                    Navigator.of(context).pop();
                    SubtitleTranslationSettingsSheet.show(context);
                  },
                ),
                SettingsNavTile(
                  icon: Icons.keyboard_alt_outlined,
                  title: context.t.player.keyboardShortcuts,
                  subtitle: context.t.player.viewShortcutsAndHotkeyBindings,
                  onTap: () {
                    Navigator.of(context).pop();
                    KeyboardShortcutsSheet.show(context);
                  },
                ),
              ],
            ),
            if (hasEngineSettings)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: AppExpandable(
                  flat: true,
                  headerPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  titleWidget: Text(
                    context.t.player.advancedEngine,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  child: engineSettingsView,
                ),
              ),
            if (isCompact &&
                ((mode is PlayerModeOnline && onComments != null) || true))
              SettingsSection(
                title: context.t.player.quickActions,
                children: [
                  if (mode is PlayerModeOnline && onComments != null)
                    SettingsNavTile(
                      icon: Icons.comment_outlined,
                      title: context.t.player.discussionComments,
                      subtitle: context.t.player.openEpisodeDiscussionPanel,
                      onTap: () {
                        Navigator.of(context).pop();
                        onComments!();
                      },
                    ),
                  SettingsActionTile(
                    icon: Icons.camera_alt_outlined,
                    title: context.t.player.takeScreenshot,
                    subtitle: context.t.player.captureAndShareCurrentFrame,
                    onTap: () async {
                      Navigator.of(context).pop();
                      final result = await ref
                          .read(playerControllerProvider.notifier)
                          .takeAndShareScreenshot();
                      if (context.mounted &&
                          result.message != 'Save cancelled') {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result.message),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
