enum FilterControlType {
  singleSelect,
  multiSelect,
  searchableMultiSelect,
}

class FilterOption {
  final String id;
  final String label;

  const FilterOption({required this.id, required this.label});
}

class FilterGroup {
  final String id;
  final String label;
  final FilterControlType type;
  final List<FilterOption> options;
  final String? defaultValue;
  final bool showInQuickBrowse;

  const FilterGroup({
    required this.id,
    required this.label,
    required this.type,
    required this.options,
    this.defaultValue,
    this.showInQuickBrowse = false,
  });

  bool get isSupported => type == FilterControlType.singleSelect
      ? options.length > 1
      : options.isNotEmpty;

  String labelFor(String id) {
    for (final opt in options) {
      if (opt.id == id) return opt.label;
    }
    return id;
  }
}

enum SearchSort {
  popularity('Popularity'),
  score('Rating (Highest)'),
  newest('Release Date (Newest)'),
  oldest('Release Date (Oldest)'),
  alphabeticalAZ('Alphabetical (A-Z)'),
  alphabeticalZA('Alphabetical (Z-A)');

  final String label;
  const SearchSort(this.label);

  static SearchSort tryFromId(String? id) {
    if (id == null || id.isEmpty) return SearchSort.popularity;
    final clean = id.trim().toLowerCase();
    for (final val in values) {
      if (val.name.toLowerCase() == clean || val.label.toLowerCase() == clean) {
        return val;
      }
    }
    if (clean.contains('score') ||
        clean.contains('rate') ||
        clean.contains('rating')) {
      return SearchSort.score;
    }
    return SearchSort.popularity;
  }
}

enum SearchStatusFilter {
  all('All Statuses'),
  releasing('Ongoing'),
  finished('Completed'),
  notYetReleased('Not Yet Released');

  final String label;
  const SearchStatusFilter(this.label);

  static SearchStatusFilter tryFromId(String? id) {
    if (id == null || id.isEmpty) return SearchStatusFilter.all;
    for (final val in values) {
      if (val.name == id || val.label == id) return val;
    }
    return SearchStatusFilter.all;
  }
}

enum SearchFormatFilter {
  all('All Formats'),
  tv('TV Series'),
  movie('Movie'),
  ova('OVA / Special'),
  manga('Manga'),
  oneShot('One Shot');

  final String label;
  const SearchFormatFilter(this.label);

  static SearchFormatFilter tryFromId(String? id) {
    if (id == null || id.isEmpty) return SearchFormatFilter.all;
    for (final val in values) {
      if (val.name == id || val.label == id) return val;
    }
    return SearchFormatFilter.all;
  }
}
