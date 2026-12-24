import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode/discovery_sources_tab.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode/discovery_tracker_tab.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

class DiscoveryModeSheet extends ConsumerWidget {
  const DiscoveryModeSheet({super.key});

  static Future<T?> show<T>(BuildContext context) {
    return AppSheet.showContent<T>(
      context: context,
      builder: (_) => const DiscoveryModeSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(
      discoveryPrefsProvider.select((prefs) => prefs.mode),
    );
    final showSources = mode == MetadataMode.source;

    return AppSheet(
      title: context.t.discovery.discoveryMode,
      footer: Row(
        children: [
          if (showSources) ...[
            Expanded(
              child: AppButton(
                label: context.t.common.manage,
                icon: Icons.extension_rounded,
                variant: AppButtonVariant.tonal,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.pushSettingsExtensions();
                },
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: AppButton(
              label: context.t.common.done,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButtonGroup<MetadataMode>(
              expandSegments: true,
              height: 44,
              segments: [
                ButtonSegment(
                  value: MetadataMode.tracker,
                  label: Text(context.t.discovery.tracker),
                  icon: Icon(Icons.cloud_rounded),
                ),
                ButtonSegment(
                  value: MetadataMode.source,
                  label: Text(context.t.extensions.sourcesTitle),
                  icon: Icon(Icons.extension_rounded),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (value) {
                ref.read(discoveryPrefsProvider.notifier).setMode(value.first);
              },
            ),
            const SizedBox(height: 16),
            if (showSources)
              const DiscoverySourcesTab()
            else
              const DiscoveryTrackerTab(),
          ],
        ),
      ),
    );
  }
}
