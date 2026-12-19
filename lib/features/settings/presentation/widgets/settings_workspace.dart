import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/settings_catalogue.dart';
import 'package:shonenx/features/settings/presentation/widgets/language_selection_sheet.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:url_launcher/url_launcher.dart';

const settingsWideBreakpoint = 840.0;

void openSetting(
  BuildContext context,
  SettingsDestination destination, [
  SettingsTopic? topic,
]) {
  FocusScope.of(context).unfocus();
  if (destination.location(topic) case final location?) {
    context.push(location);
    return;
  }
  switch (destination.action) {
    case SettingsAction.language:
      LanguageSelectionSheet.show(context);
    case SettingsAction.support:
      launchUrl(
        Uri.parse('https://buymeacoffee.com/roshan.codespace'),
        mode: LaunchMode.externalApplication,
      );
    case null:
      break;
  }
}

class SettingsWorkspace extends StatelessWidget {
  const SettingsWorkspace({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPageInsetScope(
    sides: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width >= settingsWideBreakpoint
          ? 28
          : 16,
    ),
    child: child,
  );
}
