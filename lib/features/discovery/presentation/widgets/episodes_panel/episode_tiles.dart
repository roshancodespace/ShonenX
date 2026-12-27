import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/core/utils/image_headers.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/cached_blurred_image.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

enum EpisodeImageFadeDirection {
  horizontal,
  vertical,
  left,
  right,
  top,
  bottom,
}

abstract class BaseEpisodeTile extends StatelessWidget {
  final UnifiedEpisode episode;
  final MediaType mediaType;
  final bool isCurrent;
  final bool isWatched;
  final bool isDownloaded;
  final bool isFiller;
  final VoidCallback onTap;
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onLongPress;
  final List<AppActionItem> actionItems;
  final List<Widget> actions;
  final String? fallbackThumbnailUrl;
  final EpisodeImageFadeDirection imageFadeDirection;
  final List<double>? imageFadeStops;
  final double imageOpacity;
  final double imageBlurSigma;
  final double? progress;
  final String? durationText;
  final Color? fillerColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool enableHaptics;
  final bool showThumbnail;
  final double actionGroupHeight;
  final AppActionGroupVariant? actionGroupVariant;

  const BaseEpisodeTile({
    super.key,
    required this.episode,
    this.mediaType = MediaType.ANIME,
    required this.isCurrent,
    required this.isWatched,
    this.isDownloaded = false,
    this.isFiller = false,
    required this.onTap,
    this.onSecondaryTap,
    this.onLongPress,
    this.actionItems = const [],
    this.actions = const [],
    this.fallbackThumbnailUrl,
    this.imageFadeDirection = EpisodeImageFadeDirection.left,
    this.imageFadeStops,
    this.imageOpacity = 0.3,
    this.imageBlurSigma = 0,
    this.progress,
    this.durationText,
    this.fillerColor,
    this.borderRadius,
    this.padding,
    this.enableHaptics = false,
    this.showThumbnail = true,
    this.actionGroupHeight = 32,
    this.actionGroupVariant,
  });

  String? get resolvedThumbnailUrl {
    if (!showThumbnail) return null;
    final epThumb = episode.thumbnailUrl;
    if (epThumb != null && epThumb.isNotEmpty) return epThumb;
    final fb = fallbackThumbnailUrl;
    if (fb != null && fb.isNotEmpty) return fb;
    return null;
  }

  String? get imageUrl => resolvedThumbnailUrl?.split('#').first;

  Map<String, String> get imageHeaders => resolvedThumbnailUrl != null
      ? decodeUrlHeaders(resolvedThumbnailUrl!)
      : const {};

  String? get displayDate =>
      formatDateString(episode.uploadDate ?? episode.airDate);

  bool get hasActions => actionItems.isNotEmpty || actions.isNotEmpty;

  double? get clampedProgress => progress?.clamp(0.0, 1.0);

  bool get _isAnime => mediaType.usesAnimeSources;

  String get _unitUpper => _isAnime ? 'EPISODE' : 'CHAPTER';

  String get _unitTitle => _isAnime ? 'Episode' : 'Chapter';

  String get _unitShort => _isAnime ? 'Ep' : 'Ch';

  String get _completedLabel => _isAnime ? 'WATCHED' : 'READ';

  String get _formattedNum => formatEpisodeNumber(episode.number) ?? '';

  String get _resolvedTitle {
    final raw = episode.title?.trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return '$_unitTitle $_formattedNum';
  }

  Color _fillerAccent(ColorScheme cs) => fillerColor ?? Colors.amber.shade700;

  void triggerMenuAction() {
    for (final item in actionItems.reversed) {
      if (item.enabled && item.onTap != null) {
        item.onTap!();
        return;
      }
    }
    for (final action in actions.reversed) {
      if (action is AppIconButton && action.onPressed != null) {
        action.onPressed!();
        return;
      }
      if (action is IconButton && action.onPressed != null) {
        action.onPressed!();
        return;
      }
    }
  }

