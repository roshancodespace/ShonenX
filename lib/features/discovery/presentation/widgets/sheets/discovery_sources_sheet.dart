import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_mode/discovery_sources_tab.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';

class DiscoverySourcesSheet extends StatelessWidget {
  final MediaType? mediaType;

  const DiscoverySourcesSheet({super.key, this.mediaType});

  static Future<T?> show<T>(BuildContext context, {MediaType? mediaType}) {
    return AppSheet.showContent<T>(
      context: context,
      builder: (_) => DiscoverySourcesSheet(mediaType: mediaType),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Discovery sources',
      subtitle: 'Choose catalogs for Home and Discover.',
      footer: AppButton(
        label: context.t.extensions.manageExtensions,
        icon: Icons.extension_outlined,
        variant: AppButtonVariant.text,
        isExpanded: true,
        onPressed: () {
          Navigator.of(context).pop();
          context.pushSettingsExtensions(mediaType: mediaType);
        },
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: DiscoverySourcesTab(mediaType: mediaType),
      ),
    );
  }
}
