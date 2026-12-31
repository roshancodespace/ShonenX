import 'dart:convert';

import 'activity_session.dart';

typedef ActivityTitleKey = (String, String);

Map<ActivityTitleKey, ActivityTitleKey> activityTitleKeys(
  Iterable<ActivitySession> sessions,
) {
  final ids = <ActivityTitleKey, Map<String, Set<String>>>{};
  for (final row in sessions) {
    final key = (row.mediaType, row.mediaKey);
    final values = ids.putIfAbsent(key, () => {});
    final raw = row.externalIdsJson;
    if (raw == null) continue;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      continue;
    }
    if (decoded is! Map) continue;
    final namespaces = switch (row.mediaType) {
      'anime' || 'manga' || 'novel' => ['anilist', 'mal', 'kitsu'],
      'movie' || 'tv' => ['imdb', 'tmdb', 'tvdb'],
      _ => const <String>[],
    };
    for (final namespace in namespaces) {
      final rawId = decoded[namespace]?.toString().trim().toLowerCase();
      if (rawId == null) continue;
      final number = int.tryParse(rawId);
      final normalized = namespace == 'imdb'
          ? (RegExp(r'^tt[0-9]+$').hasMatch(rawId) ? rawId : null)
          : (number != null && number > 0 ? number.toString() : null);
      if (normalized != null) {
        values.putIfAbsent(namespace, () => {}).add(normalized);
      }
    }
  }

  final parents = {for (final key in ids.keys) key: key};
  ActivityTitleKey root(ActivityTitleKey key) {
    while (parents[key] != key) {
      parents[key] = parents[parents[key]]!;
      key = parents[key]!;
    }
    return key;
  }

  final owners = <(String, String, String), ActivityTitleKey>{};
  for (final entry in ids.entries) {
    for (final namespace in entry.value.entries) {
      for (final id in namespace.value) {
        final token = (entry.key.$1, namespace.key, id);
        final owner = owners.putIfAbsent(token, () => entry.key);
        parents[root(entry.key)] = root(owner);
      }
    }
  }
  final groups = <ActivityTitleKey, Map<String, Set<String>>>{};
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
