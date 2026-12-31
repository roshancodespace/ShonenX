import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

import 'extension_beginner_sheet.dart';
import 'extension_section.dart';
import 'extension_tile.dart';
import 'runtime_setup_sheet.dart';

class SourcesTab extends ConsumerStatefulWidget {
  final String engineFilter;
  final String repoFilter;
  final fw.MediaType type;
  final String searchQuery;
  final String langFilter;
  final bool isInstalled;
  final VoidCallback? onBrowseAvailable;
  final VoidCallback? onOpenRepos;
  final VoidCallback? onResetFilters;

  const SourcesTab({
    super.key,
    this.engineFilter = 'All',
    this.repoFilter = 'All',
    required this.type,
    required this.searchQuery,
    required this.langFilter,
    required this.isInstalled,
    this.onBrowseAvailable,
    this.onOpenRepos,
    this.onResetFilters,
  });

  @override
  ConsumerState<SourcesTab> createState() => _SourcesTabState();
}

class _SourcesTabState extends ConsumerState<SourcesTab> {
  final Set<String> _expandedLangs = {};
  final Set<String> _expandedGroups = {};
  bool _isUpdatesExpanded = true;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _checkRuntimeIfNeeded();
  }

  Future<void> _checkRuntimeIfNeeded() async {
    final engine = ShonenXExtensionService.instance?.framework.engines.find(
      widget.engineFilter,
    );
    final requiresJvm = engine?.requiredRuntimeId == 'jvm';
    final jvm = ShonenXExtensionService.instance?.framework.runtimes.find(
      'jvm',
    );
    if (requiresJvm && jvm != null && !jvm.status.isReady) {
      if (await jvm.isAvailable()) {
        await jvm.initialize();
        ref.invalidate(jvmRuntimeReadyProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mangaSources = ref.watch(installedMangaSourcesProvider).value ?? [];
    final novelSources = ref.watch(installedNovelSourcesProvider).value ?? [];
    final videoSources = ref.watch(installedVideoSourcesProvider).value ?? [];
    final enabledManagers = ref.watch(enabledExtensionManagersProvider);

    if (widget.isInstalled) {
      final sourcesAsync = switch (widget.type) {
        fw.MediaType.anime ||
        fw.MediaType.video => ref.watch(installedVideoSourcesProvider),
        fw.MediaType.manga => ref.watch(installedMangaSourcesProvider),
        fw.MediaType.novel => ref.watch(installedNovelSourcesProvider),
      };

      final catalog = ref.watch(installedExtensionCatalogProvider);
      return sourcesAsync.when(
        data: (_) {
          final unified = ExtensionsService.getFilteredSources(
            type: widget.type,
            isInstalled: true,
            engineFilter: widget.engineFilter,
            repoFilter: widget.repoFilter,
            searchQuery: widget.searchQuery,
            langFilter: widget.langFilter,
            mangaSources: mangaSources,
            novelSources: novelSources,
            videoSources: videoSources,
            enabledManagers: enabledManagers.toList(),
          );
          final content = _buildContent(context, unified);
          if (!catalog.hasError) return content;
          return Column(
            children: [
              ListTile(
                leading: const Icon(Icons.error_outline_rounded),
                title: Text(context.t.extensions.failedLoad),
                subtitle: Text(catalog.error.toString(), maxLines: 3, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  onPressed: () => ref.invalidateAllSources(),
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: context.t.common.retry,
                ),
              ),
              Expanded(child: content),
            ],
          );
        },
        loading: () => const Center(
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
        error: (error, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: context.t.extensions.failedLoad,
          subtitle: error.toString(),
          action: AppButton(
            label: context.t.common.retry,
            onPressed: () => ref.invalidateAllSources(),
          ),
        ),
      );
    }

    ref.watch(extensionCatalogVersionProvider);
    final unified = ExtensionsService.getFilteredSources(
      type: widget.type,
      isInstalled: false,
      engineFilter: widget.engineFilter,
      repoFilter: widget.repoFilter,
      searchQuery: widget.searchQuery,
      langFilter: widget.langFilter,
      mangaSources: mangaSources,
      novelSources: novelSources,
      videoSources: videoSources,
      enabledManagers: enabledManagers.toList(),
    );
    return _buildContent(context, unified);
  }

  Widget _buildEmptyState(BuildContext context) {
    final jvmReady = ref.watch(jvmRuntimeReadyProvider).value ?? false;
    final adapter = ref.read(extensionAdapterProvider);
    final selectedEngine = widget.engineFilter == 'All'
        ? null
        : adapter.supportedEngines
              .where((e) => e.id == widget.engineFilter)
              .firstOrNull;
    final selectedNeedsJvm =
        selectedEngine?.requiredRuntimeId == 'jvm' && !jvmReady;
    final hasSearchOrFilter =
        widget.searchQuery.isNotEmpty ||
        widget.langFilter != 'All' ||
        widget.repoFilter != 'All';

    if (selectedNeedsJvm) {
      return AppEmptyState(
        icon: Icons.memory_rounded,
        title: '${selectedEngine!.displayName} requires JVM Runtime',
        subtitle:
            'Set up the runtime to discover and install ${selectedEngine.displayName} extensions.',
        action: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            AppButton(
              label: context.t.extensions.setupRuntime,
              icon: Icons.download_rounded,
              variant: AppButtonVariant.primary,
              onPressed: () => showRuntimeSetupSheet(context, ref),
            ),
            AppButton(
              label: context.t.common.recheck,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: () async {
                final jvm = ShonenXExtensionService.instance?.framework.runtimes
                    .find('jvm');
                if (jvm != null && await jvm.isAvailable()) {
                  await jvm.initialize();
                }
                ref.invalidate(jvmRuntimeReadyProvider);
                ref.invalidateAllSources();
              },
            ),
          ],
        ),
      );
    }

    if (hasSearchOrFilter) {
      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: 'No ${widget.type.label.toLowerCase()} extensions found',
        subtitle: context.t.extensions.tryDifferentSearchQueryReset,
        action: widget.onResetFilters != null
            ? AppButton(
                label: context.t.common.resetFilters,
                icon: Icons.close_rounded,
                variant: AppButtonVariant.tonal,
                onPressed: widget.onResetFilters,
              )
            : null,
      );
    }

    if (widget.isInstalled) {
      return AppEmptyState(
        icon: Icons.extension_off_outlined,
        title: 'No ${widget.type.label.toLowerCase()} extensions installed',
        subtitle: !jvmReady
            ? 'Set up the JVM runtime for Aniyomi, Kotatsu, or CloudStream, or browse Sora extensions.'
            : 'Browse the catalog to install ${widget.type.label.toLowerCase()} extensions.',
        action: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            if (widget.onBrowseAvailable != null)
              AppButton(
                label: 'Browse ${widget.type.label}',
                icon: Icons.explore_outlined,
                variant: AppButtonVariant.primary,
                onPressed: widget.onBrowseAvailable,
              ),
            if (!jvmReady)
              AppButton(
                label: context.t.extensions.setupRuntime,
                icon: Icons.memory_rounded,
                variant: AppButtonVariant.tonal,
                onPressed: () => showRuntimeSetupSheet(context, ref),
              ),
          ],
        ),
      );
    }

    final repos = ref.watch(activeExtReposProvider).asData?.value ?? const [];
    final supportedEngineNames = adapter.supportedEngines
        .where((e) => e.supportedMediaTypes.contains(widget.type))
        .map((e) => e.displayName)
        .join(', ');

    return AppEmptyState(
      icon: Icons.storage_rounded,
      title: repos.isEmpty
          ? 'No repositories added'
          : 'No ${widget.type.label.toLowerCase()} extensions available',
      subtitle: selectedEngine != null
          ? 'Add a ${selectedEngine.displayName} repository to browse ${widget.type.label.toLowerCase()} extensions.'
          : 'Supported engines for ${widget.type.label}: $supportedEngineNames.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          if (widget.onOpenRepos != null)
            AppButton(
              label: context.t.extensions.manageRepos,
              icon: Icons.add_link_rounded,
              variant: AppButtonVariant.primary,
              onPressed: widget.onOpenRepos,
            ),
          AppButton(
            label: context.t.extensions.setupWalkthrough,
            icon: Icons.help_outline_rounded,
            variant: AppButtonVariant.tonal,
            onPressed: () => ExtensionBeginnerSheet.show(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<UnifiedSource> sources) {
    if (sources.isEmpty) {
      return _buildEmptyState(context);
    }

    final prefKey = ExtensionsController.orderPrefKey(widget.type);
    final prefs = ref.watch(sharedPreferencesProvider);
    final order = prefs.getStringList(prefKey) ?? [];

    final groupedByLang = ExtensionsService.groupSourcesByLanguage(
      sources,
      widget.isInstalled,
      order,
    );
    final sortedLangs = groupedByLang.keys.toList();

    if (_isFirstLoad && sortedLangs.isNotEmpty) {
      _expandedLangs.add(sortedLangs.first);
      _isFirstLoad = false;
    }

    final outdatedSources = widget.isInstalled
        ? sources.where((s) => s.hasUpdate).toList()
        : <UnifiedSource>[];
    final outdatedGroups = {
      for (final groups in ExtensionsService.groupSourcesByLanguage(
        outdatedSources,
        true,
        order,
      ).values)
        ...groups,
    };

    final sectionWidgets = <Widget>[
      if (widget.isInstalled && outdatedSources.isNotEmpty)
        _buildUpdatesSection(context, outdatedSources, outdatedGroups),
      for (final lang in sortedLangs)
        _buildLanguageSection(lang, groupedByLang[lang]!),
    ];

    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(extensionsControllerProvider.notifier)
            .refreshAll(context);
      },
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
            sliver: SliverList.builder(
              itemCount: sectionWidgets.length,
              itemBuilder: (context, index) => sectionWidgets[index],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdatesSection(
    BuildContext context,
    List<UnifiedSource> outdatedSources,
    Map<String, List<UnifiedSource>> outdatedGroups,
  ) {
    final processing = ref.watch(extensionsControllerProvider);
    return ExtensionSection(
      title: 'Updates',
      count: outdatedSources.length,
      icon: Icons.system_update_rounded,
      expanded: _isUpdatesExpanded,
      onExpansionChanged: (val) => setState(() => _isUpdatesExpanded = val),
      trailing: AppButton(
        label: context.t.extensions.updateAll,
        icon: Icons.update_rounded,
        variant: AppButtonVariant.text,
        size: AppButtonSize.small,
        isLoading: processing.contains(ExtensionsController.updateOperation),
        onPressed: processing.isNotEmpty
            ? null
            : () => ref
                  .read(extensionsControllerProvider.notifier)
                  .updateAllSources(context),
      ),
      children: [
        for (final entry in outdatedGroups.entries)
          _buildSourceEntry(
            '__UPDATE_GROUP__${entry.key}',
            entry.value.first.name,
            entry.value,
          ),
      ],
    );
  }

  Widget _buildLanguageSection(
    String lang,
    Map<String, List<UnifiedSource>> nameGroups,
  ) {
    final isLangExpanded = _expandedLangs.contains(lang);

    return ExtensionSection(
      title: lang,
      count: nameGroups.length,
      expanded: isLangExpanded,
      onExpansionChanged: (val) {
        setState(() {
          if (val) {
            _expandedLangs.add(lang);
          } else {
            _expandedLangs.remove(lang);
          }
        });
      },
      children: [
        for (final entry in nameGroups.entries)
          _buildSourceEntry(
            '${lang}_${entry.key}',
            entry.value.first.name,
            entry.value,
          ),
      ],
    );
  }

  Widget _buildSourceEntry(
    String groupKey,
    String name,
    List<UnifiedSource> groupSources,
  ) {
    if (groupSources.length == 1) {
      return ExtensionTile(
        source: groupSources.first,
        type: widget.type,
        isInstalled: widget.isInstalled,
      );
    }

    return ExtensionGroupTile(
      name: name,
      groupSources: groupSources,
      isExpanded: _expandedGroups.contains(groupKey),
      onTap: () {
        setState(() {
          if (_expandedGroups.contains(groupKey)) {
            _expandedGroups.remove(groupKey);
          } else {
            _expandedGroups.add(groupKey);
          }
        });
      },
      isInstalled: widget.isInstalled,
      type: widget.type,
    );
  }
}
