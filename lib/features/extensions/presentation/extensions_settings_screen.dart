import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shonenx/app_init.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/source_engine/source_registry.dart';

import 'widgets/extension_guide_sheet.dart';
import 'widgets/manage_repos_sheet.dart';
import 'widgets/runtime_setup_sheet.dart';
import 'widgets/sources_tab.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';

class ExtensionsSettingsScreen extends ConsumerStatefulWidget {
  final String? autoAddUrl;
  final String? autoAddType;
  final String? autoAddManager;

  const ExtensionsSettingsScreen({
    super.key,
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
  MediaType _selectedMediaType = MediaType.ANIME;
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.autoAddUrl != null && widget.autoAddUrl!.isNotEmpty) {
        _showManageReposSheet(
          context,
          autoAddUrl: widget.autoAddUrl,
          autoAddType: widget.autoAddType,
          autoAddManager: widget.autoAddManager,
        );
      } else {
        final repos = ref.read(activeExtReposProvider);
        if (repos.isEmpty) {
          ExtensionGuideSheet.show(context);
        }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final l10n = context.l10n;

    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        title: l10n.extensionsSourcesTitle,
        subtitle: l10n.extensionsCatalogsSubtitle,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        barBottom: _buildBarBottom(),
        actions: _buildActions(context),
        body: Builder(
          builder: (context) => TabBarView(
            children: [
              SourcesTab(
                key: ValueKey('${_selectedMediaType.name}_installed'),
                engineFilter: _selectedEngineFilter,
                type: _selectedMediaType,
                searchQuery: _searchQuery,
                langFilter: _selectedLangFilter,
                isInstalled: true,
                onBrowseAvailable: () =>
                    DefaultTabController.of(context).animateTo(1),
              ),
              SourcesTab(
                key: ValueKey('${_selectedMediaType.name}_available'),
                engineFilter: _selectedEngineFilter,
                type: _selectedMediaType,
                searchQuery: _searchQuery,
                langFilter: _selectedLangFilter,
                isInstalled: false,
                onBrowseAvailable: () {},
              ),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) => _buildFab(context, theme),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildBarBottom() {
    final animeSources = ref.watch(availableAnimeSourcesProvider).value ?? [];
    final mangaSources = ref.watch(availableMangaSourcesProvider).value ?? [];
    final novelSources = ref.watch(availableNovelSourcesProvider).value ?? [];
    final enabledManagers = ref.watch(enabledExtensionManagersProvider);

    int countFor(MediaType type, bool isInstalled) =>
        ExtensionsService.getSourcesTabCount(
          type: type,
          isInstalled: isInstalled,
          engineFilter: _selectedEngineFilter,
          searchQuery: _searchQuery,
          langFilter: _selectedLangFilter,
          animeSources: animeSources,
          mangaSources: mangaSources,
          novelSources: novelSources,
          enabledManagers: enabledManagers.toList(),
        );

    final countInstalledAnime = countFor(MediaType.ANIME, true);
    final countInstalledManga = countFor(MediaType.MANGA, true);
    final countInstalledNovel = countFor(MediaType.NOVEL, true);
    final countAvailableAnime = countFor(MediaType.ANIME, false);
    final countAvailableManga = countFor(MediaType.MANGA, false);
    final countAvailableNovel = countFor(MediaType.NOVEL, false);

    final totalInstalled =
        countInstalledAnime + countInstalledManga + countInstalledNovel;
    final totalAvailable =
        countAvailableAnime + countAvailableManga + countAvailableNovel;

    return PreferredSize(
      preferredSize: const Size.fromHeight(138),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildModeSelector(totalInstalled, totalAvailable),
          _buildFilterBar(),
          _buildTabBarContent(
            countInstalledAnime: countInstalledAnime,
            countInstalledManga: countInstalledManga,
            countAvailableAnime: countAvailableAnime,
            countAvailableManga: countAvailableManga,
            countAvailableNovel: countAvailableNovel,
            countInstalledNovel: countInstalledNovel,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildEngineDropdown(),
            const SizedBox(width: 8),
            _buildLanguageDropdown(),
            if (_selectedEngineFilter != 'All' ||
                _selectedLangFilter != 'All') ...[
              const SizedBox(width: 8),
              AppChip(
                icon: Icons.close_rounded,
                label: context.l10n.commonReset,
                onTap: () => setState(() {
                  _selectedEngineFilter = 'All';
                  _selectedLangFilter = 'All';
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEngineDropdown() {
    const engines = [
      'All',
      'Mangayomi',
      'Tachiyomi',
      'CloudStream',
      'Kotatsu',
      'Sora',
    ];

    return AppDropdown<String>(
      value: _selectedEngineFilter,
      isExpanded: false,
      compact: true,
      hint: context.l10n.extensionsAllEngines,
      onChanged: (val) {
        if (val != null) {
          setState(() => _selectedEngineFilter = val);
        }
      },
      items: engines.map((e) {
        return DropdownMenuItem<String>(
          value: e,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.extension_rounded, size: 16),
              const SizedBox(width: 6),
              Text(e == 'All' ? context.l10n.extensionsAllEngines : e),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLanguageDropdown() {
    final sortedLangs = ExtensionsService.getAvailableLanguages();
    final safeValue = sortedLangs.contains(_selectedLangFilter)
        ? _selectedLangFilter
        : 'All';

    return AppDropdown<String>(
      value: safeValue,
      isExpanded: false,
      compact: true,
      hint: context.l10n.extensionsAllLanguages,
      onChanged: (val) {
        if (val != null) {
          setState(() => _selectedLangFilter = val);
        }
      },
      items: sortedLangs.map((l) {
        return DropdownMenuItem<String>(
          value: l,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language_rounded, size: 16),
              const SizedBox(width: 6),
              Text(
                l == 'All'
                    ? context.l10n.extensionsAllLanguages
                    : l.toUpperCase(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildModeSelector(int totalInstalled, int totalAvailable) {
    final segments = [
      ButtonSegment<MediaType>(
        value: MediaType.ANIME,
        icon: const Icon(Icons.movie_outlined, size: 18),
        label: Text(
          context.l10n.libraryAnimeTab,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
      ButtonSegment<MediaType>(
        value: MediaType.MANGA,
        icon: const Icon(Icons.menu_book_outlined, size: 18),
        label: Text(
          context.l10n.libraryMangaTab,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
      const ButtonSegment<MediaType>(
        value: MediaType.NOVEL,
        icon: Icon(Icons.auto_stories_outlined, size: 18),
        label: Text(
          'Novel',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: AppButtonGroup<MediaType>(
        segments: segments,
        selected: {_selectedMediaType},
        expandSegments: true,
        onSelectionChanged: (newSelection) {
          setState(() => _selectedMediaType = newSelection.first);
        },
      ),
    );
  }

  Widget _buildTabBarContent({
    required int countInstalledAnime,
    required int countInstalledManga,
    required int countAvailableAnime,
    required int countAvailableManga,
    required int countAvailableNovel,
    required int countInstalledNovel,
  }) {
    final (installedCount, availableCount) = switch (_selectedMediaType) {
      MediaType.ANIME => (countInstalledAnime, countAvailableAnime),
      MediaType.MANGA => (countInstalledManga, countAvailableManga),
      MediaType.NOVEL => (countInstalledNovel, countAvailableNovel),
      _ => (0, 0),
    };

    return TabBar(
      isScrollable: false,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorAnimation: TabIndicatorAnimation.linear,
      dividerColor: Colors.transparent,
      tabs: [
        _buildTab('Installed', installedCount),
        _buildTab('Get Extensions', availableCount),
      ],
    );
  }

  Widget _buildTab(String text, int count) {
    final countStr = count > 99 ? '99+' : count.toString();
    final cs = Theme.of(context).colorScheme;
    final roundness = ref.watch(
      themePrefsProvider.select((s) => s.uiRoundness),
    );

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
    final l10n = context.l10n;
    return [
      AppActionButtonGroup(
        height: 36,
        items: [
          AppActionItem(
            icon: Icons.dashboard_customize_outlined,
            tooltip: l10n.extensionsAddonsTooltip,
            onTap: () => context.pushSettingsAddons(),
          ),
          AppActionItem(
            icon: Icons.speed_rounded,
            tooltip: l10n.extensionsTestTooltip,
            onTap: () => context.pushSettingsExtensionsTest(),
          ),
          AppActionItem(
            icon: Icons.info_outline_rounded,
            tooltip: l10n.extensionsGuideTooltip,
            onTap: () => ExtensionGuideSheet.show(context),
          ),
        ],
      ),
      const SizedBox(width: 8),
    ];
  }

  Widget _buildFab(BuildContext context, ThemeData theme) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AppSearchBar(
          isExpanded: _isSearching,
          expandedWidth: MediaQuery.of(context).size.width * 0.75,
          height: 52,
          controller: _searchController,
          hintText: l10n.extensionsSearchHint,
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
              label: l10n.extensionsManageEngines,
              icon: Icons.extension_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: () => _showManageEnginesSheet(context),
            ),
            AppButton(
              label: l10n.extensionsManageRepos,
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final enabled = ref.watch(enabledExtensionManagersProvider);
            final notifier = ref.read(
              enabledExtensionManagersProvider.notifier,
            );

            final isRuntimeReady = AppInit.isBridgeInitialized;
            final cs = Theme.of(context).colorScheme;
            final l10n = context.l10n;

            final engines = [
              (
                'mangayomi',
                'Mangayomi Engine',
                l10n.extensionsEngineMangayomiDesc,
                Icons.auto_awesome_mosaic_rounded,
              ),
              (
                'aniyomi',
                'Tachiyomi / Aniyomi Engine',
                l10n.extensionsEngineAniyomiDesc,
                Icons.video_library_rounded,
              ),
              (
                'cloudstream',
                'CloudStream Engine',
                l10n.extensionsEngineCloudStreamDesc,
                Icons.cloud_queue_rounded,
              ),
              (
                'kotatsu',
                'Kotatsu Engine',
                l10n.extensionsEngineKotatsuDesc,
                Icons.menu_book_rounded,
              ),
              (
                'sora',
                'Sora Engine',
                l10n.extensionsEngineSoraDesc,
                Icons.auto_stories_rounded,
              ),
              (
                'lnreader',
                'LNReader Engine',
                'Light novel extensions from LNReader repositories',
                Icons.menu_book_outlined,
              ),
              (
                'legado',
                'Legado Engine',
                'Book and novel extensions from Legado sources',
                Icons.library_books_outlined,
              ),
              (
                'ireader',
                'IReader Engine',
                'Novel extensions from IReader repositories',
                Icons.chrome_reader_mode_outlined,
              ),
              (
                'tsundoku',
                'Tsundoku Engine',
                'Manga and comic extensions from Tsundoku',
                Icons.collections_bookmark_outlined,
              ),
              (
                'stremio',
                'Stremio Engine',
                'Video add-ons from Stremio manifests',
                Icons.live_tv_rounded,
              ),
              (
                'nuvio',
                'Nuvio Engine',
                'Plugin extensions from Nuvio repositories',
                Icons.extension_rounded,
              ),
            ];

            return AppBottomSheet(
              title: l10n.extensionsManageEnginesTitle,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        l10n.extensionsManageEnginesDesc,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SettingsGroup(
                      padding: EdgeInsets.zero,
                      children: engines.map((e) {
                        final id = e.$1;
                        final title = e.$2;
                        final desc = e.$3;
                        final isRuntimeEngine = [
                          'mangayomi',
                          'aniyomi',
                          'cloudstream',
                          'kotatsu',
                          'sora',
                        ].contains(id);

                        final isEnabled =
                            enabled.contains(id) &&
                            (!isRuntimeEngine || isRuntimeReady);

                        return SettingsSwitchTile(
                          icon: e.$4,
                          title: title,
                          subtitle: desc,
                          value: isEnabled,
                          onChanged: (val) {
                            if (val && isRuntimeEngine) {
                              if (!isRuntimeReady) {
                                showRuntimeSetupSheet(
                                  context,
                                  ref,
                                  onComplete: () {
                                    notifier.toggleManager(id, true);
                                    ref.invalidate(
                                      availableAnimeSourcesProvider,
                                    );
                                    ref.invalidate(
                                      availableMangaSourcesProvider,
                                    );
                                    ref.invalidate(
                                      availableNovelSourcesProvider,
                                    );
                                  },
                                );
                                return;
                              }
                            }
                            notifier.toggleManager(id, val);
                            ref.invalidate(availableAnimeSourcesProvider);
                            ref.invalidate(availableMangaSourcesProvider);
                            ref.invalidate(availableNovelSourcesProvider);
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ManageReposSheet(
        managerId: 'aniyomi',
        autoAddUrl: autoAddUrl,
        autoAddType: autoAddType,
        autoAddManager: autoAddManager,
      ),
    );
  }
}
