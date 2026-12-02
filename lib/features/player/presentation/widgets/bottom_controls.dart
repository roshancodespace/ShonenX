import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_list_panel.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/subtitle_translation_control_card.dart';
import 'package:shonenx/features/player/providers/aniskip_provider.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_prefs_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/widgets/app_sheet_action.dart';
import 'package:file_picker/file_picker.dart';
import 'package:window_manager/window_manager.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class BottomControls extends ConsumerStatefulWidget {
  final bool showControls;
  final Function onToggleLockControls;
  final VideoEngine engine;
  final PlayerState playerState;
  final PlayerController controller;
  final ThemeData theme;
  final PlayerMode mode;
  final bool? isFullScreen;
  final VoidCallback? onToggleFullScreen;
  final VoidCallback? onShowEpisodePanel;

  const BottomControls({
    super.key,
    required this.showControls,
    required this.onToggleLockControls,
    required this.engine,
    required this.playerState,
    required this.controller,
    required this.theme,
    required this.mode,
    this.isFullScreen,
    this.onToggleFullScreen,
    this.onShowEpisodePanel,
  });

  @override
  ConsumerState<BottomControls> createState() => _BottomControlsState();
}

class _BottomControlsState extends ConsumerState<BottomControls> {
  double? _dragingValue;
  bool _isFullScreen = false;
  bool _isPortrait = false;

