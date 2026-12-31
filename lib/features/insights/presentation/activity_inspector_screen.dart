import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';

import '../activity_recorder.dart';
import '../activity_session.dart';
import '../insights_repository.dart';

final _savedActivityProvider =
    StreamProvider.autoDispose<List<ActivitySession>>(
      (ref) => ref.watch(insightsRepositoryProvider).watch(),
    );

enum _ActivityFilter {
  all('All'),
  video('Video'),
  manga('Manga'),
  novel('Novel');

  final String label;
  const _ActivityFilter(this.label);

  bool matches(ActivitySession row) => switch (this) {
    all => true,
    video => _isVideo(row.mediaType),
    manga => row.mediaType == 'manga',
    novel => row.mediaType == 'novel',
  };
}

bool _isVideo(String type) => type != 'manga' && type != 'novel';

String _typeLabel(String type) => switch (type) {
  'tv' => 'TV',
  'anime' => 'Anime',
  'movie' => 'Movie',
  'manga' => 'Manga',
  'novel' => 'Novel',
  _ => 'Video',
};

String _duration(int milliseconds) {
  final seconds = Duration(milliseconds: milliseconds).inSeconds;
  final hours = seconds ~/ 3600;
  final minutes = seconds ~/ 60 % 60;
  final rest = seconds % 60;
  return hours > 0 ? '${hours}h ${minutes}m ${rest}s' : '${minutes}m ${rest}s';
}

String _itemLabel(String type, int? season, double? number) {
  final parts = [_typeLabel(type)];
  if (season != null) parts.add('S$season');
  if (number != null && type != 'movie') {
    final item = number == number.roundToDouble() ? number.toInt() : number;
    parts.add('${_isVideo(type) ? 'Ep' : 'Ch'} $item');
  }
  return parts.join(' · ');
}

class ActivityInspectorScreen extends ConsumerStatefulWidget {
  const ActivityInspectorScreen({super.key});

  @override
  ConsumerState<ActivityInspectorScreen> createState() =>
      _ActivityInspectorScreenState();
}

