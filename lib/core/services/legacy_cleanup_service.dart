import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/core/utils/app_logger.dart';

typedef _CleanupTask = Future<void> Function(
  Directory docsDir,
  Directory supportDir,
);

/// Removes residual files and directories left behind by removed features.
class LegacyCleanupService {
  LegacyCleanupService._();

  static final _log = AppLogger.scope('LegacyCleanup');

  static const _tasks = <String, _CleanupTask>{
    'dsl_providers': _cleanupOldDslProviders,
    'anymex_extension_bridge': _cleanupLegacyAnymexRuntime,
  };

  static Future<void> run() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final supportDir = await getApplicationSupportDirectory();

    for (final entry in _tasks.entries) {
      try {
        await entry.value(docsDir, supportDir);
      } catch (e) {
        _log.w('Cleanup "${entry.key}" failed: $e');
      }
    }
  }

  static Future<void> _cleanupOldDslProviders(
    Directory docsDir,
    Directory supportDir,
  ) async {
    final dslDir = Platform.isAndroid || Platform.isIOS || Platform.isMacOS
        ? Directory(p.join(docsDir.path, 'dsl_providers'))
        : Directory(p.join(docsDir.path, 'ShonenX', 'dsl_providers'));
    await _deleteDirIfExists(dslDir);
  }

  static Future<void> _cleanupLegacyAnymexRuntime(
    Directory docsDir,
    Directory supportDir,
  ) async {
    final baseDir = Platform.isIOS ? supportDir : docsDir;
    const roots = ['ShonenX', 'AnymeX'];
    const subdirs = ['Tools', 'Runtime', 'Extensions'];

    for (final root in roots) {
      final rootDir = Directory(p.join(baseDir.path, root));
      if (!await rootDir.exists()) continue;

      for (final sub in subdirs) {
        await _deleteDirIfExists(Directory(p.join(rootDir.path, sub)));
      }

      await for (final entity in rootDir.list(followLinks: false)) {
        if (entity is File &&
            p.basename(entity.path).startsWith('jre_archive')) {
          await _deleteFileIfExists(entity);
        }
      }
    }
  }

  static Future<void> _deleteDirIfExists(Directory dir) async {
    if (!await dir.exists()) return;
    await dir.delete(recursive: true);
    _log.i('Deleted legacy directory: ${dir.path}');
  }

  static Future<void> _deleteFileIfExists(File file) async {
    if (!await file.exists()) return;
    await file.delete();
    _log.i('Deleted legacy file: ${file.path}');
  }
}
