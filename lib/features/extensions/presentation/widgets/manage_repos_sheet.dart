import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/core/utils/snackbar_utils.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';

class ManageReposSheet extends ConsumerStatefulWidget {
  final String? managerId;
  final String? autoAddUrl;
  final String? autoAddType;
  final String? autoAddManager;

  const ManageReposSheet({
    super.key,
    this.managerId,
    this.autoAddUrl,
    this.autoAddType,
    this.autoAddManager,
  });

  @override
  ConsumerState<ManageReposSheet> createState() => _ManageReposSheetState();
}

class _ManageReposSheetState extends ConsumerState<ManageReposSheet> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  late String _selectedEngineId;
  late fw.MediaType _selectedType;
  late int _selectedTab = widget.autoAddUrl != null ? 1 : 0;

  @override
  void initState() {
    super.initState();
    if (widget.autoAddManager != null &&
        _availableEngines.any((e) => e.$1 == widget.autoAddManager)) {
      _selectedEngineId = widget.autoAddManager!;
    } else if (widget.autoAddUrl != null) {
      final lower = widget.autoAddUrl!.toLowerCase();
      _selectedEngineId = _availableEngines
          .map((e) => e.$1)
          .firstWhere(
            (id) => lower.contains(id),
            orElse: () =>
                widget.managerId?.replaceAll('-desktop', '') ?? 'aniyomi',
          );
    } else {
      _selectedEngineId =
          widget.managerId?.replaceAll('-desktop', '') ?? 'aniyomi';
    }

    if (!_availableEngines.any((e) => e.$1 == _selectedEngineId)) {
      _selectedEngineId = 'aniyomi';
    }

    if (widget.autoAddType != null &&
        widget.autoAddType!.toLowerCase() == 'manga') {
      _selectedType = fw.MediaType.manga;
    } else if (widget.autoAddType != null &&
        widget.autoAddType!.toLowerCase() == 'novel') {
      _selectedType = fw.MediaType.novel;
    } else if (widget.autoAddType != null &&
        widget.autoAddType!.toLowerCase() == 'anime') {
      _selectedType = fw.MediaType.anime;
    } else if (_selectedEngineId == 'kotatsu' ||
        _selectedEngineId == 'mihon' ||
        _selectedEngineId == 'tsundoku') {
      _selectedType = fw.MediaType.manga;
    } else if (const {
      'lnreader',
      'legado',
      'ireader',
    }.contains(_selectedEngineId)) {
      _selectedType = fw.MediaType.novel;
    } else {
      _selectedType = fw.MediaType.anime;
    }

    if (widget.autoAddUrl != null && widget.autoAddUrl!.isNotEmpty) {
      _controller.text = widget.autoAddUrl!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _addRepo());
    }
  }

  @override
  void dispose() {
    SnackbarUtils.dismissCurrent();
    _controller.dispose();
    super.dispose();
  }

  String? _parseRepoUrl(String input) {
    input = input.trim();
    if (input.isEmpty) return null;
    return ExtensionAdapter.normalizeRepoUrl(input, _selectedEngineId);
  }

  void _showSnackBar(
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    AppSnackbar.show(
      context,
      message: message,
      type: isError
          ? AppSnackbarType.error
          : isSuccess
          ? AppSnackbarType.success
          : AppSnackbarType.info,
    );
  }

  Future<void> _addRepo() async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;

    final parsedUrl = _parseRepoUrl(url);
    if (parsedUrl == null) {
      _showSnackBar('Invalid repository URL.', isError: true);
      return;
    }

    // Check if repository already exists in active repositories for selected type
    try {
      final engine = ShonenXExtensionService.instance?.framework.engines.find(
        _selectedEngineId.replaceAll('-desktop', ''),
      );
      if (engine != null) {
        final existingRepos = await engine.getRepositories();
        if (existingRepos.any(
          (r) => r.url.trim().toLowerCase() == parsedUrl.trim().toLowerCase(),
        )) {
          final typeName = _selectedType == fw.MediaType.anime
              ? 'Anime'
              : 'Manga';
          _showSnackBar(
            '$typeName repository is already in your active list for ${_getEngineName(_selectedEngineId)}.',
            isError: true,
          );
          return;
        }
      }
    } catch (_) {}

    setState(() => _isLoading = true);
    try {
      final adapter = ref.read(extensionAdapterProvider);
      final added = await adapter.addRepo(
        parsedUrl,
        _selectedEngineId,
        _selectedType,
      );

      if (mounted) {
        if (added) {
          _controller.clear();
          final engineId = _selectedEngineId.replaceAll('-desktop', '');
          await ShonenXExtensionService.instance?.refreshAvailableSources(
            engineId: engineId,
            forceRefresh: true,
          );
          if (!mounted) return;
          // Invalidate so the UI rebuilds with fresh data
          ref.invalidate(activeExtReposProvider);
          ref.invalidateAllSources();
          final typeName = _selectedType == fw.MediaType.anime
              ? 'Anime'
              : 'Manga';
          _showSnackBar(
            '$typeName repository added to ${_getEngineName(_selectedEngineId)} successfully!',
            isSuccess: true,
          );
        } else {
          _showSnackBar(
            'Failed to add repository to ${_getEngineName(_selectedEngineId)}.',
            isError: true,
          );
        }
      }
    } catch (e) {
      String message = e.toString();
      if (message.startsWith('Exception: ')) {
        message = message.substring('Exception: '.length);
      }
      if (mounted) {
        _showSnackBar('Failed to add repository: $message', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _removeRepo(String url, String managerId) async {
    setState(() => _isLoading = true);
    try {
      final adapter = ref.read(extensionAdapterProvider);
      final removed = await adapter.removeRepo(url, managerId);

      if (removed) {
        final engineId = managerId.replaceAll('-desktop', '');
        await ShonenXExtensionService.instance?.refreshAvailableSources(
          engineId: engineId,
          forceRefresh: true,
        );
        if (!mounted) return;
        ref.invalidate(activeExtReposProvider);
        ref.invalidateAllSources();
        if (mounted) {
          _showSnackBar('Repository removed successfully.', isSuccess: true);
        }
      } else {
        if (mounted) {
          _showSnackBar('Failed to remove repository.', isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Failed to remove repository: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  static const _availableEngines = [
    ('aniyomi', 'Tachiyomi / Aniyomi', Icons.video_library_rounded),
    ('mangayomi', 'Mangayomi', Icons.auto_awesome_mosaic_rounded),
    ('cloudstream', 'CloudStream', Icons.cloud_queue_rounded),
    ('kotatsu', 'Kotatsu', Icons.menu_book_rounded),
    ('sora', 'Sora', Icons.auto_stories_rounded),
    ('lnreader', 'LNReader', Icons.menu_book_outlined),
    ('legado', 'Legado', Icons.library_books_outlined),
    ('ireader', 'IReader', Icons.chrome_reader_mode_outlined),
    ('tsundoku', 'Tsundoku', Icons.collections_bookmark_outlined),
    ('stremio', 'Stremio', Icons.live_tv_rounded),
    ('nuvio', 'Nuvio', Icons.extension_rounded),
  ];

  Future<void> _confirmClearAllRepos() async {
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: 'Delete All Repositories?',
      icon: Icon(
        Icons.delete_sweep_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      child: Text(
        'This will remove all added extension repositories across all engines.\n\nAre you sure you want to delete all repositories?',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Delete All',
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        final adapter = ref.read(extensionAdapterProvider);
        await adapter.clearAllRepos();
        ref.invalidate(activeExtReposProvider);
        ref.invalidate(availableAnimeSourcesProvider);
        ref.invalidate(availableMangaSourcesProvider);
        ref.invalidate(availableNovelSourcesProvider);
        if (mounted) {
          _showSnackBar('All repositories have been deleted.', isSuccess: true);
        }
      } catch (e) {
        if (mounted) {
          _showSnackBar('Failed to delete repositories: $e', isError: true);
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  String _getEngineName(String id) {
    switch (id.replaceAll('-desktop', '').toLowerCase()) {
      case 'mangayomi':
        return 'Mangayomi';
      case 'aniyomi':
        return 'Tachiyomi / Aniyomi';
      case 'cloudstream':
        return 'CloudStream';
      case 'kotatsu':
        return 'Kotatsu';
      case 'sora':
        return 'Sora';
      default:
        return id.toUpperCase();
    }
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: 0.9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildRepoTitle(BuildContext context, String displayName) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (displayName.contains(' / ')) {
      final parts = displayName.split(' / ');
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${parts[0]} / ',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: cs.onSurfaceVariant,
                fontSize: 13.5,
              ),
            ),
            TextSpan(
              text: parts[1],
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Text(
      displayName,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildEngineChip({
    required BuildContext context,
    required String id,
    required String label,
    required IconData icon,
    required bool isSelected,
    required double roundness,
  }) {
    final cs = Theme.of(context).colorScheme;
    return AppChip(
      label: label,
      selected: isSelected,
      showBorder: false,
      enabled: !_isLoading,
      avatar: Icon(
        icon,
        size: 16,
        color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
      ),
      onSelected: (_) {
        setState(() {
          _selectedEngineId = id;
          if (id == 'kotatsu') {
            _selectedType = fw.MediaType.manga;
          } else if (id == 'cloudstream') {
            _selectedType = fw.MediaType.anime;
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final roundness = GlobalUI.uiRoundness;
    final activeRepos =
        ref.watch(activeExtReposProvider).asData?.value ?? const [];

    return AppBottomSheet(
      title: 'Manage Repositories',
      titleIcon: Icons.folder_copy_rounded,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButtonGroup<int>(
              expandSegments: true,
              segments: [
                ButtonSegment(
                  value: 0,
                  icon: const Icon(Icons.list_alt_rounded, size: 18),
                  label: Text('Repositories (${activeRepos.length})'),
                ),
                const ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.add_link_rounded, size: 18),
                  label: Text('Add Repo'),
                ),
              ],
              selected: {_selectedTab},
              onSelectionChanged: (set) =>
                  setState(() => _selectedTab = set.first),
            ),
            const SizedBox(height: 16),
            if (_selectedTab == 1) ...[
              _buildSectionHeader(context, 'TARGET ENGINE'),
              const SizedBox(height: 2),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _availableEngines.map((engine) {
                    final isSelected = _selectedEngineId == engine.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildEngineChip(
                        context: context,
                        id: engine.$1,
                        label: engine.$2,
                        icon: engine.$3,
                        isSelected: isSelected,
                        roundness: roundness,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              _buildSectionHeader(context, 'REPOSITORY TYPE'),
              const SizedBox(height: 2),
              AppButtonGroup<fw.MediaType>(
                expandSegments: true,
                segments: [
                  ButtonSegment<fw.MediaType>(
                    value: fw.MediaType.anime,
                    enabled: !_isLoading && _selectedEngineId != 'kotatsu',
                    icon: const Icon(Icons.movie_filter_rounded, size: 18),
                    label: const Text('Anime'),
                  ),
                  ButtonSegment<fw.MediaType>(
                    value: fw.MediaType.manga,
                    enabled: !_isLoading && _selectedEngineId != 'cloudstream',
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: const Text('Manga'),
                  ),
                  ButtonSegment<fw.MediaType>(
                    value: fw.MediaType.novel,
                    enabled: !_isLoading,
                    icon: const Icon(Icons.auto_stories_outlined, size: 18),
                    label: const Text('Novel'),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: _isLoading
                    ? null
                    : (newSelection) {
                        setState(() => _selectedType = newSelection.first);
                      },
              ),
              const SizedBox(height: 16),
              _buildSectionHeader(context, 'REPOSITORY URL'),
              const SizedBox(height: 2),
              AppSearchBar(
                controller: _controller,
                autofocus: false,
                hintText: 'https://... (GitHub, JSON, or repo URL)',
                leading: Icon(Icons.link_rounded, color: cs.primary, size: 20),
                onBackPressed: () => Navigator.of(context).pop(),
                onClearPressed: () {
                  _controller.clear();
                  setState(() {});
                },
                onSubmitted: (_) => _addRepo(),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: _isLoading
                    ? 'Adding Repository...'
                    : 'Add to ${_getEngineName(_selectedEngineId)}',
                icon: Icons.add_link_rounded,
                variant: AppButtonVariant.primary,
                isLoading: _isLoading,
                isExpanded: true,
                onPressed: _isLoading ? null : _addRepo,
              ),
            ] else ...[
              if (activeRepos.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader(context, 'ACTIVE REPOSITORIES'),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppButton(
                        label: 'Delete All',
                        icon: Icons.delete_sweep_rounded,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.small,
                        onPressed: _isLoading ? null : _confirmClearAllRepos,
                      ),
                    ),
                  ],
                ),

              // Active Repositories List
              if (activeRepos.isEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 32,
                    horizontal: 20,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.folder_open_rounded,
                        size: 40,
                        color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No repositories added yet',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add repository URLs above to discover and install extensions for anime, manga, and novels.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: activeRepos.map((repo) {
                    final displayName = ExtensionAdapter.extractRepoDisplayName(
                      repo.url,
                      repo.name,
                    );
                    final engineName = _getEngineName(repo.managerId);

                    return AppCardSurface(
                      padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: _buildRepoTitle(
                                        context,
                                        displayName,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildBadge(context, engineName, roundness),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  repo.url,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant.withValues(
                                      alpha: 0.75,
                                    ),
                                    fontSize: 11.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          AppIconButton(
                            icon: const Icon(Icons.copy_rounded),
                            foregroundColor: cs.onSurfaceVariant,
                            tooltip: 'Copy URL',
                            size: 34,
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: repo.url));
                              _showSnackBar('URL copied to clipboard');
                            },
                          ),
                          const SizedBox(width: 2),
                          AppIconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            foregroundColor: cs.error,
                            tooltip: 'Remove Repository',
                            size: 34,
                            onPressed: () =>
                                _removeRepo(repo.url, repo.managerId),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(BuildContext context, String label, double roundness) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(roundness * 0.4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: cs.primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
