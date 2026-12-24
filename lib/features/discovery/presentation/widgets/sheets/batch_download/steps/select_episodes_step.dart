import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';

import '../batch_download_sheet.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class SelectEpisodesStep extends ConsumerWidget {
  final BatchDownloadSheetState state;

  const SelectEpisodesStep({super.key, required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(uiPrefsProvider.select((s) => s.settingsStyle));
    final isClassic = style == SettingsStyle.classic;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      key: const ValueKey('selectEpisodes'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildPresetPill('Select All', _selectAll, cs),
              const SizedBox(width: 8),
              _buildPresetPill('Unwatched', _selectUnwatched, cs),
              const SizedBox(width: 8),
              _buildPresetPill('Range', () => _showRangeDialog(context), cs),
              const SizedBox(width: 8),
              _buildPresetPill('Next 5', () => _selectNext(5), cs),
              const SizedBox(width: 8),
              _buildPresetPill('Next 10', () => _selectNext(10), cs),
              const SizedBox(width: 8),
              _buildPresetPill('Clear', _clearSelection, cs),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              context.t.discovery.selectedEpisodes,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${state.selectedEpisodes.length} / ${state.widget.episodes.length}',
                style: textTheme.labelSmall?.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: state.widget.episodes.length,
            separatorBuilder: (_, __) => isClassic
                ? Divider(
                    height: 1,
                    color: cs.outlineVariant.withValues(alpha: 0.25),
                  )
                : const SizedBox(height: 3),
            itemBuilder: (context, index) {
              final ep = state.widget.episodes[index];
              final isSelected = state.selectedEpisodes.contains(ep);
              final isWatched = state.isEpisodeWatched(ep);
              final epNumStr = ep.number.toString().contains('.0')
                  ? ep.number.toInt().toString()
                  : ep.number.toString();

              final total = state.widget.episodes.length;
              final pos = total == 1
                  ? AppCardPosition.single
                  : index == 0
                  ? AppCardPosition.first
                  : index == total - 1
                  ? AppCardPosition.last
                  : AppCardPosition.middle;
              final radius = isClassic
                  ? BorderRadius.circular(10)
                  : pos.expressiveRadius;

              return Material(
                color: isSelected
                    ? cs.primaryContainer.withValues(alpha: 0.35)
                    : (isClassic
                          ? Colors.transparent
                          : cs.surfaceContainerHigh),
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    state.updateState(() {
                      if (isSelected) {
                        state.selectedEpisodes.remove(ep);
                      } else {
                        state.selectedEpisodes.add(ep);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ep.title?.isNotEmpty == true
                                    ? '${ep.title}'
                                    : 'Episode $epNumStr',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected ? cs.primary : cs.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    'Episode $epNumStr',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  if (isWatched) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: cs.primary.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        context.t.discovery.watched,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: cs.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? cs.primary : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? cs.primary
                                  : cs.outlineVariant,
                              width: 1.5,
                            ),
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: cs.onPrimary,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: state.selectedEpisodes.isEmpty
              ? null
              : state.goToChoosePreference,
          icon: const Icon(Icons.settings_suggest_rounded, size: 20),
          label: Text(
            'Configure Quality & Server (${state.selectedEpisodes.length})',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetPill(String label, VoidCallback onTap, ColorScheme cs) {
    return AppChip(label: label, onTap: onTap);
  }

  void _selectAll() {
    state.updateState(
      () => state.selectedEpisodes = state.widget.episodes.toSet(),
    );
  }

  void _selectUnwatched() {
    state.updateState(() {
      state.selectedEpisodes = state.widget.episodes
          .where((e) => !state.isEpisodeWatched(e))
          .toSet();
    });
  }

  void _selectNext(int count) {
    final sorted = state.widget.episodes.toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    final unwatched = sorted.where((e) => !state.isEpisodeWatched(e)).toList();
    final list = unwatched.isNotEmpty ? unwatched : sorted;
    state.updateState(() {
      state.selectedEpisodes = list.take(count).toSet();
    });
  }

  void _clearSelection() {
    state.updateState(() => state.selectedEpisodes.clear());
  }

  void _showRangeDialog(BuildContext context) {
    final sorted = state.widget.episodes.toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    if (sorted.isEmpty) return;

    final unwatched = sorted.where((e) => !state.isEpisodeWatched(e));
    final initialStart = unwatched.isNotEmpty
        ? unwatched.first.number
        : sorted.first.number;
    final initialEnd = sorted.last.number;

    final startCtrl = TextEditingController(
      text: initialStart.toString().contains('.0')
          ? initialStart.toInt().toString()
          : initialStart.toString(),
    );
    final endCtrl = TextEditingController(
      text: initialEnd.toString().contains('.0')
          ? initialEnd.toInt().toString()
          : initialEnd.toString(),
    );

    AppDialog.show(
      context: context,
      title: context.t.discovery.selectEpisodeRange,
      child: StatefulBuilder(
        builder: (context, setState) {
          final cs = Theme.of(context).colorScheme;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter start and end episode numbers (available: ${sorted.first.number} to ${sorted.last.number}):',
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: startCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.t.discovery.fromEpisode,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '—',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: AppTextField(
                      controller: endCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.t.discovery.toEpisode,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      actions: [
        AppButton(
          label: context.t.common.cancel,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: context.t.discovery.applyRange,
          size: AppButtonSize.small,
          onPressed: () {
            final start =
                double.tryParse(startCtrl.text.trim()) ?? initialStart;
            final end = double.tryParse(endCtrl.text.trim()) ?? initialEnd;
            final minNum = start <= end ? start : end;
            final maxNum = start <= end ? end : start;

            final matched = sorted
                .where((e) => e.number >= minNum && e.number <= maxNum)
                .toSet();
            state.updateState(() {
              state.selectedEpisodes = matched;
            });
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
