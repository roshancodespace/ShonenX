import 'dart:convert';

import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

const cinemetaId = 'cinemeta';
const cinemetaManifestUrl = 'https://v3-cinemeta.strem.io/manifest.json';

const cinemetaSources = [
  SourceInfo(
    id: cinemetaId,
    name: 'Cinemeta',
    type: SourceType.metadata,
    mediaType: MediaType.MOVIE,
    engineId: 'stremio',
    metadataOnly: true,
  ),
  SourceInfo(
    id: cinemetaId,
    name: 'Cinemeta',
    type: SourceType.metadata,
    mediaType: MediaType.TV,
    engineId: 'stremio',
    metadataOnly: true,
  ),
];

fw.ExtensionSource cinemetaRuntimeSource(MediaType mediaType) {
  final type = mediaType == MediaType.MOVIE ? 'movie' : 'series';
  final genres = [
    'Action',
    'Adventure',
    'Animation',
    'Biography',
    'Comedy',
    'Crime',
    'Documentary',
    'Drama',
    'Family',
    'Fantasy',
    'History',
    'Horror',
    'Mystery',
    'Romance',
    'Sci-Fi',
    'Sport',
    'Thriller',
    'War',
    'Western',
    if (type == 'series') ...['Reality-TV', 'Talk-Show', 'Game-Show'],
  ];
  final manifest = {
    'id': 'com.linvo.cinemeta',
    'name': 'Cinemeta',
    'version': '3.0.14',
    'resources': ['catalog', 'meta'],
    'types': [type],
    'idPrefixes': ['tt'],
    'catalogs': [
      {
        'type': type,
        'id': 'top',
        'name': 'Popular',
        'extra': [
          {'name': 'genre', 'options': genres},
          {'name': 'search'},
          {'name': 'skip'},
        ],
      },
      {
        'type': type,
        'id': 'imdbRating',
        'name': 'Featured',
        'extra': [
          {'name': 'genre', 'options': genres},
          {'name': 'skip'},
        ],
      },
    ],
  };
  return fw.StremioEngine()
      .parseCatalog(jsonEncode(manifest), cinemetaManifestUrl)
      .single;
}
