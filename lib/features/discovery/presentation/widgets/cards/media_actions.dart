import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_manager_sheet.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

typedef MediaAction = ({
  String label,
  IconData icon,
  FutureOr<void> Function() run,
});

Future<void> showMediaActions(
  BuildContext context, {
  required String title,
  required List<MediaAction> actions,
  Offset? position,
}) async {
  final platform = Theme.of(context).platform;
  final desktop = platform == TargetPlatform.windows ||
      platform == TargetPlatform.linux ||
      platform == TargetPlatform.macOS;
  final int? selected;
  if (desktop && position != null) {
    final overlay = Overlay.of(context, rootOverlay: true)
        .context.findRenderObject() as RenderBox;
    final point = overlay.globalToLocal(position);
    selected = await showMenu<int>(
      context: context,
      useRootNavigator: true,
      position: RelativeRect.fromSize(
        Rect.fromLTWH(point.dx, point.dy, 1, 1),
        overlay.size,
      ),
      items: [
        for (var i = 0; i < actions.length; i++)
          PopupMenuItem(
            value: i,
            child: Row(
              children: [
                Icon(actions[i].icon, size: 20),
                const SizedBox(width: 12),
                Flexible(child: Text(actions[i].label)),
              ],
            ),
          ),
      ],
    );
  } else {
    selected = await AppSheet.show<int>(
      context: context,
      title: title,
      child: Builder(
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < actions.length; i++)
              ListTile(
                leading: Icon(actions[i].icon),
                title: Text(actions[i].label),
                onTap: () => Navigator.of(sheetContext).pop(i),
              ),
          ],
        ),
      ),
    );
  }
  if (!context.mounted || selected == null) return;
  await actions[selected].run();
}

Future<void> showCardActions(
  BuildContext context,
  UnifiedMedia media, {
  VoidCallback? onDetails,
  Offset? position,
}) => showMediaActions(
  context,
  title: media.title.getPreferedTitle,
  position: position,
  actions: [
    if (onDetails != null)
      (
        label: context.t.common.details,
        icon: Icons.info_outline,
        run: () async => onDetails(),
      ),
    (
      label: context.t.details.manageTrackers,
      icon: Icons.bookmark_outline,
      run: () async {
        await AppSheet.showContent(
          context: context,
          builder: (_) => TrackerManagerSheet(media: media),
        );
      },
    ),
    (
      label: context.t.details.shareMedia,
      icon: Icons.share_outlined,
      run: () async {
        final box = context.findRenderObject();
        await SharePlus.instance.share(
          ShareParams(
            text: media.title.getPreferedTitle,
            sharePositionOrigin: box is RenderBox && box.hasSize
                ? box.localToGlobal(Offset.zero) & box.size
                : null,
          ),
        );
      },
    ),
  ],
);
