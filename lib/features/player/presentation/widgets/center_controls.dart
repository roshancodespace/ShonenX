
import 'dart:async';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/torrent_status_sheet.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart'
    show TorrentStats;
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class CenterControls extends ConsumerStatefulWidget {
  final bool showControls;
  final PlayerState playerState;
  final PlayerController controller;
  final String mediaTitle;
  final VideoEngine engine;

  final bool showPlaybackButtons;

  const CenterControls({
    super.key,
    required this.showControls,
    required this.playerState,
    required this.controller,
    required this.mediaTitle,
    required this.engine,
    this.showPlaybackButtons = true,
  });

  @override
  ConsumerState<CenterControls> createState() => _CenterControlsState();
}

class _CenterControlsState extends ConsumerState<CenterControls> {
  @override
  Widget build(BuildContext context) {
    if (widget.playerState.error != null || widget.playerState.isLoading) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final layout = ref.watch(playerLayoutProvider);

    final media = widget.controller.media;
    if (media != null && widget.controller.canSwitchToOnline) {
      ref.watch(
        episodesListProvider(MediaArgs.fromMedia(media))
            .select((s) => s.value?.episodes),
      );
    }
    final isFirst = !widget.controller.hasPrevEpisode;
    final isLast = !widget.controller.hasNextEpisode;

    return ListenableBuilder(
      listenable: widget.engine.playbackNotifier,
      builder: (context, _) {
        final playback = widget.engine.playbackNotifier.value;
        final loading = widget.playerState.isLoading;
        final isBuffering =
            playback.playWhenReady && playback.status == PlayerStatus.buffering;

        return Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: AnimatedAlign(
                duration: Durations.short4,
                alignment: widget.showControls && !loading
                    ? const Alignment(0, -0.55)
                    : Alignment.center,
                child: ValueListenableBuilder<TorrentStats?>(
                  valueListenable: widget.controller.torrentStats,
                  builder: (_, stats, _) {
                    final active =
                        isBuffering || playback.status == PlayerStatus.loading;
                    if (active && stats != null) {
                      return AppCardSurface(
                        color: theme.colorScheme.surfaceContainerHigh,
                        padding: const EdgeInsets.all(12),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const AppProgressIndicator(
                                    type: AppProgressType.circular,
                                    size: 16,
                                    strokeWidth: 2,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    context.t.player.buffering2,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              TorrentStatusSummary(stats: stats),
                            ],
                          ),
                        ),
                      );
                    }
                    return _BufferingIndicator(
                      active: active,
                      color: theme.colorScheme.primary,
                    );
                  },
                ),
              ),
            ),
            if (widget.showPlaybackButtons) IgnorePointer(
              ignoring: !widget.showControls || loading,
              child: AnimatedOpacity(
                curve: Curves.easeInOut,
                opacity: (widget.showControls && !loading) ? 1 : 0,
                duration: Durations.medium2,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final control in layout.center)
                        switch (control) {
                          PlayerControl.previous => PlayerEpisodeNavButton(
                            isNext: false,
                            isEnabled: !isFirst,
                            scale: layout.centerScale,
                            onTap: () =>
                                widget.controller.skipEpisode(forward: false),
                          ),
                          PlayerControl.playPause => PlayerPlayPauseButton(
                            isPlaying: playback.playWhenReady,
                            scale: layout.centerScale,
                            onToggle: widget.controller.togglePlayback,
                          ),
                          PlayerControl.next => PlayerEpisodeNavButton(
                            isNext: true,
                            isEnabled: !isLast,
                            scale: layout.centerScale,
                            onTap: () =>
                                widget.controller.skipEpisode(forward: true),
                          ),
                          _ => const SizedBox.shrink(),
                        },
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BufferingIndicator extends StatefulWidget {
  const _BufferingIndicator({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  State<_BufferingIndicator> createState() => _BufferingIndicatorState();
}

class _BufferingIndicatorState extends State<_BufferingIndicator> {
  Timer? _delay;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(covariant _BufferingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _update();
  }

  void _update() {
    _delay?.cancel();
    if (!widget.active) {
      _visible = false;
    } else {
      _delay = Timer(const Duration(milliseconds: 200), () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _visible ? 1 : 0,
    duration: const Duration(milliseconds: 150),
    child: TickerMode(
      enabled: _visible,
      child: AppProgressIndicator(
        type: AppProgressType.circular,
        size: 56,
        strokeWidth: 4,
        color: widget.color,
      ),
    ),
  );
}
