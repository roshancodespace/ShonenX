import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/source_engine/source_registry.dart';

final metadataSourcesProvider = Provider.autoDispose<List<SourceInfo>>((ref) {
  final trackers = [
    for (final type in TrackerType.values)
      if (type != TrackerType.local)
        ref.watch(discoveryTrackerProvider(type.id)),
  ];
  return [
    ...cinemetaSources,
    for (final tracker in trackers)
      for (final type in tracker.supportedMediaTypes)
        SourceInfo(
          id: tracker.type.id,
          name: tracker.type.displayName,
          type: SourceType.metadata,
          mediaType: type,
          metadataOnly: true,
        ),
  ];
});

bool isDiscoverySource(SourceInfo source) =>
    source.canSearch || source.canBrowse;

final discoverySourcesProvider = Provider.autoDispose<List<SourceInfo>>((ref) {
  final metadata = ref.watch(metadataSourcesProvider);
  final sources = [
    for (final provider in [
      availableVideoSourcesProvider,
      availableMangaSourcesProvider,
      availableNovelSourcesProvider,
    ])
      ...ref.watch(provider).value ?? const <SourceInfo>[],
  ];
  return [...metadata, ...sources.where(isDiscoverySource)];
});

final selectedDiscoverySourcesProvider = Provider.autoDispose<List<SourceInfo>>(
  (ref) {
    final prefs = ref.watch(discoveryPrefsProvider);
    return ref.watch(discoverySourcesProvider).where(prefs.includes).toList();
  },
);

final discoveryMediaTypesProvider = Provider.autoDispose<List<MediaType>>((
  ref,
) {
  final enabled = ref.watch(
    contentPrefsProvider.select((p) => p.enabledMediaTypes),
  );
  final sources = ref.watch(selectedDiscoverySourcesProvider);
  return MediaType.values
      .where(
        (type) =>
            enabled.contains(type) && sources.any((s) => s.supportsType(type)),
      )
      .toList();
});

final discoveryTrackerProvider = Provider.autoDispose
    .family<TrackerMetadata, String>((ref, id) {
      final type = TrackerType.fromId(id);
      return type.getTracker(ref) as TrackerMetadata;
    });

List<SourceInfo> discoveryTargets(
  List<SourceInfo> sources,
  DiscoveryPrefs prefs,
  MediaType type, {
  List<String> keys = const [],
}) => sources
    .where(
      (source) =>
          source.supportsType(type) &&
          (keys.isEmpty ? prefs.includes(source) : keys.any(source.matchesKey)),
    )
    .toList();

SourceInfo? discoveryDisplaySource(
  List<SourceInfo> sources, {
  String? primaryTrackerId,
}) {
  final metadata = sources.where(
    (source) => source.type == SourceType.metadata,
  );
  return metadata
          .where((source) => source.id == primaryTrackerId)
          .firstOrNull ??
      (metadata.map((source) => source.key).toSet().length == 1
          ? metadata.first
          : sources.length == 1 ? sources.single : null);
}
