import 'dart:convert';

import 'package:shonenx/shared/models/unified_media.dart';

class MediaArgs {
  final String mediaTitle;
  final MediaType type;
  final String? sourceId;
  final String? providerId;
  final String? mediaId;
  final String? mediaIdMal;
  final String? mediaTitleRomaji;
  final String? mediaTitleNative;
  final MediaExternalIds? externalIds;
  final MediaRef? origin;
  final int? episodeCount;
  final int? year;

  const MediaArgs({
    required this.mediaTitle,
    required this.type,
    this.sourceId,
    this.providerId,
    this.mediaId,
    this.mediaIdMal,
    this.mediaTitleRomaji,
    this.mediaTitleNative,
    this.externalIds,
    this.origin,
    this.episodeCount,
    this.year,
  });

  MediaArgs copyWith({
    String? mediaTitle,
    MediaType? type,
    String? sourceId,
    String? providerId,
    String? mediaId,
    String? mediaIdMal,
    String? mediaTitleRomaji,
    String? mediaTitleNative,
    MediaExternalIds? externalIds,
    int? episodeCount,
    int? year,
  }) {
    return MediaArgs(
      mediaTitle: mediaTitle ?? this.mediaTitle,
      type: type ?? this.type,
      sourceId: sourceId ?? this.sourceId,
      providerId: providerId ?? this.providerId,
      mediaId: mediaId ?? this.mediaId,
      mediaIdMal: mediaIdMal ?? this.mediaIdMal,
      mediaTitleRomaji: mediaTitleRomaji ?? this.mediaTitleRomaji,
      mediaTitleNative: mediaTitleNative ?? this.mediaTitleNative,
      externalIds: externalIds ?? this.externalIds,
      origin: origin,
      episodeCount: episodeCount ?? this.episodeCount,
      year: year ?? this.year,
    );
  }

  factory MediaArgs.fromMedia(UnifiedMedia media) {
    final origin = media.detailsRef;
    final isExtension = origin?.origin == MediaOrigin.extension;
    return MediaArgs(
      mediaTitle: media.title.getPreferedTitle,
      type: media.type,
      sourceId: isExtension
          ? origin!.provider
          : (origin == null ? media.sourceId : null),
      providerId: isExtension
          ? origin!.id.split('|').first
          : (origin == null && media.sourceId != null
                ? (media.providerId ?? media.id)
                : null),
      mediaId: media.id,
      mediaIdMal: media.idMal,
      mediaTitleRomaji: media.title.romaji,
      mediaTitleNative: media.title.native,
      externalIds: media.externalIds,
      origin: media.detailsRef,
      episodeCount: media.episodes,
      year: media.year,
    );
  }

  factory MediaArgs.fromTitle(
    String title, {
    required MediaType type,
    String? sourceId,
    String? providerId,
  }) {
    return MediaArgs(
      mediaTitle: title,
      type: type,
      sourceId: sourceId,
      providerId: providerId,
    );
  }

  UnifiedMedia toMedia() {
    return UnifiedMedia(
      id: mediaId ?? '',
      origin: origin,
      idMal: mediaIdMal,
      providerId: providerId,
      sourceId: sourceId,
      type: type,
      episodes: episodeCount,
      year: year,
      externalIds: externalIds ?? const MediaExternalIds(),
      title: MediaTitle(
        english: mediaTitle,
        romaji: mediaTitleRomaji,
        native: mediaTitleNative,
      ),
    );
  }

  String get preferenceKey {
    final reference = toMedia().detailsRef;
    if (reference != null) return reference.storageKey(type);
    return 'media-pref:${type.id}:${jsonEncode([
      sourceId, providerId, mediaId, mediaTitle, year,
    ])}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaArgs &&
          mediaTitle == other.mediaTitle &&
          type == other.type &&
          sourceId == other.sourceId &&
          providerId == other.providerId &&
          mediaId == other.mediaId &&
          origin == other.origin &&
          externalIds == other.externalIds &&
          mediaIdMal == other.mediaIdMal &&
          year == other.year;

  @override
  int get hashCode =>
      Object.hash(mediaTitle, type, sourceId, providerId, mediaId, origin, externalIds, mediaIdMal, year);
}

@Deprecated('Use MediaArgs instead')
typedef MatchArgs = MediaArgs;
