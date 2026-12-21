import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/discovery/presentation/widgets/continue/continue_media_mixin.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/continue_history_resolver.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/source_engine/source_registry.dart';

import 'continue_card_layout.dart';

class ContinueWatchingItem extends ConsumerStatefulWidget {
  final HistoryEntry entry;
  final double progress;
  final ContinueWatchingStyle style;

  const ContinueWatchingItem({
    super.key,
    required this.entry,
    required this.progress,
    required this.style,
  });

  @override
  ConsumerState<ContinueWatchingItem> createState() =>
      _ContinueWatchingItemState();
}

class _ContinueWatchingItemState extends ConsumerState<ContinueWatchingItem>
    with ContinueMediaMixin {
  Future<void> _resumeEpisode() async {
    await handleResumeMedia(
      resolveAndPlay: () async {
        final mode = await ref
            .read(continueHistoryResolverProvider)
            .resolve(widget.entry);
        if (!mounted) return;
        if (mode is PlayerModeOffline) {
          context.pushPlayer(mode);
          return;
        }
        context.pushDetails(
          mediaType: mode.media.type,
          media: mode.media,
          initialTabIndex: 1,
          autoPlayMode: mode,
        );
      },
      mediaType: MediaType.ANIME,
      mediaTitle: widget.entry.mediaTitle,
      availableSourcesProvider: availableVideoSourcesProvider,
    );
  }

  void _showContextMenu(Offset position) {
    showItemContextMenu(
      position: position,
      mediaType: MediaType.ANIME,
      mediaTitle: widget.entry.mediaTitle,
      onViewDetails: () {
        context.pushDetails(
          mediaType: MediaType.ANIME,
          media: UnifiedMedia(
            id: widget.entry.mediaId,
            title: MediaTitle(english: widget.entry.mediaTitle),
            type: MediaType.ANIME,
            cover: widget.entry.cover,
            banner: widget.entry.banner,
          ),
        );
      },
      onRemoveHistory: () =>
          ref.read(historyRepositoryProvider).deleteEntry(widget.entry.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppFocusHover(
      onTap: () {
        _resumeEpisode();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      onSecondaryTapDown: (details) => _showContextMenu(details.globalPosition),
      onLongPressStart: (details) => _showContextMenu(details.globalPosition),
      builder: (context, isFocused, isHovered) {
        return _buildStyledContent(widget.style, theme, isFocused || isHovered);
      },
    );
  }

  Widget _buildStyledContent(
    ContinueWatchingStyle style,
    ThemeData theme,
    bool isActive,
  ) {
    final epNum = widget.entry.itemNumber;
    final cleanNum = epNum.toString().contains('.0') ? epNum.toInt() : epNum;
    final epTitle = widget.entry.itemTitle?.trim();
    final subtitleText = (epTitle != null && epTitle.isNotEmpty)
        ? epTitle
        : 'Episode $cleanNum';

    final isWideMode = ref.watch(
      uiPrefsProvider.select((s) => s.isContinueWatchingWide(style.name)),
    );
    final scale = ref.watch(themePrefsProvider.select((s) => s.uiScaleFactor));
    final baseLayout = style.getBaseLayout(
      isContinueWatching: true,
      isWideMode: isWideMode,
    );
    final layout = style.getScaledLayout(
      scale,
      isContinueWatching: true,
      isWideMode: isWideMode,
    );

    final card = ContinueCardLayout(
      variant: style.name,
      width: baseLayout.width,
      height: baseLayout.height,
      isActive: isActive,
      isLoading: isLoading,
      isWideMode: isWideMode,
      title: widget.entry.mediaTitle,
      subtitle: subtitleText,
      progress: widget.progress,
      progressText: formatTimeRemaining(
        widget.entry.total.toInt() - widget.entry.progress.toInt(),
      ),
      badgeText: widget.entry.season != null
          ? 'S${widget.entry.season} · EP $cleanNum'
          : 'EP $cleanNum',
      imageUrl: widget.entry.thumbnailUrl?.trim().isNotEmpty == true
          ? widget.entry.thumbnailUrl
          : widget.entry.banner ?? widget.entry.cover,
      fallbackIcon: Icons.play_circle_outline_rounded,
      badgeType: 'WATCHING',
    );

    final currentTextScale = MediaQuery.of(context).textScaler.scale(1.0);
    final scaleFactor = layout.width / baseLayout.width;
    final normalizedCard = MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(currentTextScale / scaleFactor)),
      child: card,
    );

    return SizedBox(
      width: layout.width,
      height: layout.height,
      child: RepaintBoundary(
        child: AnimatedScale(
          scale: isActive ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: baseLayout.width,
              height: baseLayout.height,
              child: normalizedCard,
            ),
          ),
        ),
      ),
    );
  }
}

