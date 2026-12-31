import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_surface.dart';
import 'package:shonenx/features/player/presentation/widgets/progress_bar.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

class PlayerLayoutEditorPreview extends StatelessWidget {
  const PlayerLayoutEditorPreview({
    super.key,
    required this.layout,
    required this.selected,
    this.onSelect,
    this.onSelectAt,
    required this.onMove,
  });

  final PlayerLayout layout;
  final PlayerControl? selected;
  final ValueChanged<PlayerControl>? onSelect;
  final void Function(PlayerControl control, Offset globalPosition)? onSelectAt;
  final PlayerControlMove onMove;

  static const specialControls = {
    PlayerControl.title,
    PlayerControl.time,
    PlayerControl.subDub,
    PlayerControl.skip,
  };

  static IconData iconFor(PlayerControl c) => switch (c) {
    PlayerControl.previous => Icons.skip_previous_rounded,
    PlayerControl.playPause => Icons.play_arrow_rounded,
    PlayerControl.next => Icons.skip_next_rounded,
    PlayerControl.rewind => Icons.replay_10_rounded,
    PlayerControl.forward => Icons.forward_10_rounded,
    PlayerControl.lock => Icons.lock_outline_rounded,
    PlayerControl.torrent => Icons.network_check_rounded,
    PlayerControl.subtitles => Icons.subtitles_outlined,
    PlayerControl.audio => Icons.audiotrack_outlined,
    PlayerControl.episodes => Icons.format_list_bulleted_rounded,
    PlayerControl.server => Icons.dns_outlined,
    PlayerControl.streams || PlayerControl.quality => Icons.hd_outlined,
    PlayerControl.orientation => Icons.screen_lock_landscape_outlined,
    PlayerControl.fullscreen => Icons.fullscreen_rounded,
    PlayerControl.back => Icons.arrow_back_ios_new_outlined,
    PlayerControl.comments => Icons.comment_outlined,
    PlayerControl.fit => Icons.fit_screen_rounded,
    PlayerControl.screenshot => Icons.camera_alt_outlined,
    PlayerControl.pip => Icons.picture_in_picture_alt_rounded,
    PlayerControl.settings => Icons.settings_outlined,
    _ => Icons.more_horiz,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff334768), Color(0xff675271), Color(0xff223749)],
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final surface = Material(
                type: MaterialType.transparency,
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: PlayerLayoutSurface(
                    layout: layout,
                    selected: selected,
                    onSelect: onSelect,
                    onSelectAt: onSelectAt,
                    onMove: onMove,
                    actions: {
                      for (final c in PlayerControl.values)
                        if (!specialControls.contains(c))
                          c: AppActionItem(
                            icon: iconFor(c),
                            label: switch (c) {
                              PlayerControl.quality => '1080p',
                              PlayerControl.server => 'Default',
                              PlayerControl.streams => 'Auto',
                              _ => null,
                            },
                            onTap: () {},
                          ),
                    },
                    specials: {
                      PlayerControl.title: const SizedBox(
                        width: 180,
                        child: PlayerTitle(
                          title: 'Sample title',
                          subtitle: 'Episode 12',
                        ),
                      ),
                      PlayerControl.time: const PlayerTimeText(
                        position: Duration(minutes: 8, seconds: 42),
                        duration: Duration(minutes: 23, seconds: 14),
                      ),
                      PlayerControl.subDub: PlayerActionButton(
                        displayText: 'SUB',
                        onTap: () {},
                        isHighlighted: true,
                        highlightedAccentColor: colors.secondary,
                        highlightedBackgroundColor:
                            colors.secondary.withValues(alpha: 0.1),
                      ),
                      PlayerControl.skip: PlayerQuickSkipButton(
                        skipDuration: 10,
                        onTap: () {},
                      ),
                    },
                    timeline: IgnorePointer(
                      child: PlayerTimeline(
                        value: 0.38,
                        buffer: 0.6,
                        max: 1,
                        trackHeight: layout.seekHeight,
                        layout: layout,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              );

              // Render 1:1 on normal/desktop widths so sizes match real playback.
              // Only scale down on narrow phone portrait previews.
              if (constraints.maxWidth >= 720) return surface;
              return FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 720,
                  height: 405,
                  child: surface,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
