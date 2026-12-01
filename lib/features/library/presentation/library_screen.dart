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
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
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

  void _syncNavSelectables(MediaType selectedType) {
    Future.microtask(() {
      if (!mounted) return;
      try {
        ref
            .read(navBarProvider.notifier)
            .setSelectables(
              NavBarSelectables(
                items: _supportedMediaTypes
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
                  final next = _supportedMediaTypes.firstWhere(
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

    return AppScaffold(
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
            child: _LibraryModeToggle(
              mode: viewState.mode,
              onChanged: (mode) {
                ref.read(libraryViewStateProvider.notifier).setMode(mode);
              },
            ),
          ),
      ],
      body: Column(
        children: const [
          LibraryFiltersWidget(),
          Expanded(child: LibraryGridWidget()),
        ],
      ),
    );
  }
}

class _LibraryModeToggle extends StatelessWidget {
  final LibraryMode mode;
  final ValueChanged<LibraryMode> onChanged;

  const _LibraryModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = GlobalUI.uiRoundness.clamp(10.0, 22.0);
    final innerRadius = (radius - 3).clamp(7.0, 19.0);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(
            context: context,
            cs: cs,
            icon: mode == LibraryMode.cloud
                ? Icons.cloud_rounded
                : Icons.cloud_outlined,
            tooltip: context.l10n.libraryCloud,
            selected: mode == LibraryMode.cloud,
            radius: innerRadius,
            onTap: () => onChanged(LibraryMode.cloud),
          ),
          _buildButton(
            context: context,
            cs: cs,
            icon: mode == LibraryMode.local
                ? Icons.folder_rounded
                : Icons.folder_outlined,
            tooltip: context.l10n.libraryLocal,
            selected: mode == LibraryMode.local,
            radius: innerRadius,
            onTap: () => onChanged(LibraryMode.local),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required BuildContext context,
    required ColorScheme cs,
    required IconData icon,
    required String tooltip,
    required bool selected,
    required double radius,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? cs.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Icon(
              icon,
              size: 18,
              color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
