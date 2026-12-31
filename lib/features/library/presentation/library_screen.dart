import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/library/presentation/widgets/library_filters.dart';
import 'package:shonenx/features/library/presentation/widgets/library_grid.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  bool _isSearchOpen = false;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(libraryViewStateProvider).searchQuery,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncNavSelectables();
      }
    });
  }

  IconData _iconFor(MediaType type) => switch (type) {
    MediaType.ANIME => Icons.movie_outlined,
    MediaType.MANGA => Icons.menu_book_outlined,
    MediaType.NOVEL => Icons.menu_book_rounded,
    MediaType.TV => Icons.tv_outlined,
    MediaType.MOVIE => Icons.local_movies_outlined,
  };

  void _syncNavSelectables() {
    Future.microtask(() {
      if (!mounted) return;
      final types = ref.read(libraryMediaTypesProvider);
      final selectedType = ref.read(libraryViewStateProvider).mediaType;
      try {
        ref
            .read(navBarProvider.notifier)
            .setSelectables(
              NavBarSelectables(
                items: types
                    .map(
                      (t) => NavBarSelectableItem(
                        id: t.name,
                        label: t == MediaType.TV ? 'TV' : t.displayName,
                        icon: _iconFor(t),
                      ),
                    )
                    .toList(),
                selectedId: selectedType.name,
                onSelected: (id) {
                  final next = types.firstWhere(
                    (t) => t.name == id,
                    orElse: () => selectedType,
                  );
                  ref
                      .read(libraryViewStateProvider.notifier)
                      .setMediaType(next);
                },
              ),
              branchIndex: 2,
            );
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    Future.microtask(() {
      try {
        ref.read(navBarProvider.notifier).clearSelectables(branchIndex: 2);
      } catch (_) {}
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewState = ref.watch(libraryViewStateProvider);
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;

    ref.listen(libraryMediaTypesProvider, (_, _) => _syncNavSelectables());
    ref.listen(
      libraryViewStateProvider.select((s) => s.mediaType),
      (_, _) => _syncNavSelectables(),
    );
    final hasRemoteTracker =
        ref.watch(primaryTrackerProvider(viewState.mediaType)).type != TrackerType.local;

    return AppScaffold(
      showBackButton: false,
      title: viewState.status.getLocalizedLabelForMedia(
        context,
        viewState.mediaType,
      ),
      subtitle: context.t.library.fromLibrary,
      actions: [
        AppActionButtonGroup(
          height: 36,
          outlined: false,
          items: [
            AppActionItem(
              icon: Icons.grid_view_rounded,
              activeIcon: Icons.view_agenda_rounded,
              isActive: viewState.layout == LibraryLayout.list,
              tooltip: viewState.layout == LibraryLayout.list
                  ? 'Grid View'
                  : 'List View',
              onTap: () =>
                  ref.read(libraryViewStateProvider.notifier).toggleLayout(),
            ),
            AppActionItem(
              icon: Icons.search_rounded,
              activeIcon: Icons.close_rounded,
              isActive: _isSearchOpen,
              tooltip: _isSearchOpen ? 'Close Search' : 'Search Library',
              onTap: () {
                setState(() {
                  _isSearchOpen = !_isSearchOpen;
                  if (!_isSearchOpen) {
                    _searchController.clear();
                    ref
                        .read(libraryViewStateProvider.notifier)
                        .setSearchQuery('');
                  }
                });
              },
            ),
          ],
        ),
        if (hasRemoteTracker) ...[
          const SizedBox(width: 8),
          AppButtonGroup<LibraryMode>(
            height: 36,
            selected: {viewState.mode},
            segments: [
              ButtonSegment(
                value: LibraryMode.cloud,
                icon: Icon(
                  viewState.mode == LibraryMode.cloud
                      ? Icons.cloud_rounded
                      : Icons.cloud_outlined,
                  size: 16,
                ),
                tooltip: context.t.library.cloud,
              ),
              ButtonSegment(
                value: LibraryMode.local,
                icon: Icon(
                  viewState.mode == LibraryMode.local
                      ? Icons.folder_rounded
                      : Icons.folder_outlined,
                  size: 16,
                ),
                tooltip: context.t.library.local,
              ),
            ],
            onSelectionChanged: (sel) {
              if (sel.isNotEmpty) {
                ref.read(libraryViewStateProvider.notifier).setMode(sel.first);
              }
            },
          ),
        ],
        const SizedBox(width: AppPageInsets.horizontal),
      ],
      body: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _isSearchOpen
                ? Padding(
                    padding: AppPageInsets.sides.copyWith(
                      top: AppPageInsets.top,
                      bottom: 6,
                    ),
                    child: AppSearchBar(
                      controller: _searchController,
                      hintText: context.t.library.filterLibrary,
                      height: 46,
                      onChanged: (val) => ref
                          .read(libraryViewStateProvider.notifier)
                          .setSearchQuery(val),
                      onBackPressed: () {
                        setState(() {
                          _isSearchOpen = false;
                          _searchController.clear();
                          ref
                              .read(libraryViewStateProvider.notifier)
                              .setSearchQuery('');
                        });
                      },
                      onClearPressed: () {
                        _searchController.clear();
                        ref
                            .read(libraryViewStateProvider.notifier)
                            .setSearchQuery('');
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: isWideScreen
                ? const Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 280,
                        child: LibraryFiltersWidget(isSidebar: true),
                      ),
                      SizedBox(width: AppPageInsets.paneGap),
                      Expanded(child: LibraryGridWidget()),
                    ],
                  )
                : const Column(
                    children: [
                      LibraryFiltersWidget(),
                      Expanded(child: LibraryGridWidget()),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
