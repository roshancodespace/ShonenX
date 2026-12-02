import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/library/presentation/widgets/library_filters.dart';
import 'package:shonenx/features/library/presentation/widgets/library_grid.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  List<MediaType> _supportedMediaTypes = [];

  @override
  void initState() {
    super.initState();
    _supportedMediaTypes = ref.read(primaryTrackerProvider).supportedMediaTypes;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncNavSelectables(ref.read(libraryViewStateProvider).mediaType);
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

  void _syncNavSelectables(MediaType selectedType, {LibraryMode? mode}) {
    final effectiveMode = mode ?? ref.read(libraryViewStateProvider).mode;
    final types = effectiveMode == LibraryMode.local
        ? MediaType.values
        : _supportedMediaTypes;
    Future.microtask(() {
      if (!mounted) return;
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

    ref.listen(primaryTrackerProvider, (previous, next) {
      if (previous?.supportedMediaTypes != next.supportedMediaTypes) {
        setState(() => _supportedMediaTypes = next.supportedMediaTypes);
        _syncNavSelectables(viewState.mediaType);
      }
    });
    ref.listen(libraryViewStateProvider.select((s) => s.mediaType), (
      prev,
      next,
    ) {
      if (prev != next) _syncNavSelectables(next);
    });
    ref.listen(libraryViewStateProvider.select((s) => s.mode), (prev, next) {
      if (prev != next) _syncNavSelectables(viewState.mediaType, mode: next);
    });

    return AppScaffold(
      showBackButton: false,
      title: viewState.status.getLocalizedLabelForMedia(
        context,
        viewState.mediaType,
      ),
      subtitle: context.l10n.libraryFromLibrary,
      actions: [
        if (ref.watch(trackingPrefsProvider.select((s) => s.primaryTracker)) !=
                TrackerType.local &&
            ref.watch(trackerProfileProvider)[ref.watch(
                  trackingPrefsProvider.select((s) => s.primaryTracker),
                )] !=
                null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AppButtonGroup<LibraryMode>(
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
                  tooltip: context.l10n.libraryCloud,
                ),
                ButtonSegment(
                  value: LibraryMode.local,
                  icon: Icon(
                    viewState.mode == LibraryMode.local
                        ? Icons.folder_rounded
                        : Icons.folder_outlined,
                    size: 16,
                  ),
                  tooltip: context.l10n.libraryLocal,
                ),
              ],
              onSelectionChanged: (sel) {
                if (sel.isNotEmpty) {
                  ref
                      .read(libraryViewStateProvider.notifier)
                      .setMode(sel.first);
                }
              },
            ),
          ),
      ],
      body: const Column(
        children: [
          LibraryFiltersWidget(),
          Expanded(child: LibraryGridWidget()),
        ],
      ),
    );
  }
}