  @override
  void initState() {
    super.initState();
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      windowManager.isFullScreen().then((val) {
        if (mounted) setState(() => _isFullScreen = val);
      });
    }
  }

  void _toggleFullScreen() async {
    if (widget.onToggleFullScreen != null) {
      widget.onToggleFullScreen!();
      return;
    }
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      bool isFull = await windowManager.isFullScreen();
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
  }

  void _toggleOrientation() {
    setState(() => _isPortrait = !_isPortrait);
    SystemChrome.setPreferredOrientations(
      _isPortrait
          ? [DeviceOrientation.portraitUp]
          : [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.engine.durationNotifier,
        widget.engine.audioTracksNotifier,
        widget.engine.activeAudioNotifier,
      ]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final activeEpisode = widget.playerState.activeEpisode;
        final malId = widget.playerState.malId;
        final durationSec = widget.engine.durationNotifier.value.inSeconds;

        final aniskipArgs =
            (malId != null &&
                activeEpisode != null &&
                activeEpisode.number % 1 == 0 &&
                durationSec >= 50)
            ? AniSkipArgs(
                malId: malId,
                episodeNumber: activeEpisode.number.toInt(),
                episodeLength: durationSec,
              )
            : null;
        final aniSkips = ref.watch(aniSkipProvider(aniskipArgs));

        final isCompact = MediaQuery.of(context).size.width < 450;
        final isVeryCompact = MediaQuery.of(context).size.width < 350;

        final audioTracks = widget.engine.audioTracksNotifier.value;
        final activeAudioTrack = widget.engine.activeAudioNotifier.value;
        final actualAudioCount = audioTracks
            .where((t) => t.id != 'auto' && t.id != 'no')
            .length;

        return AnimatedPositioned(
          duration: Durations.medium2,
          curve: Curves.fastEaseInToSlowEaseOut,
          bottom: widget.showControls ? 0 : -100,
          left: 0,
          right: 0,
          child: AnimatedOpacity(
            duration: Durations.short4,
            opacity: widget.showControls ? 1 : 0,
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.3),
                            Colors.black,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 12,
                    top: 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          right: 10,
                          bottom: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: _buildLeftControls(
                                  audioTracks: audioTracks,
                                  activeAudioTrack: activeAudioTrack,
                                  actualAudioCount: actualAudioCount,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            PlayerSkipActionArea(
                              aniSkips: aniSkips,
                              engine: widget.engine,
                              controller: widget.controller,
                              playerState: widget.playerState,
                            ),
                          ],
                        ),
                      ),

                      ProgressBar(
                        aniSkips: aniSkips.value ?? [],
                        engine: widget.engine,
                        draggingValue: _dragingValue,
                        onDragStart: (value) {
                          setState(() => _dragingValue = value);
                        },
                        onChanged: (value) {
                          setState(() => _dragingValue = value);
                        },
                        onDragEnd: (value) {
                          widget.engine
                              .seekTo(Duration(seconds: value.toInt()))
                              .then(
                                (_) => setState(() => _dragingValue = null),
                              );
                        },
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            if (!isVeryCompact)
                              PlayerTimeDisplay(engine: widget.engine),

                            _buildRightControls(
                              theme: theme,
                              isCompact: isCompact,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeftControls({
    required List<AudioTrack> audioTracks,
    required AudioTrack? activeAudioTrack,
    required int actualAudioCount,
  }) {
    final subCount = widget.playerState.subtitles.length - 1;
    final hasSub =
        widget.playerState.subtitles.isNotEmpty &&
        widget.playerState.activeSubtitle != null;

    return AppActionButtonGroup(
      outlined: true,
      height: 36,
      foregroundColor: Colors.white,
      borderColor: Colors.white30,
      items: [
        AppActionItem(
          icon: Icons.lock_outline_rounded,
          tooltip: 'Lock Controls',
          onTap: () => widget.onToggleLockControls(),
        ),
        if (widget.playerState.subtitles.isNotEmpty)
          AppActionItem(
            icon: hasSub
                ? Icons.subtitles_outlined
                : Icons.subtitles_off_outlined,
            tooltip: 'Subtitles',
            badge: subCount > 0 ? '$subCount' : null,
            onTap: () => _showSubtitleSelector(context),
            onLongPress: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                constraints: const BoxConstraints(maxWidth: double.infinity),
                builder: (context) => const SubtitleSettingsSheet(),
              );
            },
          ),
        if (actualAudioCount > 0)
          AppActionItem(
            icon: activeAudioTrack?.id == 'no'
                ? Icons.volume_off_outlined
                : Icons.audiotrack_outlined,
            tooltip: 'Audio',
            badge: '$actualAudioCount',
            onTap: () {
              AppBottomSheet.showSelector<AudioTrack>(
                context: context,
                title: 'Audio',
                items: audioTracks,
                selectedValue: activeAudioTrack,
                itemLabel: (s) => s.label,
                onChanged: (v) => widget.controller.changeAudioTrack(v),
              );
            },
          ),
        if (widget.mode is PlayerModeOnline ||
            (widget.controller.offlineEpisodes?.isNotEmpty ?? false))
          AppActionItem(
            icon: Icons.format_list_bulleted_rounded,
            tooltip: 'Episodes',
            onTap: () {
              if (widget.onShowEpisodePanel != null) {
                widget.onShowEpisodePanel!();
              } else {
                _showEpisodePanel(context);
              }
            },
          ),
      ],
    );
  }

  Widget _buildRightControls({
    required ThemeData theme,
    required bool isCompact,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerSubDubToggle(
          playerState: widget.playerState,
          controller: widget.controller,
        ),

        if ((widget.playerState.servers.length > 1 ||
                widget.playerState.availableLocalPath != null) &&
            !isCompact) ...[
          PlayerBottomSheetTrigger<VideoServer>(
            value: widget.playerState.activeServer,
            items: widget.playerState.servers,
            itemLabel: (s) => '[ ${trimText(s.id, maxLength: 30)} ] ${s.name}',
            onChanged: (v) {
              widget.controller.changeServer(v);
            },
            displayText: (() {
              if (widget.playerState.isUsingLocalFile) return 'Offline';
              final server = widget.playerState.activeServer;
              if (server == null) return 'Default';
              if (server.id.length <= 20) return server.id;
              final name = server.name;
              return name.length > 30 ? '${name.substring(0, 27)}...' : name;
            })(),
            onTap: () => _showServerSelector(context),
          ),
        ],

        if (widget.playerState.streams.length > 1 && !isCompact) ...[
          const SizedBox(width: 14),
          PlayerBottomSheetTrigger<VideoStream>(
            value: widget.playerState.activeStream,
            items: widget.playerState.streams,
            sheetTitle: 'Select Stream',
            itemLabel: (s) => s.displayTitle,
            onChanged: (v) {
              widget.controller.changeStream(v);
            },
            displayText: trimText(
              widget.playerState.activeStream?.displayTitle ?? 'Auto',
              maxLength: 40,
            ),
          ),
        ],

        if (Platform.isAndroid || Platform.isIOS) ...[
          const SizedBox(width: 14),
          PlayerIconButton(
            icon: _isPortrait
                ? Icons.screen_lock_landscape_outlined
                : Icons.screen_lock_portrait_outlined,
            onTap: _toggleOrientation,
          ),
        ],

        if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) ...[
          const SizedBox(width: 14),
          PlayerIconButton(
            icon: (widget.isFullScreen ?? _isFullScreen)
                ? Icons.fullscreen_exit_rounded
                : Icons.fullscreen_rounded,
            onTap: _toggleFullScreen,
          ),
        ],
      ],
    );
  }

  void _showSubtitleSelector(BuildContext context) {
    final theme = Theme.of(context);
    final activeSub = widget.playerState.activeSubtitle;

    final offOption = widget.playerState.subtitles.firstWhere(
      (s) => s.url.isEmpty,
      orElse: () => SubtitleTrack.none,
    );

    final groups = <String, List<SubtitleTrack>>{};
    for (final sub in widget.playerState.subtitles) {
      if (sub.url.isEmpty) continue;
      groups.putIfAbsent(sub.language, () => []).add(sub);
    }

    AppBottomSheet.show(
      context: context,
      title: 'Subtitles',
      actions: [
        AppSheetAction(
          tooltip: 'Load Local Subtitle',
          icon: Icons.folder_open_rounded,
          onTap: () async {
            Navigator.of(context).pop();
            final result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
            );
            if (result != null && result.files.single.path != null) {
              final path = result.files.single.path!;
              final name = result.files.single.name;
              widget.controller.loadLocalSubtitle(path, name);
            }
          },
        ),
        const SizedBox(width: 8),
        AppSheetAction(
          tooltip: 'Customize Subtitles',
          isPrimary: true,
          icon: Icons.tune_rounded,
          onTap: () {
            Navigator.of(context).pop();
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              constraints: const BoxConstraints(maxWidth: double.infinity),
              builder: (context) => const SubtitleSettingsSheet(),
            );
          },
        ),
      ],
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Consumer(
              builder: (context, ref, _) {
                final translationState = ref.watch(
                  runtimeSubtitleTranslationProvider,
                );
                final translationConfig = ref.watch(
                  subtitleTranslationPrefsProvider,
                );
                final hasActiveSub =
                    activeSub != null &&
                    activeSub != SubtitleTrack.none &&
                    activeSub.url.isNotEmpty;

                return SubtitleTranslationControlCard(
                  translationState: translationState,
                  translationConfig: translationConfig,
                  hasActiveSub: hasActiveSub,
                  onSelectTargetLanguage: (lang) {
                    ref
                        .read(runtimeSubtitleTranslationProvider.notifier)
                        .translateCurrentSubtitles(targetLang: lang);
                  },
                  onDisableTranslation: () {
                    ref
                        .read(runtimeSubtitleTranslationProvider.notifier)
                        .disableTranslation();
                  },
                  onOpenSettings: () {
                    Navigator.of(context).pop();
                    SubtitleTranslationSettingsSheet.show(context);
                  },
                );
              },
            ),
            SelectionCardGroup(
              children: [
                _buildSubtitleTile(offOption, activeSub == offOption),
                for (final entry in groups.entries)
                  if (entry.value.length == 1)
                    _buildSubtitleTile(
                      entry.value.first,
                      activeSub == entry.value.first,
                      title: entry.key,
                      subtitle: entry.value.first.label,
                    ),
              ],
            ),
            for (final entry in groups.entries)
              if (entry.value.length > 1) ...[
                const SizedBox(height: 8),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: entry.value.any(
                      (sub) => activeSub == sub,
                    ),
                    title: Text(
                      entry.key,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: entry.value.any((sub) => activeSub == sub)
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    childrenPadding: const EdgeInsets.only(left: 12, bottom: 4),
                    children: [
                      SelectionCardGroup(
                        children: [
                          for (int i = 0; i < entry.value.length; i++)
                            _buildSubtitleTile(
                              entry.value[i],
                              activeSub == entry.value[i],
                              title: _resolveSubtitleItemTitle(
                                entry.value[i],
                                i,
                                entry.value,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }

  String _resolveSubtitleItemTitle(
    SubtitleTrack sub,
    int index,
    List<SubtitleTrack> group,
  ) {
    final label = sub.label?.trim();
    if (label != null &&
        label.isNotEmpty &&
        label.toLowerCase() != 'auto' &&
        label.toLowerCase() != 'default') {
      final duplicateCount = group
          .where((s) => s.label?.trim() == label)
          .length;
      if (duplicateCount > 1) {
        return '$label (${index + 1})';
      }
      return label;
    }
    return 'Track ${index + 1}';
  }

  Widget _buildSubtitleTile(
    SubtitleTrack item,
    bool isSelected, {
    String? title,
    String? subtitle,
  }) {
    final cleanSubtitle =
        (subtitle != null &&
            subtitle.trim().isNotEmpty &&
            subtitle.trim().toLowerCase() != 'auto' &&
            subtitle.trim().toLowerCase() != 'default' &&
            (title == null ||
                subtitle.trim().toLowerCase() != title.trim().toLowerCase()))
        ? subtitle.trim()
        : null;

    return SelectionCardTile(
      title: title ?? item.language,
      subtitle: cleanSubtitle,
      isSelected: isSelected,
      onTap: () {
        widget.controller.changeSubtitle(item);
        Navigator.of(context).pop();
      },
    );
  }

  void _showServerSelector(BuildContext context) {
    final activeServer = widget.playerState.activeServer;

    final groups = <ServerType, List<VideoServer>>{};
    for (final server in widget.playerState.servers) {
      groups.putIfAbsent(server.type, () => []).add(server);
    }

    final sortedGroupKeys = groups.keys.toList()
      ..sort((a, b) => a.index.compareTo(b.index));

    final hasLocal = widget.playerState.availableLocalPath != null;
    final canOnline = widget.controller.canSwitchToOnline;

    AppBottomSheet.show(
      context: context,
      title: 'Playback Source & Servers',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasLocal || canOnline) ...[
              SelectionCardGroup(
                title: 'PLAYBACK SOURCE',
                children: [
                  if (hasLocal)
                    SelectionCardTile(
                      title: 'Downloaded File (Offline)',
                      subtitle: 'Save bandwidth · Play from device',
                      isSelected: widget.playerState.isUsingLocalFile,
                      onTap: () {
                        Navigator.of(context).pop();
                        if (!widget.playerState.isUsingLocalFile) {
                          widget.controller.switchPlaybackSource(
                            useLocal: true,
                          );
                        }
                      },
                    ),
                  if (canOnline)
                    SelectionCardTile(
                      title: 'Online Stream',
                      subtitle: 'Stream from extension servers',
                      isSelected: !widget.playerState.isUsingLocalFile,
                      onTap: () {
                        Navigator.of(context).pop();
                        if (widget.playerState.isUsingLocalFile) {
                          widget.controller.switchPlaybackSource(
                            useLocal: false,
                          );
                        }
                      },
                    ),
                ],
              ),
              if (sortedGroupKeys.isNotEmpty) const SizedBox(height: 14),
            ],
            for (int gi = 0; gi < sortedGroupKeys.length; gi++) ...[
              if (gi > 0) const SizedBox(height: 14),
              SelectionCardGroup(
                title: sortedGroupKeys[gi].displayName.toUpperCase(),
                children: [
                  for (final server in groups[sortedGroupKeys[gi]]!)
                    SelectionCardTile(
                      title: server.name,
                      subtitle: server.id,
                      isSelected: activeServer == server,
                      onTap: () {
                        widget.controller.changeServer(server);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showEpisodePanel(BuildContext context) {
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
            child: Column(
              children: [
                Expanded(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final currentEpisode = ref.watch(
                        playerControllerProvider.select((s) => s.activeEpisode),
                      );
                      if (currentEpisode == null) {
                        return const Center(
                          child: AppProgressIndicator(
                            type: AppProgressType.circular,
                          ),
                        );
                      }
                      if (widget.mode is PlayerModeOnline ||
            (widget.controller.offlineEpisodes?.isNotEmpty ?? false)) {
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
                      final offlineList =
                          widget.controller.offlineEpisodes ?? const [];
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
                                color: isActive
                                    ? cs.onPrimaryContainer
                                    : cs.primary,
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
                                widget.controller.loadEpisode(ep);
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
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
    );
  }
}
