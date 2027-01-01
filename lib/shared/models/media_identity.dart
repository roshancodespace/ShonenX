typedef MediaIdentityKey = (String, String);
typedef MediaIdentityRecord = ({
  String type,
  String key,
  Map<String, dynamic> externalIds,
});

Map<String, String> normalizedMediaIds(
  String type,
  Map<String, dynamic> ids,
) {
  final namespaces = switch (type) {
    'anime' || 'manga' || 'novel' => ['anilist', 'mal', 'kitsu'],
    'movie' || 'tv' => ['imdb', 'tmdb', 'tvdb'],
    _ => const <String>[],
  };
  final result = <String, String>{};
  for (final namespace in namespaces) {
    final value = ids[namespace]?.toString().trim().toLowerCase();
    if (value == null) continue;
    final number = int.tryParse(value);
    final normalized = namespace == 'imdb'
        ? (RegExp(r'^tt[0-9]+$').hasMatch(value) ? value : null)
        : (number != null && number > 0 ? number.toString() : null);
    if (normalized != null) result[namespace] = normalized;
  }
  return result;
}

bool verifiedMediaIdsMatch(
  String type,
  Map<String, dynamic> left,
  Map<String, dynamic> right,
) {
  final a = normalizedMediaIds(type, left);
  final b = normalizedMediaIds(type, right);
  final shared = a.keys.where(b.containsKey);
  return shared.isNotEmpty && shared.every((key) => a[key] == b[key]);
}

Map<MediaIdentityKey, MediaIdentityKey> mediaIdentityGroups(
  Iterable<MediaIdentityRecord> records,
) {
  final ids = <MediaIdentityKey, Map<String, Set<String>>>{};
  for (final row in records) {
    final key = (row.type, row.key);
    final values = ids.putIfAbsent(key, () => {});
    for (final entry in normalizedMediaIds(row.type, row.externalIds).entries) {
      values.putIfAbsent(entry.key, () => {}).add(entry.value);
    }
  }

  final parents = {for (final key in ids.keys) key: key};
  MediaIdentityKey root(MediaIdentityKey key) {
    while (parents[key] != key) {
      parents[key] = parents[parents[key]]!;
      key = parents[key]!;
    }
    return key;
  }

  final owners = <(String, String, String), MediaIdentityKey>{};
  for (final entry in ids.entries) {
    for (final namespace in entry.value.entries) {
      for (final id in namespace.value) {
        final token = (entry.key.$1, namespace.key, id);
        final owner = owners.putIfAbsent(token, () => entry.key);
        parents[root(entry.key)] = root(owner);
      }
    }
  }
  final groups = <MediaIdentityKey, Map<String, Set<String>>>{};
  for (final entry in ids.entries) {
    final group = groups.putIfAbsent(root(entry.key), () => {});
    for (final namespace in entry.value.entries) {
      group.putIfAbsent(namespace.key, () => {}).addAll(namespace.value);
    }
  }
  return {
    for (final key in ids.keys)
      key: groups[root(key)]!.values.any((values) => values.length > 1)
          ? key
          : root(key),
  };
}
