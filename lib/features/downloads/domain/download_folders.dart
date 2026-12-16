import 'package:path/path.dart' as p;
import 'package:shonenx/shared/models/unified_media.dart';

class DownloadFolders {
  static final _unsafeCharacters = RegExp(r'[\\/:*?"<>|]');

  static String sanitizeName(String name) {
    final sanitized = name.replaceAll(_unsafeCharacters, '_');
    return switch (sanitized) {
      '' || '.' || '..' => '_',
      _ => sanitized,
    };
  }

  static String typePath(String rootPath, MediaType type) =>
      p.join(rootPath, type.displayName);

  static String? seasonFolderName(int? season) =>
      season != null ? 'S$season' : null;

  static int? parseSeasonFolder(String name) {
    final match = RegExp(r'^S(\d+)$', caseSensitive: false).firstMatch(name);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  static String mediaPath(
    String rootPath,
    UnifiedMedia media, {
    int? season,
  }) {
    final base = p.join(
      typePath(rootPath, media.type),
      sanitizeName(media.title.getPreferedTitle),
    );
    final seasonDir = seasonFolderName(season);
    return seasonDir != null ? p.join(base, seasonDir) : base;
  }

  static MediaType? typeForFolder(String name) {
    final normalized = name.toLowerCase();
    return MediaType.values
        .where(
          (type) =>
              normalized == type.displayName.toLowerCase() ||
              normalized == type.id,
        )
        .firstOrNull;
  }
}
