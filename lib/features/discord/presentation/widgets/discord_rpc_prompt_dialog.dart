import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class DiscordRpcPromptRequest {
  final UnifiedMedia media;
  final String activityLabel;
  final bool isAdult;

  const DiscordRpcPromptRequest({
    required this.media,
    required this.activityLabel,
    required this.isAdult,
  });
}

enum DiscordRpcPromptDecision { allow, deny, unavailable }

typedef DiscordRpcPromptHandler =
    Future<DiscordRpcPromptDecision> Function(DiscordRpcPromptRequest request);

Future<bool?> showDiscordRpcPromptDialog(
  BuildContext context,
  DiscordRpcPromptRequest request,
) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final title = request.media.title.getPreferedTitle;
  final coverUrl = request.media.cover ?? request.media.banner;

  return AppDialog.show<bool>(
    context: context,
    title: request.isAdult ? 'Share 18+ Content?' : 'Update Discord Presence?',
    icon: Icon(
      request.isAdult ? Icons.warning_amber_rounded : Icons.discord,
      color: request.isAdult ? cs.error : cs.primary,
    ),
    maxWidth: 440,
    barrierDismissible: true,
    showCloseButton: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 46,
                  height: 64,
                  child: coverUrl != null && coverUrl.isNotEmpty
                      ? SmartImage(imageUrl: coverUrl, fit: BoxFit.cover)
                      : ColoredBox(
                          color: cs.surfaceContainerHighest,
                          child: Icon(
                            Icons.movie_outlined,
                            color: cs.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.activityLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (request.isAdult) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.errorContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '18+ Adult',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onErrorContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          request.isAdult
              ? 'This title is marked as adult (18+) content. Do you want to share it on your Discord status for this session?'
              : 'Do you want to share this activity on your Discord status for this session?',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    ),
    actions: [
      AppButton(
        label: "Don't Share",
        variant: AppButtonVariant.tonal,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      AppButton(
        label: 'Share',
        variant: AppButtonVariant.primary,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ],
  );
}
