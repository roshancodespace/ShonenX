import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode/discovery_sources_tab.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';

class DiscoverySourcesSheet extends ConsumerWidget {
  const DiscoverySourcesSheet({super.key});

  static Future<T?> show<T>(BuildContext context) {
    return AppSheet.showContent<T>(
      context: context,
      builder: (_) => const DiscoverySourcesSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSheet(
      title: context.t.source.selectSources,
      footer: Row(
        children: [
          ...[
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
          children: [const DiscoverySourcesTab()],
        ),
      ),
    );
  }
}
