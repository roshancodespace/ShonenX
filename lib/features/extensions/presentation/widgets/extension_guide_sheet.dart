import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'extension_beginner_sheet.dart';
import 'runtime_setup_sheet.dart';

class ExtensionGuideSheet extends ConsumerWidget {
  const ExtensionGuideSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ExtensionGuideSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isRuntimeReady = ref.watch(jvmRuntimeReadyProvider).value ?? false;

    return AppBottomSheet(
      title: 'Extensions Guide',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCardGroup(
              padding: EdgeInsets.zero,
              children: [
                AppCardSurface(
                  color: isRuntimeReady
                      ? cs.primaryContainer.withValues(alpha: 0.45)
                      : cs.errorContainer.withValues(alpha: 0.45),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isRuntimeReady
                            ? Icons.verified_rounded
                            : Icons.memory_rounded,
                        color: isRuntimeReady
                            ? cs.primary
                            : cs.onErrorContainer,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isRuntimeReady
                                  ? 'JVM Runtime Active'
                                  : 'JVM Runtime Not Set Up',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isRuntimeReady
                                    ? cs.onSurface
                                    : cs.onErrorContainer,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isRuntimeReady
                                  ? 'Aniyomi, Mihon, Kotatsu, and CloudStream are ready. Sora uses built-in JS.'
                                  : 'Required for Aniyomi, Mihon, Kotatsu, and CloudStream. Sora works without setup.',
                              style: textTheme.bodySmall?.copyWith(
                                color: isRuntimeReady
                                    ? cs.onSurfaceVariant
                                    : cs.onErrorContainer.withValues(
                                        alpha: 0.9,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: isRuntimeReady ? 'Manage' : 'Setup',
                        variant: AppButtonVariant.tonal,
                        size: AppButtonSize.small,
                        onPressed: () {
                          Navigator.pop(context);
                          showRuntimeSetupSheet(context, ref);
                        },
                      ),
                    ],
                  ),
                ),
                AppCardSurface(
                  padding: const EdgeInsets.all(14),
                  child: const _GuideRow(
                    icon: Icons.extension_rounded,
                    title: 'Engines & Media Types',
                    description:
                        'Aniyomi (Anime, Manga) • Mihon (Manga) • Kotatsu (Manga) • CloudStream (Anime, Video) • Sora (Anime, Manga, Novel, Video)',
                  ),
                ),
                AppCardSurface(
                  padding: const EdgeInsets.all(14),
                  child: const _GuideRow(
                    icon: Icons.push_pin_outlined,
                    title: 'Pin Default & Configure',
                    description:
                        'Tap the pin icon on any installed source to make it your default, or use the settings icon for source preferences.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppActionButtonGroup(
              expandItems: true,
              variant: AppActionGroupVariant.tonal,
              items: [
                AppActionItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Setup Walkthrough',
                  onTap: () {
                    Navigator.pop(context);
                    ExtensionBeginnerSheet.show(context);
                  },
                ),
                AppActionItem(
                  icon: Icons.check_rounded,
                  label: 'Done',
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _GuideRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: cs.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
