import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/library/data/library_repository.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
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
    return LibraryViewState();
  }

  void setMode(LibraryMode mode) {
    state = state.copyWith(mode: mode);
  }

  void setStatus(TrackedStatus status) {
    state = state.copyWith(status: status);
  }

  void setMediaType(MediaType mediaType) {
    state = state.copyWith(mediaType: mediaType);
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

final dynamicLibraryProvider =
    Provider.autoDispose<AsyncValue<List<LibraryEntry>>>((ref) {
      final primaryTrackerType = ref.watch(
        trackingPrefsProvider.select((s) => s.primaryTracker),
      );
      final libraryView = ref.watch(libraryViewStateProvider);
      final isCloudLoggedIn =
          ref.watch(trackerProfileProvider)[primaryTrackerType] != null;

      if (libraryView.mode == LibraryMode.local ||
          primaryTrackerType == TrackerType.local ||
          !isCloudLoggedIn) {
        return ref.watch(
          localLibraryListProvider((
            status: libraryView.status,
            mediaType: libraryView.mediaType,
          )),
        );
      } else {
        return ref.watch(
          cloudLibraryProvider((
            status: libraryView.status,
            trackerType: null,
            mediaType: libraryView.mediaType,
          )),
        );
      }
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
