import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/updates/models/app_version.dart';
import 'package:shonenx/features/updates/models/github_release.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/core/utils/env.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class UpdatePreferences {
  final bool includePrerelease;
  final bool autoCheckOnStartup;
  final bool autoCheckExtensions;
  final int? lastSeenReleaseId;
  final int? lastDismissedReleaseId;

  const UpdatePreferences({
    this.includePrerelease = false,
    this.autoCheckOnStartup = true,
    this.autoCheckExtensions = true,
    this.lastSeenReleaseId,
    this.lastDismissedReleaseId,
  });

  UpdatePreferences copyWith({
    bool? includePrerelease,
    bool? autoCheckOnStartup,
    bool? autoCheckExtensions,
    int? lastSeenReleaseId,
    int? lastDismissedReleaseId,
    bool clearDismissed = false,
  }) {
    return UpdatePreferences(
      includePrerelease: includePrerelease ?? this.includePrerelease,
      autoCheckOnStartup: autoCheckOnStartup ?? this.autoCheckOnStartup,
      autoCheckExtensions: autoCheckExtensions ?? this.autoCheckExtensions,
      lastSeenReleaseId: lastSeenReleaseId ?? this.lastSeenReleaseId,
      lastDismissedReleaseId: clearDismissed
          ? null
          : (lastDismissedReleaseId ?? this.lastDismissedReleaseId),
    );
  }
}

class UpdatePrefsNotifier extends Notifier<UpdatePreferences> {
  static const _keyIncludePrerelease = 'update_include_prerelease';
  static const _keyAutoCheck = 'update_auto_check_startup';
  static const _keyAutoCheckExtensions = 'update_auto_check_extensions';
  static const _keyLastSeenId = 'update_last_seen_release_id';
  static const _keyLastDismissedId = 'update_last_dismissed_release_id';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  UpdatePreferences build() {
    return UpdatePreferences(
      includePrerelease: _prefs.getBool(_keyIncludePrerelease) ?? false,
      autoCheckOnStartup: _prefs.getBool(_keyAutoCheck) ?? true,
      autoCheckExtensions: _prefs.getBool(_keyAutoCheckExtensions) ?? true,
      lastSeenReleaseId: _prefs.getInt(_keyLastSeenId),
      lastDismissedReleaseId: _prefs.getInt(_keyLastDismissedId),
    );
  }

  Future<void> setIncludePrerelease(bool value) async {
    final requestRef = ref;
    await _prefs.setBool(_keyIncludePrerelease, value);
    if (!requestRef.mounted) return;
    state = state.copyWith(includePrerelease: value, clearDismissed: true);
  }

  Future<void> setAutoCheckOnStartup(bool value) async {
    final requestRef = ref;
    await _prefs.setBool(_keyAutoCheck, value);
    if (!requestRef.mounted) return;
    state = state.copyWith(autoCheckOnStartup: value);
  }

  Future<void> setAutoCheckExtensions(bool value) async {
    final requestRef = ref;
    await _prefs.setBool(_keyAutoCheckExtensions, value);
    if (!requestRef.mounted) return;
    state = state.copyWith(autoCheckExtensions: value);
  }

  Future<void> setLastSeenReleaseId(int id) async {
    final requestRef = ref;
    await _prefs.setInt(_keyLastSeenId, id);
    if (!requestRef.mounted) return;
    state = state.copyWith(lastSeenReleaseId: id);
  }

  Future<void> setLastDismissedReleaseId(int id) async {
    final requestRef = ref;
    await _prefs.setInt(_keyLastDismissedId, id);
    if (!requestRef.mounted) return;
    state = state.copyWith(lastDismissedReleaseId: id);
  }
}

final updatePrefsProvider =
    NotifierProvider<UpdatePrefsNotifier, UpdatePreferences>(
      UpdatePrefsNotifier.new,
    );

class UpdateService {
  final Ref _ref;
  final _log = AppLogger.scope('UpdateService');

  UpdateService(this._ref);

  HTTP get _client => _ref.read(httpClientProvider);

  static bool get isNixManaged =>
      Platform.isLinux &&
      (Platform.environment['SHONENX_NIX_MANAGED'] == '1' ||
          Platform.resolvedExecutable.startsWith('/nix/store/'));

  static String resolveRepo() {
    final envRepo = Env.RELEASE_REPO.trim();
    if (envRepo.isNotEmpty) return envRepo;
    return getCachedInstallerRepo() ?? 'roshancodespace/ShonenX';
  }

