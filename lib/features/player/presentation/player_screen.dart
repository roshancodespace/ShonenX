import 'package:shonenx/core/utils/immersive_mode.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:floating/floating.dart';
import 'package:flutter_pip_view/flutter_pip_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screenshot/screenshot.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';

import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_list_panel.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/presentation/widgets/gesture_overlay.dart';
import 'package:shonenx/features/player/presentation/widgets/keyboard_shortcuts_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/mini_player_pip.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/player_keyboard_listener.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/player/utils/player_orientation.dart';
import 'package:shonenx/features/comments/presentation/widgets/comments_tab.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

// Main video player screen.
class PlayerScreen extends ConsumerStatefulWidget {
  final PlayerMode mode;

  const PlayerScreen({super.key, required this.mode});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen>
    with WidgetsBindingObserver {
  final ScreenshotController _screenshotController = ScreenshotController();

  bool _showControls = false;
  bool _lockControls = false;
  bool _showLockedIcon = false;
  Timer? _controlsTimer;
  Timer? _lockedIconTimer;

  bool _isFullScreen = false;
  bool _appImmersive = false;
  bool _isEpisodePanelOpen = false;
  bool _isInSystemPip = false;
  StreamSubscription<PiPStatus>? _pipSub;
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
    WidgetsBinding.instance.addObserver(this);
    try {
      WakelockPlus.enable().catchError((_) {});
    } catch (_) {}
    _appImmersive = ref.read(uiPrefsProvider).immersiveMode;
    _initSystemUI();
    _initDesktopWindowState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (PiPController.isVisible) {
        PiPController.hide();
      }
      ref
          .read(playerControllerProvider.notifier)
          .initialize(widget.mode, screenshotController: _screenshotController);
      _showControlsTemporarily();
      if (ref.read(playerPrefsProvider).showShortcutsSheetOnStart && mounted) {
        KeyboardShortcutsSheet.show(context);
      }
      _setupSystemPip();
    });
  }

  Future<void> _setupSystemPip() async {
    if (!Platform.isAndroid) return;
    try {
      final floating = Floating();
      if (!await floating.isPipAvailable) return;
      _pipSub = floating.pipStatusStream.listen((status) {
        if (!mounted) return;
        final inPip = status == PiPStatus.enabled;
        if (inPip != _isInSystemPip) {
          setState(() => _isInSystemPip = inPip);
        }
      });
      final behavior = ref.read(playerPrefsProvider).pipBehavior;
      if (behavior == PipBehavior.systemOnLeave ||
          behavior == PipBehavior.both) {
        await floating.enable(const OnLeavePiP());
      }
    } catch (_) {}
  }

  void _initSystemUI() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
    unawaited(PlayerOrientation.setLandscape());
  }

  void _initDesktopWindowState() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      windowManager.isFullScreen().then((isFull) {
        if (mounted) setState(() => _isFullScreen = isFull);
      });
    }
  }

  @override
  void dispose() {
    _pipSub?.cancel();
    if (Platform.isAndroid) {
      unawaited(Floating().cancelOnLeavePiP().catchError((_) {}));
    }
    WidgetsBinding.instance.removeObserver(this);
    try {
      WakelockPlus.disable().catchError((_) {});
    } catch (_) {}
    _controlsTimer?.cancel();
    _lockedIconTimer?.cancel();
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (_isInSystemPip) return;
    final pipBehavior = ref.read(playerPrefsProvider).pipBehavior;
    final autoSystemPip =
        Platform.isAndroid &&
        (pipBehavior == PipBehavior.systemOnLeave ||
            pipBehavior == PipBehavior.both);
    switch (state) {
      case AppLifecycleState.inactive:
        if (!autoSystemPip && ref.read(playerPrefsProvider).pauseOnInactive) {
          ref.read(playerControllerProvider.notifier).onAppBackgrounded();
        }
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (!autoSystemPip) {
          ref.read(playerControllerProvider.notifier).onAppBackgrounded();
        }
        break;
      case AppLifecycleState.resumed:
        ref.read(playerControllerProvider.notifier).onAppForegrounded();
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  void _disposeSystemUI() {
    unawaited(PlayerOrientation.reset());
    applyAppImmersiveMode(_appImmersive);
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
      _showControls = false;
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
    if (!_showControls && mounted) setState(() => _showControls = true);
    _controlsTimer = Timer(_controlsAutoHideDuration, () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    if (_lockControls) return;
    if (_showControls) {
      _controlsTimer?.cancel();
      setState(() => _showControls = false);
    } else {
      _showControlsTemporarily();
    }
  }

  void _hideControls() {
    if (_showControls) {
      _controlsTimer?.cancel();
      if (mounted) setState(() => _showControls = false);
    }
  }

  Future<void> _toggleFullScreen() async {
    if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) return;

    final isFull = await windowManager.isFullScreen();
    if (isFull) {
      await windowManager.setFullScreen(false);
      if (Platform.isWindows) {
        await windowManager.setTitleBarStyle(TitleBarStyle.normal);
      }
      if (mounted) setState(() => _isFullScreen = false);
    } else {
      if (Platform.isWindows) {
        await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
      }
      await windowManager.setFullScreen(true);
      if (mounted) setState(() => _isFullScreen = true);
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
                if (widget.mode is PlayerModeOnline) {
                  return EpisodeListPanel(
                    media: (widget.mode as PlayerModeOnline).media,
                    currentEpisodeNumber: currentEpisode.number,
                    onEpisodeTap: (episode, sourceInfo) {
                      Navigator.of(context).pop();
                      ref
                          .read(playerControllerProvider.notifier)
                          .loadEpisode(episode);
                    },
                  );
                }
                final offlineList = controller.offlineEpisodes ?? const [];
                final cs = Theme.of(context).colorScheme;
                return SafeArea(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: offlineList.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final ep = offlineList[index];
                      final isActive = ep.id == currentEpisode.id;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: isActive
                            ? cs.primaryContainer
                            : cs.surfaceContainerLow,
                        leading: Icon(
                          isActive
                              ? Icons.play_arrow_rounded
                              : Icons.download_done_rounded,
                          color: isActive ? cs.onPrimaryContainer : cs.primary,
                        ),
                        title: Text(
                          ep.title ?? 'Episode ${ep.number.toInt()}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isActive
                                ? cs.onPrimaryContainer
                                : cs.onSurface,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          controller.loadEpisode(ep);
                        },
                      );
                    },
                  ),
                );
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
      if (mounted) setState(() => _isEpisodePanelOpen = false);
    });
  }

  void _showCommentsSheet() {
    if (widget.mode is! PlayerModeOnline) return;
    final media = (widget.mode as PlayerModeOnline).media;
    final activeEpisode = ref.read(playerControllerProvider).activeEpisode;

    AppBottomSheet.show(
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

  void _enterInAppPip() {
    if (_isExiting) return;
    _isExiting = true;
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width > 700;
    PiPController.show(
      context,
      child: MiniPlayerPip(mode: widget.mode),
      config: PiPConfig(
        width: isWide ? 320 : 210,
        height: isWide ? 180 : 120,
        minWidth: 160,
        minHeight: 90,
        maxWidth: 480,
        maxHeight: 270,
        borderRadius: 16,
        showCloseButton: false,
        showExpandButton: false,
        showDragHandle: false,
        tapToFullscreen: false,
      ),
    );
    if (mounted) {
      context.pop();
    }
  }

  Future<void> _triggerManualPip() async {
    final behavior = ref.read(playerPrefsProvider).pipBehavior;
    if (Platform.isAndroid && behavior != PipBehavior.inAppOnExit) {
      try {
        final floating = Floating();
        if (await floating.isPipAvailable) {
          await floating.enable(const ImmediatePiP());
          return;
        }
      } catch (_) {}
    }
    _enterInAppPip();
  }

  Future<void> _handlePop(
    bool didPop,
    VideoEngine engine,
    PlayerController controller,
  ) async {
    if (_lockControls) {
      _unlockScreen();
      return;
    }
    if (didPop || _isExiting) return;
    final behavior = ref.read(playerPrefsProvider).pipBehavior;
    if (behavior == PipBehavior.inAppOnExit || behavior == PipBehavior.both) {
      _enterInAppPip();
      return;
    }
    _isExiting = true;
    try {
      engine.pause();
    } catch (_) {}
    await controller.saveExitProgress();
    if (mounted) {
      context.pop();
    }
  }

  Widget _buildVideoLayer(VideoEngine engine, PlayerState playerState) {
    return SizedBox.expand(
      child: Offstage(
        offstage: playerState.isLoading,
        child: Screenshot(
          controller: _screenshotController,
          child: Consumer(
            builder: (context, ref, _) {
              final fit = ref.watch(playerPrefsProvider.select((s) => s.fit));
              return engine.buildVideoView(fit: fit);
            },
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

    ref.listen(playerControllerProvider.select((s) => s.error), (prev, next) {
      if (next != null && next != prev && mounted) {
        AppBottomSheet.show(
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
      onPopInvokedWithResult: (didPop, _) =>
          _handlePop(didPop, engine, controller),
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
            } else if (_isFullScreen) {
              _toggleFullScreen();
            } else {
              _handlePop(false, engine, controller);
            }
          },
          child: MouseRegion(
            cursor: _lockControls
                ? (_showLockedIcon
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.none)
                : (_showControls
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.none),
            onHover: _onMouseHover,
            child: Stack(
              children: [
                _buildVideoLayer(engine, playerState),
                if (playerState.activeSubtitle != null)
                  CustomSubtitleOverlay(
                    engine: engine,
                    scaleFactor: _isInSystemPip
                        ? ref.watch(
                            playerPrefsProvider.select(
                              (s) => s.pipSubtitleScale,
                            ),
                          )
                        : 1.0,
                  ),
                if (!_isInSystemPip) ...[
                  Positioned.fill(
                    child: PlayerGestureOverlay(
                      onToggleControls: _toggleControls,
                      onHideControls: _hideControls,
                      onRightClick: _toggleEpisodePanel,
                      onSeek: engine.seekRelative,
                      onSeekTo: engine.seekTo,
                      onSetSpeed: engine.setSpeed,
                      onTogglePlayPause: () {
                        if (engine.statusNotifier.value ==
                            PlayerStatus.playing) {
                          engine.pause();
                        } else {
                          engine.play();
                        }
                      },
                      onTogglePinchFit: () =>
                          ref.read(playerPrefsProvider.notifier).cycleFit(),
                      currentFitLabel: switch (ref.watch(
                        playerPrefsProvider.select((s) => s.fit),
                      )) {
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
                    PlayerControlsOverlay(
                      showControls: _showControls,
                      engine: engine,
                      playerState: playerState,
                      controller: controller,
                      mode: widget.mode,
                      mediaTitle: _mediaTitle,
                      isFullScreen: _isFullScreen,
                      onBack: () => _handlePop(false, engine, controller),
                      onComments: _showCommentsSheet,
                      onEnterPip:
                          ref.watch(
                                playerPrefsProvider.select(
                                  (s) => s.pipBehavior,
                                ),
                              ) !=
                              PipBehavior.disabled
                          ? _triggerManualPip
                          : null,
                      onToggleFullScreen: _toggleFullScreen,
                      onShowEpisodePanel: _toggleEpisodePanel,
                      onToggleLockControls: _lockScreen,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
