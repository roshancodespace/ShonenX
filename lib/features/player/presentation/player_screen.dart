import 'package:shonenx/core/utils/immersive_mode.dart';
import 'package:shonenx/core/utils/desktop_fullscreen_controller.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';

import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_list_panel.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/presentation/widgets/gesture_overlay.dart';
import 'package:shonenx/features/player/presentation/widgets/keyboard_shortcuts_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/player_keyboard_listener.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/player/utils/player_orientation.dart';
import 'package:shonenx/features/comments/presentation/widgets/comments_tab.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

// Main video player screen.
class PlayerScreen extends ConsumerStatefulWidget {
  final PlayerMode mode;

  const PlayerScreen({super.key, required this.mode});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final PlayerController _controller;
  final ScreenshotController _screenshotController = ScreenshotController();

  final _controlsVisible = ValueNotifier(false);
  final _tapSequenceActive = ValueNotifier(false);
  bool _lockControls = false;
  bool _showLockedIcon = false;
  Timer? _controlsTimer;
  Timer? _lockedIconTimer;

  bool _isFullScreen = false;
  bool _ownsDesktopFullscreen = false;
  bool _togglingFullscreen = false;
  bool _appImmersive = false;
  bool _isEpisodePanelOpen = false;
  Offset? _lastHoverPosition;

  static const _controlsAutoHideDuration = Duration(seconds: 3);

  String get _mediaTitle {
    final mode = widget.mode;
    if (mode is PlayerModeOnline) return mode.media.title.getPreferedTitle;
    return (mode as PlayerModeOffline).title ?? 'Local Media';
  }

