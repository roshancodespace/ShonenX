import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/utils/episode_navigation.dart';
import 'package:shonenx/shared/models/unified_episode.dart';

void main() {
  UnifiedEpisode ep(
    String id,
    double number, {
    int? season,
    String? scanlator,
  }) {
    return UnifiedEpisode(
      id: id,
      number: number,
      season: season,
      scanlator: scanlator,
    );
  }

  group('resolveSeasonEpisodes', () {
    test('deduplicates multiple scanlators and preserves active scanlator', () {
      final all = [
        ep('s1-e1-a', 1, season: 1, scanlator: 'GroupA'),
        ep('s1-e1-b', 1, season: 1, scanlator: 'GroupB'),
        ep('s1-e2-a', 2, season: 1, scanlator: 'GroupA'),
        ep('s1-e2-b', 2, season: 1, scanlator: 'GroupB'),
        ep('s1-e3-a', 3, season: 1, scanlator: 'GroupA'),
      ];

      final active = all[1]; // s1-e1-b (GroupB)
      final resolved = resolveSeasonEpisodes(all, active);

      expect(resolved.map((e) => e.id).toList(), [
        's1-e1-b',
        's1-e2-b',
        's1-e3-a',
      ]);
      expect(findEpisodeIndex(resolved, active), 0);
      expect(resolved[1].number, 2);
    });

    test('falls back to preferredScanlator when active scanlator is absent', () {
      final all = [
        ep('e1-a', 1, scanlator: 'GroupA'),
        ep('e2-b', 2, scanlator: 'GroupB'),
        ep('e2-c', 2, scanlator: 'GroupC'),
      ];

      final active = all[0]; // GroupA, not available for ep 2
      final resolved = resolveSeasonEpisodes(
        all,
        active,
        preferredScanlator: 'GroupC',
      );

      expect(resolved.map((e) => e.id).toList(), ['e1-a', 'e2-c']);
    });

    test('scopes strictly to active season when multiple seasons exist', () {
      final all = [
        ep('s1-e1', 1, season: 1),
        ep('s1-e2', 2, season: 1),
        ep('s2-e1', 1, season: 2),
        ep('s2-e2', 2, season: 2),
      ];

      final s1Last = all[1];
      final s1Resolved = resolveSeasonEpisodes(all, s1Last);
      expect(s1Resolved.map((e) => e.id).toList(), ['s1-e1', 's1-e2']);
      expect(findEpisodeIndex(s1Resolved, s1Last), s1Resolved.length - 1);

      final s2First = all[2];
      final s2Resolved = resolveSeasonEpisodes(all, s2First);
      expect(s2Resolved.map((e) => e.id).toList(), ['s2-e1', 's2-e2']);
      expect(findEpisodeIndex(s2Resolved, s2First), 0);
    });

    test('infers season from matching episode ID when active.season is null', () {
      final all = [
        ep('s1-e1', 1, season: 1),
        ep('s1-e2', 2, season: 1),
        ep('s2-e1', 1, season: 2),
        ep('s2-e2', 2, season: 2),
      ];

      final activeWithoutSeason = ep('s2-e1', 1, season: null);
      final resolved = resolveSeasonEpisodes(all, activeWithoutSeason);

      expect(resolved.map((e) => e.id).toList(), ['s2-e1', 's2-e2']);
      expect(findEpisodeIndex(resolved, activeWithoutSeason), 0);
    });

    test('sorts descending source lists ascending by episode number', () {
      final all = [
        ep('e3', 3),
        ep('e2', 2),
        ep('e1', 1),
      ];

      final resolved = resolveSeasonEpisodes(all, all[1]);
      expect(resolved.map((e) => e.number).toList(), [1, 2, 3]);
    });
  });

  group('findEpisodeIndex', () {
    test('falls back to episode number for float episodes', () {
      final list = [ep('a', 12), ep('b', 12.5), ep('c', 13)];
      expect(findEpisodeIndex(list, ep('other-id', 12.5)), 1);
    });
  });
}
