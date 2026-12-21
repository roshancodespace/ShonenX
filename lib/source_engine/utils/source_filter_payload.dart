List<dynamic> buildSourceFilterPayload(
  List<dynamic> rawFilters, {
  Map<String, List<String>>? selections,
  List<String> legacySelections = const [],
}) {
  String normalize(Object? value) =>
      value?.toString().trim().toLowerCase() ?? '';
  String groupId(Object? name) =>
      normalize(name).replaceAll(RegExp(r'\s+'), '_');
  Set<String> selectedValues(Iterable<String> values) =>
      values.map(normalize).toSet()
        ..removeWhere((value) => value.isEmpty || value == 'search_match');
  final legacy = selectedValues(legacySelections);
  bool changed = false;

  bool matches(Object? option, Set<String> selected) {
    if (option is Map) {
      return selected.contains(normalize(option['value'])) ||
          selected.contains(normalize(option['name']));
    }
    return selected.contains(normalize(option));
  }

  Map<String, dynamic> mapNode(dynamic node, [Set<String>? inherited]) {
    if (node is! Map) return {};
    final type = normalize(node['type']);
    final state = node['state'];
    final name = normalize(node['name']);
    final selected =
        inherited ??
        (selections == null
            ? legacy
            : selectedValues(
                selections[groupId(name)] ??
                    (type == 'checkbox' || type == 'tristate'
                        ? selections['filters'] ?? const []
                        : const []),
              ));
    if (type == 'checkbox' || type == 'tristate') {
      final match = matches(node, selected);
      if (match) changed = true;
      return {
        'state': type == 'checkbox'
            ? match || state == true
            : match
            ? 1
            : state is int
            ? state
            : 0,
      };
    }
    if (type == 'select' || type == 'sort') {
      final values = node['values'] as List? ?? const [];
      final index = values.indexWhere((value) => matches(value, selected));
      if (index < 0) return {'state': state};
      changed = true;
      return {
        'state': type == 'sort' ? {'index': index, 'ascending': false} : index,
      };
    }
    if (type == 'group') {
      final children = state is List ? state : const [];
      return {
        'state': children.map((child) => mapNode(child, selected)).toList(),
      };
    }
    return {'state': state};
  }

  final payload = rawFilters.map((node) => mapNode(node)).toList();
  return changed ? payload : const [];
}
