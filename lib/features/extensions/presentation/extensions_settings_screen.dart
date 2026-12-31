import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

import 'widgets/extension_guide_sheet.dart';
import 'widgets/manage_repos_sheet.dart';
import 'widgets/runtime_setup_sheet.dart';
import 'widgets/sources_tab.dart';

class ExtensionsSettingsScreen extends ConsumerStatefulWidget {
  final String? mediaType;
  final String? autoAddUrl;
  final String? autoAddType;
  final String? autoAddManager;

  const ExtensionsSettingsScreen({
    super.key,
    this.mediaType,
    this.autoAddUrl,
    this.autoAddType,
    this.autoAddManager,
  });

  @override
  ConsumerState<ExtensionsSettingsScreen> createState() =>
      _ExtensionsSettingsScreenState();
}

class _ExtensionsSettingsScreenState
    extends ConsumerState<ExtensionsSettingsScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  String _selectedLangFilter = 'All';
  String _selectedEngineFilter = 'All';
  String _selectedRepoFilter = 'All';
  fw.MediaType _selectedMediaType = fw.MediaType.video;
  Timer? _debounceTimer;

  void _onSearchTextChanged() {
    _debounceTimer?.cancel();
    final text = _searchController.text.trim();
    if (_searchQuery == text) return;
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _searchQuery = text;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchTextChanged);
    if (widget.mediaType != null) {
      _selectedMediaType = switch (widget.mediaType) {
        'manga' => fw.MediaType.manga,
        'novel' => fw.MediaType.novel,
        _ => fw.MediaType.video,
      };
    } else if (widget.autoAddUrl == null) {
      final update = ShonenXExtensionService.instance?.installedSources
          .where((source) => source.hasUpdate)
          .firstOrNull;
      if (update != null) {
        _selectedMediaType = ExtensionsController.isWatchType(update.mediaType)
            ? fw.MediaType.video
            : update.mediaType;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.autoAddUrl != null && widget.autoAddUrl!.isNotEmpty) {
        _showManageReposSheet(
          context,
          autoAddUrl: widget.autoAddUrl,
          autoAddType: widget.autoAddType,
          autoAddManager: widget.autoAddManager,
        );
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  List<fw.ExtensionEngine> _enginesForCurrentMode() {
    final engines = ref.read(extensionAdapterProvider).supportedEngines;
    return engines.where((e) {
      if (ExtensionsController.isWatchType(_selectedMediaType)) {
        return e.supportedMediaTypes.any(ExtensionsController.isWatchType);
      }
      return e.supportedMediaTypes.contains(_selectedMediaType);
    }).toList();
  }

  List<ExtRepo> _reposForCurrentFilters(
    List<ExtRepo> allRepos,
    String engineFilter,
  ) {
    return allRepos.where((repo) {
      if (engineFilter != 'All' && repo.managerId != engineFilter) {
        return false;
      }
      if (repo.mediaTypes.isNotEmpty) {
        final matches = ExtensionsController.isWatchType(_selectedMediaType)
            ? repo.mediaTypes.any(ExtensionsController.isWatchType)
            : repo.mediaTypes.contains(_selectedMediaType);
        if (!matches) return false;
      }
      return true;
    }).toList();
  }

  void _selectMediaType(fw.MediaType next) {
    setState(() {
      _selectedMediaType = next;
      if (_selectedEngineFilter != 'All' &&
          _selectedEngineFilter != 'Inbuilt') {
        final supported = _enginesForCurrentMode();
        if (!supported.any((e) => e.id == _selectedEngineFilter)) {
          _selectedEngineFilter = 'All';
        }
      }
      if (_selectedRepoFilter != 'All') {
        final allRepos =
            ref.read(activeExtReposProvider).asData?.value ?? const [];
        final validRepos = _reposForCurrentFilters(
          allRepos,
          _selectedEngineFilter,
        );
        if (!validRepos.any(
          (r) =>
              ExtensionAdapter.repoKey(r.url) ==
              ExtensionAdapter.repoKey(_selectedRepoFilter),
        )) {
          _selectedRepoFilter = 'All';
        }
      }
    });
  }

  void _resetAllFilters() {
    setState(() {
      _selectedEngineFilter = 'All';
      _selectedRepoFilter = 'All';
      _selectedLangFilter = 'All';
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return DefaultTabController(
      length: 2,
      initialIndex: widget.mediaType == null ? 0 : 1,
      child: AppScaffold(
        title: t.extensions.sourcesTitle,
        subtitle: t.extensions.catalogsSubtitle,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        barBottom: _buildBarBottom(),
        actions: _buildActions(context),
        body: Builder(
          builder: (context) => TabBarView(
            children: [
              SourcesTab(
                key: ValueKey('${_selectedMediaType.name}_installed'),
                engineFilter: _selectedEngineFilter,
                repoFilter: _selectedRepoFilter,
                type: _selectedMediaType,
                searchQuery: _searchQuery,
                langFilter: _selectedLangFilter,
                isInstalled: true,
                onBrowseAvailable: () =>
                    DefaultTabController.of(context).animateTo(1),
                onOpenRepos: () => _showManageReposSheet(context),
                onResetFilters: _resetAllFilters,
              ),
              SourcesTab(
                key: ValueKey('${_selectedMediaType.name}_available'),
                engineFilter: _selectedEngineFilter,
                repoFilter: _selectedRepoFilter,
                type: _selectedMediaType,
                searchQuery: _searchQuery,
                langFilter: _selectedLangFilter,
                isInstalled: false,
                onBrowseAvailable: () {},
                onOpenRepos: () => _showManageReposSheet(context),
                onResetFilters: _resetAllFilters,
              ),
            ],
          ),
        ),
        floatingActionButton: Builder(builder: (context) => _buildFab(context)),
      ),
    );
  }

  PreferredSizeWidget _buildBarBottom() {
    final mangaSources = ref.watch(installedMangaSourcesProvider).value ?? [];
    final novelSources = ref.watch(installedNovelSourcesProvider).value ?? [];
    final videoSources = ref.watch(installedVideoSourcesProvider).value ?? [];
    final enabledManagers = ref.watch(enabledExtensionManagersProvider);

    final installedCount = ExtensionsService.getSourcesTabCount(
      type: _selectedMediaType,
      isInstalled: true,
      engineFilter: _selectedEngineFilter,
      repoFilter: _selectedRepoFilter,
      searchQuery: _searchQuery,
      langFilter: _selectedLangFilter,
      mangaSources: mangaSources,
      novelSources: novelSources,
      videoSources: videoSources,
      enabledManagers: enabledManagers.toList(),
    );
    final availableCount = ExtensionsService.getSourcesTabCount(
      type: _selectedMediaType,
      isInstalled: false,
      engineFilter: _selectedEngineFilter,
      repoFilter: _selectedRepoFilter,
      searchQuery: _searchQuery,
      langFilter: _selectedLangFilter,
      mangaSources: mangaSources,
      novelSources: novelSources,
      videoSources: videoSources,
      enabledManagers: enabledManagers.toList(),
    );

    return PreferredSize(
      preferredSize: const Size.fromHeight(134),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildModeSelector(),
          _buildFilterBar(),
          _buildTabBarContent(
            installedCount: installedCount,
            availableCount: availableCount,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final jvmReady = ref.watch(jvmRuntimeReadyProvider).value ?? false;
    final allRepos =
        ref.watch(activeExtReposProvider).asData?.value ?? const [];
    final activeRepo = _selectedRepoFilter == 'All'
        ? null
        : allRepos
              .where(
                (r) =>
                    ExtensionAdapter.repoKey(r.url) ==
                    ExtensionAdapter.repoKey(_selectedRepoFilter),
              )
              .firstOrNull;
    final activeFilterCount =
        (_selectedEngineFilter != 'All' ? 1 : 0) +
        (_selectedRepoFilter != 'All' ? 1 : 0) +
        (_selectedLangFilter != 'All' ? 1 : 0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            AppChip(
              icon: Icons.tune_rounded,
              label: activeFilterCount > 0
                  ? 'Filters ($activeFilterCount)'
                  : 'Filters',
              selected: activeFilterCount > 0,
              showCheckmark: false,
              showBorder: false,
              onTap: () => _showFilterSheet(context),
            ),
            if (_selectedEngineFilter != 'All') ...[
              const SizedBox(width: 6),
              AppChip(
                icon: ExtensionAdapter.engineIcon(_selectedEngineFilter),
                label: ExtensionAdapter.engineDisplayName(
                  _selectedEngineFilter,
                ),
                selected: true,
                showCheckmark: false,
                showBorder: false,
                onDeleted: () => setState(() {
                  _selectedEngineFilter = 'All';
                }),
              ),
            ],
            if (_selectedRepoFilter != 'All') ...[
              const SizedBox(width: 6),
              AppChip(
                icon: Icons.folder_outlined,
                label: activeRepo != null
                    ? activeRepo.name
                    : ExtensionAdapter.extractRepoDisplayName(
                        _selectedRepoFilter,
                      ),
                selected: true,
                showCheckmark: false,
                showBorder: false,
                onDeleted: () => setState(() => _selectedRepoFilter = 'All'),
              ),
            ],
            if (_selectedLangFilter != 'All') ...[
              const SizedBox(width: 6),
              AppChip(
                icon: Icons.language_rounded,
                label: _selectedLangFilter.toUpperCase(),
                selected: true,
                showCheckmark: false,
                showBorder: false,
                onDeleted: () => setState(() => _selectedLangFilter = 'All'),
              ),
            ],
            if (!jvmReady) ...[
              const SizedBox(width: 6),
              AppChip(
                icon: Icons.memory_rounded,
                label: context.t.extensions.setupRuntime,
                showBorder: false,
                onTap: () => showRuntimeSetupSheet(context, ref),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Consumer(
              builder: (sheetContext, ref, _) {
                final supportedEngines = _enginesForCurrentMode();
                final allRepos =
                    ref.watch(activeExtReposProvider).asData?.value ?? const [];
                final repos = _reposForCurrentFilters(
                  allRepos,
                  _selectedEngineFilter,
                );
                final langs = ExtensionsService.getAvailableLanguages();

                void updateFilters(VoidCallback fn) {
                  setState(fn);
                  setSheetState(() {});
                }

                return AppSheet(
                  title: context.t.extensions.filterExtensions,
                  titleIcon: Icons.tune_rounded,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppChipGroup(
                          title: context.t.extensions.engine,
                          children: [
                            AppChip(
                              label: context.t.extensions.allEngines,
                              icon: Icons.extension_rounded,
                              selected: _selectedEngineFilter == 'All',
                              showCheckmark: false,
                              showBorder: false,
                              onSelected: (_) => updateFilters(
                                () => _selectedEngineFilter = 'All',
                              ),
                            ),
                            ...supportedEngines.map((engine) {
                              return AppChip(
                                label: engine.displayName,
                                icon: ExtensionAdapter.engineIcon(engine.id),
                                selected: _selectedEngineFilter == engine.id,
                                showCheckmark: false,
                                showBorder: false,
                                onSelected: (_) => updateFilters(() {
                                  _selectedEngineFilter = engine.id;
                                  final validRepos = _reposForCurrentFilters(
                                    allRepos,
                                    engine.id,
                                  );
                                  if (_selectedRepoFilter != 'All' &&
                                      !validRepos.any(
                                        (r) =>
                                            ExtensionAdapter.repoKey(r.url) ==
                                            ExtensionAdapter.repoKey(
                                              _selectedRepoFilter,
                                            ),
                                      )) {
                                    _selectedRepoFilter = 'All';
                                  }
                                }),
                              );
                            }),
                          ],
                        ),
                        if (repos.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          AppChipGroup(
                            title: context.t.extensions.repository,
                            children: [
                              AppChip(
                                label: context.t.extensions.allRepositories,
                                icon: Icons.folder_copy_outlined,
                                selected: _selectedRepoFilter == 'All',
                                showCheckmark: false,
                                showBorder: false,
                                onSelected: (_) => updateFilters(
                                  () => _selectedRepoFilter = 'All',
                                ),
                              ),
                              ...repos.map((repo) {
                                final isSelected =
                                    _selectedRepoFilter != 'All' &&
                                    ExtensionAdapter.repoKey(
                                          _selectedRepoFilter,
                                        ) ==
                                        ExtensionAdapter.repoKey(repo.url);
                                return AppChip(
                                  label: repo.name,
                                  selected: isSelected,
                                  showCheckmark: false,
                                  showBorder: false,
                                  onSelected: (_) => updateFilters(
                                    () => _selectedRepoFilter = repo.url,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                        const SizedBox(height: 18),
                        AppChipGroup(
                          title: context.t.extensions.language,
                          children: langs.map((lang) {
                            return AppChip(
                              label: lang == 'All'
                                  ? context.t.extensions.allLanguages
                                  : lang.toUpperCase(),
                              selected: _selectedLangFilter == lang,
                              showCheckmark: false,
                              showBorder: false,
                              onSelected: (_) => updateFilters(
                                () => _selectedLangFilter = lang,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: context.t.common.reset,
                                icon: Icons.close_rounded,
                                variant: AppButtonVariant.tonal,
                                isExpanded: true,
                                onPressed: () => updateFilters(() {
                                  _selectedEngineFilter = 'All';
                                  _selectedRepoFilter = 'All';
                                  _selectedLangFilter = 'All';
                                  _searchQuery = '';
                                  _searchController.clear();
                                }),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AppButton(
                                label: context.t.common.done,
                                icon: Icons.check_rounded,
                                variant: AppButtonVariant.primary,
                                isExpanded: true,
                                onPressed: () => Navigator.pop(sheetContext),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildModeSelector() {
    const modeTypes = [
      fw.MediaType.video,
      fw.MediaType.manga,
      fw.MediaType.novel,
    ];
    final segments = modeTypes.map((type) {
      return ButtonSegment<fw.MediaType>(
        value: type,
        icon: Icon(ExtensionAdapter.mediaTypeIcon(type), size: 17),
        label: Text(
          type == fw.MediaType.video ? 'Video' : type.label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: AppButtonGroup<fw.MediaType>(
        segments: segments,
        selected: {_selectedMediaType},
        expandSegments: true,
        onSelectionChanged: (newSelection) =>
            _selectMediaType(newSelection.first),
      ),
    );
  }

  Widget _buildTabBarContent({
    required int installedCount,
    required int availableCount,
  }) {
    return TabBar(
      isScrollable: false,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorAnimation: TabIndicatorAnimation.linear,
      dividerColor: Colors.transparent,
      tabs: [
        _buildTab('Installed', installedCount),
        _buildTab('Browse', availableCount),
      ],
    );
  }

  Widget _buildTab(String text, int count) {
    final countStr = count > 99 ? '99+' : count.toString();
    final cs = Theme.of(context).colorScheme;
    final roundness = GlobalUI.uiRoundness;

    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(roundness * 0.5),
            ),
            child: Text(
              countStr,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: cs.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    final t = context.t;
    final processing = ref.watch(extensionsControllerProvider);
    final controller = ref.read(extensionsControllerProvider.notifier);
    return [
      AppIconButton(
        icon: processing.contains(ExtensionsController.checkOperation)
            ? const SizedBox.square(
                dimension: 18,
                child: AppProgressIndicator(
                  type: AppProgressType.circular,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.refresh_rounded),
        tooltip: context.t.extensions.checkForUpdates,
        size: 44,
        onPressed: processing.isEmpty
            ? () => controller.refreshAll(context)
            : null,
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: AppDropdown<VoidCallback>(
          value: null,
          customTrigger: Tooltip(
            message: context.t.common.moreActions,
            child: SizedBox.square(
              dimension: 44,
              child: Icon(Icons.more_vert_rounded),
            ),
          ),
          items: [
            DropdownMenuItem(
              value: () => context.pushSettingsAddons(),
              child: Text(t.extensions.addonsTooltip),
            ),
            DropdownMenuItem(
              value: () => context.pushSettingsExtensionsTest(),
              child: Text(t.extensions.testTooltip),
            ),
            DropdownMenuItem(
              value: () => ExtensionGuideSheet.show(context),
              child: Text(t.extensions.guideTooltip),
            ),
          ],
          onChanged: (action) => action?.call(),
        ),
      ),
    ];
  }

  Widget _buildFab(BuildContext context) {
    final t = context.t;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AppSearchBar(
          isExpanded: _isSearching,
          expandedWidth: MediaQuery.of(context).size.width * 0.75,
          height: 52,
          controller: _searchController,
          hintText: t.extensions.searchHint,
          onExpand: () => setState(() => _isSearching = true),
          onBackPressed: () => setState(() {
            _isSearching = false;
            _searchQuery = '';
            _searchController.clear();
          }),
          onClearPressed: () => setState(() {
            _searchQuery = '';
            _searchController.clear();
          }),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          verticalDirection: VerticalDirection.up,
          children: [
            AppButton(
              label: t.extensions.manageEngines,
              icon: Icons.extension_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: () => _showManageEnginesSheet(context),
            ),
            AppButton(
              label: t.extensions.manageRepos,
              icon: Icons.storage_rounded,
              variant: AppButtonVariant.primary,
              onPressed: () => _showManageReposSheet(context),
            ),
          ],
        ),
      ],
    );
  }

  void _showManageEnginesSheet(BuildContext context) {
    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final enabled = ref.watch(enabledExtensionManagersProvider);
            final notifier = ref.read(
              enabledExtensionManagersProvider.notifier,
            );
            final jvmReady = ref.watch(jvmRuntimeReadyProvider).value ?? false;
            final engines = ref.read(extensionAdapterProvider).supportedEngines;
            final cs = Theme.of(context).colorScheme;
            final t = context.t;

            return AppSheet(
              title: t.extensions.manageEnginesTitle,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!jvmReady) ...[
                      AppCardGroup(
                        padding: EdgeInsets.zero,
                        children: [
                          AppCardSurface(
                            color: cs.errorContainer.withValues(alpha: 0.45),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.memory_rounded,
                                  color: cs.onErrorContainer,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    context
                                        .t
                                        .extensions
                                        .jvmRuntimeIsNotSetUpOnlySoraWorks,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: cs.onErrorContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AppButton(
                                  label: context.t.common.setup,
                                  size: AppButtonSize.small,
                                  variant: AppButtonVariant.primary,
                                  onPressed: () {
                                    Navigator.pop(context);
                                    showRuntimeSetupSheet(context, ref);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    SettingsGroup(
                      padding: EdgeInsets.zero,
                      children: engines.map((engine) {
                        final isJvmEngine = engine.requiredRuntimeId == 'jvm';
                        final isEnabled = enabled.contains(engine.id);
                        final typesText = engine.sourceCategories
                            .map((m) => m.label)
                            .join(', ');
                        final runtimeText = isJvmEngine
                            ? (jvmReady ? 'JVM Ready' : 'Requires JVM Runtime')
                            : 'Built-in JS';

                        return SettingsSwitchTile(
                          icon: ExtensionAdapter.engineIcon(engine.id),
                          title: engine.displayName,
                          subtitle: '$typesText • $runtimeText',
                          value: isEnabled,
                          onChanged: (val) {
                            if (val && isJvmEngine && !jvmReady) {
                              showRuntimeSetupSheet(
                                context,
                                ref,
                                onComplete: () {
                                  ref.invalidate(jvmRuntimeReadyProvider);
                                  notifier.toggleManager(engine.id, true);
                                  ref.invalidateAllSources();
                                },
                              );
                              return;
                            }
                            notifier.toggleManager(engine.id, val);
                            ref.invalidateAllSources();
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showManageReposSheet(
    BuildContext context, {
    String? autoAddUrl,
    String? autoAddType,
    String? autoAddManager,
  }) {
    final supportedForMode = _enginesForCurrentMode();
    final initialManager = _selectedEngineFilter != 'All'
        ? _selectedEngineFilter
        : (supportedForMode.firstOrNull?.id ?? 'aniyomi');

    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (context) => ManageReposSheet(
        managerId: initialManager,
        autoAddUrl: autoAddUrl,
        autoAddType: autoAddType ?? _selectedMediaType.name,
        autoAddManager: autoAddManager,
      ),
    );
  }
}
