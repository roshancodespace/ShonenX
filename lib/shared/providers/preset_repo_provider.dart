import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/shared/models/app_theme_preset.dart';
import 'package:shonenx/shared/models/preset_repo_models.dart';
import 'package:shonenx/shared/models/sxtheme_codec.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class PresetRepoState {
  final List<PresetRepo> repos;
  final String selectedRepoId;
  final Map<String, List<RemotePresetEntry>> entriesByRepo;
  final bool isLoading;
  final String? error;

  const PresetRepoState({
    this.repos = const [PresetRepo.official],
    this.selectedRepoId = PresetRepo.officialId,
    this.entriesByRepo = const {},
    this.isLoading = false,
    this.error,
  });

  PresetRepo get selectedRepo => repos.firstWhere(
    (r) => r.id == selectedRepoId,
    orElse: () => repos.first,
  );

  List<RemotePresetEntry> get currentEntries =>
      entriesByRepo[selectedRepo.id] ?? const [];

  PresetRepoState copyWith({
    List<PresetRepo>? repos,
    String? selectedRepoId,
    Map<String, List<RemotePresetEntry>>? entriesByRepo,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return PresetRepoState(
      repos: repos ?? this.repos,
      selectedRepoId: selectedRepoId ?? this.selectedRepoId,
      entriesByRepo: entriesByRepo ?? this.entriesByRepo,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class PresetRepoNotifier extends Notifier<PresetRepoState> {
  static const _reposKey = 'app_preset_repos_v1';
  static const _selectedRepoKey = 'app_selected_preset_repo_v1';

  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

  @override
  PresetRepoState build() {
    final rawRepos = _storage.getString(_reposKey);
    final List<PresetRepo> loaded = [PresetRepo.official];

    if (rawRepos != null) {
      try {
        final list = jsonDecode(rawRepos) as List<dynamic>;
        for (final item in list) {
          final repo = PresetRepo.fromMap(item as Map<String, dynamic>);
          if (repo.id != PresetRepo.officialId && repo.url.isNotEmpty) {
            loaded.add(repo);
          }
        }
      } catch (_) {}
    }

    final selectedId =
        _storage.getString(_selectedRepoKey) ?? PresetRepo.officialId;

    return PresetRepoState(
      repos: loaded,
      selectedRepoId: loaded.any((r) => r.id == selectedId)
          ? selectedId
          : PresetRepo.officialId,
    );
  }

  void selectRepo(String repoId) {
    if (state.selectedRepoId == repoId) return;
    _storage.setString(_selectedRepoKey, repoId);
    state = state.copyWith(selectedRepoId: repoId, clearError: true);
    if (!state.entriesByRepo.containsKey(repoId)) {
      refreshSelectedRepo();
    }
  }

  void addRepo(String rawUrlOrSlug, {String? name}) {
    final normalizedUrl = PresetRepo.normalizeUrl(rawUrlOrSlug);
    if (normalizedUrl.isEmpty) return;

    final existing = state.repos.where((r) => r.url == normalizedUrl).firstOrNull;
    if (existing != null) {
      selectRepo(existing.id);
      return;
    }

    final repo = PresetRepo(
      id: 'repo_${DateTime.now().millisecondsSinceEpoch}',
      name: (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : PresetRepo.inferName(rawUrlOrSlug),
      url: normalizedUrl,
    );

    final updated = [...state.repos, repo];
    _saveRepos(updated);
    _storage.setString(_selectedRepoKey, repo.id);
    state = state.copyWith(
      repos: updated,
      selectedRepoId: repo.id,
      clearError: true,
    );
    refreshSelectedRepo();
  }

  void removeRepo(String repoId) {
    if (repoId == PresetRepo.officialId) return;
    final updated = state.repos.where((r) => r.id != repoId).toList();
    final nextSelected = state.selectedRepoId == repoId
        ? PresetRepo.officialId
        : state.selectedRepoId;
    final updatedEntries = Map<String, List<RemotePresetEntry>>.from(
      state.entriesByRepo,
    )..remove(repoId);

    _saveRepos(updated);
    _storage.setString(_selectedRepoKey, nextSelected);
    state = state.copyWith(
      repos: updated,
      selectedRepoId: nextSelected,
      entriesByRepo: updatedEntries,
    );
  }

  Future<void> refreshSelectedRepo() async {
    final repo = state.selectedRepo;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final http = ref.read(httpClientProvider);
      final response = await http.get(repo.url);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      final rawList = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic>
                ? (decoded['presets'] as List<dynamic>? ?? const [])
                : const <dynamic>[]);

      final entries = rawList
          .whereType<Map<String, dynamic>>()
          .map(
            (m) => RemotePresetEntry.fromMap(
              m,
              repoId: repo.id,
              repoIndexUrl: repo.url,
            ),
          )
          .where((e) => e.presetUrl.isNotEmpty)
          .toList();

      final updatedMap = Map<String, List<RemotePresetEntry>>.from(
        state.entriesByRepo,
      )..[repo.id] = entries;

      state = state.copyWith(entriesByRepo: updatedMap, isLoading: false);
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load repository: $e',
      );
    }
  }

  Future<AppThemePreset> downloadRemotePreset(RemotePresetEntry entry) async {
    final http = ref.read(httpClientProvider);
    final response = await http.get(entry.presetUrl);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Failed to download preset (HTTP ${response.statusCode})',
      );
    }

    var preset = SxThemeCodec.decode(response.bodyBytes);

    // Ensure repo-level metadata/wallpaperUrl are preserved if omitted in file
    if (entry.wallpaperUrl != null &&
        (preset.wallpaper?.imageUrl == null ||
            preset.wallpaper!.imageUrl!.isEmpty)) {
      final wp = preset.wallpaper ?? const PresetWallpaper();
      preset = preset.copyWith(
        wallpaper: PresetWallpaper(
          imageUrl: entry.wallpaperUrl,
          blur: wp.blur,
          opacity: wp.opacity,
          saturation: wp.saturation,
          brightness: wp.brightness,
          imageColorSeed: wp.imageColorSeed,
        ),
      );
    }

    return preset.copyWith(
      id: entry.id.isNotEmpty ? entry.id : preset.id,
      formFactor: entry.formFactor,
      previewImageUrl: entry.previewImageUrl ?? preset.previewImageUrl,
    );
  }

  void _saveRepos(List<PresetRepo> repos) {
    final customOnly = repos.where((r) => !r.isOfficial).map((r) => r.toMap()).toList();
    _storage.setString(_reposKey, jsonEncode(customOnly));
  }
}

final presetRepoProvider =
    NotifierProvider.autoDispose<PresetRepoNotifier, PresetRepoState>(
      PresetRepoNotifier.new,
    );
