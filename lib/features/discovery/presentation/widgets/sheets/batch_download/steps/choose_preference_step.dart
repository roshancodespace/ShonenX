
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/services/one_dm_service.dart';
import 'package:shonenx/core/utils/subtitle_extractor.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

import '../batch_download_sheet.dart';

class ChoosePreferenceStep extends StatelessWidget {
  final BatchDownloadSheetState state;

  const ChoosePreferenceStep({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isFallback = state.currentStep == BatchStep.preferenceFallbackPrompt;
    final epNumStr =
        state.referenceEpisode?.number.toString().contains('.0') == true
        ? state.referenceEpisode?.number.toInt().toString()
        : state.referenceEpisode?.number.toString();

    return Column(
      key: const ValueKey('choosePreference'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCardGroup(
          padding: EdgeInsets.zero,
          children: [
            Builder(
              builder: (context) => Material(
                color: isFallback
                    ? cs.errorContainer.withValues(alpha: 0.35)
                    : cs.surfaceContainerLow,
                borderRadius: AppCardScope.radiusOf(context),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isFallback
                            ? Icons.warning_amber_rounded
                            : Icons.auto_awesome_rounded,
                        color: isFallback ? cs.error : cs.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isFallback
                                  ? 'Preference Missing for Episode $epNumStr'
                                  : 'Template Reference: Episode $epNumStr',
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isFallback ? cs.error : cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isFallback
                                  ? 'Please choose a new server & quality for the remaining ${state.sortedSelected.length - state.currentIndex} episodes.'
                                  : 'Select your preferred server and quality for all ${state.selectedEpisodes.length} selected episodes.',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.serversError != null)
                  Text(
                    'Error loading servers: ${state.serversError}',
                    style: TextStyle(color: cs.error),
                  )
                else if (state.availableServers == null)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    ),
                  )
                else if (state.availableServers!.isEmpty)
                  Text(
                    context.t.discovery.noServersAvailable,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  )
                else
                  SelectionCardGroup(
                    title: 'Select Server',
                    children: [
                      for (final server in state.availableServers!)
                        SelectionCardTile(
                          leading: Icon(
                            Icons.dns_outlined,
                            size: 18,
                            color: state.selectedServer == server
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          title: server.name,
                          subtitle: server.type.displayName,
                          isSelected: state.selectedServer == server,
                          onTap: () {
                            if (state.referenceEpisode != null) {
                              state.fetchStreamsForReference(
                                state.referenceEpisode!,
                                server,
                              );
                            }
                          },
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                if (state.loadingStreams)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    ),
                  )
                else if (state.streamsError != null)
                  Text(
                    'Error loading qualities: ${state.streamsError}',
                    style: TextStyle(color: cs.error),
                  )
                else if (state.availableStreams == null ||
                    state.availableStreams!.isEmpty)
                  Text(
                    context.t.discovery.noStreamLinksFoundForThisServer,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  )
                else
                  SelectionCardGroup(
                    title: 'Select Video Quality',
                    children: [
                      for (final stream in state.availableStreams!)
                        SelectionCardTile(
                          leading: Icon(
                            Icons.high_quality_rounded,
                            size: 18,
                            color: state.selectedStream == stream
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          title: stream.displayTitle,
                          isSelected: state.selectedStream == stream,
                          onTap: () {
                            state.updateState(
                              () => state.selectedStream = stream,
                            );
                          },
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                if (state.loadingSubtitles)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: AppProgressIndicator(
                          type: AppProgressType.circular,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                  )
                else if (state.availableSubtitles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      context.t.discovery.noSubtitlesAvailableForThisEpisode,
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12.5,
                      ),
                    ),
                  )
                else
                  Builder(
                    builder: (context) {
                      final uniqueTemplateSubs = <String, SubtitleTrack>{};
                      for (final sub in state.availableSubtitles) {
                        final label = SubtitleExtractor.formatDisplayTitle(sub);
                        uniqueTemplateSubs.putIfAbsent(label, () => sub);
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 10),
                            child: Text(
                              context.t.discovery.subtitleMatchingTemplate,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: cs.primary,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: uniqueTemplateSubs.keys.map((subLabel) {
                              final isSelected = state.selectedSubtitleLabels
                                  .contains(subLabel);
                              return AppChip(
                                label: subLabel,
                                selected: isSelected,
                                showCheckmark: true,
                                onSelected: (selected) {
                                  state.updateState(() {
                                    if (selected) {
                                      state.selectedSubtitleLabels.add(
                                        subLabel,
                                      );
                                    } else {
                                      state.selectedSubtitleLabels.remove(
                                        subLabel,
                                      );
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (context) {
            final isOneDMInstalledAsync = state.ref.watch(
              isOneDMInstalledProvider,
            );
            final isOneDMInstalled = isOneDMInstalledAsync.value ?? false;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: isFallback
                      ? 'Resume Downloading'
                      : 'Start Batch Download (${state.selectedEpisodes.length})',
                  icon: isFallback
                      ? Icons.play_arrow_rounded
                      : Icons.download_rounded,
                  isExpanded: true,
                  borderRadius: 14,
                  onPressed:
                      (state.selectedServer == null ||
                          state.selectedStream == null)
                      ? null
                      : () => state.startQueueLoop(fromIndexZero: !isFallback),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (!isFallback) ...[
                      Expanded(
                        child: AppButton(
                          label: context.t.common.back,
                          variant: AppButtonVariant.outlined,
                          isExpanded: true,
                          borderRadius: 14,
                          onPressed: () => state.updateState(
                            () => state.currentStep = BatchStep.selectEpisodes,
                          ),
                        ),
                      ),
                      if (isOneDMInstalled && Platform.isAndroid)
                        const SizedBox(width: 12),
                    ],
                    if (isOneDMInstalled && Platform.isAndroid)
                      Expanded(
                        child: AppButton(
                          label: '1DM Batch',
                          icon: Icons.cloud_download_outlined,
                          variant: AppButtonVariant.outlined,
                          isExpanded: true,
                          borderRadius: 14,
                          onPressed:
                              (state.selectedServer == null ||
                                  state.selectedStream == null)
                              ? null
                              : () => state.startQueueLoop(
                                  fromIndexZero: !isFallback,
                                  overrideOneDM: true,
                                ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
