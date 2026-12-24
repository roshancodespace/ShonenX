
import 'dart:async';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/manual_match_list.dart';

import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class ManualTrackerMatchSheet extends ConsumerStatefulWidget {
  final String mediaTitle;
  final MediaType type;
  final TrackerType targetTracker;

  const ManualTrackerMatchSheet({
    super.key,
    required this.mediaTitle,
    required this.type,
    required this.targetTracker,
  });

  @override
  ConsumerState<ManualTrackerMatchSheet> createState() =>
      _ManualTrackerMatchSheetState();
}

class _ManualTrackerMatchSheetState
    extends ConsumerState<ManualTrackerMatchSheet> {
  late TextEditingController _controller;
  Timer? _debounceTimer;

  List<UnifiedMedia>? _results;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.mediaTitle);
    _search(widget.mediaTitle);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _search(query);
    });
  }

  Future<void> _search(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    setState(() {
      _isLoading = true;
      _results = null;
    });

    try {
      final trackers = ref.read(availableTrackersProvider);
      final trackerService = trackers.firstWhere(
        (t) => t.type == widget.targetTracker,
      );
      if (trackerService is RemoteTracker) {
        final results = await trackerService.searchMedia(
          cleanQuery,
          type: widget.type,
        );
        if (mounted) {
          setState(
            () => _results = results
                .map(
                  (r) => UnifiedMedia(
                    id: r.id,
                    type: widget.type,
                    title: r.title,
                    cover: r.cover,
                  ),
                )
                .toList(),
          );
        }
      } else {
        if (mounted) setState(() => _results = []);
      }
    } catch (e, st) {
      AppLogger.scope('ManualTrackerMatchSheet').e(
        'Search failed for "$cleanQuery" on ${widget.targetTracker.displayName}',
        e,
        st,
      );
      if (mounted) setState(() => _results = []);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onSelect(UnifiedMedia result) async {
    final provider = mediaPreferenceProvider(
      MediaArgs.fromTitle(widget.mediaTitle, type: widget.type),
    );
    final subscription = ref.listenManual(provider, (_, _) {});
    try {
      await ref.read(provider.future);
      if (!mounted) return;
      final notifier = ref.read(provider.notifier);
      await notifier.setPreferredTracker(widget.targetTracker);
      if (!mounted) return;
      await notifier.setTrackerMediaId(result.id);
      if (mounted) context.pop(true);
    } finally {
      subscription.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: context.t.details.manualMatch,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText:
                  'Search ${widget.type == MediaType.MANGA ? 'Manga' : 'Anime'}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              suffixIcon: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: AppProgressIndicator(
                          type: AppProgressType.circular,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  : AppIconButton(
                      icon: const Icon(Icons.search_rounded),
                      tooltip: context.t.common.search,
                      onPressed: () => _search(_controller.text),
                    ),
            ),
            onChanged: _onSearchChanged,
            onSubmitted: _search,
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ManualMatchList(
              results: _results,
              isLoading: _isLoading,
              onMatchSelected: _onSelect,
            ),
          ),
        ],
      ),
    );
  }
}
