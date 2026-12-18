import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/core/utils/app_logger.dart';

class MpvBundleSpec {
  final String abi;
  final Uri url;
  final String sha256;
  final String archiveEntry;
  final String version;

  const MpvBundleSpec({
    required this.abi,
    required this.url,
    required this.sha256,
    required this.archiveEntry,
    required this.version,
  });
}

/// Manages downloading, verifying, extracting, and locating `libmpv.so` on Android.
class MpvEngineService {
  MpvEngineService._();
  static final MpvEngineService instance = MpvEngineService._();

  static final _log = AppLogger.scope('MpvEngineService');
  static const _version = 'v1.3.2';

  static final Map<Abi, MpvBundleSpec> _androidBundles = {
    Abi.androidArm64: MpvBundleSpec(
      abi: 'arm64-v8a',
      url: Uri(
        scheme: 'https',
        host: 'github.com',
        path:
            '/Predidit/libmpv-android-video-build/releases/download/$_version/default-arm64-v8a.jar',
      ),
      sha256:
          '3daf92f3c678f992f9ab27977135a6e76c5a2567656ebe5c3363df1c713992d7',
      archiveEntry: 'lib/arm64-v8a/libmpv.so',
      version: _version,
    ),
    Abi.androidArm: MpvBundleSpec(
      abi: 'armeabi-v7a',
      url: Uri(
        scheme: 'https',
        host: 'github.com',
        path:
            '/Predidit/libmpv-android-video-build/releases/download/$_version/default-armeabi-v7a.jar',
      ),
      sha256:
          'cb1030dd5ddcbe6beb5cd0c922a44797fdf2121282b11a12922a7fe0f65e4ff2',
      archiveEntry: 'lib/armeabi-v7a/libmpv.so',
      version: _version,
    ),
    Abi.androidX64: MpvBundleSpec(
      abi: 'x86_64',
      url: Uri(
        scheme: 'https',
        host: 'github.com',
        path:
            '/Predidit/libmpv-android-video-build/releases/download/$_version/default-x86_64.jar',
      ),
      sha256:
          '2504eb12c2c5674cec0b7df9ad36739967593f830cd218b9c8dc70cfdef7dcb1',
      archiveEntry: 'lib/x86_64/libmpv.so',
      version: _version,
    ),
    Abi.androidIA32: MpvBundleSpec(
      abi: 'x86',
      url: Uri(
        scheme: 'https',
        host: 'github.com',
        path:
            '/Predidit/libmpv-android-video-build/releases/download/$_version/default-x86.jar',
      ),
      sha256:
          '90b7a3315be20ab7963f7083d61c5ba9700a366b3bc51b5c65ffc48f96aa1f6d',
      archiveEntry: 'lib/x86/libmpv.so',
      version: _version,
    ),
  };

  bool get isDownloadSupported => Platform.isAndroid;

  MpvBundleSpec? get currentSpec {
    if (!Platform.isAndroid) return null;
    return _androidBundles[Abi.current()];
  }

