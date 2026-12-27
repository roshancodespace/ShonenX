import 'package:shonenx/shared/models/unified_chapter.dart';

class UnifiedEpisode {
  final String id;
  final double number;
  final int? season;
  final String? title;
  final String? description;
  final bool isFiller;
  final String? thumbnailUrl;
  final String? airDate;
  final String? uploadDate;
  final String? scanlator;

  const UnifiedEpisode({
    required this.id,
    required this.number,
    this.season,
    this.title,
    this.description,
    this.isFiller = false,
    this.thumbnailUrl,
    this.scanlator,
    this.airDate,
    this.uploadDate,
  });

  factory UnifiedEpisode.fromChapter(UnifiedChapter chapter) {
    return UnifiedEpisode(
      id: chapter.id,
      number: chapter.number,
      season: null,
      title: chapter.title,
      scanlator: chapter.scanlator,
      airDate: chapter.airDate,
      uploadDate: chapter.uploadDate,
    );
  }

  UnifiedEpisode copyWith({
    String? id,
    double? number,
    int? season,
    String? title,
    String? description,
    bool? isFiller,
    String? thumbnailUrl,
    String? airDate,
    String? uploadDate,
    String? scanlator,
  }) {
    return UnifiedEpisode(
      id: id ?? this.id,
      number: number ?? this.number,
      season: season ?? this.season,
      title: title ?? this.title,
      description: description ?? this.description,
      isFiller: isFiller ?? this.isFiller,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      airDate: airDate ?? this.airDate,
      uploadDate: uploadDate ?? this.uploadDate,
      scanlator: scanlator ?? this.scanlator,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'season': season,
      'title': title,
      if (description != null) 'description': description,
      'isFiller': isFiller,
      'thumbnailUrl': thumbnailUrl,
      'airDate': airDate,
      'uploadDate': uploadDate,
      'scanlator': scanlator,
    };
  }
}

int compareEpisodeSeasons(int? a, int? b) {
  if (a == b) return 0;
  if (a == 0) return 1;
  if (b == 0) return -1;
  if (a == null) return 1;
  if (b == null) return -1;
  return a.compareTo(b);
}

List<int?> episodeSeasons(Iterable<UnifiedEpisode> episodes) =>
    episodes.map((episode) => episode.season).toSet().toList()
      ..sort(compareEpisodeSeasons);

String episodeSeasonLabel(int? season) => switch (season) {
  0 => 'Specials',
  null => 'Default Season',
  _ => 'Season $season',
};
