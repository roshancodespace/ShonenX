
import 'dart:async';
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/playback_stream_selector.dart';
import 'package:shonenx/features/player/presentation/widgets/torrent_status_sheet.dart';
import 'package:shonenx/features/downloads/utils/download_url_helper.dart';
import 'package:shonenx/features/player/presentation/widgets/subtitle_translation_control_card.dart';
import 'package:shonenx/features/player/providers/aniskip_provider.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_prefs_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_provider.dart';
import 'package:shonenx/features/player/utils/player_orientation.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:file_picker/file_picker.dart';

enum _SubtitleAction { load, customize }

class BottomControls extends ConsumerStatefulWidget {
  final bool showControls;
  final Function onToggleLockControls;
  final VideoEngine engine;
  final PlayerState playerState;
  final PlayerController controller;
  final PlayerMode mode;
  final bool isFullScreen;
  final VoidCallback onToggleFullScreen;
  final VoidCallback onShowEpisodePanel;

  final Widget Function(Map<PlayerControl, AppActionItem>, Map<PlayerControl, Widget>, Widget)? customBuilder;

  const BottomControls({
    super.key,
    required this.showControls,
    required this.onToggleLockControls,
    required this.engine,
    required this.playerState,
    required this.controller,
    required this.mode,
    required this.isFullScreen,
    required this.onToggleFullScreen,
    required this.onShowEpisodePanel,
    this.customBuilder,
  });

  @override
  ConsumerState<BottomControls> createState() => _BottomControlsState();
}

class _BottomControlsState extends ConsumerState<BottomControls> {
  bool _isPortrait = false;

