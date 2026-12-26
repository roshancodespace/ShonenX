import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/home_sections_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class HomeSectionsScreen extends ConsumerStatefulWidget {
  const HomeSectionsScreen({super.key});

  @override
  ConsumerState<HomeSectionsScreen> createState() => _HomeSectionsScreenState();
}

class _HomeSectionsScreenState extends ConsumerState<HomeSectionsScreen> {
  bool _reorder = false;

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(homeSectionsProvider);
    final sources = ref.watch(selectedDiscoverySourcesProvider);
    final enabledTypes = ref.watch(
      contentPrefsProvider.select((p) => p.enabledMediaTypes),
    );
    final notifier = ref.read(homeSectionsProvider.notifier);
    final groups = <String, List<SourceInfo>>{};
    for (final source in sources) {
      groups.putIfAbsent(source.key, () => []).add(source);
    }
    bool visible(HomeSection row) =>
        enabledTypes.contains(row.targetMediaType ?? MediaType.ANIME) &&
        (row.type != HomeSectionType.discovery ||
            sources.any((s) => s.matchesKey(row.sourceKey ?? '')));
    final visibleRows = sections.where(visible).toList();
    final ordered = visibleRows.where((s) => !s.disabled).toList();

    return AppScaffold(
      title: context.t.home.settingsTitle,
      actions: [
        IconButton(
          tooltip: context.t.common.reset,
          icon: const Icon(Icons.restore_rounded),
          onPressed: notifier.reset,
        ),
        IconButton(
          tooltip: 'Add library section',
          icon: const Icon(Icons.add_rounded),
          onPressed: () => AppSheet.showContent(
            context: context,
            builder: (_) => const _LibrarySectionSheet(),
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AppButtonGroup<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Catalogs'),
                  icon: Icon(Icons.view_list_rounded),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Reorder'),
                  icon: Icon(Icons.swap_vert_rounded),
                ),
              ],
              selected: {_reorder},
              expandSegments: true,
              onSelectionChanged: (values) =>
                  setState(() => _reorder = values.first),
            ),
          ),
          Expanded(
            child: _reorder
                ? ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    buildDefaultDragHandles: false,
                    itemCount: ordered.length,
                    onReorder: (oldIndex, newIndex) {
                      final rows = [...ordered];
                      final item = rows.removeAt(oldIndex);
                      if (newIndex > oldIndex) newIndex--;
                      rows.insert(newIndex, item);
                      final ids = ordered.map((s) => s.id).toSet();
                      final next = rows.iterator;
                      notifier.setSections([
                        for (final section in sections)
                          if (ids.contains(section.id) && next.moveNext())
                            next.current
                          else
                            section,
                      ]);
                    },
                    itemBuilder: (context, index) {
                      final row = ordered[index];
                      final source = sources
                          .where((s) => s.matchesKey(row.sourceKey ?? ''))
                          .firstOrNull;
                      return ListTile(
                        key: ValueKey(row.id),
                        leading: source == null
                            ? const Icon(Icons.history_rounded)
                            : SourceAvatarIcon(source: source, size: 24),
                        title: Text(row.title),
                        subtitle: source == null ? null : Text(source.name),
                        trailing: ReorderableDragStartListener(
                          index: index,
                          child: const Icon(Icons.drag_indicator_rounded),
                        ),
                      );
                    },
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      if (groups.isEmpty)
                        AppEmptyState(
                          icon: Icons.explore_off_rounded,
                          title: context.t.discovery.noDiscoverySourcesSelected,
                          action: AppButton(
                            label: context.t.source.selectSources,
                            onPressed: () =>
                                DiscoverySourcesSheet.show(context),
                          ),
                        ),
                      for (final group in groups.values)
                        _SourceSections(
                          sources: group,
                          rows: visibleRows
                              .where(
                                (s) =>
                                    group.first.matchesKey(s.sourceKey ?? ''),
                              )
                              .toList(),
                        ),
                      _title(
                        context,
                        'Your activity',
                        const Icon(Icons.history_rounded),
                      ),
                      SettingsGroup(
                        children: [
                          for (final section in visibleRows.where(
                            (s) => s.type != HomeSectionType.discovery,
                          ))
                            _sectionTile(context, section, notifier),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: context.t.source.selectSources,
                        variant: AppButtonVariant.tonal,
                        onPressed: () => DiscoverySourcesSheet.show(context),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

Widget _title(BuildContext context, String title, Widget icon) => Padding(
  padding: const EdgeInsets.only(top: 16, bottom: 8),
  child: Row(
    children: [
      icon,
      const SizedBox(width: 8),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
    ],
  ),
);

Widget _sectionTile(
  BuildContext context,
  HomeSection section,
  HomeSectionsNotifier notifier,
) => SettingsSwitchTile(
  title: section.title,
  subtitle: section.targetMediaType?.displayName,
  value: !section.disabled,
  onChanged: (enabled) =>
      notifier.updateSection(section.copyWith(disabled: !enabled)),
  onInfoCallback: section.type != HomeSectionType.libraryStatus
      ? null
      : () => AppSheet.showContent(
          context: context,
          builder: (_) => _LibrarySectionSheet(section: section),
        ),
);

class _SourceSections extends ConsumerWidget {
  const _SourceSections({required this.sources, required this.rows});
  final List<SourceInfo> sources;
  final List<HomeSection> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogs = sources
        .map((s) => ref.watch(sourceCatalogsProvider(s)))
        .toList();
    final notifier = ref.read(homeSectionsProvider.notifier);
    final source = sources.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(
          context,
          source.name,
          SourceAvatarIcon(source: source, size: 28),
        ),
        if (rows.isNotEmpty)
          SettingsGroup(
            children: rows
                .map((row) => _sectionTile(context, row, notifier))
                .toList(),
          )
        else if (catalogs.any((c) => c.isLoading))
          const Center(
            child: AppProgressIndicator(type: AppProgressType.circular),
          )
        else if (catalogs.any((c) => c.hasError))
          TextButton(
            onPressed: () {
              for (final s in sources) {
                ref.invalidate(sourceCatalogsProvider(s));
              }
            },
            child: Text(context.t.common.retry),
          )
        else
          const ListTile(title: Text('No home catalogs')),
      ],
    );
  }
}

class _LibrarySectionSheet extends ConsumerStatefulWidget {
  const _LibrarySectionSheet({this.section});
  final HomeSection? section;

