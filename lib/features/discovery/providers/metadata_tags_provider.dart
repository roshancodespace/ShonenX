import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/concurrency.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

class MetadataTagsState {
  final List<FilterGroup> groups;

  const MetadataTagsState({this.groups = const []});

  List<FilterGroup> get quickBrowseGroups =>
      groups.where((g) => g.showInQuickBrowse).toList();

  List<String> get genres => _optionsFor('genre');
  List<String> get tags => _optionsFor('tag');

  List<String> _optionsFor(String groupId) {
    for (final g in groups) {
      if (g.id == groupId) {
        return g.options.map((o) => o.id).toList();
      }
    }
    return const [];
  }
}

typedef DiscoveryFilterArgs = ({MediaType type, String? sourceId});

const _maxConcurrentFilterLoads = 3;

final discoveryFiltersProvider = FutureProvider.autoDispose
    .family<MetadataTagsState, DiscoveryFilterArgs>(
      retry: (retryCount, error) => null,
      (ref, args) async {
        final mode = ref.watch(discoveryPrefsProvider.select((p) => p.mode));
        final activeSourceIds = ref.watch(
          discoveryPrefsProvider.select((p) => p.activeSources),
        );

        if (args.sourceId != null || mode == MetadataMode.source) {
          final allSources = await ref.watch(
            args.type.availableSourcesProvider.future,
          );

          final targetSourceIds = args.sourceId != null
              ? [args.sourceId!]
              : activeSourceIds;

          final activeSources = allSources
              .where((s) => targetSourceIds.contains(s.id))
              .toList();

          final merged = <String, FilterGroup>{};

          await mapWithConcurrency(
            activeSources,
            _maxConcurrentFilterLoads,
            (info) async {
              if (!ref.mounted) return;
              try {
                final source = args.type.usesAnimeSources
                    ? ref.read(animeSourceProvider(info))
                    : ref.read(readingSourceProvider(info));

                final schema = await source.getFilterSchema();
                if (!ref.mounted) return;

                for (final group in schema) {
                  if (!group.isSupported) continue;
                  final existing = merged[group.id];
                  if (existing == null) {
                    merged[group.id] = group;
                  } else {
                    final seen = existing.options.map((o) => o.id).toSet();
                    final combined = [
                      ...existing.options,
                      ...group.options.where((o) => seen.add(o.id)),
                    ];
                    merged[group.id] = FilterGroup(
                      id: existing.id,
                      label: existing.label,
                      type: existing.type,
                      options: combined,
                      defaultValue: existing.defaultValue,
                      showInQuickBrowse: existing.showInQuickBrowse,
                    );
                  }
                }
              } catch (_) {
                // A single broken source must not fail the whole tab.
              }
            },
          );

          return MetadataTagsState(groups: merged.values.toList());
        } else {
          final tracker = ref.watch(metadataSourceProvider);
          final options = await tracker.fetchFilterOptions(args.type);
          return MetadataTagsState(groups: options.toFilterGroups());
        }
      },
    );