class _ActivityInspectorScreenState
    extends ConsumerState<ActivityInspectorScreen> {
  bool _preview = false;
  late final _previewRows = _sampleSessions;
  _ActivityFilter _filter = _ActivityFilter.all;

  @override
  Widget build(BuildContext context) {
    final rows = _preview
        ? AsyncData(_previewRows)
        : ref.watch(_savedActivityProvider);
    return AppScaffold(
      title: 'Activity Inspector',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Wrap(
                  spacing: 8,
                  children: [
                    AppChip(
                      label: 'Recorded',
                      selected: !_preview,
                      onSelected: (_) => setState(() => _preview = false),
                    ),
                    AppChip(
                      label: 'Sample data',
                      selected: _preview,
                      onSelected: (_) => setState(() => _preview = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: rows.when(
                  loading: () => const Center(
                    child: AppProgressIndicator(type: AppProgressType.circular),
                  ),
                  error: (error, _) => AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Unable to load activity',
                    subtitle: error.toString(),
                    action: AppButton(
                      label: 'Retry',
                      onPressed: () => ref.invalidate(_savedActivityProvider),
                    ),
                  ),
                  data: (sessions) => _buildSessions(context, sessions),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessions(BuildContext context, List<ActivitySession> sessions) {
    final visible = sessions.where(_filter.matches).toList()
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
    final total = visible.fold<int>(
      0,
      (sum, row) => sum + row.activeDurationMs,
    );
    final count = visible.map((row) => row.sessionId).toSet().length;
    return ListView.builder(
      padding: AppPageInsets.scroll(context),
      itemCount: visible.isEmpty ? 2 : visible.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_preview)
                _ActivityPanel(
                  status: 'Sample data · never saved',
                  enabled: true,
                  active: [_sampleActive],
                )
              else
                const _LiveActivityPanel(),
              const SizedBox(height: 24),
              Text(
                _preview ? 'Sample segments' : 'Saved segments',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '$count sessions · ${visible.length} segments · ${_duration(total)} active',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final filter in _ActivityFilter.values)
                    AppChip(
                      label: filter.label,
                      selected: filter == _filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          );
        }
        if (visible.isEmpty) {
          return const AppEmptyState(
            icon: Icons.history_rounded,
            title: 'No saved segments',
            subtitle: 'Activity appears after a checkpoint, pause or exit.',
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: _SegmentTile(row: visible[index - 1], preview: _preview),
        );
      },
    );
  }
}

class _LiveActivityPanel extends ConsumerStatefulWidget {
  const _LiveActivityPanel();

  @override
  ConsumerState<_LiveActivityPanel> createState() => _LiveActivityPanelState();
}

class _LiveActivityPanelState extends ConsumerState<_LiveActivityPanel> {
  late final Timer _timer;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _checkpoint(InsightsRepository repository) async {
    setState(() => _saving = true);
    try {
      await repository.checkpoint();
      if (mounted) AppSnackbar.info(context, 'Checkpoint requested');
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Checkpoint failed');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(insightsRepositoryProvider);
    final prefs = ref.watch(securityPrefsProvider);
    final active = repo.activeActivity;
    return _ActivityPanel(
      status: prefs.incognitoMode
          ? 'Incognito · recording paused'
          : repo.enabled
          ? 'Recording enabled'
          : 'Recording disabled',
      enabled: repo.enabled,
      active: active,
      checkpoint: active.isEmpty || !repo.enabled || _saving
          ? null
          : () => _checkpoint(repo),
      saving: _saving,
      showCheckpoint: true,
    );
  }
}

class _ActivityPanel extends StatelessWidget {
  final String status;
  final bool enabled;
  final List<ActivityDebugState> active;
  final VoidCallback? checkpoint;
  final bool saving;
  final bool showCheckpoint;

  const _ActivityPanel({
    required this.status,
    required this.enabled,
    required this.active,
    this.checkpoint,
    this.saving = false,
    this.showCheckpoint = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppCardGroup(
      gap: 4,
      padding: EdgeInsets.zero,
      children: [
        AppCardSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    enabled
                        ? Icons.fiber_manual_record_rounded
                        : Icons.pause_circle_outline_rounded,
                    color: enabled ? colors.primary : colors.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(status, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                active.isEmpty
                    ? 'No current session'
                    : '${active.length} current session(s)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (showCheckpoint) ...[
                const SizedBox(height: 12),
                AppButton(
                  label: 'Checkpoint now',
                  icon: Icons.save_outlined,
                  variant: AppButtonVariant.tonal,
                  size: AppButtonSize.small,
                  isLoading: saving,
                  onPressed: checkpoint,
                ),
              ],
            ],
          ),
        ),
        for (final state in active)
          AppCardSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.item.title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _itemLabel(
                    state.item.mediaType,
                    state.item.season,
                    state.item.itemNumber,
                  ),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text(
                  _duration(state.activeDurationMs),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(state.sampling ? 'Recording active' : 'Waiting or paused'),
                const SizedBox(height: 8),
                Text(
                  _isVideo(state.item.mediaType)
                      ? 'Content progressed: ${_duration(state.contentConsumedMs)}'
                      : state.item.mediaType == 'manga'
                      ? 'Pages observed: ${state.pagesRead}'
                      : 'Reading time only',
                ),
                Text(state.completed ? 'Completed' : 'Not completed'),
                SelectableText(
                  'Session: ${state.sessionId}',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  state.pending
                      ? 'Uncheckpointed activity'
                      : 'No uncheckpointed activity',
                ),
                if (state.checkpointAge != null)
                  Text(
                    'Last checkpoint request: ${state.checkpointAge!.inSeconds}s ago',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SegmentTile extends StatelessWidget {
  final ActivitySession row;
  final bool preview;
  const _SegmentTile({required this.row, required this.preview});

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm:ss').format(row.startedAt.toLocal());
    final item = _itemLabel(row.mediaType, row.season, row.itemNumber);
    return SettingsActionTile(
      icon: _isVideo(row.mediaType)
          ? Icons.play_circle_outline_rounded
          : Icons.menu_book_outlined,
      title: row.title,
      titleMaxLines: 2,
      subtitle:
          '$item · ${row.localDay} $time${row.completed ? ' · Completed' : ''}',
      trailing: Text(_duration(row.activeDurationMs)),
      onTap: () => _showDetails(context),
    );
  }

  void _showDetails(BuildContext context) {
    final format = DateFormat('yyyy-MM-dd HH:mm:ss');
    final fields = <String, String>{
      'Media': _itemLabel(row.mediaType, row.season, row.itemNumber),
      'Local day': row.localDay,
      'Started (local)': format.format(row.startedAt.toLocal()),
      'Ended (local)': format.format(row.endedAt.toLocal()),
      'Active time': '${row.activeDurationMs} ms',
      if (_isVideo(row.mediaType))
        'Content progressed': '${row.contentConsumedMs} ms',
      if (row.mediaType == 'manga') 'Pages observed': '${row.pagesRead}',
      'Completed': row.completed ? 'Yes' : 'No',
      'Session ID': row.sessionId,
      'Segment key': row.key,
      'Media key': row.mediaKey,
      if (row.itemId != null) 'Item ID': row.itemId!,
    };
    AppSheet.show(
      context: context,
      title: row.title,
      subtitle: preview ? 'Sample activity segment' : 'Saved activity segment',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final entry in fields.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    SelectableText(entry.value),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const _sampleItem = ActivityItem(
  mediaKey: 'sample:anime',
  mediaType: 'anime',
  title: 'Sample anime',
  season: 1,
  itemNumber: 4,
);

final ActivityDebugState _sampleActive = (
  item: _sampleItem,
  sessionId: 'sample-live',
  activeDurationMs: 754000,
  contentConsumedMs: 1131000,
  pagesRead: 0,
  completed: false,
  sampling: true,
  pending: true,
  checkpointAge: const Duration(seconds: 8),
);

List<ActivitySession> get _sampleSessions => [
  _sampleRow(
    'sample-1',
    'Sample anime',
    'anime',
    3,
    1260000,
    1260000,
    0,
    true,
    2,
  ),
  _sampleRow('sample-2', 'Sample manga', 'manga', 12, 420000, 0, 18, true, 1),
  _sampleRow('sample-3', 'Sample novel', 'novel', 8, 1050000, 0, 0, false, 0),
];

ActivitySession _sampleRow(
  String id,
  String title,
  String type,
  double item,
  int active,
  int content,
  int pages,
  bool completed,
  int daysAgo,
) {
  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day - daysAgo, 18);
  final start = end.subtract(Duration(milliseconds: active));
  return ActivitySession()
    ..key = '$id:0'
    ..sessionId = id
    ..mediaKey = 'sample:$type'
    ..mediaType = type
    ..title = title
    ..itemNumber = item
    ..localDay = DateFormat('yyyy-MM-dd').format(start)
    ..startedAt = start
    ..endedAt = end
    ..activeDurationMs = active
    ..contentConsumedMs = content
    ..pagesRead = pages
    ..completed = completed;
}