  Widget buildImage({
    BoxFit fit = BoxFit.cover,
    Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
  }) {
    final url = resolvedThumbnailUrl;
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    return SmartImage(
      imageUrl: url,
      fit: fit,
      errorWidget: errorBuilder != null
          ? (context, url, error) => errorBuilder(context, error, null)
          : null,
    );
  }

  (Alignment, Alignment) _fadeAlignments() {
    return switch (imageFadeDirection) {
      EpisodeImageFadeDirection.horizontal || EpisodeImageFadeDirection.left =>
        (Alignment.centerLeft, Alignment.centerRight),
      EpisodeImageFadeDirection.right => (
        Alignment.centerRight,
        Alignment.centerLeft,
      ),
      EpisodeImageFadeDirection.vertical || EpisodeImageFadeDirection.top => (
        Alignment.topCenter,
        Alignment.bottomCenter,
      ),
      EpisodeImageFadeDirection.bottom => (
        Alignment.bottomCenter,
        Alignment.topCenter,
      ),
    };
  }

  Color getDimColor(ThemeData theme) =>
      theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5);

  Color getLabelColor(ThemeData theme) =>
      isWatched ? getDimColor(theme) : theme.colorScheme.primary;

  Color getTitleColor(ThemeData theme) =>
      isWatched ? getDimColor(theme) : theme.colorScheme.onSurface;

  double getResolvedOpacity() {
    if (isCurrent) return imageOpacity * 0.65;
    if (isWatched) return imageOpacity * 0.5;
    return imageOpacity;
  }

  Widget buildFadedImage(ThemeData theme) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    final (begin, end) = _fadeAlignments();
    final surface = theme.colorScheme.surface;
    final veil = (1.0 - getResolvedOpacity().clamp(0.0, 1.0)).clamp(0.0, 1.0);

    final Widget img = imageBlurSigma > 0.01
        ? CachedBlurredImage(
            imageUrl: resolvedThumbnailUrl,
            sigma: imageBlurSigma,
            cacheWidth: 160,
            fit: BoxFit.cover,
            fallback: const SizedBox.shrink(),
          )
        : buildImage(fit: BoxFit.cover);

    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            img,
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: begin,
                  end: end,
                  stops: imageFadeStops ?? const [0.0, 0.45, 1.0],
                  colors: [
                    surface,
                    surface.withValues(alpha: (veil + 0.25).clamp(0.0, 1.0)),
                    surface.withValues(alpha: veil),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, {bool overlay = false}) {
    if (!hasActions) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (actionItems.isNotEmpty)
          AppActionButtonGroup(
            items: actionItems,
            outlined: false,
            variant: actionGroupVariant ?? AppActionGroupVariant.surface,
            height: actionGroupHeight,
            iconSize: overlay ? 15 : 17,
            backgroundColor: overlay
                ? Colors.black.withValues(alpha: 0.62)
                : cs.surfaceContainerHighest.withValues(alpha: 0.72),
            foregroundColor: overlay ? Colors.white : cs.onSurfaceVariant,
            enableHaptics: enableHaptics,
            itemPadding: EdgeInsets.symmetric(horizontal: overlay ? 8 : 9),
          ),
        if (actionItems.isNotEmpty && actions.isNotEmpty)
          const SizedBox(width: 4),
        if (actions.isNotEmpty)
          overlay
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: IconTheme(
                      data: const IconThemeData(color: Colors.white, size: 17),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions,
                      ),
                    ),
                  ),
                )
              : IconTheme(
                  data: IconThemeData(color: cs.onSurfaceVariant, size: 19),
                  child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                ),
      ],
    );
  }

  BorderRadius _radiusOf(
    BuildContext context, {
    required bool pressed,
    double? fallback,
  }) {
    if (borderRadius != null) return borderRadius!;
    if (AppCardScope.maybeOf(context) != null) {
      return AppCardScope.radiusOf(
        context,
        pressed: pressed,
        selected: isCurrent,
      );
    }
    final base = fallback ?? GlobalUI.uiRoundness;
    if (base == 0) return BorderRadius.zero;
    return BorderRadius.circular(
      pressed ? (base * 0.68).clamp(8.0, 16.0) : base,
    );
  }
}