  @override
  void initState() {
    super.initState();
    _controller = ref.read(playerControllerProvider.notifier);
    _appImmersive = ref.read(uiPrefsProvider).immersiveMode;
    ref.listenManual(
      uiPrefsProvider.select((prefs) => prefs.immersiveMode),
      (_, immersive) => _appImmersive = immersive,
    );
    _initSystemUI();
    _initDesktopWindowState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.initialize(
        widget.mode,
        screenshotController: _screenshotController,
      );
      _showControlsTemporarily();
      if (ref.read(playerPrefsProvider).showShortcutsSheetOnStart && mounted) {
        KeyboardShortcutsSheet.show(context);
      }
    });
  }

  void _initSystemUI() {
    if (!isDesktopWindow) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
        overlays: [],
      );
    }
    unawaited(PlayerOrientation.setLandscape());
  }

  void _initDesktopWindowState() {
    if (!isDesktopWindow) return;
    _isFullScreen = desktopFullscreenController.value;
    desktopFullscreenController.addListener(_onDesktopFullscreenChanged);
    unawaited(desktopFullscreenController.refresh());
  }

  void _onDesktopFullscreenChanged() {
    final fullscreen = desktopFullscreenController.value;
    if (!fullscreen) _ownsDesktopFullscreen = false;
    if (mounted && _isFullScreen != fullscreen) {
      setState(() => _isFullScreen = fullscreen);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.setPlayerVisible(
        this,
        !_isExiting && route?.isCurrent == true,
      );
    });
  }

  @override
  void dispose() {
    _controller.setPlayerVisible(this, false);
    _controlsTimer?.cancel();
    _controlsVisible.dispose();
    _tapSequenceActive.dispose();
    _lockedIconTimer?.cancel();
    if (isDesktopWindow) {
      desktopFullscreenController.removeListener(_onDesktopFullscreenChanged);
    }
    _disposeSystemUI();

    try {
      if (widget.mode is PlayerModeOnline) {
        ref
            .read(discordRpcProvider.notifier)
            .updateMediaPresence((widget.mode as PlayerModeOnline).media);
      } else {
        ref.read(discordRpcProvider.notifier).updateBrowsingPresence();
      }
    } catch (_) {}

    super.dispose();
  }

  void _disposeSystemUI() {
    unawaited(PlayerOrientation.reset());
    if (isDesktopWindow) {
      if (_ownsDesktopFullscreen && !_appImmersive) {
        unawaited(desktopFullscreenController.setFullscreen(false));
      }
    } else {
      unawaited(applyAppImmersiveMode(_appImmersive));
    }
  }

  void _startLockedIconTimer() {
    _lockedIconTimer?.cancel();
    _lockedIconTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _showLockedIcon = false);
    });
  }

  void _showLockedIconTemporarily() {
    if (!_lockControls) return;
    if (!_showLockedIcon && mounted) setState(() => _showLockedIcon = true);
    _startLockedIconTimer();
  }

  void _toggleLockedIcon() {
    if (!_lockControls) return;
    if (_showLockedIcon) {
      _lockedIconTimer?.cancel();
      if (mounted) setState(() => _showLockedIcon = false);
    } else {
      _showLockedIconTemporarily();
    }
  }

  void _lockScreen() {
    _controlsTimer?.cancel();
    setState(() {
      _lockControls = true;
      _controlsVisible.value = false;
      _showLockedIcon = true;
    });
    _startLockedIconTimer();
  }

  void _unlockScreen() {
    _lockedIconTimer?.cancel();
    setState(() {
      _lockControls = false;
      _showLockedIcon = false;
    });
    _showControlsTemporarily();
  }

  void _showControlsTemporarily() {
    if (_lockControls) return;
    _controlsTimer?.cancel();
    if (!mounted) return;
    _controlsVisible.value = true;
    _controlsTimer = Timer(_controlsAutoHideDuration, () {
      _controlsVisible.value = false;
    });
  }

  void _toggleControls() {
    if (_lockControls) return;
    if (_controlsVisible.value) {
      _controlsTimer?.cancel();
      _controlsVisible.value = false;
    } else {
      _showControlsTemporarily();
    }
  }

  void _hideControls() {
    if (_controlsVisible.value) {
      _controlsTimer?.cancel();
      _controlsVisible.value = false;
    }
  }

  Future<void> _toggleFullScreen() async {
    if (!isDesktopWindow || _togglingFullscreen) return;
    _togglingFullscreen = true;
    final entering = !desktopFullscreenController.value;
    if (entering) _ownsDesktopFullscreen = true;
    try {
      await desktopFullscreenController.toggle();
    } finally {
      _togglingFullscreen = false;
      if (!desktopFullscreenController.value) _ownsDesktopFullscreen = false;
    }
  }

  void _onMouseHover(PointerHoverEvent event) {
    if (_lockControls) return;
    if (event.kind == PointerDeviceKind.touch) return;
    if (_lastHoverPosition == event.position) return;
    _lastHoverPosition = event.position;
    _showControlsTemporarily();
  }

  void _toggleEpisodePanel() {
    final controller = ref.read(playerControllerProvider.notifier);
    final hasOfflineList =
        controller.offlineEpisodes != null &&
        controller.offlineEpisodes!.isNotEmpty;
    if (widget.mode is! PlayerModeOnline && !hasOfflineList) return;
    if (_isEpisodePanelOpen) {
      Navigator.of(context).pop();
      return;
    }
    _isEpisodePanelOpen = true;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Episodes',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.38,
          height: double.infinity,
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            child: Consumer(
              builder: (context, ref, child) {
                final currentEpisode = ref.watch(
                  playerControllerProvider.select((s) => s.activeEpisode),
                );
                if (currentEpisode == null) {
                  return const Center(
                    child: AppProgressIndicator(type: AppProgressType.circular),
                  );
                }
                void selectEpisode(UnifiedEpisode episode) {
                  Navigator.of(context).pop();
                  unawaited(controller.selectEpisode(episode));
                }

                final mode = widget.mode;
                return switch (mode) {
                  PlayerModeOnline() => EpisodeListPanel(
                    media: mode.media,
                    currentEpisodeNumber: currentEpisode.number,
                    onEpisodeTap: (episode, _) => selectEpisode(episode),
                  ),
                  PlayerModeOffline() => EpisodeListPanel.offline(
                    media: mode.media,
                    episodes: controller.offlineEpisodes ?? const [],
                    currentEpisodeId: currentEpisode.id,
                    onLocalEpisodeTap: selectEpisode,
                  ),
                };
              },
            ),
          ),
        ),
      ),
      transitionBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ).then((_) {
      _isEpisodePanelOpen = false;
    });
  }

  void _showCommentsSheet() {
    if (widget.mode is! PlayerModeOnline) return;
    final media = (widget.mode as PlayerModeOnline).media;
    final activeEpisode = ref.read(playerControllerProvider).activeEpisode;

    AppSheet.show(
      context: context,
      title:
          'Episode ${activeEpisode != null ? (activeEpisode.number % 1 == 0 ? activeEpisode.number.toInt() : activeEpisode.number) : 1} Discussion',
      contentPadding: EdgeInsets.zero,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: CommentsTabWidget(
          media: media,
          initialEpisodeNumber: activeEpisode?.number.toInt(),
          forceEpisodeFilter: true,
        ),
      ),
    );
  }

  bool _isExiting = false;

  Future<void> _handlePop(bool didPop, PlayerController controller) async {
    if (_lockControls) {
      _unlockScreen();
      return;
    }
    if (didPop || _isExiting) return;
    _isExiting = true;
    controller.setPlayerVisible(this, false);
    try {
      await controller.handleExitWithPip();
    } finally {
      if (mounted) context.pop();
    }
  }

  Widget _buildVideoLayer(VideoEngine engine, PlayerState playerState) {
    return SizedBox.expand(
      child: Offstage(
        offstage: playerState.isLoading,
        child: Screenshot(
          controller: _screenshotController,
          child: ValueListenableBuilder<bool>(
            valueListenable: engine.isInSystemPipNotifier,
            builder: (context, isInSystemPip, _) => Consumer(
              builder: (context, ref, _) {
                final fit = ref.watch(playerPrefsProvider.select((s) => s.fit));
                return engine.buildVideoView(
                  fit: fit,
                  filterQuality: isInSystemPip
                      ? FilterQuality.none
                      : FilterQuality.low,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockedOverlay() {
    return Positioned.fill(
      child: AnimatedOpacity(
        opacity: _showLockedIcon ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: IgnorePointer(
          ignoring: !_showLockedIcon,
          child: SafeArea(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 32),
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.55),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                  ),
                  icon: const Icon(Icons.lock_outline_rounded, size: 26),
                  tooltip: 'Unlock',
                  onPressed: _unlockScreen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerControllerProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    final engine = controller.engine;
    final prefs = ref.watch(
      playerPrefsProvider.select(
        (prefs) => (prefs.fit, prefs.pipSubtitleScale, prefs.pipBehavior),
      ),
    );
    final (fit, pipSubtitleScale, pipBehavior) = prefs;

    ref.listen(playerControllerProvider.select((s) => s.error), (prev, next) {
      if (next != null && next != prev && mounted) {
        AppSheet.show(
          context: context,
          title: 'Playback Error',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Failed to load media stream',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  next,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'We recommend selecting a different video server, changing the extension source, or trying another episode.',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Dismiss',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  if (widget.mode is PlayerModeOnline) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _toggleEpisodePanel();
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.playlist_play_rounded),
                        label: const Text('Change Source / Episode'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _handlePop(didPop, controller),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: PlayerKeyboardListener(
          engine: engine,
          controller: controller,
          onUserInteraction: _showControlsTemporarily,
          onToggleFullScreen: _toggleFullScreen,
          onToggleEpisodePanel: _toggleEpisodePanel,
          onShowShortcutsGuide: () => KeyboardShortcutsSheet.show(context),
          onExit: () {
            if (_isEpisodePanelOpen) {
              Navigator.of(context).pop();
            } else if (isDesktopWindow && desktopFullscreenController.value) {
              _toggleFullScreen();
            } else {
              _handlePop(false, controller);
            }
          },
          child: ValueListenableBuilder<bool>(
            valueListenable: _controlsVisible,
            builder: (context, visible, child) => MouseRegion(
              cursor: (_lockControls ? _showLockedIcon : visible)
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.none,
              onHover: _onMouseHover,
              child: child,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildVideoLayer(engine, playerState),
                if (playerState.activeSubtitle != null)
                  ValueListenableBuilder<bool>(
                    valueListenable: engine.isInSystemPipNotifier,
                    builder: (context, isInSystemPip, _) =>
                        CustomSubtitleOverlay(
                          engine: engine,
                          fit: fit,
                          scaleFactor: isInSystemPip ? pipSubtitleScale : 1.0,
                        ),
                  ),
                ValueListenableBuilder<bool>(
                  valueListenable: engine.isInSystemPipNotifier,
                  builder: (_, isInSystemPip, _) {
                    return Visibility(
                      visible: !isInSystemPip,
                      maintainState: true,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned.fill(
                            child: PlayerGestureOverlay(
                              onToggleControls: _toggleControls,
                              controlsVisible: () => _controlsVisible.value,
                              onShowControls: _showControlsTemporarily,
                              onTapSequenceChanged: (active) =>
                                  _tapSequenceActive.value = active,
                              onHideControls: _hideControls,
                              onRightClick: _toggleEpisodePanel,
                              onSeek: engine.seekRelative,
                              onSeekTo: engine.seekTo,
                              onSetSpeed: engine.setSpeed,
                              getVolume: () => engine.currentVolume,
                              onSetVolume: (v) => engine.setVolume(v),
                              onTogglePlayPause: () {
                                if (engine.statusNotifier.value ==
                                    PlayerStatus.playing) {
                                  engine.pause();
                                } else {
                                  engine.play();
                                }
                              },
                              onTogglePinchFit: () => ref
                                  .read(playerPrefsProvider.notifier)
                                  .cycleFit(),
                              currentFitLabel: switch (fit) {
                                BoxFit.contain => 'Fit Screen (Contain)',
                                BoxFit.cover => 'Fill Screen (Cover)',
                                BoxFit.fill => 'Stretch (Fill)',
                                _ => 'Fit Changed',
                              },
                              getPosition: () => engine.currentPosition,
                              getDuration: () => engine.durationNotifier.value,
                              baseSpeed: playerState.playbackSpeed,
                              isLocked: _lockControls,
                              onToggleLockedIcon: _toggleLockedIcon,
                            ),
                          ),
                          if (_lockControls)
                            _buildLockedOverlay()
                          else
                            ValueListenableBuilder<bool>(
                              valueListenable: _controlsVisible,
                              builder: (context, visible, _) =>
                                  PlayerControlsOverlay(
                                    showControls: visible,
                                    tapSequenceActive: _tapSequenceActive,
                                    engine: engine,
                                    playerState: playerState,
                                    controller: controller,
                                    mode: widget.mode,
                                    mediaTitle: _mediaTitle,
                                    isFullScreen: _isFullScreen,
                                    onBack: () => _handlePop(false, controller),
                                    onComments: _showCommentsSheet,
                                    onEnterPip:
                                        pipBehavior != PipBehavior.disabled
                                        ? () async {
                                            if (_isExiting) return;
                                            final enteredInApp =
                                                await controller.enterPip(
                                                  context,
                                                );
                                            if (enteredInApp &&
                                                context.mounted) {
                                              _isExiting = true;
                                              controller.setPlayerVisible(
                                                this,
                                                false,
                                              );
                                              context.pop();
                                            }
                                          }
                                        : null,
                                    onToggleFullScreen: _toggleFullScreen,
                                    onShowEpisodePanel: _toggleEpisodePanel,
                                    onToggleLockControls: _lockScreen,
                                  ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
