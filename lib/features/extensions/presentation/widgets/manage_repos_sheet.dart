import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/snackbar_utils.dart';
import 'package:shonenx/features/extensions/presentation/widgets/runtime_setup_sheet.dart';
import 'package:shonenx/features/extensions/presentation/utils/extension_discovery.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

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

  List<fw.ExtensionEngine> get _engines =>
      ref.read(extensionAdapterProvider).supportedEngines;

  fw.ExtensionEngine? get _selectedEngine {
    for (final engine in _engines) {
      if (engine.id == _selectedEngineId) return engine;
    }
    return _engines.firstOrNull;
  }

  fw.MediaType _resolveInitialType(
    fw.ExtensionEngine? engine,
    String? rawType,
  ) {
    final supported = engine?.sourceCategories ?? const {fw.MediaType.video};
    if (rawType != null && rawType.isNotEmpty) {
      final lower = rawType.toLowerCase();
      for (final t in supported) {
        if (t.name == lower) return t;
      }
      if (lower == 'movie' || lower == 'tv' || lower == 'anime') {
        if (supported.contains(fw.MediaType.video)) return fw.MediaType.video;
      }
    }
    return supported.first;
  }

  @override
  void initState() {
    super.initState();
    final engines = _engines;
    final requested =
        widget.autoAddManager?.replaceAll('-desktop', '') ??
        widget.managerId?.replaceAll('-desktop', '');

    if (requested != null && engines.any((e) => e.id == requested)) {
      _selectedEngineId = requested;
    } else if (widget.autoAddUrl != null) {
      final lower = widget.autoAddUrl!.toLowerCase();
      _selectedEngineId = engines
          .map((e) => e.id)
          .firstWhere(
            (id) => lower.contains(id),
            orElse: () => engines.firstOrNull?.id ?? 'aniyomi',
          );
    } else {
      _selectedEngineId = engines.firstOrNull?.id ?? 'aniyomi';
    }

    _selectedType = _resolveInitialType(_selectedEngine, widget.autoAddType);

    if (widget.autoAddUrl != null && widget.autoAddUrl!.isNotEmpty) {
      _controller.text = widget.autoAddUrl!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final engine = _selectedEngine;
        final adapter = ref.read(extensionAdapterProvider);
        if (engine != null && adapter.isEngineRuntimeReady(engine)) {
          _addRepo();
        }
      });
    }
  }

  @override
  void dispose() {
    SnackbarUtils.dismissCurrent();
    _controller.dispose();
    super.dispose();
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
    final engine = _selectedEngine;
    if (engine == null) return;

    final adapter = ref.read(extensionAdapterProvider);
    final runtimeReady = await adapter.ensureEngineRuntimeReady(engine);
    if (!runtimeReady) {
      if (!mounted) return;
      _showSnackBar(
        'Set up the JVM runtime before adding ${engine.displayName} repositories.',
        isError: true,
      );
      return;
    }

    final url = _controller.text.trim();
    if (url.isEmpty) return;

    if (engine.id == 'stremio' || engine.id == 'nuvio') {
      setState(() => _isLoading = true);
      try {
        final result = await adapter.addAddonUrl(
          url,
          preferredEngineId: engine.id,
          http: ref.read(httpClientProvider),
        );
        if (!mounted) return;
        _controller.clear();
        ref.invalidate(activeExtReposProvider);
        ref.invalidateAllSources();
        final installed = result.installedSource;
        if (installed != null) {
          showExtensionInstalled(
            context,
            installed,
            ref.read(contentPrefsProvider).enabledMediaTypes,
          );
        } else {
          _showSnackBar(
            'Added ${result.displayName} repo. Install plugins from the Available tab.',
            isSuccess: true,
          );
        }
      } catch (e) {
        var message = e.toString();
        if (message.startsWith('Exception: ')) {
          message = message.substring('Exception: '.length);
        } else if (message.startsWith('FormatException: ')) {
          message = message.substring('FormatException: '.length);
        }
        if (mounted) {
          _showSnackBar('Failed to add: $message', isError: true);
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
      return;
    }

    String parsedUrl;
    try {
      parsedUrl = ExtensionAdapter.normalizeRepoUrl(url, engine.id);
    } on FormatException catch (e) {
      _showSnackBar('Invalid repository URL: ${e.message}', isError: true);
      return;
    }

    try {
      final existingRepos = await engine.getRepositories();
      if (existingRepos.any(
        (r) =>
            ExtensionAdapter.repoKey(r.url) ==
            ExtensionAdapter.repoKey(parsedUrl),
      )) {
        _showSnackBar(
          'This repository is already added to ${engine.displayName}.',
          isError: true,
        );
        return;
      }
    } catch (_) {}

    setState(() => _isLoading = true);
    try {
      final added = await adapter.addRepo(parsedUrl, engine.id, _selectedType);
      if (!mounted) return;

      if (added) {
        _controller.clear();
        await ShonenXExtensionService.instance?.refreshAvailableSources(
          engineId: engine.id,
          forceRefresh: true,
        );
        if (!mounted) return;
        ref.invalidate(activeExtReposProvider);
        ref.invalidateAllSources();
        _showSnackBar(
          '${_selectedType.label} repository added to ${engine.displayName}.',
          isSuccess: true,
        );
      } else {
        _showSnackBar(
          'Failed to add repository to ${engine.displayName}.',
          isError: true,
        );
      }
    } catch (e) {
      var message = e.toString();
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

  Future<bool> _confirmForceRemoveBlockedRepo(
    fw.RepositoryInUseException err, {
    required String actionLabel,
  }) async {
    final names = err.dependentExtensions.take(8).map((e) => e.name).toList();
    final remaining = err.dependentExtensions.length - names.length;
    final listText =
        names.map((n) => '• $n').join('\n') +
        (remaining > 0 ? '\n• ...and $remaining more' : '');

    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: context.t.extensions.repositoryInUse,
      icon: Icon(
        Icons.warning_amber_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      child: Text(
        'Removing this repository will delete its shared parser bundle (plugin.jar) and break '
        '${err.dependentExtensions.length} installed extension(s):\n\n$listText\n\n'
        'To continue, those extensions will be uninstalled.',
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      actions: [
        AppButton(
          label: context.t.common.cancel,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: actionLabel,
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    return confirmed == true;
  }

  Future<void> _removeRepo(
    String url,
    String managerId, {
    bool force = false,
  }) async {
    setState(() => _isLoading = true);
    try {
      final adapter = ref.read(extensionAdapterProvider);
      final removed = await adapter.removeRepo(url, managerId, null, force);
      if (!mounted) return;

      if (removed) {
        final engineId = managerId.replaceAll('-desktop', '');
        await ShonenXExtensionService.instance?.refreshAvailableSources(
          engineId: engineId,
          forceRefresh: true,
        );
        await ShonenXExtensionService.instance?.refreshInstalledSources(
          engineId: engineId,
        );
        if (!mounted) return;
        ref.invalidate(activeExtReposProvider);
        ref.invalidateAllSources();
        _showSnackBar('Repository removed.', isSuccess: true);
      } else {
        _showSnackBar('Failed to remove repository.', isError: true);
      }
    } on fw.RepositoryInUseException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final confirmForce = await _confirmForceRemoveBlockedRepo(
        e,
        actionLabel: 'Uninstall & Remove',
      );
      if (confirmForce && mounted) {
        await _removeRepo(url, managerId, force: true);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Failed to remove repository: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmClearAllRepos() async {
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: context.t.extensions.deleteAllRepositories,
      icon: Icon(
        Icons.delete_sweep_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      child: Text(
        context.t.extensions.removeAllAddedExtensionRepositories,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      actions: [
        AppButton(
          label: context.t.common.cancel,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: context.t.common.deleteAll,
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.small,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await ref.read(extensionAdapterProvider).clearAllRepos();
        await ShonenXExtensionService.instance?.refreshAvailableSources(
          forceRefresh: true,
        );
        await ShonenXExtensionService.instance?.refreshInstalledSources();
        ref.invalidate(activeExtReposProvider);
        ref.invalidateAllSources();
        if (mounted) {
          _showSnackBar('All repositories deleted.', isSuccess: true);
        }
      } on fw.RepositoryInUseException catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        final confirmForce = await _confirmForceRemoveBlockedRepo(
          e,
          actionLabel: 'Uninstall All & Delete',
        );
        if (confirmForce && mounted) {
          setState(() => _isLoading = true);
          await ref.read(extensionAdapterProvider).clearAllRepos(force: true);
          await ShonenXExtensionService.instance?.refreshAvailableSources(
            forceRefresh: true,
          );
          await ShonenXExtensionService.instance?.refreshInstalledSources();
          ref.invalidate(activeExtReposProvider);
          ref.invalidateAllSources();
          if (mounted) {
            _showSnackBar('All repositories deleted.', isSuccess: true);
          }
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

  Widget _buildBadge(
    BuildContext context,
    String label, {
    Color? background,
    Color? foreground,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? cs.primaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground ?? cs.onPrimaryContainer,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final activeRepos =
        ref.watch(activeExtReposProvider).asData?.value ?? const [];
    final jvmReadyAsync = ref.watch(jvmRuntimeReadyProvider);
    final jvmReady = jvmReadyAsync.value ?? false;

    final engines = _engines;
    final selectedEngine = _selectedEngine;
    final supportedTypes =
        selectedEngine?.sourceCategories.toList() ?? const [fw.MediaType.video];
    final effectiveType = supportedTypes.contains(_selectedType)
        ? _selectedType
        : supportedTypes.first;
    final needsJvmSetup =
        selectedEngine?.requiredRuntimeId == 'jvm' && !jvmReady;

    return AppSheet(
      title: context.t.extensions.manageRepositories,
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
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.add_link_rounded, size: 18),
                  label: Text(context.t.extensions.addRepo),
                ),
              ],
              selected: {_selectedTab},
              onSelectionChanged: (set) =>
                  setState(() => _selectedTab = set.first),
            ),
            const SizedBox(height: 16),
            if (_selectedTab == 1) ...[
              _buildSectionHeader(context, 'TARGET ENGINE'),
              AppChipGroup(
                children: engines.map((engine) {
                  final isSelected = engine.id == selectedEngine?.id;
                  final locked = engine.requiredRuntimeId == 'jvm' && !jvmReady;
                  return AppChip(
                    label: locked
                        ? '${engine.displayName} (Runtime)'
                        : engine.displayName,
                    selected: isSelected,
                    showBorder: false,
                    showCheckmark: false,
                    enabled: !_isLoading,
                    avatar: Icon(
                      locked
                          ? Icons.lock_outline_rounded
                          : ExtensionAdapter.engineIcon(engine.id),
                      size: 16,
                      color: isSelected
                          ? cs.onPrimaryContainer
                          : (locked ? cs.error : cs.onSurfaceVariant),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedEngineId = engine.id;
                        _selectedType = _resolveInitialType(
                          engine,
                          _selectedType.name,
                        );
                      });
                    },
                  );
                }).toList(),
              ),
              if (selectedEngine != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Supports ${supportedTypes.map((m) => m.label).join(', ')} • '
                  '${selectedEngine.requiredRuntimeId == 'jvm' ? (jvmReady ? 'JVM Runtime Ready' : 'Requires JVM Runtime') : 'Built-in JS (No setup)'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: needsJvmSetup ? cs.error : cs.onSurfaceVariant,
                    fontWeight: needsJvmSetup ? FontWeight.w600 : null,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (needsJvmSetup) ...[
                AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: [
                    AppCardSurface(
                      color: cs.errorContainer.withValues(alpha: 0.45),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.memory_rounded,
                                color: cs.onErrorContainer,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${selectedEngine!.displayName} requires JVM Runtime',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: cs.onErrorContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Set up the runtime before adding repositories or installing extensions for ${selectedEngine.displayName}. Sora works without runtime setup.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onErrorContainer.withValues(alpha: 0.9),
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: context.t.extensions.setupRuntime,
                            icon: Icons.download_rounded,
                            variant: AppButtonVariant.primary,
                            size: AppButtonSize.small,
                            onPressed: () {
                              showRuntimeSetupSheet(
                                context,
                                ref,
                                onComplete: () {
                                  ref.invalidate(jvmRuntimeReadyProvider);
                                  if (mounted) setState(() {});
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ] else ...[
                _buildSectionHeader(context, 'REPOSITORY TYPE'),
                if (supportedTypes.length == 1)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppChip(
                      label: supportedTypes.first.label,
                      icon: ExtensionAdapter.mediaTypeIcon(
                        supportedTypes.first,
                      ),
                      selected: true,
                      showCheckmark: false,
                      showBorder: false,
                    ),
                  )
                else
                  AppButtonGroup<fw.MediaType>(
                    expandSegments: true,
                    segments: supportedTypes
                        .map(
                          (type) => ButtonSegment<fw.MediaType>(
                            value: type,
                            enabled: !_isLoading,
                            icon: Icon(
                              ExtensionAdapter.mediaTypeIcon(type),
                              size: 18,
                            ),
                            label: Text(type.label),
                          ),
                        )
                        .toList(),
                    selected: {effectiveType},
                    onSelectionChanged: _isLoading
                        ? null
                        : (newSelection) {
                            setState(() => _selectedType = newSelection.first);
                          },
                  ),
                const SizedBox(height: 16),
                _buildSectionHeader(context, 'REPOSITORY URL'),
                AppSearchBar(
                  controller: _controller,
                  autofocus: false,
                  hintText: 'https://... (GitHub, JSON, or repo URL)',
                  leading: Icon(
                    Icons.link_rounded,
                    color: cs.primary,
                    size: 20,
                  ),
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
                      : 'Add ${effectiveType.label} Repo to ${selectedEngine?.displayName ?? ''}',
                  icon: Icons.add_link_rounded,
                  variant: AppButtonVariant.primary,
                  isLoading: _isLoading,
                  isExpanded: true,
                  onPressed: _isLoading ? null : _addRepo,
                ),
              ],
            ] else ...[
              if (activeRepos.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader(context, 'ACTIVE REPOSITORIES'),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppButton(
                        label: context.t.common.deleteAll,
                        icon: Icons.delete_sweep_rounded,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.small,
                        onPressed: _isLoading ? null : _confirmClearAllRepos,
                      ),
                    ),
                  ],
                ),
              if (activeRepos.isEmpty)
                AppEmptyState(
                  icon: Icons.folder_open_rounded,
                  title: context.t.extensions.noRepositoriesAdded,
                  subtitle:
                      context.t.extensions.addRepositoryExtensionEngineBrowse,
                  action: AppButton(
                    label: context.t.extensions.addRepository,
                    icon: Icons.add_link_rounded,
                    variant: AppButtonVariant.tonal,
                    onPressed: () => setState(() => _selectedTab = 1),
                  ),
                )
              else
                AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: activeRepos.map((repo) {
                    final displayName = ExtensionAdapter.extractRepoDisplayName(
                      repo.url,
                      repo.name,
                    );
                    final engineName = ExtensionAdapter.engineDisplayName(
                      repo.managerId,
                    );
                    final typesLabel = repo.mediaTypes.isEmpty
                        ? ''
                        : repo.mediaTypes
                              .map((m) => m.sourceCategory.label)
                              .toSet()
                              .join(' • ');

                    return AppCardSurface(
                      padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _buildRepoTitle(context, displayName),
                                    _buildBadge(context, engineName),
                                    if (typesLabel.isNotEmpty)
                                      _buildBadge(
                                        context,
                                        typesLabel,
                                        background: cs.secondaryContainer,
                                        foreground: cs.onSecondaryContainer,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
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
                            tooltip: context.t.common.copyUrl,
                            size: 36,
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: repo.url));
                              _showSnackBar('URL copied to clipboard');
                            },
                          ),
                          const SizedBox(width: 2),
                          AppIconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            foregroundColor: cs.error,
                            tooltip: context.t.extensions.removeRepository,
                            size: 36,
                            onPressed: () =>
                                _removeRepo(repo.url, repo.managerId),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
