import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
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
    final isRuntimeReady =
        ShonenXExtensionService.instance?.framework.runtimes
            .find('jvm')
            ?.status
            .isReady ??
        false;

    return AppBottomSheet(
      title: 'Extensions Quick Guide',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCardGrid(
              rows: [
                [
                  AppCardGridItem(
                    color: isRuntimeReady
                        ? Colors.green.withValues(alpha: 0.1)
                        : cs.primaryContainer.withValues(alpha: 0.35),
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
                          color: isRuntimeReady ? Colors.green : cs.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRuntimeReady
                                    ? 'Extension Runtime Active'
                                    : 'Extension Runtime Required',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isRuntimeReady
                                      ? Colors.green
                                      : cs.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isRuntimeReady
                                    ? 'External engines (Aniyomi, Mihon, Kotatsu, CloudStream, Sora) are connected.'
                                    : 'Set up the runtime bridge to enable external extension engines.',
                                style: textTheme.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant,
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
                ],
                [
                  AppCardGridItem(
                    child: _GuideBentoStep(
                      stepNumber: '01',
                      title: 'Add Repositories & Install',
                      description:
                          'Add repository URLs to discover and install external extensions from Aniyomi, Mihon, Kotatsu, CloudStream, or Sora.',
                      icon: Icons.add_circle_outline_rounded,
                    ),
                  ),
                ],
                [
                  AppCardGridItem(
                    child: _GuideBentoStep(
                      stepNumber: '02',
                      title: 'Pin Default Source',
                      description:
                          'Tap the pin icon on any source to set it as your default provider.',
                      icon: Icons.push_pin_outlined,
                    ),
                  ),
                  AppCardGridItem(
                    child: _GuideBentoStep(
                      stepNumber: '03',
                      title: 'Filter by Engine',
                      description:
                          'Use the filter chips above the tabs to sort by engine or language.',
                      icon: Icons.filter_list_rounded,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            AppActionButtonGroup(
              expandItems: true,
              variant: AppActionGroupVariant.tonal,
              items: [
                AppActionItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Beginner Guide',
                  onTap: () {
                    Navigator.pop(context);
                    ExtensionBeginnerSheet.show(context);
                  },
                ),
                AppActionItem(
                  icon: Icons.check_rounded,
                  label: 'Got it!',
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

class _GuideBentoStep extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final IconData icon;

  const _GuideBentoStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                stepNumber,
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ),
            const Spacer(),
            Icon(icon, size: 17, color: cs.primary),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
