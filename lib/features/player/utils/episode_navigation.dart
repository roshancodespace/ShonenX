import 'package:collection/collection.dart';
import 'package:shonenx/shared/models/unified_episode.dart';

List<UnifiedEpisode> resolveSeasonEpisodes(
  List<UnifiedEpisode> allEpisodes,
  UnifiedEpisode active, {
  String? preferredScanlator,
}) {
  if (allEpisodes.isEmpty) return const [];

  final matchedActive = allEpisodes.firstWhereOrNull((e) => e.id == active.id);
  final targetSeason = active.season ?? matchedActive?.season;

  final seasonFiltered = allEpisodes
      .where((e) => e.season == targetSeason)
      .toList();
  final scoped = seasonFiltered.isNotEmpty ? seasonFiltered : allEpisodes;

  final deduped = <(int?, double), UnifiedEpisode>{};
  for (final ep in scoped) {
    final key = (ep.season, ep.number);
    final existing = deduped[key];
    if (existing == null ||
        _candidatePriority(ep, active, preferredScanlator) >
            _candidatePriority(existing, active, preferredScanlator)) {
      deduped[key] = ep;
    }
  }

  final result = deduped.values.toList()
    ..sort((a, b) {
      final seasonCmp = compareEpisodeSeasons(a.season, b.season);
      if (seasonCmp != 0) return seasonCmp;
      return a.number.compareTo(b.number);
    });
  return result;
}

/// Finds [target]'s index in [episodes] by ID, falling back to episode number.
int findEpisodeIndex(List<UnifiedEpisode> episodes, UnifiedEpisode target) {
  final byId = episodes.indexWhere((e) => e.id == target.id);
  if (byId != -1) return byId;
  return episodes.indexWhere((e) => (e.number - target.number).abs() < 0.01);
}

int _candidatePriority(
  UnifiedEpisode ep,
  UnifiedEpisode active,
  String? preferredScanlator,
) {
  if (ep.id == active.id) return 3;
  if (active.scanlator != null &&
      active.scanlator!.isNotEmpty &&
      ep.scanlator == active.scanlator) {
    return 2;
  }
  if (preferredScanlator != null &&
      preferredScanlator.isNotEmpty &&
      ep.scanlator == preferredScanlator) {
    return 1;
  }
  return 0;
}
