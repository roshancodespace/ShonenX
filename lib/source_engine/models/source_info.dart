import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

enum SourceType { inbuilt, extension, metadata }

class SourceInfo {
  final String id;
  final String name;
  final SourceType type;
  final MediaType mediaType;
  final String? iconUrl;
  final String? baseUrl;
  final String? lang;
  final bool isNsfw;
  final String? pkgName;
  final String? engineId;
  final String? sourceGroupId;
  final fw.MediaType? runtimeMediaType;
  final bool supportsPopular;
  final bool supportsLatest;
  final bool canSearch;
  final bool canBrowse;
  final bool metadataOnly;
  final bool supportsPlayback;
  final bool directById;
  final List<String> searchableTypes;
  final bool configurationRequired;

  bool get isTrackerSource => type == SourceType.metadata && engineId == null;
  bool get canPlay =>
      type != SourceType.metadata && !metadataOnly && supportsPlayback;

  String get key =>
      '${type == SourceType.metadata ? type.name : engineId ?? type.name}:$id';

  bool matchesKey(String value) => value == key || value == id;

  bool supportsType(MediaType type) {
    if (this.type == SourceType.metadata) return mediaType == type;
    return mediaType == type ||
        (runtimeMediaType == fw.MediaType.video &&
            (type == MediaType.MOVIE ||
                type == MediaType.TV ||
                type == MediaType.ANIME));
  }

  bool canSearchType(MediaType type) =>
      supportsType(type) &&
      !configurationRequired &&
      fw.SourceCapabilities(
        search: canSearch,
        searchableTypes: searchableTypes,
      ).supportsSearchFor(type.id);

  const SourceInfo({
    required this.id,
    required this.name,
    required this.type,
    required this.mediaType,
    this.iconUrl,
    this.baseUrl,
    this.lang,
    this.isNsfw = false,
    this.pkgName,
    this.engineId,
    this.sourceGroupId,
    this.runtimeMediaType,
    this.supportsPopular = true,
    this.supportsLatest = false,
    this.canSearch = true,
    this.canBrowse = true,
    this.metadataOnly = false,
    this.supportsPlayback = true,
    this.directById = false,
    this.searchableTypes = const [],
    this.configurationRequired = false,
  });

  factory SourceInfo.fromExtension(
    fw.ExtensionSource source,
    MediaType mediaType,
  ) => SourceInfo(
    id: source.id,
    name: source.name,
    type: SourceType.extension,
    mediaType: mediaType,
    iconUrl: source.iconUrl,
    baseUrl: source.baseUrl,
    lang: source.lang,
    isNsfw: source.isNsfw,
    pkgName: source.packageName,
    engineId: source.engineId,
    sourceGroupId: source.metadata['sourceGroupId']?.toString(),
    runtimeMediaType: source.mediaType,
    supportsPopular: source.supportsPopular,
    supportsLatest: source.supportsLatest,
    canSearch: source.capabilities.search,
    searchableTypes: source.capabilities.searchableTypes,
    configurationRequired: source.capabilities.configurationRequired,
    canBrowse: source.capabilities.catalog,
    supportsPlayback: !source.mediaType.isVideo || source.capabilities.streams,
    directById: source.capabilities.directById && source.capabilities.streams,
    metadataOnly:
        source.capabilities.metadata &&
        source.mediaType.isVideo &&
        !source.capabilities.streams,
  );

  fw.ExtensionSource toRuntimeSource() => fw.ExtensionSource(
    id: id,
    name: name,
    engineId: type == SourceType.inbuilt ? 'inbuilt' : engineId ?? '',
    mediaType:
        runtimeMediaType ??
        (switch (mediaType) {
          MediaType.ANIME => fw.MediaType.anime,
          MediaType.MANGA => fw.MediaType.manga,
          MediaType.NOVEL => fw.MediaType.novel,
          MediaType.MOVIE || MediaType.TV => fw.MediaType.video,
        }),
    iconUrl: iconUrl,
    baseUrl: baseUrl,
    lang: lang ?? 'all',
    isNsfw: isNsfw,
    metadata: {
      if (pkgName != null) 'pkgName': pkgName,
      if (sourceGroupId != null) 'sourceGroupId': sourceGroupId,
    },
  );

  String get groupKey => toRuntimeSource().sourceGroupKey;

  String get displayLang {
    if (lang != null && lang!.isNotEmpty) return lang!.toUpperCase();
    return switch (type) {
      SourceType.inbuilt => 'INBUILT',
      SourceType.metadata => 'METADATA',
      SourceType.extension => 'ALL',
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SourceInfo &&
          id == other.id &&
          type == other.type &&
          mediaType == other.mediaType &&
          engineId == other.engineId;

  @override
  int get hashCode => Object.hash(id, type, mediaType, engineId);

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'type': type.name,
    'mediaType': mediaType.name,
    'iconUrl': iconUrl,
    'baseUrl': baseUrl,
    'lang': lang,
    'isNsfw': isNsfw,
    'pkgName': pkgName,
    'engineId': engineId,
    'supportsPopular': supportsPopular,
    'supportsLatest': supportsLatest,
    'canSearch': canSearch,
    'canBrowse': canBrowse,
    'metadataOnly': metadataOnly,
    'supportsPlayback': supportsPlayback,
    'directById': directById,
    if (searchableTypes.isNotEmpty) 'searchableTypes': searchableTypes,
    if (configurationRequired) 'configurationRequired': true,
    if (sourceGroupId != null) 'sourceGroupId': sourceGroupId,
    if (runtimeMediaType != null) 'runtimeMediaType': runtimeMediaType!.name,
  };

  factory SourceInfo.fromMap(Map<String, dynamic> map) {
    return SourceInfo(
      id: map['id'],
      name: map['name'],
      type: SourceType.values.firstWhere((e) => e.name == map['type']),
      mediaType: MediaType.values.firstWhere(
        (e) => e.name == map['mediaType'],
        orElse: () => MediaType.ANIME,
      ),
      iconUrl: map['iconUrl'],
      baseUrl: map['baseUrl'],
      lang: map['lang'],
      isNsfw: map['isNsfw'] ?? false,
      pkgName: map['pkgName'],
      engineId: map['engineId'],
      supportsPopular: map['supportsPopular'] ?? true,
      supportsLatest: map['supportsLatest'] ?? false,
      canSearch: map['canSearch'] ?? true,
      canBrowse: map['canBrowse'] ?? true,
      metadataOnly: map['metadataOnly'] ?? map['type'] == 'metadata',
      supportsPlayback: map['supportsPlayback'] ?? true,
      directById: map['directById'] ?? false,
      searchableTypes:
          (map['searchableTypes'] as List?)?.whereType<String>().toList() ??
          const [],
      configurationRequired: map['configurationRequired'] == true,
      sourceGroupId: map['sourceGroupId'],
      runtimeMediaType: fw.MediaType.values
          .where((type) => type.name == map['runtimeMediaType'])
          .firstOrNull,
    );
  }
}

class SourceInfoGroup {
  final fw.ExtensionSourceGroup runtimeGroup;
  final List<SourceInfo> sources;

  const SourceInfoGroup(this.runtimeGroup, this.sources);

  String get key => runtimeGroup.key;
  String get variantLabel =>
      runtimeGroup.isMultiLanguage &&
          runtimeGroup.languages.length == sources.length
      ? '${runtimeGroup.languages.length} languages'
      : '${sources.length} variants';
}
