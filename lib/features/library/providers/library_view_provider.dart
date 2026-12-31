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
    for (final type in MediaType.values) {
      ref.listen(primaryTrackerTypeProvider(type), (_, _) {
        if (state.mediaType == type) state = _normalize(state);
      });
    }
    ref.listen(contentPrefsProvider.select((p) => p.enabledMediaTypes), (_, _) {
      state = _normalize(state);
    });
    return _normalize(LibraryViewState());
  }

  LibraryViewState _normalize(LibraryViewState view) {
    final enabled = ref.read(contentPrefsProvider).enabledMediaTypes;
    final mediaType = enabled.contains(view.mediaType) ? view.mediaType : enabled.first;
    final tracker = ref.read(primaryTrackerProvider(mediaType));
    final statuses = view.mode == LibraryMode.local || tracker.type == TrackerType.local
        ? localLibraryStatuses
        : tracker.libraryStatuses(mediaType);
    return view.copyWith(
      mediaType: mediaType,
      status: statuses.contains(view.status) ? view.status : statuses.first,
    );
  }

  void setMode(LibraryMode mode) {
    state = _normalize(state.copyWith(mode: mode));
  }

  void setStatus(TrackedStatus status) {
    state = _normalize(state.copyWith(status: status));
  }

  void setMediaType(MediaType mediaType) {
    if (ref.read(contentPrefsProvider).enabledMediaTypes.contains(mediaType)) {
      state = _normalize(state.copyWith(mediaType: mediaType));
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

final localLibraryStatuses = TrackedStatus.values
    .where((status) => status != TrackedStatus.unknown)
    .toList();

final libraryMediaTypesProvider = Provider.autoDispose<List<MediaType>>((ref) {
  final enabled = ref.watch(contentPrefsProvider.select((p) => p.enabledMediaTypes));
  return MediaType.values.where(enabled.contains).toList();
});

final libraryStatusesProvider = Provider.autoDispose<List<TrackedStatus>>((ref) {
  final view = ref.watch(libraryViewStateProvider);
  final tracker = ref.watch(primaryTrackerProvider(view.mediaType));
  return view.mode == LibraryMode.local || tracker.type == TrackerType.local
      ? localLibraryStatuses
      : tracker.libraryStatuses(view.mediaType);
});

final libraryCloudParamsProvider = Provider.autoDispose<CloudLibraryParams?>((ref) {
  final view = ref.watch(libraryViewStateProvider);
  final tracker = ref.watch(primaryTrackerTypeProvider(view.mediaType));
  if (view.mode == LibraryMode.local || tracker == TrackerType.local) return null;
  final statuses = ref.watch(libraryStatusesProvider);
  return (
    status: statuses.contains(view.status) ? view.status : statuses.first,
    trackerType: tracker,
    mediaType: view.mediaType,
  );
});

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
