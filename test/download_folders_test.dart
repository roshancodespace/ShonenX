import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_media_type_gate.dart';
import 'package:shonenx/features/downloads/domain/download_folders.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';

class _ThemePrefs extends ThemePrefsNotifier {
  @override
  ThemePrefsState build() => const ThemePrefsState();
}

void main() {
  testWidgets('remembers and updates the classification for a source title', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        themePrefsProvider.overrideWith(_ThemePrefs.new),
      ],
    );

    Future<void> open(String sourceId) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: SourceMediaTypeGate(
              media: UnifiedMedia(
                id: 'result',
                providerId: 'title-url',
                sourceId: sourceId,
                type: MediaType.ANIME,
                needsTypeSelection: true,
                title: const MediaTitle(english: 'Example'),
              ),
              builder: (media, onChangeType) => Scaffold(
                body: Column(
                  children: [
                    Text(DownloadFolders.mediaPath('downloads', media)),
                    TextButton(
                      onPressed: onChangeType,
                      child: Text(media.type.displayName),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open('source-a');
    expect(find.text('Choose media type'), findsOneWidget);
    expect(find.text('Manga'), findsNothing);
    await tester.tap(find.text('TV Series'));
    await tester.pumpAndSettle();
    final expectedPath = p.join('downloads', 'TV Series', 'Example');
    expect(find.text(expectedPath), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open('source-a');
    expect(find.text(expectedPath), findsOneWidget);

    await tester.tap(find.text('TV Series'));
    await tester.pumpAndSettle();
    final selectedCard = find.widgetWithText(SelectionCardTile, 'TV Series');
    expect(tester.widget<SelectionCardTile>(selectedCard).isSelected, isTrue);
    await tester.tap(find.text('Movie'));
    await tester.pumpAndSettle();
    final correctedPath = p.join('downloads', 'Movie', 'Example');
    expect(find.text(correctedPath), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open('source-a');
    expect(find.text(correctedPath), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open('source-b');
    expect(find.text('Choose media type'), findsOneWidget);
  });

  test(
    'uses the classified folder and still finds older video downloads',
    () async {
      final root = await Directory.systemTemp.createTemp('shonenx-folders-');
      addTearDown(() => root.delete(recursive: true));

      final movie = UnifiedMedia(
        id: 'movie',
        type: MediaType.MOVIE,
        title: const MediaTitle(english: 'Title: Example'),
      );
      final moviePath = DownloadFolders.mediaPath(root.path, movie);
      expect(moviePath, p.join(root.path, 'Movie', 'Title_ Example'));
      expect(DownloadFolders.typeForFolder('TV'), MediaType.TV);
      expect(DownloadFolders.typeForFolder('tv series'), MediaType.TV);

      final movieFile = File(p.join(moviePath, 'Episode 1.mp4'));
      final legacyFile = File(
        p.join(root.path, 'Anime', 'Title_ Example', 'Episode 2.mp4'),
      );
      await movieFile.create(recursive: true);
      await legacyFile.create(recursive: true);

      expect(
        await DownloadMetadataStore.readDownloadedEpisodeNumbers(
          rootPath: root.path,
          media: movie,
        ),
        {1.0, 2.0},
      );
      expect(
        await DownloadMetadataStore.findLocalEpisodeFile(
          rootPath: root.path,
          media: movie,
          episodeNumber: 2,
        ),
        legacyFile.path,
      );
    },
  );

  test('finds matching downloads left in a previous classification', () async {
    final root = await Directory.systemTemp.createTemp('shonenx-reclassified-');
    addTearDown(() => root.delete(recursive: true));

    final media = UnifiedMedia(
      id: 'source-title',
      sourceId: 'cloudstream',
      providerId: '/test',
      type: MediaType.TV,
      title: const MediaTitle(english: 'Example'),
    );
    final oldPath = DownloadFolders.mediaPath(root.path, media);
    final file = File(p.join(oldPath, 'Episode 1.mp4'));
    await file.create(recursive: true);
    await DownloadMetadataStore.writeEpisodeMetadata(
      mediaDirPath: oldPath,
      media: media,
      episode: UnifiedEpisode(id: '1', number: 1),
      fileName: p.basename(file.path),
    );

    final corrected = media.withType(MediaType.MOVIE);
    expect(
      await DownloadMetadataStore.readDownloadedEpisodeNumbers(
        rootPath: root.path,
        media: corrected,
      ),
      {1.0},
    );
    expect(
      await DownloadMetadataStore.findLocalEpisodeFile(
        rootPath: root.path,
        media: corrected,
        episodeNumber: 1,
      ),
      file.path,
    );

    final otherTitle = UnifiedMedia(
      id: 'other-title',
      sourceId: 'cloudstream',
      providerId: '/other',
      type: MediaType.MOVIE,
      title: media.title,
    );
    expect(
      await DownloadMetadataStore.readDownloadedEpisodeNumbers(
        rootPath: root.path,
        media: otherTitle,
      ),
      isEmpty,
    );
  });
}
