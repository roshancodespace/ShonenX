import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class EditTrackerSheet extends ConsumerStatefulWidget {
  final UnifiedMedia media;
  final TrackedListItem initialItem;
  final TrackingService tracker;
  final String? trackingId;

  const EditTrackerSheet({
    super.key,
    required this.media,
    required this.initialItem,
    required this.tracker,
    this.trackingId,
  });

  @override
  ConsumerState<EditTrackerSheet> createState() => _EditTrackerSheetState();
}

class _EditTrackerSheetState extends ConsumerState<EditTrackerSheet> {
  late TrackedStatus _status;
  late double _progress;
  late double _score;
  bool _isSaving = false;

  bool get _isTraktShow =>
      widget.tracker.type == TrackerType.trakt &&
      widget.media.type != MediaType.MOVIE;

  bool get _needsTraktSignal =>
      _isTraktShow &&
      _status != TrackedStatus.planning &&
      _progress <= 0 &&
      _score <= 0;

  @override
  void initState() {
    super.initState();
    _status = widget.initialItem.status == TrackedStatus.unknown
        ? (_isTraktShow ? TrackedStatus.planning : TrackedStatus.watching)
        : widget.initialItem.status;
    _progress = widget.initialItem.progress;
    _score = widget.initialItem.score ?? 0.0;
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);

    try {
      if (!(await widget.tracker.isAuthenticated)) {
        throw Exception('Not authenticated');
      }

      final effectiveTrackingId =
          widget.trackingId ??
          resolveTrackingIdFromMedia(
            trackerType: widget.tracker.type,
            media: widget.media,
          ) ??
          widget.media.id;

      await widget.tracker.updateListItem(
        media: widget.media,
        trackingId: effectiveTrackingId,
        status: _status,
        progress: _progress,
        score: _score,
      );

      ref.invalidate(
        mediaTrackingProvider(TrackingQuery(widget.tracker.type, widget.media)),
      );

      ref.invalidate(cloudLibraryProvider);

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error saving: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxEpisodes = widget.media.episodes;

    return AppSheet(
      title: context.t.tracking.editTracking,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t.discovery.status,
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          AppDropdown<TrackedStatus>(
            value: _status == TrackedStatus.unknown ? null : _status,
            hint: 'Select Status',
            items: TrackedStatus.values
                .where((s) => s != TrackedStatus.unknown)
                .map(
                  (s) => DropdownMenuItem<TrackedStatus>(
                    value: s,
                    child: Text(s.getLabelForMedia(widget.media.type)),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _status = val;
                  if (val == TrackedStatus.completed && maxEpisodes != null) {
                    _progress = maxEpisodes.toDouble();
                  }
                });
              }
            },
          ),
          const SizedBox(height: 24),
          Text(
            context.t.tracking.progress,
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onLongPress: () {
                  if (_progress > 0) {
                    setState(() => _progress = 0);
                  }
                },
                child: AppIconButton(
                  size: 40,
                  radius: 14,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  foregroundColor: Theme.of(context)
                      .colorScheme
                      .onPrimaryContainer,
                  onPressed: _progress > 0
                      ? () => setState(() => _progress--)
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    AppSheet.show(
                      context: context,
                      title: context.t.tracking.editProgress,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                IntrinsicWidth(
                                  child: AppTextField(
                                    autofocus: true,
                                    controller: TextEditingController(
                                      text: _progress.toInt().toString(),
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                    onChanged: (v) {
                                      if (v.isNotEmpty) {
                                        setState(
                                          () => _progress = double.parse(v),
                                        );
                                      }
                                    },
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                  ),
                                ),
                                Text(
                                  '  /  ${maxEpisodes ?? '??'}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outline,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            AppButton(
                              label: context.t.common.save,
                              size: AppButtonSize.large,
                              isExpanded: true,
                              onPressed: () => context.pop(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      '${_progress.toInt()} ${maxEpisodes != null ? '/ $maxEpisodes' : ''}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onLongPress: () {
                  if (maxEpisodes != null) {
                    setState(() => _progress = maxEpisodes.toDouble());
                  }
                },
                child: AppIconButton(
                  size: 40,
                  radius: 14,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  foregroundColor: Theme.of(context)
                      .colorScheme
                      .onPrimaryContainer,
                  onPressed: (maxEpisodes == null || _progress < maxEpisodes)
                      ? () => setState(() => _progress++)
                      : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.t.tracking.score,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              Text(
                _score > 0 ? _score.toStringAsFixed(1) : 'Unscored',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          AppSlider(
            value: _score,
            min: 0,
            max: 10,
            divisions: 100,
            trackHeight: 8.0,
            thumbHeight: 24.0,
            showStopIndicator: false,
            onChanged: (val) => setState(() => _score = val),
          ),
          if (_needsTraktSignal) ...[
            const SizedBox(height: 16),
            Text(
              'Trakt requires at least 1 watched episode, a rating, or Plan to Watch status.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: context.t.discord.saveChanges,
            isLoading: _isSaving,
            isExpanded: true,
            onPressed: _isSaving || _needsTraktSignal ? null : _save,
          ),
        ],
      ),
    );
  }
}
