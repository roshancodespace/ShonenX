class TrackerProfile {
  final String id;
  final String username;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? bio;
  final String? profileUrl;
  final int? animeCount;
  final int? episodesWatched;
  final int? minutesWatched;
  final double? meanScore;
  final int? mangaCount;
  final int? chaptersRead;
  final double? mangaMeanScore;
  final Map<String, int>? statusCounts;
  final Map<String, int>? mangaStatusCounts;
  final DateTime? lastSyncedAt;
  final List<String>? favorites;
  final List<String>? mangaFavorites;

  const TrackerProfile({
    required this.id,
    required this.username,
    this.avatarUrl,
    this.bannerUrl,
    this.bio,
    this.profileUrl,
    this.animeCount,
    this.episodesWatched,
    this.minutesWatched,
    this.meanScore,
    this.mangaCount,
    this.chaptersRead,
    this.mangaMeanScore,
    this.statusCounts,
    this.mangaStatusCounts,
    this.lastSyncedAt,
    this.favorites,
    this.mangaFavorites,
  });

  bool get hasStatistics =>
      animeCount != null ||
      episodesWatched != null ||
      minutesWatched != null ||
      meanScore != null ||
      mangaCount != null ||
      chaptersRead != null ||
      mangaMeanScore != null ||
      (statusCounts?.isNotEmpty ?? false) ||
      (mangaStatusCounts?.isNotEmpty ?? false);

  TrackerProfile copyWith({
    String? id,
    String? username,
    String? avatarUrl,
    String? bannerUrl,
    String? bio,
    String? profileUrl,
    int? animeCount,
    int? episodesWatched,
    int? minutesWatched,
    double? meanScore,
    int? mangaCount,
    int? chaptersRead,
    double? mangaMeanScore,
    Map<String, int>? statusCounts,
    Map<String, int>? mangaStatusCounts,
    DateTime? lastSyncedAt,
    List<String>? favorites,
    List<String>? mangaFavorites,
  }) {
    return TrackerProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      bio: bio ?? this.bio,
      profileUrl: profileUrl ?? this.profileUrl,
      animeCount: animeCount ?? this.animeCount,
      episodesWatched: episodesWatched ?? this.episodesWatched,
      minutesWatched: minutesWatched ?? this.minutesWatched,
      meanScore: meanScore ?? this.meanScore,
      mangaCount: mangaCount ?? this.mangaCount,
      chaptersRead: chaptersRead ?? this.chaptersRead,
      mangaMeanScore: mangaMeanScore ?? this.mangaMeanScore,
      statusCounts: statusCounts ?? this.statusCounts,
      mangaStatusCounts: mangaStatusCounts ?? this.mangaStatusCounts,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      favorites: favorites ?? this.favorites,
      mangaFavorites: mangaFavorites ?? this.mangaFavorites,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'avatarUrl': avatarUrl,
      'bannerUrl': bannerUrl,
      'bio': bio,
      'profileUrl': profileUrl,
      'animeCount': animeCount,
      'episodesWatched': episodesWatched,
      'minutesWatched': minutesWatched,
      'meanScore': meanScore,
      'mangaCount': mangaCount,
      'chaptersRead': chaptersRead,
      'mangaMeanScore': mangaMeanScore,
      'statusCounts': statusCounts,
      'mangaStatusCounts': mangaStatusCounts,
      'lastSyncedAt': lastSyncedAt?.toIso8601String(),
      'favorites': favorites,
      'mangaFavorites': mangaFavorites,
    };
  }

  factory TrackerProfile.fromMap(Map<String, dynamic> map) {
    return TrackerProfile(
      id: map['id']?.toString() ?? '',
      username: map['username']?.toString() ?? 'Unknown',
      avatarUrl: map['avatarUrl']?.toString(),
      bannerUrl: map['bannerUrl']?.toString(),
      bio: map['bio']?.toString(),
      profileUrl: map['profileUrl']?.toString(),
      animeCount: (map['animeCount'] as num?)?.toInt(),
      episodesWatched: (map['episodesWatched'] as num?)?.toInt(),
      minutesWatched: (map['minutesWatched'] as num?)?.toInt(),
      meanScore: (map['meanScore'] as num?)?.toDouble(),
      mangaCount: (map['mangaCount'] as num?)?.toInt(),
      chaptersRead: (map['chaptersRead'] as num?)?.toInt(),
      mangaMeanScore: (map['mangaMeanScore'] as num?)?.toDouble(),
      statusCounts: map['statusCounts'] != null
          ? Map<String, int>.from(map['statusCounts'] as Map)
          : null,
      mangaStatusCounts: map['mangaStatusCounts'] != null
          ? Map<String, int>.from(map['mangaStatusCounts'] as Map)
          : null,
      lastSyncedAt: DateTime.tryParse(map['lastSyncedAt']?.toString() ?? ''),
      favorites: (map['favorites'] as List?)?.map((e) => e.toString()).toList(),
      mangaFavorites: (map['mangaFavorites'] as List?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }
}
