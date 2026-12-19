import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/definitions/reader_settings.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_list.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';

import 'reader_theme_info.dart';

class ReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String mediaTitle;
  final num? episodeNumber;
  final String? chapterLabel;
  final ReaderThemeInfo themeInfo;
  final double uiRoundness;
  final VoidCallback? onDownloadTap;
  final bool autoScrollActive;
  final VoidCallback? onAutoScrollToggle;

  const ReaderAppBar({
    super.key,
    required this.mediaTitle,
    this.episodeNumber,
    this.chapterLabel,
    required this.themeInfo,
    required this.uiRoundness,
    this.onDownloadTap,
    this.autoScrollActive = false,
    this.onAutoScrollToggle,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final String chipLabel;
    if (episodeNumber != null) {
      final displayChapter = episodeNumber.toString().endsWith('.0')
          ? episodeNumber!.toInt().toString()
          : episodeNumber.toString();
      chipLabel = 'Ch. $displayChapter';
    } else {
      chipLabel = chapterLabel ?? 'Offline';
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.only(left: 5, right: 8),
                    decoration: BoxDecoration(
                      color: themeInfo.appBarBg,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIconButton(
                          onPressed: context.pop,
                          size: 34,
                          radius: 17,
                          backgroundColor: themeInfo.textColor.withValues(
                            alpha: 0.08,
                          ),
                          foregroundColor: themeInfo.textColor,
                          tooltip: context.l10n.commonBack,
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            mediaTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: themeInfo.textColor,
                              fontSize: 13.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppChip(
                          label: chipLabel,
                          selected: true,
                          showCheckmark: false,
                          showBorder: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AppActionButtonGroup(
                  outlined: false,
                  variant: AppActionGroupVariant.surface,
                  height: 44,
                  backgroundColor: themeInfo.appBarBg,
                  foregroundColor: themeInfo.textColor,
                  items: [
                    if (onAutoScrollToggle != null)
                      AppActionItem(
                        icon: autoScrollActive
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        tooltip: 'Auto Scroll',
                        isSelected: autoScrollActive,
                        onTap: onAutoScrollToggle!,
                      ),
                    if (onDownloadTap != null)
                      AppActionItem(
                        icon: Icons.download_rounded,
                        tooltip: 'Download Chapter',
                        onTap: onDownloadTap!,
                      ),
                    AppActionItem(
                      icon: Icons.tune_rounded,
                      tooltip: context.l10n.readerSettings,
                      onTap: () => AppSheet.show(
                        context: context,
                        title: context.l10n.readerSettings,
                        adaptiveFloating: true,
                        child: DefinedSettingsList(
                          sections: readerSettings.sections,
                          shrinkWrap: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
