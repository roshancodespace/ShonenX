import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/library/data/library_repository.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';

enum LibraryMode { local, cloud }

enum LibraryLayout { grid, list }

typedef LocalLibraryParams = ({TrackedStatus status, MediaType mediaType});

final localLibraryListProvider = StreamProvider.autoDispose
    .family<List<LibraryEntry>, LocalLibraryParams>((ref, params) {
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.watchLibrary(
        status: params.status,
        mediaType: params.mediaType,
      );
    });

class LibraryViewState {
  final LibraryMode mode;
  final TrackedStatus status;
  final MediaType mediaType;
  final LibraryLayout layout;
  final String searchQuery;

  LibraryViewState({
    this.mode = LibraryMode.cloud,
    this.status = TrackedStatus.watching,
    this.mediaType = MediaType.ANIME,
    this.layout = LibraryLayout.grid,
    this.searchQuery = '',
  });

  LibraryViewState copyWith({
    LibraryMode? mode,
    TrackedStatus? status,
    MediaType? mediaType,
    LibraryLayout? layout,
    String? searchQuery,
  }) {
    return LibraryViewState(
      mode: mode ?? this.mode,
      status: status ?? this.status,
      mediaType: mediaType ?? this.mediaType,
      layout: layout ?? this.layout,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class LibraryViewNotifier extends Notifier<LibraryViewState> {
  @override
  LibraryViewState build() {
    ref.listen(primaryTrackerProvider, (_, tracker) {
      state = _normalize(state, tracker);
    });
    ref.listen(contentPrefsProvider.select((p) => p.enabledMediaTypes), (_, _) {
      state = _normalize(state, ref.read(primaryTrackerProvider));
    });
    return _normalize(LibraryViewState(), ref.read(primaryTrackerProvider));
  }

  LibraryViewState _normalize(LibraryViewState view, TrackingService tracker) {
    final enabled = ref.read(contentPrefsProvider).enabledMediaTypes;
    final types = libraryMediaTypes(view.mode, tracker).where(enabled.contains).toList();
    if (types.isEmpty) {
      return view.copyWith(mode: LibraryMode.local, mediaType: enabled.first);
    }
    return types.contains(view.mediaType) || types.isEmpty
        ? view
        : view.copyWith(mediaType: types.first);
  }

  void setMode(LibraryMode mode) {
    state = _normalize(
      state.copyWith(mode: mode),
      ref.read(primaryTrackerProvider),
    );
  }

  void setStatus(TrackedStatus status) {
    state = state.copyWith(status: status);
  }

  void setMediaType(MediaType mediaType) {
    if (ref.read(contentPrefsProvider).enabledMediaTypes.contains(mediaType) &&
        libraryMediaTypes(
      state.mode,
      ref.read(primaryTrackerProvider),
    ).contains(mediaType)) {
      state = state.copyWith(mediaType: mediaType);
    }
  }

  void setLayout(LibraryLayout layout) {
    state = state.copyWith(layout: layout);
  }

  void toggleLayout() {
    state = state.copyWith(
      layout: state.layout == LibraryLayout.grid
          ? LibraryLayout.list
          : LibraryLayout.grid,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final libraryViewStateProvider =
    NotifierProvider.autoDispose<LibraryViewNotifier, LibraryViewState>(
      LibraryViewNotifier.new,
    );

List<MediaType> libraryMediaTypes(LibraryMode mode, TrackingService tracker) =>
    mode == LibraryMode.local || tracker.type == TrackerType.local
        ? MediaType.values
        : tracker.supportedMediaTypes;

final libraryMediaTypesProvider = Provider.autoDispose<List<MediaType>>((ref) {
  final mode = ref.watch(libraryViewStateProvider.select((s) => s.mode));
  final enabled = ref.watch(contentPrefsProvider.select((p) => p.enabledMediaTypes));
  return libraryMediaTypes(mode, ref.watch(primaryTrackerProvider)).where(enabled.contains).toList();
});

final libraryCloudParamsProvider = Provider.autoDispose<CloudLibraryParams?>(
  (ref) {
    final view = ref.watch(libraryViewStateProvider);
    final tracker = ref.watch(primaryTrackerProvider);
    if (view.mode == LibraryMode.local || tracker.type == TrackerType.local) {
      return null;
    }
    final enabled = ref.watch(contentPrefsProvider.select((p) => p.enabledMediaTypes));
    final mediaTypes = libraryMediaTypes(view.mode, tracker).where(enabled.contains).toList();
    if (mediaTypes.isEmpty) return null;
    final type = mediaTypes.contains(view.mediaType)
        ? view.mediaType
        : mediaTypes.first;
    return (status: view.status, trackerType: null, mediaType: type);
  },
);

final dynamicLibraryProvider =
    Provider.autoDispose<AsyncValue<List<LibraryEntry>>>((ref) {
      final cloudParams = ref.watch(libraryCloudParamsProvider);
      if (cloudParams != null) {
        return ref.watch(cloudLibraryProvider(cloudParams));
      }
      final view = ref.watch(libraryViewStateProvider);
      return ref.watch(
        localLibraryListProvider((status: view.status, mediaType: view.mediaType)),
      );
    });

final filteredLibraryProvider =
    Provider.autoDispose<AsyncValue<List<LibraryEntry>>>((ref) {
      final query = ref
          .watch(libraryViewStateProvider.select((s) => s.searchQuery))
          .trim()
          .toLowerCase();
      final adultMode = ref.watch(
        contentPrefsProvider.select((p) => p.adultContentMode),
      );
      final libraryAsync = ref.watch(dynamicLibraryProvider);

      return libraryAsync.whenData(
        (entries) => entries.where((e) {
          if (!adultMode.allows(e.isAdult)) return false;
          if (query.isEmpty) return true;
          return e.title.toLowerCase().contains(query);
        }).toList(),
      );
    });
