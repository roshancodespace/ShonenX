import 'package:shonenx/shared/models/unified_media.dart';

enum SourceType { inbuilt, extension }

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
  });

  /// Stable key identifying the owning extension package (or inbuilt source).
  String get groupKey {
    if (type == SourceType.inbuilt) return 'inbuilt:$id';
    final pkg = (pkgName != null && pkgName!.isNotEmpty) ? pkgName! : name;
    return '${engineId ?? ''}:$pkg';
  }

  String get displayLang {
    if (lang != null && lang!.isNotEmpty) return lang!.toUpperCase();
    return type == SourceType.inbuilt ? 'INBUILT' : 'ALL';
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
    );
  }
}