class _TileSurface extends StatefulWidget {
  final Widget child;
  final Color color;
  final BoxBorder? border;
  final BorderRadius Function(bool pressed) radiusOf;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final bool enableHaptics;
  final bool scaleOnPress;
  final bool selected;
  final String semanticLabel;

  const _TileSurface({
    required this.child,
    required this.color,
    this.border,
    required this.radiusOf,
    required this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    required this.enableHaptics,
    this.scaleOnPress = false,
    required this.selected,
    required this.semanticLabel,
  });

  @override
  State<_TileSurface> createState() => _TileSurfaceState();
}

class _TileSurfaceState extends State<_TileSurface> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve _springCurve = Cubic(0.34, 1.2, 0.3, 1.0);

  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = widget.radiusOf(_pressed);
    final overlay = _pressed ? 0.10 : (_hovered ? 0.05 : 0.0);
    final fill = overlay == 0.0
        ? widget.color
        : (widget.color == Colors.transparent
              ? cs.onSurface.withValues(alpha: overlay)
              : Color.alphaBlend(
                  cs.onSurface.withValues(alpha: overlay),
                  widget.color,
                ));

    Widget body = AnimatedContainer(
      duration: const Duration(milliseconds: 190),
      curve: _morphCurve,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: _focused
            ? Border.all(color: cs.primary, width: 2)
            : widget.border,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            if (widget.enableHaptics) HapticFeedback.selectionClick();
            widget.onTap();
          },
          onLongPress: widget.onLongPress,
          onSecondaryTap: widget.onSecondaryTap,
          borderRadius: radius,
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          onHighlightChanged: (v) {
            if (_pressed != v) setState(() => _pressed = v);
          },
          onHover: (v) {
            if (_hovered != v) setState(() => _hovered = v);
          },
          onFocusChange: (v) {
            if (_focused != v) setState(() => _focused = v);
          },
          child: widget.child,
        ),
      ),
    );

    if (widget.scaleOnPress) {
      body = AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: _springCurve,
        child: body,
      );
    }

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: body,
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _Pill({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: fg,
            height: 1,
            letterSpacing: 0.45,
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final ColorScheme cs;
  final double height;
  final bool overlay;

  const _ProgressBar({
    required this.progress,
    required this.cs,
    this.height = 3,
    this.overlay = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: LinearProgressIndicator(
          value: progress,
          backgroundColor: overlay
              ? Colors.white.withValues(alpha: 0.25)
              : cs.surfaceContainerHighest,
          valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String? date;
  final String? duration;
  final String? scanlator;
  final String? description;
  final Color color;
  final bool showDateIcon;

  const _MetaRow({
    this.date,
    this.duration,
    this.scanlator,
    this.description,
    required this.color,
    this.showDateIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[];
    final textStyle = TextStyle(
      color: color,
      fontSize: 10.5,
      fontWeight: FontWeight.w500,
    );

    void addDot() {
      if (parts.isNotEmpty) {
        parts.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text('•', style: TextStyle(color: color, fontSize: 10)),
          ),
        );
      }
    }

    if (date != null && date!.isNotEmpty) {
      if (showDateIcon) {
        parts.add(Icon(Icons.schedule_rounded, size: 11, color: color));
        parts.add(const SizedBox(width: 4));
      }
      parts.add(Text(date!, style: textStyle));
    }
    if (duration != null && duration!.isNotEmpty) {
      addDot();
      parts.add(Text(duration!, style: textStyle));
    }
    if (scanlator != null && scanlator!.isNotEmpty) {
      addDot();
      parts.add(
        Flexible(
          child: Text(
            scanlator!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      );
    }
    if (parts.isEmpty && description != null && description!.isNotEmpty) {
      parts.add(
        Flexible(
          child: Text(
            description!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      );
    }

    if (parts.isEmpty) return const SizedBox.shrink();
    return Row(children: parts);
  }
}

class _ThumbnailFrame extends StatelessWidget {
  final String? url;
  final MediaType mediaType;
  final bool isWatched;
  final ColorScheme cs;
  final Widget Function() imageBuilder;

  const _ThumbnailFrame({
    required this.url,
    required this.mediaType,
    required this.isWatched,
    required this.cs,
    required this.imageBuilder,
  });

  Widget _placeholder() {
    return ColoredBox(
      color: cs.surfaceContainerHigh,
      child: Center(
        child: Icon(
          mediaType.usesAnimeSources
              ? Icons.movie_outlined
              : Icons.menu_book_rounded,
          color: cs.onSurfaceVariant.withValues(alpha: 0.42),
          size: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url != null && url!.isNotEmpty) imageBuilder() else _placeholder(),
        if (isWatched) ColoredBox(color: Colors.black.withValues(alpha: 0.42)),
      ],
    );
  }
}

class EpisodeClassicTile extends BaseEpisodeTile {
  const EpisodeClassicTile({
    super.key,
    required super.episode,
    super.mediaType = MediaType.ANIME,
    required super.isCurrent,
    required super.isWatched,
    super.isDownloaded = false,
    required super.onTap,
    super.onSecondaryTap,
    super.onLongPress,
    super.isFiller = false,
    super.imageFadeDirection = EpisodeImageFadeDirection.left,
    super.imageFadeStops,
    super.imageOpacity = 0.3,
    super.imageBlurSigma = 0,
    super.actionItems = const [],
    super.actions = const [],
    super.fallbackThumbnailUrl,
    super.progress,
    super.durationText,
    super.fillerColor,
    super.borderRadius,
    super.padding,
    super.enableHaptics = false,
    super.showThumbnail = true,
    super.actionGroupHeight = 32,
    super.actionGroupVariant,
  });

  @override
  String? get resolvedThumbnailUrl {
    if (!showThumbnail) return null;
    final thumb = episode.thumbnailUrl;
    return (thumb != null && thumb.isNotEmpty) ? thumb : null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final filler = _fillerAccent(cs);
    final dimColor = getDimColor(theme);
    final labelColor = getLabelColor(theme);
    final titleColor = getTitleColor(theme);
    final progressVal = clampedProgress;
    final lineColor = isWatched
        ? dimColor.withValues(alpha: 0.5)
        : cs.primary.withValues(alpha: 0.25);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress ?? triggerMenuAction,
        onSecondaryTap: onSecondaryTap ?? triggerMenuAction,
        child: Container(
          decoration: BoxDecoration(
            color: isCurrent
                ? cs.primaryContainer.withValues(alpha: 0.22)
                : null,
          ),
          child: Stack(
            children: [
              buildFadedImage(theme),
              Padding(
                padding:
                    padding ??
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 2, height: 14, color: lineColor),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Icon(
                            isWatched
                                ? Icons.check_circle_rounded
                                : Icons.play_circle_fill_rounded,
                            size: 28,
                            color: isWatched
                                ? dimColor
                                : isFiller
                                ? filler
                                : cs.primary,
                          ),
                        ),
                        Container(width: 2, height: 14, color: lineColor),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '$_unitUpper $_formattedNum',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: isFiller ? filler : labelColor,
                                  height: 1,
                                ),
                              ),
                              if (isFiller) ...[
                                const SizedBox(width: 6),
                                _Pill(
                                  label: 'FILLER',
                                  bg: filler.withValues(alpha: 0.18),
                                  fg: filler,
                                ),
                              ],
                              if (isDownloaded) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.download_done_rounded,
                                  size: 14,
                                  color: cs.primary,
                                ),
                              ],
                              if (isCurrent) ...[
                                const SizedBox(width: 6),
                                _Pill(
                                  label: isWatched
                                      ? _completedLabel
                                      : 'IN PROGRESS',
                                  bg: isWatched
                                      ? cs.secondaryContainer
                                      : cs.primaryContainer,
                                  fg: isWatched
                                      ? cs.onSecondaryContainer
                                      : cs.onPrimaryContainer,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _resolvedTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: isCurrent
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: titleColor,
                              height: 1.15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if ((displayDate != null &&
                                  displayDate!.isNotEmpty) ||
                              (durationText != null &&
                                  durationText!.isNotEmpty) ||
                              (episode.scanlator != null &&
                                  episode.scanlator!.isNotEmpty)) ...[
                            const SizedBox(height: 3),
                            _MetaRow(
                              date: displayDate,
                              duration: durationText,
                              scanlator: episode.scanlator,
                              color: dimColor,
                            ),
                          ],
                          if (progressVal != null && progressVal > 0) ...[
                            const SizedBox(height: 6),
                            _ProgressBar(progress: progressVal, cs: cs),
                          ],
                        ],
                      ),
                    ),
                    if (hasActions) ...[
                      const SizedBox(width: 8),
                      _buildActions(context),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EpisodeGridTile extends BaseEpisodeTile {
  const EpisodeGridTile({
    super.key,
    required super.episode,
    super.mediaType = MediaType.ANIME,
    required super.isCurrent,
    required super.isWatched,
    super.isDownloaded = false,
    required super.onTap,
    super.onSecondaryTap,
    super.onLongPress,
    super.isFiller = false,
    super.actionItems = const [],
    super.actions = const [],
    super.fallbackThumbnailUrl,
    super.imageFadeDirection = EpisodeImageFadeDirection.left,
    super.imageFadeStops,
    super.imageOpacity = 0.3,
    super.imageBlurSigma = 0,
    super.progress,
    super.durationText,
    super.fillerColor,
    super.borderRadius,
    super.padding,
    super.enableHaptics = false,
    super.showThumbnail = true,
    super.actionGroupHeight = 28,
    super.actionGroupVariant,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filler = _fillerAccent(cs);
    final rawTitle = episode.title?.trim();
    final hasTitle = rawTitle != null && rawTitle.isNotEmpty;
    final date = displayDate;
    final progressVal = clampedProgress;

    return _TileSurface(
      color: cs.surfaceContainerLow,
      selected: isCurrent,
      enableHaptics: enableHaptics,
      scaleOnPress: true,
      semanticLabel:
          '$_unitTitle $_formattedNum${hasTitle ? ', $rawTitle' : ''}',
      border: isCurrent
          ? Border.all(color: cs.primary, width: 2)
          : Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
      radiusOf: (pressed) => _radiusOf(context, pressed: pressed),
      onTap: onTap,
      onLongPress: onLongPress ?? triggerMenuAction,
      onSecondaryTap: onSecondaryTap ?? triggerMenuAction,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 130;
          return Stack(
            fit: StackFit.expand,
            children: [
              _ThumbnailFrame(
                url: imageUrl,
                mediaType: mediaType,
                isWatched: isWatched,
                cs: cs,
                imageBuilder: () => buildImage(fit: BoxFit.cover),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      stops: const [0.0, 0.58, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.92),
                        Colors.black.withValues(alpha: 0.45),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Padding(
                    padding:
                        padding ??
                        EdgeInsets.fromLTRB(
                          compact ? 8 : 10,
                          20,
                          compact ? 8 : 10,
                          compact ? 7 : 9,
                        ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                _formattedNum,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isFiller
                                      ? Colors.amber.shade300
                                      : isCurrent
                                      ? cs.primaryContainer
                                      : Colors.white,
                                  fontSize: compact ? 18 : 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            if (durationText != null &&
                                durationText!.isNotEmpty)
                              Text(
                                durationText!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        if (hasTitle) ...[
                          const SizedBox(height: 2),
                          Text(
                            rawTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                        ],
                        if (date != null && date.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            date,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (progressVal != null && progressVal > 0) ...[
                          const SizedBox(height: 5),
                          _ProgressBar(
                            progress: progressVal,
                            cs: cs,
                            overlay: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (isFiller)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ColoredBox(
                    color: filler,
                    child: const SizedBox(height: 3),
                  ),
                ),
              Positioned(
                top: 7,
                left: 7,
                right: 7,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isCurrent)
                      _Pill(
                        label: isWatched ? _completedLabel : 'PLAYING',
                        bg: isWatched ? cs.secondaryContainer : cs.primary,
                        fg: isWatched ? cs.onSecondaryContainer : cs.onPrimary,
                      )
                    else if (isWatched)
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isDownloaded)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.download_done_rounded,
                              size: 13,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        if (isDownloaded && hasActions)
                          const SizedBox(width: 4),
                        if (hasActions) _buildActions(context, overlay: true),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class EpisodeBoxTile extends BaseEpisodeTile {
  const EpisodeBoxTile({
    super.key,
    required super.episode,
    super.mediaType = MediaType.ANIME,
    required super.isCurrent,
    required super.isWatched,
    super.isDownloaded = false,
    required super.onTap,
    super.onSecondaryTap,
    super.onLongPress,
    super.isFiller = false,
    super.actionItems = const [],
    super.actions = const [],
    super.fallbackThumbnailUrl,
    super.imageFadeDirection = EpisodeImageFadeDirection.left,
    super.imageFadeStops,
    super.imageOpacity = 0.3,
    super.imageBlurSigma = 0,
    super.progress,
    super.durationText,
    super.fillerColor,
    super.borderRadius,
    super.padding,
    super.enableHaptics = false,
    super.showThumbnail = true,
    super.actionGroupHeight = 28,
    super.actionGroupVariant,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final filler = _fillerAccent(cs);
    final date = displayDate;
    final progressVal = clampedProgress;

    final bgColor = isCurrent
        ? cs.primary
        : isWatched
        ? cs.surfaceContainerHighest.withValues(alpha: 0.65)
        : isFiller
        ? filler.withValues(alpha: 0.12)
        : cs.surfaceContainerLow;

    final fgColor = isCurrent
        ? cs.onPrimary
        : isWatched
        ? cs.onSurfaceVariant.withValues(alpha: 0.52)
        : cs.onSurface;

    return _TileSurface(
      color: bgColor,
      selected: isCurrent,
      enableHaptics: enableHaptics,
      scaleOnPress: true,
      semanticLabel: '$_unitTitle $_formattedNum',
      border: isCurrent
          ? null
          : isFiller
          ? Border.all(color: filler.withValues(alpha: 0.65), width: 1.25)
          : Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
      radiusOf: (pressed) => _radiusOf(context, pressed: pressed),
      onTap: onTap,
      onLongPress: onLongPress ?? triggerMenuAction,
      onSecondaryTap: onSecondaryTap ?? triggerMenuAction,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formattedNum,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: fgColor,
                        fontWeight: isCurrent
                            ? FontWeight.w900
                            : FontWeight.w700,
                        height: 1.0,
                      ),
                    ),
                    if (date != null && date.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: fgColor.withValues(alpha: 0.7),
                          fontSize: 7.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (isFiller)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isCurrent ? cs.onPrimary : filler,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          if (isDownloaded)
            Positioned(
              bottom: 3,
              right: 3,
              child: Icon(
                Icons.download_done_rounded,
                size: 11,
                color: isCurrent ? cs.onPrimary : cs.primary,
              ),
            ),
          if (progressVal != null && progressVal > 0)
            Positioned(
              left: 4,
              right: 4,
              bottom: 3,
              child: _ProgressBar(
                progress: progressVal,
                cs: cs,
                height: 2.5,
                overlay: isCurrent,
              ),
            ),
        ],
      ),
    );
  }
}

class EpisodeCompactTile extends BaseEpisodeTile {
  const EpisodeCompactTile({
    super.key,
    required super.episode,
    super.mediaType = MediaType.ANIME,
    required super.isCurrent,
    required super.isWatched,
    super.isDownloaded = false,
    required super.onTap,
    super.onSecondaryTap,
    super.onLongPress,
    super.isFiller = false,
    super.actionItems = const [],
    super.actions = const [],
    super.fallbackThumbnailUrl,
    super.imageFadeDirection = EpisodeImageFadeDirection.left,
    super.imageFadeStops,
    super.imageOpacity = 0.3,
    super.imageBlurSigma = 0,
    super.progress,
    super.durationText,
    super.fillerColor,
    super.borderRadius,
    super.padding,
    super.enableHaptics = false,
    super.showThumbnail = true,
    super.actionGroupHeight = 32,
    super.actionGroupVariant,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final filler = _fillerAccent(cs);
    final dim = getDimColor(theme);
    final progressVal = clampedProgress;

    final epNum = episode.number % 1 == 0
        ? episode.number.toInt().toString()
        : episode.number.toString();
    final raw = episode.title?.trim();
    final title = (raw != null && raw.isNotEmpty) ? raw : '$_unitShort $epNum';

    final numBg = isCurrent
        ? cs.primary
        : isWatched
        ? cs.surfaceContainerHigh
        : cs.surfaceContainerHighest;

    final numFg = isCurrent
        ? cs.onPrimary
        : isWatched
        ? dim
        : cs.onSurface;

    return _TileSurface(
      color: isCurrent
          ? cs.primaryContainer.withValues(alpha: 0.35)
          : isWatched
          ? cs.surfaceContainerLowest
          : cs.surfaceContainerLow,
      selected: isCurrent,
      enableHaptics: enableHaptics,
      semanticLabel: '$_unitTitle $epNum, $title',
      border: isCurrent
          ? Border.all(color: cs.primary.withValues(alpha: 0.6), width: 1.5)
          : null,
      radiusOf: (pressed) => _radiusOf(context, pressed: pressed),
      onTap: onTap,
      onLongPress: onLongPress ?? triggerMenuAction,
      onSecondaryTap: onSecondaryTap ?? triggerMenuAction,
      child: Padding(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 38),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: numBg,
                borderRadius: BorderRadius.circular(
                  isCurrent
                      ? 999
                      : (GlobalUI.uiRoundness * 0.65).clamp(8.0, 12.0),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                epNum,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: numFg,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                      color: isCurrent
                          ? cs.primary
                          : isWatched
                          ? dim
                          : cs.onSurface,
                      height: 1.15,
                    ),
                  ),
                  if (isFiller ||
                      (displayDate != null && displayDate!.isNotEmpty) ||
                      (durationText != null && durationText!.isNotEmpty)) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (isFiller) ...[
                          _Pill(
                            label: 'FILLER',
                            bg: filler.withValues(alpha: 0.18),
                            fg: filler,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: _MetaRow(
                            date: displayDate,
                            duration: durationText,
                            color: dim,
                            showDateIcon: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (progressVal != null && progressVal > 0) ...[
                    const SizedBox(height: 5),
                    _ProgressBar(progress: progressVal, cs: cs),
                  ],
                ],
              ),
            ),
            if (isDownloaded) ...[
              const SizedBox(width: 8),
              Icon(Icons.download_done_rounded, size: 17, color: cs.primary),
            ],
            if (isWatched) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle_rounded, size: 18, color: dim),
            ] else if (isCurrent) ...[
              const SizedBox(width: 8),
              Icon(Icons.play_circle_fill_rounded, size: 20, color: cs.primary),
            ],
            if (hasActions) ...[
              const SizedBox(width: 6),
              _buildActions(context),
            ],
          ],
        ),
      ),
    );
  }
}

class EpisodeCoverTile extends BaseEpisodeTile {
  const EpisodeCoverTile({
    super.key,
    required super.episode,
    super.mediaType = MediaType.ANIME,
    required super.isCurrent,
    required super.isWatched,
    super.isDownloaded = false,
    required super.onTap,
    super.onSecondaryTap,
    super.onLongPress,
    super.isFiller = false,
    super.actionItems = const [],
    super.actions = const [],
    super.fallbackThumbnailUrl,
    super.imageFadeDirection = EpisodeImageFadeDirection.left,
    super.imageFadeStops,
    super.imageOpacity = 0.3,
    super.imageBlurSigma = 0,
    super.progress,
    super.durationText,
    super.fillerColor,
    super.borderRadius,
    super.padding,
    super.enableHaptics = false,
    super.showThumbnail = true,
    super.actionGroupHeight = 32,
    super.actionGroupVariant,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final filler = _fillerAccent(cs);
    final dim = getDimColor(theme);
    final progressVal = clampedProgress;

    return _TileSurface(
      color: isCurrent
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : isWatched
          ? cs.surfaceContainerLowest
          : cs.surfaceContainerLow,
      selected: isCurrent,
      enableHaptics: enableHaptics,
      semanticLabel: '$_unitTitle $_formattedNum, $_resolvedTitle',
      border: isCurrent
          ? Border.all(color: cs.primary.withValues(alpha: 0.65), width: 1.5)
          : Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
      radiusOf: (pressed) => _radiusOf(context, pressed: pressed),
      onTap: onTap,
      onLongPress: onLongPress ?? triggerMenuAction,
      onSecondaryTap: onSecondaryTap ?? triggerMenuAction,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumbWidth = (constraints.maxWidth * 0.32).clamp(104.0, 148.0);
          return Padding(
            padding: padding ?? const EdgeInsets.all(8),
            child: Row(
              children: [
                if (showThumbnail) ...[
                  SizedBox(
                    width: thumbWidth,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          (GlobalUI.uiRoundness * 0.72).clamp(10.0, 16.0),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _ThumbnailFrame(
                              url: imageUrl,
                              mediaType: mediaType,
                              isWatched: isWatched,
                              cs: cs,
                              imageBuilder: () => buildImage(fit: BoxFit.cover),
                            ),
                            if (isWatched)
                              Center(
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                ),
                              )
                            else if (isCurrent) ...[
                              ColoredBox(
                                color: Colors.black.withValues(alpha: 0.28),
                              ),
                              Center(
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: cs.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.play_arrow_rounded,
                                    color: cs.onPrimary,
                                    size: 19,
                                  ),
                                ),
                              ),
                            ],
                            if (isFiller)
                              Positioned(
                                top: 5,
                                left: 5,
                                child: _Pill(
                                  label: 'FILLER',
                                  bg: filler,
                                  fg: Colors.black,
                                ),
                              ),
                            if (isDownloaded)
                              Positioned(
                                bottom: (progressVal != null && progressVal > 0)
                                    ? 7
                                    : 5,
                                right: 5,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.download_done_rounded,
                                    size: 12,
                                    color: cs.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            if (progressVal != null && progressVal > 0)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: _ProgressBar(
                                  progress: progressVal,
                                  cs: cs,
                                  overlay: true,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '$_unitUpper $_formattedNum',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isCurrent
                                  ? cs.primary
                                  : isWatched
                                  ? dim
                                  : cs.primary.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                              letterSpacing: 0.6,
                            ),
                          ),
                          if (isCurrent)
                            _Pill(
                              label: isWatched ? _completedLabel : 'PLAYING',
                              bg: isWatched
                                  ? cs.secondaryContainer
                                  : cs.primary,
                              fg: isWatched
                                  ? cs.onSecondaryContainer
                                  : cs.onPrimary,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _resolvedTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: isWatched ? dim : cs.onSurface,
                          fontWeight: isCurrent
                              ? FontWeight.w800
                              : FontWeight.w600,
                          fontSize: 13,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _MetaRow(
                        date: displayDate,
                        duration: durationText,
                        scanlator: episode.scanlator,
                        description: episode.description?.trim(),
                        color: dim,
                      ),
                    ],
                  ),
                ),
                if (hasActions) ...[
                  const SizedBox(width: 6),
                  _buildActions(context),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
