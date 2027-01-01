import 'dart:async';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/adapters/anime_source_adapter.dart';
import 'package:shonenx/source_engine/adapters/manga_source_adapter.dart';
import 'package:shonenx/source_engine/adapters/novel_source_adapter.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/source_engine/providers/inbuilt_sources_provider.dart';
import 'package:shonenx/source_engine/providers/manga_source.dart';
import 'package:shonenx/source_engine/providers/novel_source.dart';
import 'package:shonenx/source_engine/providers/reading_source.dart';
import 'package:shonenx/source_engine/providers/source_health_provider.dart';

void Function(String, Object?) _healthObserver(Ref ref, SourceInfo info) =>
    (operation, error) {
      scheduleMicrotask(() {
        if (ref.mounted) {
          ref.read(sourceHealthProvider.notifier).record(info, operation, error);
        }
      });
    };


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

  final isCinemeta = info.type == SourceType.metadata && info.id == cinemetaId;
  final ext = isCinemeta
      ? cinemetaRuntimeSource(info.mediaType)
      : service.findInstalledSource(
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
    sourceInfo: isCinemeta ? info : SourceInfo.fromExtension(ext, info.mediaType),
    source: ext,
    session: session,
    onRequest: _healthObserver(ref, info),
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

  final ext = service.findInstalledSource(
    id: info.id,
    name: info.name,
    engineId: info.engineId,
    mediaType: fw.MediaType.manga,
  );
  if (ext == null) {
    throw StateError('Extension "${info.name}" not found');
  }

  final session = service.framework.openSession(ext);
  ref.onDispose(() => unawaited(session.dispose()));
  return MangaSourceAdapter(
    sourceInfo: SourceInfo.fromExtension(ext, MediaType.MANGA),
    source: ext,
    session: session,
    onRequest: _healthObserver(ref, info),
  );
}, name: 'mangaSourceProvider');

final novelSourceProvider = Provider.family<NovelSource, SourceInfo>((
  ref,
  info,
) {
  final service = ShonenXExtensionService.instance;
  if (service == null) {
    throw StateError('ExtensionFramework is not initialized');
  }
  final ext = service.findInstalledSource(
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
  return NovelSourceAdapter(
    sourceInfo: SourceInfo.fromExtension(ext, MediaType.NOVEL),
    source: ext,
    session: session,
    onRequest: _healthObserver(ref, info),
  );
}, name: 'novelSourceProvider');

final readingSourceProvider = Provider.family<ReadingSource, SourceInfo>((
  ref,
  info,
) {
  return info.mediaType == MediaType.NOVEL
      ? ref.watch(novelSourceProvider(info))
      : ref.watch(mangaSourceProvider(info));
}, name: 'readingSourceProvider');