  /// Whether `libmpv` is already bundled in the APK/executable.
  bool isBundledAvailable() {
    if (!Platform.isAndroid) return true;
    try {
      DynamicLibrary.open('libmpv.so');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Directory> _engineDir() async {
    final supportDir = await getApplicationSupportDirectory();
    return Directory(p.join(supportDir.path, 'media_kit'));
  }

  Future<String?> getDownloadedLibraryPath() async {
    final spec = currentSpec;
    if (spec == null) return null;
    final dir = await _engineDir();
    final libFile = File(p.join(dir.path, 'libmpv.so'));
    final stampFile = File(p.join(dir.path, 'libmpv.sha256'));
    if (!await libFile.exists() || !await stampFile.exists()) {
      return null;
    }
    final stamp = (await stampFile.readAsString()).trim();
    if (stamp != spec.sha256) return null;
    return libFile.path;
  }

  Future<int?> getDownloadedSizeBytes() async {
    final path = await getDownloadedLibraryPath();
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return file.length();
  }

  Future<bool> isEngineReady() async {
    if (MediaKit.isInitialized) return true;
    if (isBundledAvailable()) return true;
    return (await getDownloadedLibraryPath()) != null;
  }

  /// Ensures `MediaKit.ensureInitialized` has been called with either the
  /// downloaded `libmpv.so` or the bundled library.
  Future<void> ensureMediaKitInitialized() async {
    if (MediaKit.isInitialized) return;
    final downloaded = await getDownloadedLibraryPath();
    if (downloaded != null) {
      MediaKit.ensureInitialized(libmpv: downloaded);
      return;
    }
    MediaKit.ensureInitialized();
  }

  /// Downloads, verifies, and extracts `libmpv.so` for the current Android ABI.
  Future<String> downloadEngine({
    void Function(int received, int total)? onProgress,
    void Function()? onExtracting,
  }) async {
    final spec = currentSpec;
    if (spec == null) {
      throw UnsupportedError(
        'Runtime libmpv download is not supported on ${Platform.operatingSystem}',
      );
    }

    final dir = await _engineDir();
    await dir.create(recursive: true);

    final partialArchive = File(p.join(dir.path, 'libmpv.jar.partial'));
    final archiveFile = File(p.join(dir.path, 'libmpv.jar'));
    final targetLib = File(p.join(dir.path, 'libmpv.so'));
    final tempLib = File(p.join(dir.path, 'libmpv.so.tmp'));
    final stampFile = File(p.join(dir.path, 'libmpv.sha256'));

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);

    try {
      _log.i('Downloading libmpv (${spec.abi}) from ${spec.url}');
      final request = await client.getUrl(spec.url);
      request.headers.set(HttpHeaders.userAgentHeader, 'ShonenX');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Failed to download video engine (HTTP ${response.statusCode})',
          uri: spec.url,
        );
      }

      final total = response.contentLength;
      var received = 0;

      if (await partialArchive.exists()) await partialArchive.delete();
      final sink = partialArchive.openWrite();
      try {
        await for (final chunk in response.timeout(
          const Duration(minutes: 5),
        )) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      final actualHash =
          (await sha256.bind(partialArchive.openRead()).first).toString();
      if (actualHash != spec.sha256) {
        await partialArchive.delete();
        throw StateError(
          'Checksum mismatch for libmpv (${spec.abi}): expected ${spec.sha256}, got $actualHash',
        );
      }

      if (await archiveFile.exists()) await archiveFile.delete();
      await partialArchive.rename(archiveFile.path);

      onExtracting?.call();
      _log.i('Extracting ${spec.archiveEntry}');

      if (await tempLib.exists()) await tempLib.delete();
      final input = InputFileStream(archiveFile.path);
      var extracted = false;
      try {
        final archive = ZipDecoder().decodeStream(input);
        for (final entry in archive) {
          if (!entry.isFile) continue;
          if (entry.name == spec.archiveEntry) {
            final out = OutputFileStream(tempLib.path);
            try {
              entry.writeContent(out);
            } finally {
              await out.close();
            }
            extracted = true;
            break;
          }
        }
      } finally {
        await input.close();
      }

      if (!extracted || !await tempLib.exists()) {
        throw StateError(
          'Missing ${spec.archiveEntry} in downloaded archive',
        );
      }

      if (await targetLib.exists()) await targetLib.delete();
      await tempLib.rename(targetLib.path);
      await stampFile.writeAsString(spec.sha256, flush: true);
      if (await archiveFile.exists()) await archiveFile.delete();

      _log.s('libmpv (${spec.abi}) ready at ${targetLib.path}');
      return targetLib.path;
    } catch (e, st) {
      _log.e('Failed to download libmpv', e, st);
      if (await partialArchive.exists()) {
        await partialArchive.delete().catchError((_) => partialArchive);
      }
      if (await tempLib.exists()) {
        await tempLib.delete().catchError((_) => tempLib);
      }
      if (await archiveFile.exists()) {
        await archiveFile.delete().catchError((_) => archiveFile);
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> deleteDownloadedEngine() async {
    final dir = await _engineDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
