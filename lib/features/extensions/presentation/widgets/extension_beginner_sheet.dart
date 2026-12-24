import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:url_launcher/url_launcher.dart';

import 'manage_repos_sheet.dart';
import 'runtime_setup_sheet.dart';

class ExtensionBeginnerSheet extends ConsumerStatefulWidget {
  const ExtensionBeginnerSheet({super.key});

  static void show(BuildContext context) {
    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (context) => const ExtensionBeginnerSheet(),
    );
  }

  @override
  ConsumerState<ExtensionBeginnerSheet> createState() =>
      _ExtensionBeginnerSheetState();
}

class _ExtensionBeginnerSheetState
    extends ConsumerState<ExtensionBeginnerSheet> {
  String _selectedEngineId = 'aniyomi';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final adapter = ref.read(extensionAdapterProvider);
    final engines = adapter.supportedEngines;
    final jvmReady = ref.watch(jvmRuntimeReadyProvider).value ?? false;

    final selectedEngine = engines.firstWhere(
      (e) => e.id == _selectedEngineId,
      orElse: () => engines.first,
    );
    final needsJvm = selectedEngine.requiredRuntimeId == 'jvm' && !jvmReady;

    return AppSheet(
      title: context.t.extensions.setupWalkthrough,
      titleIcon: Icons.help_outline_rounded,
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
                  color: jvmReady
                      ? cs.primaryContainer.withValues(alpha: 0.4)
                      : cs.errorContainer.withValues(alpha: 0.5),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        jvmReady
                            ? Icons.check_circle_outline_rounded
                            : Icons.memory_rounded,
                        color: jvmReady ? cs.primary : cs.onErrorContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          jvmReady
                              ? 'JVM Runtime is active. All engines are unlocked.'
                              : 'Aniyomi, Kotatsu, and CloudStream need the JVM Runtime. Sora works without setup.',
                          style: textTheme.bodySmall?.copyWith(
                            color: jvmReady
                                ? cs.onSurface
                                : cs.onErrorContainer,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                      if (!jvmReady) ...[
                        const SizedBox(width: 8),
                        AppButton(
                          label: context.t.common.setup,
                          size: AppButtonSize.small,
                          variant: AppButtonVariant.primary,
                          onPressed: () {
                            Navigator.pop(context);
                            showRuntimeSetupSheet(context, ref);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildTimelineStep(
              cs: cs,
              textTheme: textTheme,
              stepNumber: '1',
              title: context.t.extensions.chooseAnEngine,
              isLast: false,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppChipGroup(
                    children: engines.map((engine) {
                      return AppChip(
                        label: engine.displayName,
                        selected: _selectedEngineId == engine.id,
                        onSelected: (_) =>
                            setState(() => _selectedEngineId = engine.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Supports ${selectedEngine.supportedMediaTypes.map((m) => m.label).join(', ')} • '
                    '${selectedEngine.requiredRuntimeId == 'jvm' ? 'Requires JVM Runtime' : 'Built-in JS'}',
                    style: textTheme.bodySmall?.copyWith(
                      color: needsJvm ? cs.error : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _buildTimelineStep(
              cs: cs,
              textTheme: textTheme,
              stepNumber: '2',
              title: context.t.extensions.findARepository,
              isLast: false,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search for community ${selectedEngine.displayName} repositories and copy the repo URL.',
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: 'Search ${selectedEngine.displayName} Repos',
                    icon: Icons.search_rounded,
                    variant: AppButtonVariant.tonal,
                    size: AppButtonSize.medium,
                    onPressed: () {
                      final query =
                          '${selectedEngine.displayName} Wotaku Extensions';
                      final url =
                          'https://www.google.com/search?q=${Uri.encodeComponent(query)}';
                      launchUrl(
                        Uri.parse(url),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                ],
              ),
            ),
            _buildTimelineStep(
              cs: cs,
              textTheme: textTheme,
              stepNumber: '3',
              title: context.t.extensions.addToShonenX,
              isLast: true,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Open Manage Repositories, select ${selectedEngine.displayName}, pick the supported media type, and paste the link.',
                    style: textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: context.t.extensions.openManageRepos,
                    icon: Icons.folder_copy_rounded,
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.small,
                    onPressed: () {
                      Navigator.pop(context);
                      AppSheet.showContent(
                        context: context,
                        useRootNavigator: false,
                        builder: (context) =>
                            ManageReposSheet(managerId: selectedEngine.id),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: context.t.common.close,
              variant: AppButtonVariant.text,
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

  Widget _buildTimelineStep({
    required ColorScheme cs,
    required TextTheme textTheme,
    required String stepNumber,
    required String title,
    required Widget content,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  stepNumber,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cs.onPrimaryContainer,
                    fontSize: 13,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  content,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
