import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class CardGenreChip extends StatelessWidget {
  const CardGenreChip(this.genre, {super.key, this.padding, this.textColor});

  final String genre;
  final EdgeInsets? padding;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: UiAlpha.chip),
        borderRadius: BorderRadius.circular(UiRadius.sm),
      ),
      child: Text(
        genre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: textColor ?? cs.primary,
          fontWeight: FontWeight.w700,
          fontSize: 9.5,
          height: 1.1,
        ),
      ),
    );
  }
}

class CardInlineRating extends StatelessWidget {
  const CardInlineRating(this.score, {super.key, required this.textColor});

  final String score;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    const starColor = Color(0xFFFFB703);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: starColor.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(UiRadius.sm),
        border: Border.all(
          color: starColor.withValues(alpha: UiAlpha.border),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 11, color: starColor),
          const SizedBox(width: 2.5),
          Text(
            score,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
              fontSize: 10,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class CardCaption extends StatelessWidget {
  const CardCaption({
    super.key,
    this.subtitle,
    this.year,
    this.status,
    this.genres = const [],
    this.textColor,
    this.genreColor,
  });

  final String? subtitle;
  final String? year;
  final String? status;
  final List<String> genres;
  final Color? textColor;
  final Color? genreColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = textColor ?? theme.colorScheme.onSurfaceVariant;
    final label = theme.textTheme.labelSmall?.copyWith(
      color: mutedColor,
      fontSize: 10.5,
    );
    final customSubtitle = subtitle;
    if (customSubtitle != null) {
      return Text(
        customSubtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: label?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 1.2,
        ),
      );
    }

    final year = this.year;
    final status = this.status;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (year != null) ...[
          Text(
            year,
            style: label?.copyWith(fontWeight: FontWeight.w600, height: 1.1),
          ),
          if (status != null || genres.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '•',
                style: TextStyle(
                  color: mutedColor.withValues(alpha: 0.7),
                  fontSize: 10,
                ),
              ),
            ),
        ],
        if (status != null && genres.isEmpty)
          Expanded(
            child: Text(
              status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: label?.copyWith(fontWeight: FontWeight.w500, height: 1.1),
            ),
          ),
        if (genres.isNotEmpty)
          Flexible(
            child: CardGenreChip(
              genres.first,
              textColor: genreColor,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            ),
          ),
        if (genres.length > 1) ...[
          const SizedBox(width: 3),
          Text(
            '+${genres.length - 1}',
            style: label?.copyWith(fontWeight: FontWeight.w600, fontSize: 9.5),
          ),
        ],
      ],
    );
  }
}

class CardProgress extends StatelessWidget {
  const CardProgress({
    super.key,
    this.value,
    this.label,
    this.color,
    this.height = 4.5,
  });

  final double? value;
  final String? label;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final activeColor = color ?? cs.primary;
    final progress = value;
    final progressText = label;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          if (progress != null)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(UiRadius.sm),
                child: AppProgressIndicator(
                  type: AppProgressType.linear,
                  value: progress.clamp(0.0, 1.0),
                  height: height,
                  trackColor: cs.surfaceContainerHighest,
                  color: activeColor,
                ),
              ),
            ),
          if (progress != null && progressText != null)
            const SizedBox(width: 6),
          if (progressText != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * (progress == null ? 1 : 0.65),
              ),
              child: Text(
                progressText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: activeColor,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 10.5,
                  height: 1.1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
