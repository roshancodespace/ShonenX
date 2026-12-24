import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/downloads/presentation/download_layout.dart';
import 'package:shonenx/features/downloads/presentation/offline_item_actions.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

ValueKey<(String, OfflineMediaType)> offlineItemKey(OfflineItem item) =>
    ValueKey((item.entity.path, item.mediaType));

String offlineFolderSummary(OfflineFolder folder) {
  final count = folder.files.length;
  final unit = switch ((folder.mediaType, count)) {
    (final type, 1) when type.isReading => 'chapter',
    (final type, _) when type.isReading => 'chapters',
    (_, 1) => 'episode',
    _ => 'episodes',
  };
  return '$count $unit · ${formatDownloadSize(folder.totalSizeBytes)}';
}

enum _OfflineAction { open, external, delete }

class OfflineItemRow extends ConsumerStatefulWidget {
  const OfflineItemRow({
    super.key,
    required this.item,
    this.folder,
    this.onOpenFolder,
    this.canOpen,
    this.selected = false,
    this.borderRadius,
    this.border,
  });

  final OfflineItem item;
  final OfflineFolder? folder;
  final ValueChanged<OfflineFolder>? onOpenFolder;
  final bool Function()? canOpen;
  final bool selected;
  final BorderRadius? borderRadius;
  final BoxBorder? border;

  @override
  ConsumerState<OfflineItemRow> createState() => _OfflineItemRowState();
}

class _OfflineItemRowState extends ConsumerState<OfflineItemRow> {
  bool _busy = false;

  Future<void> _perform(_OfflineAction action) async {
    if (_busy) return;
    final item = widget.item;
    setState(() => _busy = true);
    try {
      switch (action) {
        case _OfflineAction.open:
          switch (item) {
            case OfflineFolder():
              widget.onOpenFolder?.call(item);
            case OfflineFile():
              await openOfflineFile(
                context,
                ref,
                item,
                siblings: widget.folder?.files,
                folderTitle: widget.folder?.displayTitle,
                canOpen: widget.canOpen,
              );
          }
        case _OfflineAction.external:
          if (item case OfflineFile(file: final file?)) {
            await openOfflineExternal(context, file);
          }
        case _OfflineAction.delete:
          await confirmDeleteOfflineItem(context, item);
      }
    } catch (error) {
      if (mounted) AppSnackbar.info(context, 'Could not open download: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final folder = item is OfflineFolder ? item : null;
    final file = item is OfflineFile ? item : null;
    final inFolder = widget.folder != null;
    final isReading = item.mediaType.isReading;
    final canOpenExternally = file?.file != null;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = item.displayTitle;
    final downloadedAt = inFolder ? file?.downloadedAt : null;
    final number = inFolder ? file?.episodeNumber : null;
    final numberText = number == null
        ? null
        : number % 1 == 0
        ? number.toInt().toString()
        : number.toString();
    final numberPrefix = isReading ? 'CH' : 'EP';
    final fullPrefix = isReading ? 'chapter' : 'episode';
    final normalizedTitle = title.trim().toLowerCase();
    final showNumber =
        numberText != null &&
        normalizedTitle != '$fullPrefix $numberText' &&
        normalizedTitle != '${numberPrefix.toLowerCase()} $numberText';
    final openLabel = folder != null
        ? 'Open'
        : isReading
        ? 'Read'
        : 'Play';
    final details = [
      folder != null
          ? offlineFolderSummary(folder)
          : formatDownloadSize(file!.sizeBytes),
      if (downloadedAt != null)
        DateFormat.yMMMd().format(downloadedAt.toLocal()),
    ].join(' · ');

    return AbsorbPointer(
      absorbing: _busy,
      child: AppCardSurface(
        selected: widget.selected,
        onTap: _busy ? null : () => _perform(_OfflineAction.open),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        border: widget.border,
        borderRadius: widget.borderRadius,
        child: Row(
          children: [
            if (folder != null)
              OfflinePoster(
                imageUrl: folder.cover,
                width: 42,
                height: 60,
                fallback: isReading
                    ? Icons.menu_book_rounded
                    : Icons.folder_open_rounded,
              )
            else if (showNumber)
              Text(
                '$numberPrefix $numberText',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              )
            else
              Icon(
                isReading
                    ? Icons.menu_book_rounded
                    : Icons.play_circle_outline_rounded,
                color: colors.primary,
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: widget.borderRadius == null ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (!widget.selected) ...[
                    const SizedBox(height: 2),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            AppDropdown<_OfflineAction>(
              value: null,
              isExpanded: false,
              compact: true,
              customTrigger: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.more_vert_rounded, size: 20),
              ),
              onChanged: (action) {
                if (action != null) _perform(action);
              },
              items: [
                DropdownMenuItem(
                  value: _OfflineAction.open,
                  child: Text(openLabel),
                ),
                if (canOpenExternally)
                  DropdownMenuItem(
                    value: _OfflineAction.external,
                    child: Text(context.t.downloads.openExternally),
                  ),
                DropdownMenuItem(
                  value: _OfflineAction.delete,
                  child: Text(
                    folder != null ? 'Delete Folder' : 'Delete',
                    style: TextStyle(color: colors.error),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OfflinePoster extends StatelessWidget {
  const OfflinePoster({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.fallback,
  });

  final String? imageUrl;
  final double width;
  final double height;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = Center(child: Icon(fallback, color: colors.primary));
    final url = imageUrl;
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(
          (GlobalUI.uiRoundness * 0.55).clamp(6.0, 14.0),
        ),
      ),
      child: url == null
          ? placeholder
          : SmartImage(
              imageUrl: url,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
