import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

bool useWideDownloadsLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 840;

EdgeInsets downloadListPadding(BuildContext context) {
  final insets = AppPageInsets.scroll(
    context,
    besideSidebar: useWideDownloadsLayout(context),
  );
  return kDebugMode ? insets.copyWith(bottom: insets.bottom + 56) : insets;
}

String formatDownloadSize(int bytes) {
  if (bytes >= 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

class DownloadCardSliver extends ConsumerWidget {
  const DownloadCardSliver({
    super.key,
    required this.padding,
    required this.itemCount,
    required this.itemKey,
    required this.itemBuilder,
  });

  final EdgeInsetsGeometry padding;
  final int itemCount;
  final Key Function(int index) itemKey;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(
      uiPrefsProvider.select((prefs) => prefs.settingsStyle),
    );
    final isClassic = style == SettingsStyle.classic;
    final dividerColor = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.16);
    final indices = {
      for (var index = 0; index < itemCount; index++) itemKey(index): index,
    };

    return SliverPadding(
      padding: padding,
      sliver: SliverList.builder(
        itemCount: itemCount,
        findChildIndexCallback: (key) => indices[key],
        itemBuilder: (context, index) => AppCardScope(
          key: itemKey(index),
          style: style,
          position: AppCardPosition.at(index, itemCount),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (index > 0)
                isClassic
                    ? Divider(height: 1, indent: 64, color: dividerColor)
                    : const SizedBox(height: 2),
              itemBuilder(context, index),
            ],
          ),
        ),
      ),
    );
  }
}