  @override
  ConsumerState<_LibrarySectionSheet> createState() =>
      _LibrarySectionSheetState();
}

class _LibrarySectionSheetState extends ConsumerState<_LibrarySectionSheet> {
  MediaType _mediaType = MediaType.ANIME;
  TrackedStatus _status = TrackedStatus.watching;
  TrackerType? _tracker;
  final _title = TextEditingController();

  @override
  void initState() {
    super.initState();
    final section = widget.section;
    if (section == null) return;
    _title.text = section.title;
    _mediaType = section.targetMediaType ?? MediaType.ANIME;
    _status = section.libraryStatus ?? TrackedStatus.watching;
    _tracker = section.targetTracker;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: widget.section == null
        ? context.t.home.addSection
        : context.t.home.editSection,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsGroup(
          children: [
            SettingsDropdownTile<MediaType>(
              title: context.t.home.mediaType,
              icon: Icons.category_outlined,
              value: _mediaType,
              items: [
                for (final type in MediaType.values)
                  DropdownMenuItem(value: type, child: Text(type.displayName)),
              ],
              onChanged: (type) {
                if (type != null) setState(() => _mediaType = type);
              },
            ),
            SettingsDropdownTile<TrackedStatus>(
              title: context.t.home.listToDisplay,
              icon: Icons.bookmark_border_rounded,
              value: _status,
              items: [
                for (final status in TrackedStatus.values.where(
                  (s) => s != TrackedStatus.unknown,
                ))
                  DropdownMenuItem(
                    value: status,
                    child: Text(status.getLabelForMedia(_mediaType)),
                  ),
              ],
              onChanged: (status) {
                if (status != null) setState(() => _status = status);
              },
            ),
            SettingsDropdownTile<TrackerType?>(
              title: context.t.home.dataSource,
              icon: Icons.sync_rounded,
              value: _tracker,
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(context.t.home.autoDefault),
                ),
                for (final tracker in TrackerType.values)
                  DropdownMenuItem(
                    value: tracker,
                    child: Text(tracker.displayName),
                  ),
              ],
              onChanged: (tracker) => setState(() => _tracker = tracker),
            ),
            AppTextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: context.t.home.sectionTitle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppButton(
          label: widget.section == null
              ? context.t.home.addSection
              : context.t.common.save,
          onPressed: () {
            final title = _title.text.trim();
            final previous = widget.section;
            final row = HomeSection(
              id:
                  previous?.id ??
                  'library_${_mediaType.id}_${_status.name}_${_tracker?.id ?? 'auto'}',
              title: title.isEmpty
                  ? _status.getLabelForMedia(_mediaType)
                  : title,
              type: HomeSectionType.libraryStatus,
              targetMediaType: _mediaType,
              libraryStatus: _status,
              targetTracker: _tracker,
              disabled: previous?.disabled ?? false,
            );
            final layout = ref.read(homeSectionsProvider.notifier);
            if (previous == null) {
              layout.addSection(row);
            } else {
              layout.updateSection(row);
            }
            Navigator.of(context).pop();
          },
        ),
        if (widget.section != null)
          AppButton(
            label: context.t.common.remove,
            variant: AppButtonVariant.destructive,
            onPressed: () {
              ref
                  .read(homeSectionsProvider.notifier)
                  .removeSection(widget.section!.id);
              Navigator.of(context).pop();
            },
          ),
      ],
    ),
  );
}
