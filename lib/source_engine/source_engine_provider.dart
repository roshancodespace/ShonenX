import 'dart:async';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/adapters/anime_source_adapter.dart';
import 'package:shonenx/source_engine/adapters/manga_source_adapter.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/providers/inbuilt_sources_provider.dart';
import 'package:shonenx/source_engine/providers/manga_source.dart';

final metadataSourceProvider = Provider.autoDispose<RemoteTracker>((ref) {
  final targetTrackerId = ref.watch(
    discoveryPrefsProvider.select((prefs) => prefs.metadataTrackerId),
  );

  if (targetTrackerId != null) {
    final targetType = TrackerType.tryFromId(targetTrackerId);
    if (targetType != null) {
      final trackers = ref.watch(availableTrackersProvider);
      try {
        final targetTracker = trackers.firstWhere((t) => t.type == targetType);
        if (targetTracker is RemoteTracker) {
          return targetTracker;
        }
      } catch (_) {}
    }
  }

  final primary = ref.watch(primaryTrackerProvider);
  if (primary is RemoteTracker) {
    return primary;
  }

  final trackers = ref.watch(availableTrackersProvider);
  return trackers.whereType<RemoteTracker>().firstWhere(
    (t) => t.type == TrackerType.anilist,
    orElse: () => trackers.whereType<RemoteTracker>().first,
  );
}, name: 'metadataSourceProvider');

final animeSourceProvider = Provider.family<AnimeSource, SourceInfo>((
  ref,
  info,
) {
  if (info.type == SourceType.inbuilt) {
    return ref
        .read(inbuiltAnimeSourcesProvider)
        .firstWhere((s) => s.sourceInfo.id == info.id);
  }

  final service = ShonenXExtensionService.instance;
  if (service == null) {
    throw StateError('ExtensionFramework is not initialized');
  }

  final ext =
      service.findInstalledSource(
        id: info.id,
        name: info.name,
        engineId: info.engineId,
        mediaType: fw.MediaType.anime,
      ) ??
      service.findInstalledSource(
        id: info.id,
        name: info.name,
        engineId: info.engineId,
        mediaType: fw.MediaType.video,
      );
  if (ext == null) {
    throw StateError('Extension "${info.name}" not found');
  }

  final session = service.framework.openSession(ext);
  ref.onDispose(() => unawaited(session.dispose()));
  return AnimeSourceAdapter(
    sourceInfo: SourceInfo(
      id: ext.id,
      name: ext.name,
      type: SourceType.extension,
      lang: ext.lang,
      isNsfw: ext.isNsfw,
      mediaType: MediaType.ANIME,
      iconUrl: ext.iconUrl,
      baseUrl: ext.baseUrl,
      pkgName:
          ext.metadata['pkgName']?.toString() ??
          ext.metadata['jarName']?.toString(),
      engineId: ext.engineId,
    ),
    source: ext,
    session: session,
  );
}, name: 'animeSourceProvider');

final mangaSourceProvider = Provider.family<MangaSource, SourceInfo>((
  ref,
  info,
) {
  if (info.type == SourceType.inbuilt) {
    return ref
        .read(inbuiltMangaSourcesProvider)
        .firstWhere((s) => s.sourceInfo.id == info.id);
  }

  final service = ShonenXExtensionService.instance;
  if (service == null) {
    throw StateError('ExtensionFramework is not initialized');
  }

  final ext =
      service.findInstalledSource(
        id: info.id,
        name: info.name,
        engineId: info.engineId,
        mediaType: fw.MediaType.manga,
      ) ??
      service.findInstalledSource(
        id: info.id,
        name: info.name,
        engineId: info.engineId,
        mediaType: fw.MediaType.novel,
      );
  if (ext == null) {
    throw StateError('Extension "${info.name}" not found');
  }

  final session = service.framework.openSession(ext);
  ref.onDispose(() => unawaited(session.dispose()));
  return MangaSourceAdapter(
    sourceInfo: SourceInfo(
      id: ext.id,
      name: ext.name,
      type: SourceType.extension,
      lang: ext.lang,
      isNsfw: ext.isNsfw,
      mediaType: ext.mediaType == fw.MediaType.novel
          ? MediaType.NOVEL
          : MediaType.MANGA,
      iconUrl: ext.iconUrl,
      baseUrl: ext.baseUrl,
      pkgName:
          ext.metadata['pkgName']?.toString() ??
          ext.metadata['jarName']?.toString(),
      engineId: ext.engineId,
    ),
    source: ext,
    session: session,
  );
}, name: 'mangaSourceProvider');
