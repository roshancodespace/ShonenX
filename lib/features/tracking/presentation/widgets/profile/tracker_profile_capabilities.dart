import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';

typedef ProfileStat = ({String value, String label});
typedef RankTier = ({String title, String requirement, int minEpisodes});

class TrackerProfileCapabilities {
  final TrackerType type;
  final String primaryMediaLabel;
  final String? secondaryMediaLabel;
  final bool supportsRemoteBioSync;
  final String bioHint;

  const TrackerProfileCapabilities({
    required this.type,
    required this.primaryMediaLabel,
    this.secondaryMediaLabel,
    this.supportsRemoteBioSync = false,
    this.bioHint = 'Share a short bio about what you watch or read...',
  });

  static TrackerProfileCapabilities forType(TrackerType type) {
    return switch (type) {
      TrackerType.anilist => const TrackerProfileCapabilities(
        type: TrackerType.anilist,
        primaryMediaLabel: 'Anime',
        secondaryMediaLabel: 'Manga',
        supportsRemoteBioSync: true,
      ),
      TrackerType.myanimelist => const TrackerProfileCapabilities(
        type: TrackerType.myanimelist,
        primaryMediaLabel: 'Anime',
        secondaryMediaLabel: 'Manga',
      ),
      TrackerType.kitsu => const TrackerProfileCapabilities(
        type: TrackerType.kitsu,
        primaryMediaLabel: 'Anime',
        secondaryMediaLabel: 'Manga',
      ),
      TrackerType.simkl => const TrackerProfileCapabilities(
        type: TrackerType.simkl,
        primaryMediaLabel: 'Anime / TV',
        secondaryMediaLabel: 'Movies',
      ),
      TrackerType.trakt => const TrackerProfileCapabilities(
        type: TrackerType.trakt,
        primaryMediaLabel: 'Shows',
        secondaryMediaLabel: 'Movies',
      ),
      TrackerType.mangabaka => const TrackerProfileCapabilities(
        type: TrackerType.mangabaka,
        primaryMediaLabel: 'Manga',
      ),
      TrackerType.local => const TrackerProfileCapabilities(
        type: TrackerType.local,
        primaryMediaLabel: 'Tracked',
      ),
    };
  }

  bool hasSecondaryMedia(TrackerProfile profile) =>
      secondaryMediaLabel != null &&
      (profile.mangaCount != null ||
          profile.chaptersRead != null ||
          (profile.mangaStatusCounts?.isNotEmpty ?? false));

  bool get primaryIsManga => type == TrackerType.mangabaka;

  List<ProfileStat> buildPrimaryStats(TrackerProfile profile) {
    if (primaryIsManga) return buildSecondaryStats(profile);
    return [
      if (profile.animeCount != null)
        (value: '${profile.animeCount}', label: primaryMediaLabel),
      if (profile.episodesWatched != null)
        (value: '${profile.episodesWatched}', label: 'Episodes'),
      if (profile.minutesWatched != null)
        (
          value: (profile.minutesWatched! / 1440).toStringAsFixed(1),
          label: 'Days',
        ),
      if ((profile.meanScore ?? 0) > 0)
        (value: '★ ${profile.meanScore!.toStringAsFixed(1)}', label: 'Score'),
    ];
  }

  List<ProfileStat> buildSecondaryStats(TrackerProfile profile) {
    return [
      if (profile.mangaCount != null && (secondaryMediaLabel != null || primaryIsManga))
        (value: '${profile.mangaCount}', label: secondaryMediaLabel ?? primaryMediaLabel),
      if (profile.chaptersRead != null)
        (value: '${profile.chaptersRead}', label: 'Chapters'),
      if ((profile.mangaMeanScore ?? 0) > 0)
        (
          value: '★ ${profile.mangaMeanScore!.toStringAsFixed(1)}',
          label: 'Score',
        ),
    ];
  }

  static const List<RankTier> rankTiers = [
    (
      title: 'Mythic Archivist',
      requirement: '15,000+ Episodes',
      minEpisodes: 15000,
    ),
    (
      title: 'Celestial Curator',
      requirement: '10,000+ Episodes',
      minEpisodes: 10000,
    ),
    (
      title: 'Grandmaster Watcher',
      requirement: '5,000+ Episodes',
      minEpisodes: 5000,
    ),
    (
      title: 'Veteran Binger',
      requirement: '2,500+ Episodes',
      minEpisodes: 2500,
    ),
    (
      title: 'Seasoned Enthusiast',
      requirement: '1,000+ Episodes',
      minEpisodes: 1000,
    ),
    (title: 'Dedicated Fan', requirement: '500+ Episodes', minEpisodes: 500),
    (title: 'Explorer', requirement: '100+ Episodes', minEpisodes: 100),
    (title: 'Newcomer', requirement: 'Under 100 Episodes', minEpisodes: 0),
  ];

  static String rankForEpisodes(int episodes) {
    for (final tier in rankTiers) {
      if (episodes >= tier.minEpisodes) return tier.title;
    }
    return 'Newcomer';
  }
}
