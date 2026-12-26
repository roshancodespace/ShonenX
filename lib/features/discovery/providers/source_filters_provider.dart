import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

class SourceFilters {
  final List<FilterGroup> groups;

  const SourceFilters({this.groups = const []});

  List<FilterGroup> get quickBrowseGroups =>
      groups.where((g) => g.showInQuickBrowse).toList();

  List<String> get genres => _optionsFor('genre');
  List<String> get tags => _optionsFor('tag');

  List<String> _optionsFor(String id) =>
      groups
          .where((g) => g.id == id)
          .firstOrNull
          ?.options
          .map((o) => o.id)
          .toList() ??
      const [];
}

typedef DiscoveryFilterArgs = ({MediaType type, String? sourceId});

final discoveryFiltersProvider = FutureProvider.autoDispose
    .family<SourceFilters, DiscoveryFilterArgs>((ref, args) async {
      final prefs = ref.watch(discoveryPrefsProvider);
      final sources = discoveryTargets(
        ref.watch(discoverySourcesProvider),
        prefs,
        args.type,
        keys: args.sourceId == null ? const [] : [args.sourceId!],
      );
      if (sources.length != 1) return const SourceFilters();
      final info = sources.single;
      if (info.type == SourceType.metadata) {
        final tracker = ref.watch(discoveryTrackerProvider(info.id));
        final options = await tracker.fetchFilterOptions(args.type);
        return SourceFilters(groups: options.toFilterGroups());
      }
      final source = args.type.usesAnimeSources
          ? ref.watch(animeSourceProvider(info))
          : ref.watch(readingSourceProvider(info));
      final groups = await source.getFilterSchema();
      return SourceFilters(groups: groups.where((g) => g.isSupported).toList());
    }, retry: (_, _) => null);
