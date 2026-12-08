import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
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
    final roundness = GlobalUI.uiRoundness;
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
            _buildRuntimeBanner(
              context,
              ref,
              cs,
              textTheme,
              isRuntimeReady,
              roundness,
            ),
            const SizedBox(height: 16),
            Text(
              'QUICK STEPS',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.primary,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            AppCardGroup(
              padding: EdgeInsets.zero,
              children: [
                _buildGuideStep(
                  context: context,
                  stepNumber: '1',
                  title: 'Add Repositories & Install',
                  description:
                      'Add repository URLs to discover and install external extensions from supported runtime engines (Mangayomi, Aniyomi, CloudStream, etc.).',
                  icon: Icons.add_circle_outline_rounded,
                  roundness: roundness,
                ),
                _buildGuideStep(
                  context: context,
                  stepNumber: '2',
                  title: 'Pin Your Default Source',
                  description:
                      'Tap the pin icon on any installed extension or inbuilt source to set it as your default streaming or reading provider.',
                  icon: Icons.push_pin_outlined,
                  roundness: roundness,
                ),
                _buildGuideStep(
                  context: context,
                  stepNumber: '3',
                  title: 'Filter by Engine & Language',
                  description:
                      'Use the capsule pills right above the tabs to organize sources by specific language or extension engine.',
                  icon: Icons.filter_list_rounded,
                  roundness: roundness,
                ),
              ],
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Interactive Beginner Guide',
              icon: Icons.help_outline_rounded,
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.medium,
              isExpanded: true,
              onPressed: () {
                Navigator.pop(context);
                ExtensionBeginnerSheet.show(context);
              },
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Got it!',
              variant: AppButtonVariant.primary,
              size: AppButtonSize.medium,
              isExpanded: true,
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildRuntimeBanner(
    BuildContext context,
    WidgetRef ref,
    ColorScheme cs,
    TextTheme textTheme,
    bool isRuntimeReady,
    double roundness,
  ) {
    return AppCardGroup(
      padding: EdgeInsets.zero,
      children: [
        AppCardSurface(
          color: isRuntimeReady
              ? Colors.green.withValues(alpha: 0.1)
              : cs.primaryContainer.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                isRuntimeReady ? Icons.verified_rounded : Icons.memory_rounded,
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
                        color: isRuntimeReady ? Colors.green : cs.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isRuntimeReady
                          ? 'External engines (Aniyomi, Mihon, Kotatsu, CloudStream, Sora) are connected via extension_framework.'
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
    );
  }

  Widget _buildGuideStep({
    required BuildContext context,
    required String stepNumber,
    required String title,
    required String description,
    required IconData icon,
    required double roundness,
  }) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCardSurface(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              stepNumber,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: cs.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ],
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
            ),
          ),
        ],
      ),
    );
  }
}
