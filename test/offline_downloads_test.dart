import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/presentation/downloads_screen.dart';
import 'package:shonenx/features/downloads/presentation/offline_folder_view.dart';
import 'package:shonenx/features/downloads/presentation/offline_library.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

class _DownloadPrefs extends DownloadPrefsNotifier {
  _DownloadPrefs(this.path);

  final String path;

  @override
  Future<DownloadPrefs> build() async => DownloadPrefs(downloadPath: path);
}

class _UiPrefs extends UiPrefsNotifier {
  @override
  UiPrefState build() => const UiPrefState(sheetPhysics: false);
}

class _ThemePrefs extends ThemePrefsNotifier {
  @override
  ThemePrefsState build() => const ThemePrefsState();
}

class _Repository extends Fake implements DownloadRepository {
  final tasks = <int, DownloadTask>{};

  @override
  Future<List<DownloadTask>> getUnfinishedTasks() async =>
      tasks.values.toList();

  @override
  Future<DownloadTask?> getTaskById(int id) async => tasks[id];

  @override
  Future<void> putTask(DownloadTask task) async => tasks[task.id] = task;

  @override
  Future<void> deleteTask(int id) async => tasks.remove(id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late _Repository repository;
  late ProviderContainer container;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('shonenx-offline-test-');
    repository = _Repository();
    container = ProviderContainer.test(
      overrides: [
        downloadRepositoryProvider.overrideWithValue(repository),
        downloadPrefsProvider.overrideWith(() => _DownloadPrefs(root.path)),
        uiPrefsProvider.overrideWith(_UiPrefs.new),
        themePrefsProvider.overrideWith(_ThemePrefs.new),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await root.delete(recursive: true);
  });

  test(
    'finishing a manga download updates a subscribed offline library',
    () async {
      final libraryChanged = Completer<OfflineDownloads>();
      container.listen(offlineDownloadsProvider, (_, state) {
        final library = state.value;
        if (library != null &&
            library.items.isNotEmpty &&
            !libraryChanged.isCompleted) {
          libraryChanged.complete(library);
        }
      });

      await container.read(downloadManagerProvider.future);
      final chapterPath = p.join(root.path, 'Manga', 'Series', 'Chapter 1');
      final task = DownloadTask()
        ..id = 1
        ..isManga = true
        ..savePath = chapterPath
        ..fileName = 'Chapter 1'
        ..pageUrls = ['https://example.com/001.jpg'];
      repository.tasks[task.id] = task;

      await File(p.join(chapterPath, '001.jpg')).create(recursive: true);
      await File(p.join(chapterPath, '001.jpg')).writeAsBytes([1, 2, 3]);
      expect(
        (await container.read(offlineDownloadsProvider.future)).items,
        isEmpty,
      );

      await container
          .read(downloadManagerProvider.notifier)
          .startDownload(task);
      final library = await libraryChanged.future.timeout(
        const Duration(seconds: 5),
      );
      final series = library.items.single as OfflineFolder;
      expect(series.mediaType, OfflineMediaType.manga);
      expect(series.files.single.entity.path, chapterPath);
      expect(repository.tasks, isEmpty);
    },
  );

  test('novel downloads are a separate offline media type', () async {
    final file = File(
      p.join(root.path, 'Novel', 'Series', 'Chapter 1.sxnovel'),
    );
    await file.create(recursive: true);
    await file.writeAsString('["Paragraph"]');
    final items = (await container.read(offlineDownloadsProvider.future)).items;
    final folder = items.single as OfflineFolder;
    expect(folder.mediaType, OfflineMediaType.novel);
    expect(folder.files.single.mediaType, OfflineMediaType.novel);
    expect(folder.files.single.entity.path, file.path);
  });

  Future<void> openDownloads(WidgetTester tester) async {
    await tester.runAsync(() async {
      container.listen(offlineDownloadsProvider, (_, _) {});
      await container.read(offlineDownloadsProvider.future);
      await container.read(downloadManagerProvider.future);
    });
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const DownloadsScreen())],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates:
              flutter_l10n.GlobalMaterialLocalizations.delegates,
          supportedLocales: AppLocaleUtils.supportedLocales,
          builder: (context, child) => AppTranslationScope(child: child!),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpUntil(WidgetTester tester, bool Function() ready) async {
    for (var attempt = 0; attempt < 100 && !ready(); attempt++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(ready(), isTrue);
    await tester.pumpAndSettle();
  }

  for (final move in [false, true]) {
    testWidgets(
      'migration ${move ? 'moves files' : 'can wait'} and keeps Downloads open',
      (tester) async {
        final file = File(p.join(root.path, 'Old Episode.mp4'))
          ..writeAsStringSync('old');
        final target = File(p.join(root.path, 'Anime', 'Old Episode.mp4'));

        await openDownloads(tester);
        expect(find.text('Organize Existing Downloads'), findsOneWidget);
        await tester.tap(find.text(move ? 'Move Files' : 'Later'));
        if (move) {
          await pumpUntil(
            tester,
            () =>
                container
                    .read(offlineDownloadsProvider)
                    .value
                    ?.items
                    .singleOrNull
                    ?.entity
                    .path ==
                target.path,
          );
        } else {
          await tester.pumpAndSettle();
        }

        expect(find.text('Organize Existing Downloads'), findsNothing);
        expect(find.byType(DownloadsScreen), findsOneWidget);
        expect(find.text('Old Episode'), findsOneWidget);
        expect(file.existsSync(), !move);
        expect(target.existsSync(), move);
      },
    );
  }

  for (final useButton in [true, false]) {
    testWidgets(
      '${useButton ? 'refresh button' : 'pull-to-refresh'} finds new offline files from an empty list',
      (tester) async {
        await openDownloads(tester);
        expect(find.text('No downloaded files'), findsOneWidget);

        File(p.join(root.path, 'Anime', 'New Episode.mp4'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('new');

        if (useButton) {
          await tester.tap(find.byTooltip('Refresh'));
        } else {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, 300),
          );
        }
        await pumpUntil(
          tester,
          () => find.text('New Episode').evaluate().isNotEmpty,
        );
      },
    );
  }

  for (final (width, type, extension, title, unit) in [
    (800.0, 'Anime', 'mp4', 'Episode 1', 'episode'),
    (1280.0, 'Manga', 'cbz', 'Chapter 1', 'chapter'),
  ]) {
    testWidgets('offline $type opens inline and can go back', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final isWide = width >= 840;
      final file =
          File(p.join(root.path, type, 'Example Series', '$title.$extension'))
            ..parent.createSync(recursive: true)
            ..writeAsStringSync('offline');
      if (isWide) {
        File(p.join(root.path, type, 'Other Series', 'Chapter 99.cbz'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('offline');
      }
      final episodeCount = type == 'Anime' ? 24 : 1;
      for (var number = 2; number <= episodeCount; number++) {
        File(p.join(file.parent.path, 'Episode $number.$extension'))
            .writeAsStringSync('offline');
      }
      await openDownloads(tester);
      final downloads = find.byType(DownloadsScreen);
      final route = ModalRoute.of(tester.element(downloads));
      final details = find.byType(OfflineFolderView);
      expect(find.byType(SliverGrid), isWide ? findsOneWidget : findsNothing);

      await tester.tap(find.text('Example Series'));
      await tester.pumpAndSettle();

      expect(ModalRoute.of(tester.element(details)), same(route));
      expect(
        find.descendant(of: details, matching: find.text('Example Series')),
        findsOneWidget,
      );
      final summary = episodeCount == 1 ? '1 $unit' : '$episodeCount ${unit}s';
      expect(
        find.descendant(of: details, matching: find.text('$summary · 0.0 MB')),
        findsOneWidget,
      );
      expect(find.text(title), findsOneWidget);
      final backButton = find.byIcon(Icons.arrow_back_ios_new);
      expect(backButton, findsOneWidget);
      final hero = find.byType(FlexibleSpaceBar);
      expect(tester.getSize(hero).height, greaterThan(kToolbarHeight));
      if (isWide) {
        final sidebar = find.byType(OfflineLibrary);
        await tester.tap(
          find.descendant(of: sidebar, matching: find.text('Other Series')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chapter 99'), findsOneWidget);
        expect(find.text(title), findsNothing);
        await tester.tap(
          find.descendant(of: sidebar, matching: find.text('Example Series')),
        );
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        await tester.binding.handlePopRoute();
      } else {
        final scroll = find.descendant(
          of: details,
          matching: find.byType(CustomScrollView),
        );
        await tester.drag(scroll, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.getSize(hero).height, kToolbarHeight);
        expect(backButton.hitTestable(), findsOneWidget);
        await tester.tap(backButton);
      }
      await tester.pumpAndSettle();
      expect(details, findsNothing);
      expect(downloads, findsOneWidget);

      await tester.tap(find.text('Example Series'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await pumpUntil(
        tester,
        () =>
            details.evaluate().isEmpty &&
            find.text('Example Series').evaluate().isEmpty,
      );
      expect(file.existsSync(), isFalse);
      expect(downloads, findsOneWidget);
    });
  }

  testWidgets(
    'closing an offline folder preserves the library scroll position',
    (tester) async {
      for (var index = 0; index < 30; index++) {
        final name = index.toString().padLeft(2, '0');
        File(p.join(root.path, 'Anime', 'Series $name', 'Episode 1.mp4'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('offline');
      }
      await openDownloads(tester);
      final libraryScroll = find.descendant(
        of: find.byType(OfflineLibrary),
        matching: find.byType(Scrollable),
      );
      final folder = find.text('Series 16');
      await tester.scrollUntilVisible(folder, 320, scrollable: libraryScroll);
      await tester.ensureVisible(folder);
      await tester.pumpAndSettle();
      final offset = tester
          .state<ScrollableState>(libraryScroll)
          .position
          .pixels;
      expect(offset, greaterThan(0));

      await tester.tap(folder);
      await tester.pumpAndSettle();
      expect(find.byType(OfflineFolderView), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(OfflineFolderView), findsNothing);
      expect(
        tester.state<ScrollableState>(libraryScroll).position.pixels,
        offset,
      );
    },
  );
}