  void _toggleOrientation() {
    setState(() => _isPortrait = !_isPortrait);
    unawaited(
      _isPortrait
          ? PlayerOrientation.setPortrait()
          : PlayerOrientation.setLandscape(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(playerLayoutProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.engine.durationNotifier,
        widget.engine.audioTracksNotifier,
        widget.engine.activeAudioNotifier,
      ]),
      builder: (context, _) {
        final activeEpisode = widget.playerState.activeEpisode;
        final malId = widget.playerState.malId;
        final durationSec = widget.engine.durationNotifier.value.inSeconds;

        final aniskipArgs =
            (!widget.playerState.isLoading &&
                malId != null &&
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

        final actions = {
          ..._leftActions(
            audioTracks: audioTracks,
            activeAudioTrack: activeAudioTrack,
            actualAudioCount: actualAudioCount,
          ),
          ..._rightActions(isCompact: isCompact && widget.customBuilder == null),
        };
        List<AppActionItem> visible(List<PlayerControl> controls) => [
          for (final control in controls)
            if (!layout.hidden.contains(control) && actions.containsKey(control))
              actions[control]!,
        ];

        if (widget.customBuilder != null) {
          return widget.customBuilder!(actions, {
            PlayerControl.time: PlayerTimeDisplay(engine: widget.engine),
            PlayerControl.subDub: PlayerSubDubToggle(playerState: widget.playerState, controller: widget.controller),
            PlayerControl.skip: PlayerSkipActionArea(aniSkips: aniSkips, engine: widget.engine, controller: widget.controller, playerState: widget.playerState),
          }, ProgressBar(
            key: ValueKey((activeEpisode?.id, widget.playerState.activeQuality?.url)),
            aniSkips: aniSkips.value ?? [], engine: widget.engine,
            trackHeight: layout.seekHeight, layout: layout,
          ));
        }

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
                            Colors.black.withValues(alpha: 0.3 * layout.overlayStrength),
                            Colors.black.withValues(alpha: layout.overlayStrength),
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
                                child: _actionGroup(visible(layout.left)),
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
                        key: ValueKey((
                          activeEpisode?.id,
                          widget.playerState.activeQuality?.url,
                        )),
                        aniSkips: aniSkips.value ?? [],
                        trackHeight: layout.seekHeight,
                        engine: widget.engine,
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

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: _buildRightControls(visible(layout.right)),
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

  Map<PlayerControl, AppActionItem> _leftActions({
    required List<AudioTrack> audioTracks,
    required AudioTrack? activeAudioTrack,
    required int actualAudioCount,
  }) {
    final subCount = widget.playerState.subtitles.length - 1;
    final hasSub =
        widget.playerState.subtitles.isNotEmpty &&
        widget.playerState.activeSubtitle != null;

    return {
        PlayerControl.lock: AppActionItem(
          icon: Icons.lock_outline_rounded,
          tooltip: context.t.player.lockControls,
          onTap: () => widget.onToggleLockControls(),
        ),
        if (DownloadUrlHelper.isTorrent(
          DownloadUrlHelper.extractUrl(
            widget.playerState.activeStream?.url ?? '',
          ),
        ))
          PlayerControl.torrent: AppActionItem(
            icon: Icons.network_check_rounded,
            tooltip: context.t.player.torrentStatus,
            onTap: () => showTorrentStatusSheet(
              context,
              stats: widget.controller.torrentStats,
              streamTitle: widget.playerState.activeStream?.displayTitle,
              isLive: widget.playerState.error == null,
            ),
          ),
        if (widget.playerState.subtitles.isNotEmpty)
          PlayerControl.subtitles: AppActionItem(
            icon: hasSub
                ? Icons.subtitles_outlined
                : Icons.subtitles_off_outlined,
            tooltip: context.t.player.subtitleTrack,
            badge: subCount > 0 ? '$subCount' : null,
            onTap: () => _showSubtitleSelector(context),
            onLongPress: () => _showSubtitleSettings(context),
          ),
        if (actualAudioCount > 0)
          PlayerControl.audio: AppActionItem(
            icon: activeAudioTrack?.id == 'no'
                ? Icons.volume_off_outlined
                : Icons.audiotrack_outlined,
            tooltip: context.t.common.audio,
            badge: '$actualAudioCount',
            onTap: () {
              AppSheet.showSelector<AudioTrack>(
                context: context,
                title: context.t.common.audio,
                items: audioTracks,
                selectedValue: activeAudioTrack,
                itemLabel: (s) => s.label,
                onChanged: (v) => widget.controller.changeAudioTrack(v),
              );
            },
          ),
        if (widget.mode is PlayerModeOnline ||
            (widget.controller.offlineEpisodes?.isNotEmpty ?? false))
          PlayerControl.episodes: AppActionItem(
            icon: Icons.format_list_bulleted_rounded,
            tooltip: context.t.details.episodes,
            onTap: widget.onShowEpisodePanel,
          ),
    };
  }

  Map<PlayerControl, AppActionItem> _rightActions({required bool isCompact}) {
    final serverLabel = (() {
      if (widget.playerState.isUsingLocalFile) return 'Offline';
      final server = widget.playerState.activeServer;
      if (server == null) return 'Default';
      if (server.id.length <= 20) return server.id;
      final name = server.name;
      return name.length > 24 ? '${name.substring(0, 21)}...' : name;
    })();

    return {
      if (widget.playerState.availableLocalPath != null ||
          (!isCompact && widget.playerState.servers.length > 1))
        PlayerControl.server: AppActionItem(
          icon: Icons.dns_outlined,
          label: serverLabel,
          tooltip: context.t.player.server,
          onTap: () => _showServerSelector(context),
        ),
      if (widget.playerState.streams.length > 1 && !isCompact)
        PlayerControl.streams: AppActionItem(
          icon: Icons.hd_outlined,
          label: trimText(
            widget.playerState.activeStream?.displayTitle ?? 'Auto',
            maxLength: 24,
          ),
          tooltip: widget.playerState.activeStream?.displayTitle ??
              context.t.player.streamQuality,
          onTap: () => showPlaybackStreamSelector(
            context,
            widget.playerState,
            widget.controller,
          ),
        ),
      if (Platform.isAndroid || Platform.isIOS)
        PlayerControl.orientation: AppActionItem(
          icon: _isPortrait
              ? Icons.screen_lock_landscape_outlined
              : Icons.screen_lock_portrait_outlined,
          tooltip: context.t.player.toggleOrientation,
          onTap: _toggleOrientation,
        ),
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
        PlayerControl.fullscreen: AppActionItem(
          icon: widget.isFullScreen
              ? Icons.fullscreen_exit_rounded
              : Icons.fullscreen_rounded,
          tooltip: widget.isFullScreen ? 'Exit fullscreen' : 'Fullscreen',
          onTap: widget.onToggleFullScreen,
        ),
    };
  }

  Widget _actionGroup(List<AppActionItem> items) => AppActionButtonGroup(
    outlined: true,
    height: 36,
    foregroundColor: Colors.white,
    borderColor: Colors.white30,
    items: items,
  );

  Widget _buildRightControls(List<AppActionItem> items) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerSubDubToggle(
          playerState: widget.playerState,
          controller: widget.controller,
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(width: 8),
          _actionGroup(items),
        ],
      ],
    );
  }

  void _showSubtitleSettings(BuildContext context) {
    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      maxWidth: double.infinity,
      builder: (_) => const SubtitleSettingsSheet(),
    );
  }

