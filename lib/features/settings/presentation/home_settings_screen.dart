import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/home_layout_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';

enum _SectionAction { edit, delete }

class HomeSettingsScreen extends ConsumerStatefulWidget {
  const HomeSettingsScreen({super.key});

  @override
  ConsumerState<HomeSettingsScreen> createState() => _HomeSettingsScreenState();
}

class _HomeSettingsScreenState extends ConsumerState<HomeSettingsScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(_refreshSearch);
  }

  void _refreshSearch() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _showOptions(
    BuildContext context,
    WidgetRef ref,
    HomeSection section,
    List<HomeSection> sections,
  ) async {
    final l10n = context.l10n;
    final action = await AppSheet.show<_SectionAction>(
      context: context,
      title: section.title,
      child: Builder(
        builder: (sheetContext) => SettingsGroup(
          padding: EdgeInsets.zero,
          children: [
            SettingsActionTile(
              icon: Icons.edit_rounded,
              title: l10n.commonEdit,
              onTap: () => Navigator.of(sheetContext).pop(_SectionAction.edit),
            ),
            SettingsActionTile(
              icon: Icons.delete_outline_rounded,
              title: l10n.commonDelete,
              isDestructive: true,
              onTap: () =>
                  Navigator.of(sheetContext).pop(_SectionAction.delete),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case _SectionAction.edit:
        await _showEditor(context, sections, section: section);
      case _SectionAction.delete:
        await ConfirmationBottomSheet.show(
          context,
          title: l10n.commonDelete,
          message: 'Remove “${section.title}” from Home?',
          confirmText: l10n.commonDelete,
          cancelText: l10n.commonCancel,
          isDestructive: true,
          onConfirm: () {
            if (context.mounted) {
              ref
                  .read(userHomeLayoutProvider.notifier)
                  .removeSection(section.id);
            }
          },
        );
      case null:
        break;
    }
  }

  Future<void> _showEditor(
    BuildContext context,
    List<HomeSection> sections, {
    HomeSection? section,
  }) => AppSheet.showContent<void>(
    context: context,
    builder: (_) =>
        _SectionFormSheet(existingSections: sections, sectionToEdit: section),
  );

  @override
  Widget build(BuildContext context) {
    final sections = ref.watch(userHomeLayoutProvider);
    final isSourceMode = ref.watch(
      discoveryPrefsProvider.select(
        (prefs) => prefs.mode == MetadataMode.source,
      ),
    );
    final notifier = ref.read(userHomeLayoutProvider.notifier);
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final words = settingsSearchWords(_search.text);
    final visible = words.isEmpty
        ? sections
        : sections
              .where(
                (section) => settingsSearchMatches(words, [
                  section.title,
                  _sectionSubtitle(
                    context,
                    section,
                    section.targetMediaType ?? MediaType.ANIME,
                  ),
                ]),
              )
              .toList();

    return AppScaffold(
      title: l10n.homeSettingsTitle,
      actions: [
        AppIconButton(
          tooltip: l10n.settingsResetDefaults,
          icon: const Icon(Icons.restore_rounded),
          onPressed: () => ConfirmationBottomSheet.show(
            context,
            title: l10n.settingsResetDefaults,
            message:
                'Replace your Home sections and their order with the default layout?',
            confirmText: l10n.commonReset,
            cancelText: l10n.commonCancel,
            isDestructive: true,
            onConfirm: notifier.reset,
          ),
        ),
        const SizedBox(width: AppPageInsets.horizontal),
      ],
      body: ReorderableListView.builder(
        padding: EdgeInsets.only(bottom: AppPageInsets.bottomOf(context)),
        buildDefaultDragHandles: false,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsSectionHeader(
              title: l10n.settingsHomeSections,
              trailing: AppButton(
                label: l10n.homeAddSection,
                icon: Icons.add_rounded,
                onPressed: () => _showEditor(context, sections),
              ),
            ),
            if (isSourceMode)
              Padding(
                padding: AppPageInsets.sidesOf(
                  context,
                ).copyWith(top: 6, bottom: 12),
                child: SettingsActionTile(
                  icon: Icons.info_outline_rounded,
                  title: l10n.homeSourceModeActive,
                  subtitle: l10n.homeSourceModeBannerDesc,
                  titleMaxLines: null,
                  foregroundColor: colors.onTertiaryContainer,
                  tileColor: colors.tertiaryContainer,
                ),
              ),
            if (sections.length >= 6 || words.isNotEmpty)
              SettingsSearchField(
                controller: _search,
                onClear: _search.clear,
                hint: 'Search Home sections',
              ),
            const SizedBox(height: 8),
            if (visible.isEmpty && words.isNotEmpty)
              const AppEmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching sections',
                subtitle: 'Try a different term or clear the search.',
              ),
            if (sections.isEmpty)
              AppEmptyState(
                icon: Icons.view_agenda_outlined,
                title: l10n.homeNoActiveSections,
                subtitle: 'Add a section to choose what appears on Home.',
              ),
          ],
        ),
        onReorderItem: (oldIndex, newIndex) {
          if (words.isEmpty) notifier.reorder(oldIndex, newIndex);
        },
        itemCount: visible.length,
        itemBuilder: (context, index) {
          final section = visible[index];
          final mediaType = section.targetMediaType ?? MediaType.ANIME;
          return SettingsGroupItem(
            key: ValueKey(section.id),
            index: index,
            count: visible.length,
            child: SettingsSwitchTile(
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (words.isEmpty)
                    ReorderableDragStartListener(
                      index: index,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: Tooltip(
                          message: 'Drag to reorder',
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              size: 20,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Icon(
                    _sectionIcon(section, mediaType),
                    size: 20,
                    color: section.disabled
                        ? colors.onSurfaceVariant
                        : colors.primary,
                  ),
                ],
              ),
              title: section.title,
              subtitle: _sectionSubtitle(context, section, mediaType),
              value: !section.disabled,
              onChanged: (enabled) =>
                  notifier.updateSection(section.copyWith(disabled: !enabled)),
              trailingAction: AppIconButton(
                tooltip: l10n.homeSectionOptions,
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () => _showOptions(context, ref, section, sections),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _sectionIcon(HomeSection section, MediaType type) =>
      switch (section.type) {
        HomeSectionType.continueMedia =>
          type == MediaType.MANGA || type == MediaType.NOVEL
              ? Icons.menu_book_rounded
              : Icons.play_circle_outline_rounded,
        HomeSectionType.libraryStatus => Icons.collections_bookmark_outlined,
        HomeSectionType.discovery => switch (section.trackerCategory) {
          TrackerCategory.popular ||
          TrackerCategory.popularThisSeason => Icons.star_outline_rounded,
          TrackerCategory.topRated => Icons.emoji_events_outlined,
          TrackerCategory.upcoming => Icons.upcoming_outlined,
          TrackerCategory.recentlyUpdated => Icons.update_rounded,
          _ => Icons.whatshot_outlined,
        },
      };

  String _sectionSubtitle(
    BuildContext context,
    HomeSection section,
    MediaType type,
  ) {
    final l10n = context.l10n;
    return switch (section.type) {
      HomeSectionType.continueMedia => l10n.homeContinueProgressSubtitle(
        type.displayName,
      ),
      HomeSectionType.libraryStatus =>
        '${type.displayName} · ${section.libraryStatus?.getLabelForMedia(type) ?? l10n.navLibrary} · '
            '${section.targetTracker?.displayName ?? l10n.homeAutoSource}',
      HomeSectionType.discovery =>
        '${type.displayName} · ${(section.trackerCategory ?? TrackerCategory.trending).label}',
    };
  }
}

class _SectionFormSheet extends ConsumerStatefulWidget {
  final List<HomeSection> existingSections;
  final HomeSection? sectionToEdit;

  const _SectionFormSheet({required this.existingSections, this.sectionToEdit});

  @override
  ConsumerState<_SectionFormSheet> createState() => _SectionFormSheetState();
}

class _SectionFormSheetState extends ConsumerState<_SectionFormSheet> {
  late final TextEditingController _titleController;
  late HomeSectionType _selectedType;
  late MediaType _selectedMediaType;
  TrackerCategory? _selectedCategory;
  TrackedStatus? _selectedStatus;
  TrackerType? _targetTracker;
  bool _titleModified = false;

  bool get _isEditing => widget.sectionToEdit != null;

  List<TrackerCategory> get _availableCategories {
    final isSourceMode = ref.read(
      discoveryPrefsProvider.select((p) => p.mode == MetadataMode.source),
    );
    final activeTracker = !isSourceMode
        ? ref.read(metadataSourceProvider)
        : null;

    if (isSourceMode) {
      final hasDiscoverySection = widget.existingSections.any(
        (s) =>
            s.id != widget.sectionToEdit?.id &&
            s.type == HomeSectionType.discovery &&
            (s.targetMediaType ?? MediaType.ANIME) == _selectedMediaType,
      );
      if (hasDiscoverySection) return const [];
      return const [TrackerCategory.trending];
    }

    final categories =
        activeTracker?.supportedCategories ?? TrackerCategory.values;
    if (_isEditing) return categories;

    return categories.where((cat) {
      return !widget.existingSections.any(
        (s) =>
            s.type == HomeSectionType.discovery &&
            (s.trackerCategory ?? TrackerCategory.trending) == cat &&
            (s.targetMediaType ?? MediaType.ANIME) == _selectedMediaType,
      );
    }).toList();
  }

  List<TrackedStatus> get _availableStatuses {
    final statuses = TrackedStatus.values.where(
      (e) => e != TrackedStatus.unknown,
    );
    if (_isEditing) return statuses.toList();

    return statuses.where((e) {
      return !widget.existingSections.any(
        (s) =>
            s.type == HomeSectionType.libraryStatus &&
            s.libraryStatus == e &&
            (s.targetMediaType ?? MediaType.ANIME) == _selectedMediaType,
      );
    }).toList();
  }

  bool get _isContinueMediaAvailable {
    if (_isEditing) return true;
    return !widget.existingSections.any(
      (s) =>
          s.type == HomeSectionType.continueMedia &&
          (s.targetMediaType ?? MediaType.ANIME) == _selectedMediaType,
    );
  }

  @override
  void initState() {
    super.initState();
    final edit = widget.sectionToEdit;
    if (edit != null) {
      _titleController = TextEditingController(text: edit.title);
      _selectedType = edit.type;
      _selectedMediaType = edit.targetMediaType ?? MediaType.ANIME;
      _selectedCategory = edit.trackerCategory ?? TrackerCategory.trending;
      _selectedStatus = edit.libraryStatus;
      _targetTracker = edit.targetTracker;
      _titleModified = true;
    } else {
      _titleController = TextEditingController();
      _selectedType = HomeSectionType.discovery;

      final isSourceMode =
          ref.read(discoveryPrefsProvider).mode == MetadataMode.source;
      final activeTracker = !isSourceMode
          ? ref.read(metadataSourceProvider)
          : null;
      final availableMediaTypes = isSourceMode
          ? [MediaType.ANIME, MediaType.MANGA]
          : (activeTracker?.supportedMediaTypes ?? MediaType.values);

      _selectedMediaType = availableMediaTypes.isNotEmpty
          ? availableMediaTypes.first
          : MediaType.ANIME;
      _updateFormState();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _updateFormState() {
    if (_selectedType == HomeSectionType.discovery) {
      final availableCats = _availableCategories;
      if (availableCats.isNotEmpty) {
        if (_selectedCategory == null ||
            !availableCats.contains(_selectedCategory)) {
          _selectedCategory = availableCats.first;
        }
      } else {
        _selectedCategory = null;
      }
    } else if (_selectedType == HomeSectionType.libraryStatus) {
      final availableStats = _availableStatuses;
      if (availableStats.isNotEmpty) {
        if (_selectedStatus == null ||
            !availableStats.contains(_selectedStatus)) {
          _selectedStatus = availableStats.first;
        }
      } else {
        _selectedStatus = null;
      }
    }
    _updateAutoTitle();
  }

  void _updateAutoTitle() {
    if (_titleModified) return;

    String newTitle = '';
    switch (_selectedType) {
      case HomeSectionType.discovery:
        final catLabel = _selectedCategory?.label ?? 'Discovery';
        newTitle = '$catLabel ${_selectedMediaType.displayName}';
        break;
      case HomeSectionType.continueMedia:
        newTitle =
            (_selectedMediaType == MediaType.MANGA ||
                _selectedMediaType == MediaType.NOVEL)
            ? 'Continue Reading'
            : 'Continue Watching';
        break;
      case HomeSectionType.libraryStatus:
        newTitle = _selectedStatus != null
            ? 'My ${_selectedStatus!.displayName}'
            : '';
        break;
    }
    _titleController.text = newTitle;
  }

  void _submit() {
    if (!_canSubmit) return;
    final title = _titleController.text.trim();

    if (_isEditing) {
      ref
          .read(userHomeLayoutProvider.notifier)
          .updateSection(
            widget.sectionToEdit!.copyWith(
              title: title,
              type: _selectedType,
              targetMediaType: _selectedMediaType,
              trackerCategory: _selectedCategory,
              libraryStatus: _selectedStatus,
              targetTracker: _targetTracker,
              clearTargetTracker: _targetTracker == null,
            ),
          );
    } else {
      ref
          .read(userHomeLayoutProvider.notifier)
          .addSection(
            HomeSection(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              title: title,
              type: _selectedType,
              targetMediaType: _selectedMediaType,
              trackerCategory: _selectedCategory,
              libraryStatus: _selectedStatus,
              targetTracker: _targetTracker,
            ),
          );
    }
    Navigator.of(context).pop();
  }

  bool get _canSubmit =>
      _titleController.text.trim().isNotEmpty &&
      (_isEditing ||
          switch (_selectedType) {
            HomeSectionType.discovery => _availableCategories.contains(
              _selectedCategory,
            ),
            HomeSectionType.libraryStatus => _availableStatuses.contains(
              _selectedStatus,
            ),
            HomeSectionType.continueMedia => _isContinueMediaAvailable,
          });

  @override
  Widget build(BuildContext context) {
    final isSourceMode = ref.watch(
      discoveryPrefsProvider.select((p) => p.mode == MetadataMode.source),
    );
    final activeTracker = !isSourceMode
        ? ref.watch(metadataSourceProvider)
        : null;
    final availableMediaTypes = isSourceMode
        ? [MediaType.ANIME, MediaType.MANGA]
        : (activeTracker?.supportedMediaTypes ?? MediaType.values);

    final availableCats = _availableCategories;
    final availableStats = _availableStatuses;
    final l10n = context.l10n;
    return AppSheet(
      title: _isEditing ? l10n.homeEditSection : l10n.homeAddSection,
      footer: AppButton(
        label: _isEditing ? l10n.commonSave : l10n.homeAddSection,
        icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
        isExpanded: true,
        onPressed: _canSubmit ? _submit : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsGroup(
            padding: EdgeInsets.zero,
            children: [
              if (!_isEditing)
                SettingsDropdownTile<HomeSectionType>(
                  icon: Icons.view_agenda_outlined,
                  title: l10n.homeSectionType,
                  value: _selectedType,
                  items: [
                    for (final type in HomeSectionType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(switch (type) {
                          HomeSectionType.discovery => l10n.homeDiscoveryFeed,
                          HomeSectionType.continueMedia =>
                            l10n.homeContinueProgress,
                          HomeSectionType.libraryStatus => l10n.homeLibraryList,
                        }),
                      ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedType = val;
                        _updateFormState();
                      });
                    }
                  },
                ),
              SettingsDropdownTile<MediaType>(
                icon: Icons.perm_media_outlined,
                title: l10n.homeMediaType,
                value: _selectedMediaType,
                items: availableMediaTypes
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedMediaType = val;
                      _updateFormState();
                    });
                  }
                },
              ),
              if (_selectedType == HomeSectionType.discovery &&
                  _selectedCategory != null)
                SettingsDropdownTile<TrackerCategory>(
                  icon: Icons.category_outlined,
                  title: l10n.homeCategory,
                  subtitle: isSourceMode
                      ? l10n.homeCategoriesLockedHelper
                      : null,
                  value: _selectedCategory!,
                  items: availableCats
                      .map(
                        (cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat.label),
                        ),
                      )
                      .toList(),
                  onChanged: isSourceMode
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() {
                              _selectedCategory = val;
                              _updateAutoTitle();
                            });
                          }
                        },
                ),
              if (_selectedType == HomeSectionType.libraryStatus) ...[
                if (_selectedStatus != null)
                  SettingsDropdownTile<TrackedStatus>(
                    icon: Icons.bookmark_border_rounded,
                    title: l10n.homeListToDisplay,
                    value: _selectedStatus!,
                    items: availableStats
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e.getLabelForMedia(_selectedMediaType)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedStatus = val;
                        _updateAutoTitle();
                      });
                    },
                  ),
                SettingsDropdownTile<TrackerType?>(
                  icon: Icons.sync_rounded,
                  title: l10n.homeDataSource,
                  value: _targetTracker,
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(l10n.homeAutoDefault),
                    ),
                    ...TrackerType.values.map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.displayName),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _targetTracker = val),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _titleController,
            labelText: l10n.homeSectionTitle,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _titleModified = true),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    );
  }
}
