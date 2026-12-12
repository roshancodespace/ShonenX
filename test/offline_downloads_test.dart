import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/presentation/downloads_screen.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/providers/offline_downloads_provider.dart';
import 'package:shonenx/l10n/generated/app_localizations.dart';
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

  Future<void> openDownloads(WidgetTester tester) async {
    await tester.runAsync(() async {
      container.listen(offlineDownloadsProvider, (_, _) {});
      await container.read(offlineDownloadsProvider.future);
      await container.read(downloadManagerProvider.future);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => const DownloadsScreen(),
            ),
          ),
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
}
