import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/theme/ui_visual_values.dart';

class CardCornerBadges extends StatelessWidget {
  const CardCornerBadges({
    super.key,
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.bottomRight,
  });

  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;
  final Widget? bottomRight;

  @override
  Widget build(BuildContext context) {
    if (topLeft == null &&
        topRight == null &&
        bottomLeft == null &&
        bottomRight == null) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (topLeft != null || topRight != null)
            Positioned(
              top: 7,
              left: 7,
              right: 7,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (topLeft case final badge?)
                    Flexible(child: badge)
                  else
                    const SizedBox.shrink(),
                  if (topRight case final badge?)
                    Flexible(child: badge)
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          if (bottomLeft != null || bottomRight != null)
            Positioned(
              bottom: 7,
              left: 7,
              right: 7,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (bottomLeft case final badge?)
                    Flexible(child: badge)
                  else
                    const SizedBox.shrink(),
                  if (bottomRight case final badge?)
                    Flexible(child: badge)
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CardFormatBadge extends StatelessWidget {
  const _CardFormatBadge(this.text, {required this.radius});

  final String text;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: UiAlpha.solidMid),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          fontSize: 9.5,
          height: 1.1,
        ),
      ),
    );
  }
}

class CardRatingBadge extends StatelessWidget {
  const CardRatingBadge(
    this.score, {
    super.key,
    this.decoration,
    this.iconColor = const Color(0xFFFFB703),
    this.textColor = Colors.white,
    this.fontWeight = FontWeight.w800,
    this.iconSize = 10,
  });

  final String score;
  final BoxDecoration? decoration;
  final Color iconColor;
  final Color textColor;
  final FontWeight fontWeight;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration:
          decoration ??
          BoxDecoration(
            color: Colors.black.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(UiRadius.md),
            border: Border.all(
              color: const Color(0xFFFFB703).withValues(alpha: UiAlpha.half),
            ),
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: iconSize, color: iconColor),
          const SizedBox(width: 2),
          Text(
            score,
            style: TextStyle(
              color: textColor,
              fontWeight: fontWeight,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );
  }
}

class CardProgressBadge extends StatelessWidget {
  const CardProgressBadge(
    this.text, {
    super.key,
    this.decoration,
    this.textColor,
    this.iconColor,
  });

  final String text;
  final BoxDecoration? decoration;
  final Color? textColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = text.toLowerCase();
    final isManga =
        label.contains('ch') || label.contains('read') || label.contains('vol');
    final icon = isManga
        ? Icons.auto_stories_rounded
        : Icons.play_arrow_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration:
          decoration ??
          BoxDecoration(
            color: Colors.black.withValues(alpha: UiAlpha.scrim),
            borderRadius: BorderRadius.circular(UiRadius.md),
            border: Border.all(color: cs.primary.withValues(alpha: 0.55)),
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: iconColor ?? cs.primary),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor ?? Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 9.5,
                letterSpacing: 0.25,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget? cardFormatBadge(String? text, {double radius = UiRadius.sm}) {
  if (text == null || text.isEmpty) return null;
  return _CardFormatBadge(text, radius: radius);
}
