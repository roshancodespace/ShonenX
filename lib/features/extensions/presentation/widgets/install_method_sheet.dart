import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';

void showInstallMethodSheet(
  BuildContext context,
  UnifiedSource source,
  ExtensionsController controller,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      return AppBottomSheet(
        title: 'Install ${source.name}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'How would you like to install this extension?',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SettingsGroup(
              padding: EdgeInsets.zero,
              children: [
                SettingsActionTile(
                  icon: Icons.apps_rounded,
                  title: 'App (Normal)',
                  subtitle: 'Installs as a standard Android app.',
                  onTap: () {
                    Navigator.pop(context);
                    controller.installSource(context, source);
                  },
                ),
                SettingsActionTile(
                  icon: Icons.security_rounded,
                  title: 'Private / Internal',
                  subtitle:
                      'Installs internally. Does not show up in device settings or launcher.',
                  onTap: () {
                    Navigator.pop(context);
                    controller.installSource(context, source);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
