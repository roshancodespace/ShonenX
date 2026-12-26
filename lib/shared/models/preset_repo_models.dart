import 'package:shonenx/shared/models/app_theme_preset.dart';

/// A community or official repository hosting ShonenX theme presets.
class PresetRepo {
  static const officialId = 'official_shonenx_presets';
  static const officialUrl =
      'https://raw.githubusercontent.com/roshancodespace/shonenx-presets/main/index.json';

  static const official = PresetRepo(
    id: officialId,
    name: 'ShonenX Official',
    url: officialUrl,
    isOfficial: true,
  );

  final String id;
  final String name;
  final String url;
  final bool isOfficial;

  const PresetRepo({
    required this.id,
    required this.name,
    required this.url,
    this.isOfficial = false,
  });

  /// Normalizes a GitHub `owner/repo`, GitHub web URL, or direct `index.json` URL
  /// into a raw `index.json` URL.
  static String normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;

    // owner/repo shorthand
    final slugMatch = RegExp(
      r'^([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)$',
    ).firstMatch(trimmed);
    if (slugMatch != null) {
      final owner = slugMatch.group(1);
      final repo = slugMatch.group(2);
      return 'https://raw.githubusercontent.com/$owner/$repo/main/index.json';
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.host == 'github.com') {
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segments.length >= 2) {
        final owner = segments[0];
        final repo = segments[1].replaceAll('.git', '');
        final branch = (segments.length >= 4 && segments[2] == 'tree')
            ? segments[3]
            : 'main';
        return 'https://raw.githubusercontent.com/$owner/$repo/$branch/index.json';
      }
    }

    return trimmed;
  }

  static String inferName(String raw) {
    final trimmed = raw.trim();
    final slugMatch = RegExp(
      r'^([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)$',
    ).firstMatch(trimmed);
    if (slugMatch != null) {
      return '${slugMatch.group(1)}/${slugMatch.group(2)}';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.pathSegments.length >= 2) {
      return '${uri.pathSegments[0]}/${uri.pathSegments[1]}';
    }
    return trimmed;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'url': url,
    'isOfficial': isOfficial,
  };

  factory PresetRepo.fromMap(Map<String, dynamic> map) => PresetRepo(
    id:
        map['id']?.toString() ??
        'repo_${DateTime.now().millisecondsSinceEpoch}',
    name: map['name']?.toString() ?? 'Custom Repo',
    url: map['url']?.toString() ?? '',
    isOfficial: map['isOfficial'] == true,
  );
}

/// An entry inside a preset repository's `index.json`.
class RemotePresetEntry {
  final String id;
  final String name;
  final String description;
  final String author;
  final int version;
  final PresetFormFactor formFactor;
  final List<int> previewColors;
  final String? previewImageUrl;
  final String presetUrl;
  final String? wallpaperUrl;
  final bool hasWallpaper;
  final String repoId;

  const RemotePresetEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.author,
    this.version = 1,
    this.formFactor = PresetFormFactor.both,
    required this.previewColors,
    this.previewImageUrl,
    required this.presetUrl,
    this.wallpaperUrl,
    bool? hasWallpaper,
    required this.repoId,
  }) : hasWallpaper = hasWallpaper ?? (wallpaperUrl != null);

  static String? _resolveUrl(String baseUrl, String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return Uri.parse(baseUrl).resolve(trimmed).toString();
  }

  static int? _parseColor(dynamic val) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) {
      var hex = val.trim().replaceFirst('#', '');
      if (hex.toLowerCase().startsWith('0x')) {
        hex = hex.substring(2);
      }
      if (hex.length == 6) hex = 'FF$hex';
      return int.tryParse(hex, radix: 16);
    }
    return null;
  }

  factory RemotePresetEntry.fromMap(
    Map<String, dynamic> map, {
    required String repoId,
    required String repoIndexUrl,
  }) {
    final resolvedPresetUrl =
        _resolveUrl(
          repoIndexUrl,
          map['presetUrl']?.toString() ?? map['file']?.toString(),
        ) ??
        '';
    final resolvedWallpaperUrl = _resolveUrl(
      repoIndexUrl,
      map['wallpaperUrl']?.toString(),
    );
    final parsedColors = (map['previewColors'] as List<dynamic>?)
        ?.map(_parseColor)
        .whereType<int>()
        .toList();
    return RemotePresetEntry(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Unnamed Preset',
      description: map['description']?.toString() ?? '',
      author: map['author']?.toString() ?? 'Community',
      version: (map['version'] as num?)?.toInt() ?? 1,
      formFactor: PresetFormFactor.fromString(map['formFactor']?.toString()),
      previewColors: (parsedColors != null && parsedColors.isNotEmpty)
          ? parsedColors
          : const [0xFF3D5AFE, 0xFF00E676, 0xFF1E1E2E],
      previewImageUrl: _resolveUrl(
        repoIndexUrl,
        map['previewImageUrl']?.toString() ?? map['preview']?.toString(),
      ),
      presetUrl: resolvedPresetUrl,
      wallpaperUrl: resolvedWallpaperUrl,
      hasWallpaper: map['hasWallpaper'] == true || resolvedWallpaperUrl != null,
      repoId: repoId,
    );
  }
}
