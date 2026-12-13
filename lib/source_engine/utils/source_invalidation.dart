import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/source_engine/source_registry.dart';

extension SourceInvalidation on Ref {
  void invalidateAllSources() {
    read(extensionCatalogVersionProvider.notifier).bump();
    invalidate(extensionManagerProvider);
    invalidate(installedAnimeSourcesProvider);
    invalidate(installedMangaSourcesProvider);
    invalidate(installedNovelSourcesProvider);
    invalidate(installedVideoSourcesProvider);
    invalidate(installedVideoAndAnimeSourcesProvider);
    invalidate(availableAnimeSourcesProvider);
    invalidate(availableMangaSourcesProvider);
    invalidate(availableNovelSourcesProvider);
    invalidate(availableVideoSourcesProvider);
    invalidate(availableVideoAndAnimeSourcesProvider);
    invalidate(allAvailableSourcesProvider);
  }
}

extension WidgetSourceInvalidation on WidgetRef {
  void invalidateAllSources() {
    read(extensionCatalogVersionProvider.notifier).bump();
    invalidate(extensionManagerProvider);
    invalidate(installedAnimeSourcesProvider);
    invalidate(installedMangaSourcesProvider);
    invalidate(installedNovelSourcesProvider);
    invalidate(installedVideoSourcesProvider);
    invalidate(installedVideoAndAnimeSourcesProvider);
    invalidate(availableAnimeSourcesProvider);
    invalidate(availableMangaSourcesProvider);
    invalidate(availableNovelSourcesProvider);
    invalidate(availableVideoSourcesProvider);
    invalidate(availableVideoAndAnimeSourcesProvider);
    invalidate(allAvailableSourcesProvider);
  }
}
