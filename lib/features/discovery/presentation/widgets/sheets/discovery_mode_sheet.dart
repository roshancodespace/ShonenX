import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode/discovery_sources_tab.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode/discovery_tracker_tab.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

class DiscoveryModeSheet extends ConsumerWidget {
  const DiscoveryModeSheet({super.key});

  static Future<T?> show<T>(BuildContext context) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DiscoveryModeSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(
      discoveryPrefsProvider.select((prefs) => prefs.mode),
    );
    final showSources = mode == MetadataMode.source;

    return AppBottomSheet(
      title: 'Discovery Mode',
      footer: Row(
        children: [
          if (showSources) ...[
            Expanded(
              child: AppButton(
                label: 'Manage',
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
              label: 'Done',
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
              segments: const [
                ButtonSegment(
                  value: MetadataMode.tracker,
                  label: Text('Tracker'),
                  icon: Icon(Icons.cloud_rounded),
                ),
                ButtonSegment(
                  value: MetadataMode.source,
                  label: Text('Sources'),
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