  static String? getCachedInstallerRepo() {
    try {
      final home = Platform.environment['HOME'] ?? '';
      final configHome =
          Platform.environment['XDG_CONFIG_HOME'] ??
          (home.isNotEmpty ? '$home/.config' : '');
      final candidates = [
        if (configHome.isNotEmpty) '$configHome/ShonenX/installer.cache',
        if (configHome.isNotEmpty) '$configHome/shonenx/installer.cache',
        if (home.isNotEmpty) '$home/.local/share/ShonenX/installer.cache',
        if (home.isNotEmpty) '$home/.local/share/shonenx/installer.cache',
      ];
      for (final path in candidates) {
        final f = File(path);
        if (f.existsSync()) {
          final lines = f.readAsLinesSync();
          for (final line in lines) {
            final match = RegExp(
              r'^REPO=["\x27]?([^"\x27\s]+)["\x27]?',
            ).firstMatch(line.trim());
            if (match != null &&
                match.group(1) != null &&
                match.group(1)!.isNotEmpty) {
              return match.group(1)!.trim();
            }
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<GitHubRelease?> checkForUpdate({bool force = false}) async {
    if (!_ref.mounted) return null;
    final repo = resolveRepo();
    if (repo.isEmpty) {
      _log.w('Release repo is not configured and no cached repo found.');
      return null;
    }

    final prefs = _ref.read(updatePrefsProvider);
    final apiUrl = 'https://api.github.com/repos/$repo/releases';

    _log.i(
      'Checking for updates from $apiUrl (includePrerelease: ${prefs.includePrerelease})...',
    );

    try {
      final response = await _client.get(
        apiUrl,
        headers: {
          'Accept': 'application/vnd.github.v3+json',
          'User-Agent': 'ShonenX-App',
        },
        cacheDuration: const Duration(minutes: 1),
      );
      if (!_ref.mounted) return null;

      if (response.statusCode != 200) {
        _log.w('Failed to fetch releases. Status code: ${response.statusCode}');
        return null;
      }

      final List<dynamic> data = jsonDecode(response.body);
      final releases = data
          .map((item) => GitHubRelease.fromJson(item as Map<String, dynamic>))
          .where((r) => !r.draft)
          .where((r) => prefs.includePrerelease || !r.prerelease)
          .where(
            (r) => isNixManaged
                ? r.assets.any(
                    (a) => a.name.toLowerCase() == 'shonenx-linux.zip',
                  )
                : r.hasCompatibleAsset,
          )
          .toList();

      if (releases.isEmpty) {
        _log.i('No suitable releases found on GitHub.');
        return null;
      }

      // Sort releases by Version descending (highest version first), then date, then ID
      releases.sort((a, b) {
        final verA = AppVersion.parse(a.tagName);
        final verB = AppVersion.parse(b.tagName);
        final cmp = verB.compareTo(verA);
        if (cmp != 0) return cmp;
        final dateCmp = b.publishedAt.compareTo(a.publishedAt);
        if (dateCmp != 0) return dateCmp;
        return b.id.compareTo(a.id);
      });
      final latestRelease = releases.first;

      final packageInfo = await PackageInfo.fromPlatform();
      if (!_ref.mounted) return null;
      final currentVersionStr =
          '${packageInfo.version}+${packageInfo.buildNumber}';
      final currentVersion = AppVersion.parse(currentVersionStr);
      final latestVersion = AppVersion.parse(latestRelease.tagName);

      _log.i(
        'Current version: $currentVersionStr ($currentVersion), Latest release tag: ${latestRelease.tagName} ($latestVersion, id: ${latestRelease.id})',
      );

      // Compare versions
      final cmp = latestVersion.compareTo(currentVersion);
      if (cmp > 0) {
        // Tag version is strictly newer
        if (!force && latestRelease.id == prefs.lastDismissedReleaseId) {
          _log.i('Release ${latestRelease.tagName} was previously dismissed.');
          return null;
        }
        return latestRelease;
      } else if (cmp == 0) {
        // Version string matches or couldn't be distinguished by string alone.
        // Compare release ID with stored last seen/installed ID.
        if (prefs.lastSeenReleaseId != null &&
            latestRelease.id != prefs.lastSeenReleaseId &&
            latestRelease.id != prefs.lastDismissedReleaseId &&
            latestRelease.id > prefs.lastSeenReleaseId!) {
          if (!force && latestRelease.id == prefs.lastDismissedReleaseId) {
            return null;
          }
          _log.i(
            'Same tag version but higher release ID (${latestRelease.id} > ${prefs.lastSeenReleaseId}).',
          );
          return latestRelease;
        }
      } else {
        // App version is newer or equal to latest release tag. Record as seen.
        if (prefs.lastSeenReleaseId != latestRelease.id) {
          await _ref
              .read(updatePrefsProvider.notifier)
              .setLastSeenReleaseId(latestRelease.id);
        }
      }
    } catch (e, st) {
      _log.e('Error while checking for updates', e, st);
    }

    return null;
  }

  static int compareVersions(String tag, String currentVersion) {
    return AppVersion.compare(tag, currentVersion);
  }

  Future<List<GitHubRelease>> fetchAllReleases() async {
    final repo = resolveRepo();
    if (repo.isEmpty) return [];
    final apiUrl = 'https://api.github.com/repos/$repo/releases';
    try {
      final response = await _client.get(
        apiUrl,
        headers: {
          'Accept': 'application/vnd.github.v3+json',
          'User-Agent': 'ShonenX-App',
        },
        cacheDuration: const Duration(minutes: 1),
      );
      if (response.statusCode != 200) return [];
      final List<dynamic> data = jsonDecode(response.body);
      final releases = data
          .map((item) => GitHubRelease.fromJson(item as Map<String, dynamic>))
          .where((r) => !r.draft)
          .toList();
      releases.sort((a, b) {
        final verA = AppVersion.parse(a.tagName);
        final verB = AppVersion.parse(b.tagName);
        final cmp = verB.compareTo(verA);
        if (cmp != 0) return cmp;
        return b.publishedAt.compareTo(a.publishedAt);
      });
      return releases;
    } catch (e, st) {
      _log.e('Error fetching all releases', e, st);
      return [];
    }
  }
}

final updateServiceProvider = Provider<UpdateService>((ref) {
  return UpdateService(ref);
});

final releasesListProvider = FutureProvider.autoDispose<List<GitHubRelease>>((
  ref,
) async {
  final service = ref.watch(updateServiceProvider);
  return service.fetchAllReleases();
});
