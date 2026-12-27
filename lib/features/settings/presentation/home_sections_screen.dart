import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';
import 'package:shonenx/features/discovery/providers/home_sections_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

class HomeSectionsScreen extends ConsumerStatefulWidget {
  const HomeSectionsScreen({super.key});

  @override
  ConsumerState<HomeSectionsScreen> createState() => _HomeSectionsScreenState();
}

class _HomeSectionsScreenState extends ConsumerState<HomeSectionsScreen> {
  MediaType? _filter;

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(
      contentPrefsProvider.select((p) => p.enabledMediaTypes),
    );
    final types = MediaType.values.where(enabled.contains).toList();
    final filter = types.contains(_filter) ? _filter : null;
    final sections = ref
        .watch(homeFeedSectionsProvider)
        .where((section) => filter == null || section.mediaType == filter)
        .toList();
    final notifier = ref.read(homeSectionsProvider.notifier);

    return AppScaffold(
      title: context.t.home.settingsTitle,
      actions: [
        IconButton(
          tooltip: context.t.common.reset,
          icon: const Icon(Icons.restore_rounded),
          onPressed: notifier.reset,
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (types.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  for (final type in [null, ...types])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: AppChip(
                        label: type?.displayName ?? context.t.common.all,
                        selected: filter == type,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = type),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: sections.isEmpty
                ? Center(
                    child: AppEmptyState(
                      icon: Icons.view_agenda_outlined,
                      title: context.t.home.noActiveSections,
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    buildDefaultDragHandles: false,
                    itemCount: sections.length,
                    onReorder: (oldIndex, newIndex) => notifier.reorderVisible(
                      sections.map((section) => section.id).toList(),
                      oldIndex,
                      newIndex,
                    ),
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      final row = section.homeSection!;
                      final source = section.sourceInfo;
                      final subtitle = [
                        if (filter == null) section.mediaType.displayName,
                        if (source != null) source.name,
                        if (section.isLibraryStatus)
                          row.targetTracker?.displayName ??
                              context.t.home.autoDefault,
                      ].join(' · ');
                      return SettingsGroupItem(
                        key: ValueKey(section.id),
                        index: index,
                        count: sections.length,
                        child: SettingsActionTile(
                          icon: _sectionIcon(section.type),
                          leading: source == null
                              ? null
                              : SourceAvatarIcon(source: source, size: 24),
                          title: section.getLocalizedTitle(context),
                          subtitle: subtitle.isEmpty ? null : subtitle,
                          onTap: () => AppSheet.showContent(
                            context: context,
                            builder: (_) => _EditSectionSheet(
                              type: section.mediaType,
                              section: row,
                            ),
                          ),
                          trailing: ReorderableDragStartListener(
                            index: index,
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Icon(Icons.drag_indicator_rounded),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: AppButton(
              label: context.t.home.addSection,
              icon: Icons.add_rounded,
              isExpanded: true,
              onPressed: types.isEmpty
                  ? null
                  : () => AppSheet.showContent(
                      context: context,
                      builder: (_) => _AddSectionsSheet(
                        types: types,
                        initialType: filter ?? types.first,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _sectionIcon(HomeSectionType type) => switch (type) {
  HomeSectionType.discovery => Icons.explore_outlined,
  HomeSectionType.libraryStatus => Icons.bookmark_border_rounded,
  HomeSectionType.continueMedia => Icons.history_rounded,
};

class _AddSectionsSheet extends ConsumerStatefulWidget {
  const _AddSectionsSheet({required this.types, required this.initialType});

  final List<MediaType> types;
  final MediaType initialType;

  @override
  ConsumerState<_AddSectionsSheet> createState() => _AddSectionsSheetState();
}

class _AddSectionsSheetState extends ConsumerState<_AddSectionsSheet> {
  late MediaType _type = widget.initialType;

  void _toggle(HomeSection section, HomeSection? saved) {
    final notifier = ref.read(homeSectionsProvider.notifier);
    if (saved?.disabled == false) {
      notifier.removeSection(section.id);
    } else {
      notifier.addSection((saved ?? section).copyWith(disabled: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sources = {
      for (final source in ref.watch(selectedDiscoverySourcesProvider))
        if (source.supportsType(_type) && source.canBrowse) source.key: source,
    }.values.toList();
    final saved = {
      for (final section in ref.watch(homeSectionsProvider))
        section.id: section,
    };
    final catalogs = {
      for (final section in ref.watch(homeCatalogSectionsProvider))
        if (section.targetMediaType == _type) section.id: section,
    }.values.toList();
    final progress = continueSection(_type);
    final loading = sources.any(
      (source) => ref.watch(sourceCatalogsProvider(source)).isLoading,
    );
    final failed = sources
        .where((source) => ref.watch(sourceCatalogsProvider(source)).hasError)
        .toList();

    return AppSheet(
      title: context.t.home.addSection,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.types.length > 1) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final type in widget.types)
                    AppChip(
                      label: type.displayName,
                      selected: type == _type,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            SettingsGroup(
              padding: EdgeInsets.zero,
              children: [
                SettingsActionTile(
                  title: context.t.home.continueProgress,
                  icon: _sectionIcon(HomeSectionType.continueMedia),
                  trailing: Icon(
                    saved[progress.id]?.disabled == false
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: saved[progress.id]?.disabled == false
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onTap: () => _toggle(progress, saved[progress.id]),
                ),
                SettingsActionTile(
                  title: context.t.home.libraryList,
                  icon: _sectionIcon(HomeSectionType.libraryStatus),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppSheet.showContent(
                    context: context,
                    builder: (_) => _EditSectionSheet(type: _type),
                  ),
                ),
              ],
            ),
            for (final source in sources)
              if (catalogs.any((section) => section.sourceKey == source.key)) ...[
                const SizedBox(height: 20),
                SelectionCardGroup(
                  title: source.name,
                  children: [
                    for (final section in catalogs.where(
                      (section) => section.sourceKey == source.key,
                    ))
                      SelectionCardTile(
                        title: section.title,
                        isSelected: saved[section.id]?.disabled == false,
                        onTap: () => _toggle(section, saved[section.id]),
                      ),
                  ],
                ),
              ],
            if (loading)
              const Center(
                child: AppProgressIndicator(type: AppProgressType.circular),
              ),
            if (failed.isNotEmpty)
              AppButton(
                label: context.t.common.retry,
                variant: AppButtonVariant.tonal,
                onPressed: () {
                  for (final source in failed) {
                    ref.invalidate(sourceCatalogsProvider(source));
                  }
                },
              ),
            if (catalogs.isEmpty && !loading && failed.isEmpty) ...[
              const SizedBox(height: 16),
              AppEmptyState(
                icon: Icons.explore_off_rounded,
                title: sources.isEmpty
                    ? context.t.discovery.noDiscoverySourcesSelected
                    : context.t.common.noResults,
              ),
            ],
            AppButton(
              label: context.t.source.selectSources,
              variant: AppButtonVariant.text,
              onPressed: () => DiscoverySourcesSheet.show(context),
            ),
          ],
        ),
      ),
      footer: AppButton(
        label: context.t.common.done,
        isExpanded: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _EditSectionSheet extends ConsumerStatefulWidget {
  const _EditSectionSheet({required this.type, this.section});
  final MediaType type;
  final HomeSection? section;

  @override
  ConsumerState<_EditSectionSheet> createState() => _EditSectionSheetState();
}

class _EditSectionSheetState extends ConsumerState<_EditSectionSheet> {
  late TrackedStatus _status =
      widget.section?.libraryStatus ?? TrackedStatus.watching;
  late TrackerType? _tracker = widget.section?.targetTracker;
  late final _title = TextEditingController(
    text: widget.section?.customTitle == true ? widget.section!.title : '',
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final library =
        section == null || section.type == HomeSectionType.libraryStatus;
    final type = widget.type;
    final trackers = ref
        .watch(metadataSourcesProvider)
        .where((source) => source.supportsType(type))
        .map((source) => TrackerType.tryFromId(source.id))
        .whereType<TrackerType>()
        .toSet();
    final defaultTitle = switch (section?.type) {
      HomeSectionType.discovery =>
        ref
                .watch(homeCatalogSectionsProvider)
                .where((catalog) => catalog.id == section!.id)
                .firstOrNull
                ?.title ??
            section!.title,
      HomeSectionType.continueMedia => continueSection(type).title,
      _ => _status.getLabelForMedia(type),
    };

    return AppSheet(
      title: section == null
          ? context.t.home.addSection
          : context.t.home.editSection,
      subtitle: type.displayName,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SettingsGroup(
              padding: EdgeInsets.zero,
              children: [
                if (library) ...[
                  SettingsDropdownTile<TrackedStatus>(
                    title: context.t.home.listToDisplay,
                    icon: Icons.bookmark_border_rounded,
                    value: _status,
                    items: [
                      for (final status in TrackedStatus.values.where(
                        (s) => s != TrackedStatus.unknown || s == _status,
                      ))
                        DropdownMenuItem(
                          value: status,
                          child: Text(
                            status.getLocalizedLabelForMedia(context, type),
                          ),
                        ),
                    ],
                    onChanged: (status) {
                      if (status != null) setState(() => _status = status);
                    },
                  ),
                  SettingsDropdownTile<String>(
                    title: context.t.home.dataSource,
                    icon: Icons.sync_rounded,
                    value: _tracker?.id ?? 'auto',
                    items: [
                      DropdownMenuItem(
                        value: 'auto',
                        child: Text(context.t.home.autoDefault),
                      ),
                      for (final tracker in {
                        TrackerType.local,
                        ...trackers,
                        if (_tracker != null) _tracker!,
                      })
                        DropdownMenuItem(
                          value: tracker.id,
                          child: Text(tracker.displayName),
                        ),
                    ],
                    onChanged: (tracker) => setState(
                      () => _tracker = TrackerType.tryFromId(tracker ?? 'auto'),
                    ),
                  ),
                ],
                AppTextField(
                  controller: _title,
                  decoration: InputDecoration(
                    labelText: context.t.home.sectionTitle,
                    hintText: defaultTitle,
                  ),
                ),
              ],
            ),
            if (section != null) ...[
              const SizedBox(height: 16),
              SettingsGroup(
                padding: EdgeInsets.zero,
                children: [
                  SettingsActionTile(
                    title: context.t.common.remove,
                    icon: Icons.remove_circle_outline_rounded,
                    isDestructive: true,
                    onTap: () {
                      ref
                          .read(homeSectionsProvider.notifier)
                          .removeSection(section.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      footer: AppButton(
        label: section == null
            ? context.t.home.addSection
            : context.t.common.save,
        isExpanded: true,
        onPressed: () {
          final title = _title.text.trim();
          final layout = ref.read(homeSectionsProvider.notifier);
          final row = library
              ? HomeSection(
                  id: 'library_${type.id}_${_status.name}_${_tracker?.id ?? 'auto'}',
                  title: title.isEmpty ? defaultTitle : title,
                  customTitle: title.isNotEmpty,
                  type: HomeSectionType.libraryStatus,
                  targetMediaType: type,
                  libraryStatus: _status,
                  targetTracker: _tracker,
                )
              : section.copyWith(
                  title: title.isEmpty ? defaultTitle : title,
                  customTitle: title.isNotEmpty,
                );
          if (section == null) {
            final previous = ref
                .read(homeSectionsProvider)
                .where(
                  (s) =>
                      s.type == HomeSectionType.libraryStatus &&
                      s.libraryStatus == _status &&
                      s.targetMediaType == type &&
                      s.targetTracker == _tracker,
                )
                .firstOrNull;
            if (previous == null) {
              layout.addSection(row);
            } else {
              layout.replaceSection(previous.id, row);
            }
          } else {
            layout.replaceSection(section.id, row);
          }
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
