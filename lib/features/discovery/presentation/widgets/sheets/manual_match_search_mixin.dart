import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

/// Shared debounced search state and execution for manual-match UIs.
mixin ManualMatchSearchMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  Timer? _debounceTimer;
  List<UnifiedMedia>? _results;
  bool _isLoading = false;

  List<UnifiedMedia>? get searchResults => _results;
  bool get isSearching => _isLoading;

  MediaArgs get searchPreferenceArgs;
  MediaType get searchMediaType;

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      performSearch(query);
    });
  }

  Future<void> performSearch(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    setState(() {
      _isLoading = true;
      _results = null;
    });

    try {
      final pref = await ref.read(
        mediaPreferenceProvider(searchPreferenceArgs).future,
      );
      final source = searchMediaType.usesAnimeSources
          ? ref.read(animeSourceProvider(pref.sourceInfo))
          : ref.read(readingSourceProvider(pref.sourceInfo));
      final results = await source.search(cleanQuery, searchMediaType);
      if (mounted) setState(() => _results = results);
    } catch (e, st) {
      AppLogger.scope(
        'ManualMatchSearch',
      ).e('Search failed for "$cleanQuery"', e, st);
      if (mounted) setState(() => _results = []);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void clearSearchResults() {
    setState(() => _results = []);
  }

  void disposeSearch() {
    _debounceTimer?.cancel();
  }
}
