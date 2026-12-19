import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/features/discovery/presentation/widgets/continue/continue_media_mixin.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/continue_history_resolver.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'continue_card_layout.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';

class ContinueReadingItem extends ConsumerStatefulWidget {
  final HistoryEntry entry;
  final double progress;
  final ContinueReadingStyle style;

  const ContinueReadingItem({
    super.key,
    required this.entry,
    required this.progress,
    required this.style,
  });

  @override
  ConsumerState<ContinueReadingItem> createState() =>
      _ContinueReadingItemState();
}

class _ContinueReadingItemState extends ConsumerState<ContinueReadingItem>
    with ContinueMediaMixin {
  Future<void> _resumeReading() async {
    await handleResumeMedia(
      resolveAndPlay: () async {
        final mode = await ref
            .read(continueHistoryResolverProvider)
            .resolve(widget.entry);
        if (!mounted) return;
        if (mode is ReaderModeOffline) {
          context.pushReader(mode);
          return;
        }
        context.pushDetails(
          mediaType: mode.media.type,
          media: mode.media,
          initialTabIndex: 1,
          autoPlayMode: mode,
        );
      },
      mediaType: MediaType.MANGA,
      mediaTitle: widget.entry.mediaTitle,
      availableSourcesProvider: availableMangaSourcesProvider,
    );
  }

  void _showContextMenu(Offset position) {
    showItemContextMenu(
      position: position,
      mediaType: MediaType.MANGA,
      mediaTitle: widget.entry.mediaTitle,
      onViewDetails: () {
        context.pushDetails(
          mediaType: MediaType.MANGA,
          media: UnifiedMedia(
            id: widget.entry.mediaId,
            title: MediaTitle(english: widget.entry.mediaTitle),
            type: MediaType.MANGA,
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
        _resumeReading();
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
    ContinueReadingStyle style,
    ThemeData theme,
    bool isActive,
  ) {
    final epNum = widget.entry.itemNumber;
    final cleanNum = epNum.toString().contains('.0') ? epNum.toInt() : epNum;
    final epTitle = widget.entry.itemTitle?.trim();
    final subtitleText = (epTitle != null && epTitle.isNotEmpty)
        ? epTitle
        : 'Chapter $cleanNum';

    final isWideMode = ref.watch(
      uiPrefsProvider.select((s) => s.isContinueReadingWide(style.name)),
    );
    final scale = ref.watch(themePrefsProvider.select((s) => s.uiScaleFactor));
    final baseLayout = style.getBaseLayout(
      isContinueReading: true,
      isWideMode: isWideMode,
    );
    final layout = style.getScaledLayout(
      scale,
      isContinueReading: true,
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
      progressText: '${(widget.progress * 100).toInt()}% read',
      badgeText: 'CH $cleanNum',
      imageUrl: widget.entry.banner ?? widget.entry.cover,
      fallbackIcon: Icons.menu_book_rounded,
      badgeType: 'READING',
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
          scale: isActive ? 1.04 : 1.0,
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
