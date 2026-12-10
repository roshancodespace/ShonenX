import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class ChapterTransitionCard extends StatelessWidget {
  final bool isPrevious;
  final bool isHorizontal;
  final bool isRtl;
  final String currentLabel;
  final String? targetLabel;
  final String? targetTitle;
  final bool isLoading;
  final bool isLoaded;
  final bool isPullReady;
  final Color textColor;
  final Color surfaceColor;
  final VoidCallback? onTrigger;

  const ChapterTransitionCard({
    super.key,
    required this.isPrevious,
    this.isHorizontal = false,
    this.isRtl = false,
    required this.currentLabel,
    this.targetLabel,
    this.targetTitle,
    this.isLoading = false,
    this.isLoaded = false,
    this.isPullReady = false,
    required this.textColor,
    required this.surfaceColor,
    this.onTrigger,
  });

  IconData _arrowIcon() {
    if (!isHorizontal) {
      return isPrevious
          ? Icons.arrow_upward_rounded
          : Icons.arrow_downward_rounded;
    }
    final goLeft = isRtl ? !isPrevious : isPrevious;
    return goLeft
        ? Icons.arrow_back_ios_new_rounded
        : Icons.arrow_forward_ios_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTarget = targetLabel != null;

    if (isLoaded && hasTarget) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Center(
          child: AppCardSurface(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppChip(
                  label: isPrevious ? targetLabel! : currentLabel,
                  showBorder: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    isHorizontal
                        ? (isRtl
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded)
                        : Icons.arrow_downward_rounded,
                    size: 16,
                    color: textColor.withValues(alpha: 0.5),
                  ),
                ),
                AppChip(
                  label: isPrevious ? currentLabel : targetLabel!,
                  selected: true,
                  showCheckmark: false,
                  showBorder: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pillBg = isPullReady
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.primary.withValues(alpha: 0.14);
    final pillFg = isPullReady
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.primary;

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: AppCardSurface(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(28),
            pressedBorderRadius: BorderRadius.circular(18),
            onTap: hasTarget && !isLoading ? onTrigger : null,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isPullReady ? 1.12 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: hasTarget
                          ? pillBg
                          : textColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(
                        isPullReady ? 18 : 26,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: isLoading
                          ? const AppProgressIndicator(
                              key: ValueKey('loading'),
                              type: AppProgressType.circular,
                              size: 22,
                              strokeWidth: 2.5,
                            )
                          : Icon(
                              hasTarget
                                  ? _arrowIcon()
                                  : Icons.menu_book_rounded,
                              key: ValueKey(hasTarget ? 'arrow' : 'end'),
                              size: 22,
                              color: hasTarget
                                  ? pillFg
                                  : textColor.withValues(alpha: 0.45),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  hasTarget
                      ? (isPrevious ? 'Previous Chapter' : 'Next Chapter')
                      : (isPrevious ? 'First Chapter' : 'Latest Chapter'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: textColor.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 6),
                if (hasTarget) ...[
                  Text(
                    targetTitle != null && targetTitle!.isNotEmpty
                        ? '$targetLabel • $targetTitle'
                        : targetLabel!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppChip(
                    label: isLoading
                        ? 'Loading $targetLabel...'
                        : (isPullReady
                              ? 'Release to load $targetLabel'
                              : (isHorizontal
                                    ? 'Swipe again or tap'
                                    : 'Scroll again or tap')),
                    selected: isPullReady,
                    showCheckmark: false,
                    showBorder: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                  ),
                ] else ...[
                  Text(
                    currentLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPrevious
                        ? 'You are at the beginning'
                        : 'You are all caught up',
                    style: TextStyle(
                      fontSize: 13,
                      color: textColor.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (isHorizontal) {
      return SizedBox.expand(child: content);
    }
    return content;
  }
}
