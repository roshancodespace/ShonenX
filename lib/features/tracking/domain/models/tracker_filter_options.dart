import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';

class TrackerFilterOptions {
  final List<String> genres;
  final List<String> tags;
  final List<SearchSort> sorts;
  final List<SearchStatusFilter> statuses;
  final List<SearchFormatFilter> formats;
  final List<FilterGroup> customGroups;

  const TrackerFilterOptions({
    this.genres = const [],
    this.tags = const [],
    this.sorts = SearchSort.values,
    this.statuses = SearchStatusFilter.values,
    this.formats = SearchFormatFilter.values,
    this.customGroups = const [],
  });

  bool get supportsGenres => genres.isNotEmpty;
  bool get supportsTags => tags.isNotEmpty;
  bool get supportsSorts => sorts.length > 1;
  bool get supportsStatuses => statuses.length > 1;
  bool get supportsFormats => formats.length > 1;

  bool get hasAnyFilter => toFilterGroups().isNotEmpty;

  List<FilterGroup> toFilterGroups() {
    final groups = <FilterGroup>[
      if (supportsSorts)
        FilterGroup(
          id: 'sort',
          label: 'Sort By',
          type: FilterControlType.singleSelect,
          defaultValue: SearchSort.popularity.name,
          options: sorts
              .map((s) => FilterOption(id: s.name, label: s.label))
              .toList(),
        ),
      if (supportsStatuses)
        FilterGroup(
          id: 'status',
          label: 'Status',
          type: FilterControlType.singleSelect,
          defaultValue: SearchStatusFilter.all.name,
          options: statuses
              .map((s) => FilterOption(id: s.name, label: s.label))
              .toList(),
        ),
      if (supportsFormats)
        FilterGroup(
          id: 'format',
          label: 'Format',
          type: FilterControlType.singleSelect,
          defaultValue: SearchFormatFilter.all.name,
          options: formats
              .map((f) => FilterOption(id: f.name, label: f.label))
              .toList(),
        ),
      if (supportsGenres)
        FilterGroup(
          id: 'genre',
          label: 'Genres',
          type: FilterControlType.multiSelect,
          showInQuickBrowse: true,
          options: genres.map((g) => FilterOption(id: g, label: g)).toList(),
        ),
      if (supportsTags)
        FilterGroup(
          id: 'tag',
          label: 'Tags',
          type: FilterControlType.searchableMultiSelect,
          showInQuickBrowse: true,
          options: tags.map((t) => FilterOption(id: t, label: t)).toList(),
        ),
      for (final group in customGroups)
        if (group.isSupported) group,
    ];
    return groups;
  }

  static const none = TrackerFilterOptions(
    genres: [],
    tags: [],
    sorts: [],
    statuses: [],
    formats: [],
  );
}