  Future<void> _showSubtitleSelector(BuildContext context) async {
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

    final action = await AppSheet.show<_SubtitleAction>(
      context: context,
      title: context.t.player.subtitleTrack,
      actions: [
        Builder(
          builder: (sheetContext) => AppActionButtonGroup(
            height: 36,
            variant: AppActionGroupVariant.surface,
            items: [
              AppActionItem(
                tooltip: context.t.player.loadLocalSubtitle,
                icon: Icons.folder_open_rounded,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_SubtitleAction.load),
              ),
              AppActionItem(
                tooltip: context.t.player.customizeSubtitles,
                icon: Icons.tune_rounded,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_SubtitleAction.customize),
              ),
            ],
          ),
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
                      subtitle: _formatSubtitleOrigin(entry.value.first),
                    ),
              ],
            ),
            for (final entry in groups.entries)
              if (entry.value.length > 1) ...[
                const SizedBox(height: 8),
                AppExpandable(
                  initiallyExpanded: entry.value.any((sub) => activeSub == sub),
                  titleWidget: Text(
                    entry.key,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: entry.value.any((sub) => activeSub == sub)
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  wrapChildrenInGroup: false,
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 10, 8),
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
              ],
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) return;
    switch (action) {
      case _SubtitleAction.load:
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
        );
        final file = result?.files.single;
        final path = file?.path;
        if (mounted && file != null && path != null) {
          widget.controller.loadLocalSubtitle(path, file.name);
        }
      case _SubtitleAction.customize:
        _showSubtitleSettings(context);
    }
  }

  String _formatSubtitleOrigin(SubtitleTrack sub) {
    final origin = sub.url.startsWith('internal:') ? 'Embedded' : 'Online';
    final label = sub.label?.trim();
    if (label == null ||
        label.isEmpty ||
        label.toLowerCase() == 'auto' ||
        label.toLowerCase() == 'default') {
      return origin;
    }
    return '$origin · $label';
  }

  String _resolveSubtitleItemTitle(
    SubtitleTrack sub,
    int index,
    List<SubtitleTrack> group,
  ) {
    final origin = sub.url.startsWith('internal:') ? 'Embedded' : 'Online';
    final label = sub.label?.trim();
    if (label != null &&
        label.isNotEmpty &&
        label.toLowerCase() != 'auto' &&
        label.toLowerCase() != 'default') {
      final duplicateCount = group
          .where((s) => s.label?.trim() == label)
          .length;
      if (duplicateCount > 1) {
        return '$origin · $label (${index + 1})';
      }
      return '$origin · $label';
    }
    return '$origin · Track ${index + 1}';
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

    AppSheet.show(
      context: context,
      title: context.t.player.playbackSourceServers,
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
}
