import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_prefs_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_translation_provider.dart';
import 'package:shonenx/features/player/presentation/widgets/subtitle_translation_control_card.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:file_picker/file_picker.dart';

enum _SubtitleAction { load, customize, translation, secondary }

void showSubtitleSettings(BuildContext context) {
  AppSheet.showContent(
    context: context,
    useRootNavigator: false,
    maxWidth: double.infinity,
    builder: (_) => const SubtitleSettingsSheet(),
  );
}

class SubtitleTrackSheet {
  final PlayerState playerState;
  final PlayerController controller;

  const SubtitleTrackSheet(this.playerState, this.controller);

  Future<void> show(BuildContext context) async {
    final theme = Theme.of(context);
    final activeSub = playerState.activeSubtitle;

    final offOption = playerState.subtitles.firstWhere(
      (s) => s.url.isEmpty,
      orElse: () => SubtitleTrack.none,
    );

    final groups = <String, List<SubtitleTrack>>{};
    for (final sub in playerState.subtitles) {
      if (sub.url.isEmpty) continue;
      groups.putIfAbsent(sub.language, () => []).add(sub);
    }

    final action = await AppSheet.show<_SubtitleAction>(
      context: context,
      title: context.t.player.subtitleTrack,
      actions: [
        Builder(
          builder: (sheetContext) => AppActionButtonGroup(
            height: 36,
            variant: AppActionGroupVariant.surface,
            items: [
              AppActionItem(
                tooltip: context.t.player.loadLocalSubtitle,
                icon: Icons.folder_open_rounded,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_SubtitleAction.load),
              ),
              AppActionItem(
                tooltip: context.t.player.customizeSubtitles,
                icon: Icons.tune_rounded,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_SubtitleAction.customize),
              ),
            ],
          ),
        ),
      ],
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Consumer(
              builder: (context, ref, _) {
                final translationState = ref.watch(
                  runtimeSubtitleTranslationProvider,
                );
                final translationConfig = ref.watch(
                  subtitleTranslationPrefsProvider,
                );
                final hasActiveSub =
                    activeSub != null &&
                    activeSub != SubtitleTrack.none &&
                    activeSub.url.isNotEmpty;

                return SubtitleTranslationControlCard(
                  translationState: translationState,
                  translationConfig: translationConfig,
                  hasActiveSub: hasActiveSub,
                  onSelectTargetLanguage: (lang) {
                    ref
                        .read(runtimeSubtitleTranslationProvider.notifier)
                        .translateCurrentSubtitles(targetLang: lang);
                  },
                  onDisableTranslation: () {
                    ref
                        .read(runtimeSubtitleTranslationProvider.notifier)
                        .disableTranslation();
                  },
                  onOpenSettings: () {
                    Navigator.of(context).pop(_SubtitleAction.translation);
                  },
                );
              },
            ),
            if (controller.engine.supports(PlayerCapability.secondarySubtitles))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Builder(
                  builder: (sheetContext) => SelectionCardTile(
                    title: 'Secondary subtitles',
                    isSelected: false,
                    subtitle: 'Embedded tracks · native rendering',
                    onTap: () =>
                        Navigator.of(sheetContext)
                            .pop(_SubtitleAction.secondary),
                  ),
                ),
              ),
            SelectionCardGroup(
              children: [
                _buildSubtitleTile(offOption, activeSub == offOption),
                for (final entry in groups.entries)
                  if (entry.value.length == 1)
                    _buildSubtitleTile(
                      entry.value.first,
                      activeSub == entry.value.first,
                      title: entry.key,
                      subtitle: _formatSubtitleOrigin(entry.value.first),
                    ),
              ],
            ),
            for (final entry in groups.entries)
              if (entry.value.length > 1) ...[
                const SizedBox(height: 8),
                AppExpandable(
                  initiallyExpanded: entry.value.any((sub) => activeSub == sub),
                  titleWidget: Text(
                    entry.key,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: entry.value.any((sub) => activeSub == sub)
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  wrapChildrenInGroup: false,
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 10, 8),
                  children: [
                    SelectionCardGroup(
                      children: [
                        for (int i = 0; i < entry.value.length; i++)
                          _buildSubtitleTile(
                            entry.value[i],
                            activeSub == entry.value[i],
                            title: _resolveSubtitleItemTitle(
                              entry.value[i],
                              i,
                              entry.value,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) return;
    switch (action) {
      case _SubtitleAction.load:
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
        );
        final file = result?.files.single;
        final path = file?.path;
        if (context.mounted && file != null && path != null) {
          controller.loadLocalSubtitle(path, file.name);
        }
      case _SubtitleAction.customize:
        showSubtitleSettings(context);
      case _SubtitleAction.translation:
        SubtitleTranslationSettingsSheet.show(context);
      case _SubtitleAction.secondary:
        final engine = controller.engine;
        if (engine is! SecondarySubtitleEngine) return;
        final secondary = engine as SecondarySubtitleEngine;
        await AppSheet.showSelector<SubtitleTrack>(
          context: context,
          title: 'Secondary subtitles',
          items: [
            SubtitleTrack.none,
            ...engine.subtitleTracksNotifier.value.where(
              (track) =>
                  track.url.startsWith('internal:') &&
                  track.url != playerState.activeSubtitle?.url,
            ),
          ],
          selectedValue: secondary.secondarySubtitle ?? SubtitleTrack.none,
          itemLabel: (track) => track.language,
          onChanged: (track) async {
            final applied = await secondary.setSecondarySubtitle(track);
            if (!applied && context.mounted)
              AppSnackbar.error(context, 'Secondary track unavailable');
          },
        );
    }
  }

  String _formatSubtitleOrigin(SubtitleTrack sub) {
    final origin = sub.url.startsWith('internal:') ? 'Embedded' : 'Online';
    final label = sub.label?.trim();
    if (label == null ||
        label.isEmpty ||
        label.toLowerCase() == 'auto' ||
        label.toLowerCase() == 'default') {
      return origin;
    }
    return '$origin · $label';
  }

  String _resolveSubtitleItemTitle(
    SubtitleTrack sub,
    int index,
    List<SubtitleTrack> group,
  ) {
    final origin = sub.url.startsWith('internal:') ? 'Embedded' : 'Online';
    final label = sub.label?.trim();
    if (label != null &&
        label.isNotEmpty &&
        label.toLowerCase() != 'auto' &&
        label.toLowerCase() != 'default') {
      final duplicateCount = group
          .where((s) => s.label?.trim() == label)
          .length;
      if (duplicateCount > 1) {
        return '$origin · $label (${index + 1})';
      }
      return '$origin · $label';
    }
    return '$origin · Track ${index + 1}';
  }

  Widget _buildSubtitleTile(
    SubtitleTrack item,
    bool isSelected, {
    String? title,
    String? subtitle,
  }) {
    final cleanSubtitle =
        (subtitle != null &&
            subtitle.trim().isNotEmpty &&
            subtitle.trim().toLowerCase() != 'auto' &&
            subtitle.trim().toLowerCase() != 'default' &&
            (title == null ||
                subtitle.trim().toLowerCase() != title.trim().toLowerCase()))
        ? subtitle.trim()
        : null;

    return Builder(
      builder: (context) => SelectionCardTile(
        title: title ?? item.language,
        subtitle: cleanSubtitle,
        isSelected: isSelected,
        onTap: () {
          controller.changeSubtitle(item);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
