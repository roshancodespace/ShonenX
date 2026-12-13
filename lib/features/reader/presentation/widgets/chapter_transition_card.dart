import 'package:material_ui/material_ui.dart';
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
        ? Icons.arrow_back_rounded
        : Icons.arrow_forward_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasTarget = targetLabel != null;

    if (isLoaded && hasTarget) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Center(
          child: Row(
            children: [
              Expanded(
                child: Divider(
                  color: textColor.withValues(alpha: 0.12),
                  thickness: 1,
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isPrevious ? targetLabel! : currentLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textColor.withValues(alpha: 0.6),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        isHorizontal
                            ? (isRtl
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded)
                            : Icons.arrow_downward_rounded,
                        size: 14,
                        color: scheme.primary,
                      ),
                    ),
                    Text(
                      isPrevious ? currentLabel : targetLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Divider(
                  color: textColor.withValues(alpha: 0.12),
                  thickness: 1,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final pillBg = isPullReady
        ? scheme.primary
        : scheme.primaryContainer.withValues(alpha: 0.85);
    final pillFg = isPullReady ? scheme.onPrimary : scheme.onPrimaryContainer;

    final actionLabel = isLoading
        ? 'Loading $targetLabel...'
        : (isPullReady
              ? 'Release to load'
              : (isHorizontal
                    ? 'Tap or swipe to continue'
                    : 'Tap or scroll to continue'));

    final overline = hasTarget
        ? (isPrevious ? 'PREVIOUS CHAPTER' : 'NEXT UP')
        : (isPrevious ? 'BEGINNING' : 'ALL CAUGHT UP');

    final headline = hasTarget ? targetLabel! : currentLabel;

    final subtitle = hasTarget
        ? (targetTitle != null && targetTitle!.isNotEmpty ? targetTitle : null)
        : (isPrevious
              ? 'You are at the first chapter'
              : 'No newer chapters available');

    final pageBody = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: hasTarget && !isLoading ? onTrigger : null,
        splashColor: scheme.primary.withValues(alpha: 0.08),
        highlightColor: scheme.primary.withValues(alpha: 0.04),
        child: Container(
          width: double.infinity,
          height: isHorizontal ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isPullReady ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: hasTarget
                        ? pillBg
                        : textColor.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(
                      isPullReady ? 22 : 34,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: isLoading
                        ? AppProgressIndicator(
                            key: const ValueKey('loading'),
                            type: AppProgressType.circular,
                            size: 26,
                            strokeWidth: 2.8,
                            color: pillFg,
                          )
                        : Icon(
                            hasTarget
                                ? _arrowIcon()
                                : Icons.auto_stories_outlined,
                            key: ValueKey(hasTarget ? 'arrow' : 'end'),
                            size: 28,
                            color: hasTarget
                                ? pillFg
                                : textColor.withValues(alpha: 0.45),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                overline,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: hasTarget
                      ? scheme.primary
                      : textColor.withValues(alpha: 0.48),
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  headline,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.15,
                    color: textColor,
                  ),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                      color: textColor.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
              if (hasTarget) ...[
                const SizedBox(height: 24),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isPullReady
                        ? scheme.primaryContainer
                        : textColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isPullReady
                          ? scheme.onPrimaryContainer
                          : textColor.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (isHorizontal) {
      return SizedBox.expand(child: pageBody);
    }
    return pageBody;
  }
}
