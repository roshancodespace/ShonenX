import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';

import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/models/unified_media.dart';

typedef CloudLibraryParams = ({
  TrackedStatus status,
  TrackerType? trackerType,
  MediaType mediaType,
});

final cloudLibraryProvider = AsyncNotifierProvider.autoDispose
    .family<CloudLibraryNotifier, List<LibraryEntry>, CloudLibraryParams>(
      CloudLibraryNotifier.new,
    );

final cloudLibraryLoadingMoreProvider = NotifierProvider.autoDispose
    .family<CloudLibraryLoadingMoreNotifier, bool, CloudLibraryParams>(
      CloudLibraryLoadingMoreNotifier.new,
    );

class CloudLibraryLoadingMoreNotifier extends Notifier<bool> {
  final CloudLibraryParams params;
  CloudLibraryLoadingMoreNotifier(this.params);

  @override
  bool build() => false;

  void setLoading(bool value) => state = value;
}

class CloudLibraryNotifier extends AsyncNotifier<List<LibraryEntry>> {
  final CloudLibraryParams params;

  CloudLibraryNotifier(this.params);

  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  int _revision = 0;

  static List<LibraryEntry> _deduplicateEntries(
    Iterable<LibraryEntry> entries,
  ) {
    final seen = <String>{};
    final unique = <LibraryEntry>[];
    for (final entry in entries) {
      final key = '${entry.providerId}_${entry.type}';
      if (entry.providerId.isNotEmpty && seen.add(key)) {
        unique.add(entry);
      }
    }
    return unique;
  }

  @override
  Future<List<LibraryEntry>> build() async {
    retainProviderFor(ref, const Duration(minutes: 2));
    final buildRef = ref;
    final revision = ++_revision;
    _page = 1;
    _hasMore = true;
    _isLoadingMore = false;
    Future.microtask(() {
      if (buildRef.mounted && revision == _revision) {
        buildRef
            .read(cloudLibraryLoadingMoreProvider(params).notifier)
            .setLoading(false);
      }
    });
    final entries = await _fetchPage(_tracker(buildRef, watch: true), 1);
    if (!buildRef.mounted || revision != _revision) return [];
    if (entries.length < 50) {
      _hasMore = false;
    }
    return _deduplicateEntries(entries);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore || state.isLoading) return;
    final operationRef = ref;
    final revision = _revision;

    _isLoadingMore = true;
    ref.read(cloudLibraryLoadingMoreProvider(params).notifier).setLoading(true);
    final nextPage = _page + 1;

    try {
      final newEntries = await _fetchPage(_tracker(operationRef), nextPage);
      if (!operationRef.mounted || revision != _revision) return;
      if (newEntries.isEmpty) {
        _hasMore = false;
      } else {
        _page = nextPage;
        if (newEntries.length < 50) {
          _hasMore = false;
        }
        final currentList = state.value ?? [];
        final existingKeys = currentList
            .map((e) => '${e.providerId}_${e.type}')
            .toSet();

        final filteredNewEntries = newEntries.where((e) {
          final key = '${e.providerId}_${e.type}';
          return e.providerId.isNotEmpty && existingKeys.add(key);
        }).toList();

        if (filteredNewEntries.isNotEmpty) {
          state = AsyncData([...currentList, ...filteredNewEntries]);
        }
      }
    } catch (e, st) {
      if (operationRef.mounted && revision == _revision) {
        state = AsyncError<List<LibraryEntry>>(e, st).copyWithPrevious(state);
      }
    } finally {
      if (operationRef.mounted && revision == _revision) {
        _isLoadingMore = false;
        operationRef
            .read(cloudLibraryLoadingMoreProvider(params).notifier)
            .setLoading(false);
      }
    }
  }

  TrackingService _tracker(Ref requestRef, {bool watch = false}) {
    if (params.trackerType == null) {
      return watch
          ? requestRef.watch(primaryTrackerProvider)
          : requestRef.read(primaryTrackerProvider);
    }
    final trackers = watch
        ? requestRef.watch(availableTrackersProvider)
        : requestRef.read(availableTrackersProvider);
    return trackers.firstWhere((t) => t.type == params.trackerType);
  }

  Future<List<LibraryEntry>> _fetchPage(TrackingService tracker, int page) async {
    if (!(await tracker.isAuthenticated)) return [];

    return await tracker.fetchUserLibrary(
      status: params.status,
      page: page,
      mediaType: params.mediaType,
    );
  }

  Future<void> removeEntry(String providerId, MediaType mediaType) async {
    final operationRef = ref;
    final revision = _revision;
    final tracker = _tracker(operationRef);

    if (!(await tracker.isAuthenticated)) return;

    await tracker.removeEntry(trackingId: providerId, mediaType: mediaType);
    if (!operationRef.mounted || revision != _revision) return;

    final currentList = state.value ?? [];
    state = AsyncData(
      currentList.where((e) => e.providerId != providerId || e.type != mediaType).toList(),
    );
  }

  Future<void> refresh() async {
    final operationRef = ref;
    final revision = ++_revision;
    _page = 1;
    _hasMore = true;
    _isLoadingMore = false;
    operationRef.read(cloudLibraryLoadingMoreProvider(params).notifier).setLoading(false);
    state = const AsyncLoading();
    try {
      final entries = await _fetchPage(_tracker(operationRef), 1);
      if (!operationRef.mounted || revision != _revision) return;
      _hasMore = entries.length >= 50;
      state = AsyncData(_deduplicateEntries(entries));
    } catch (e, st) {
      if (operationRef.mounted && revision == _revision) {
        state = AsyncError(e, st);
      }
    }
  }
}
