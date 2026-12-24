import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_section.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_source_helpers.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_tile.dart';
import 'package:shonenx/features/extensions/presentation/widgets/sources_tab.dart';
import 'package:shonenx/shared/models/unified_media.dart' as unified;
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/manga_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

class _FakeMangaSource extends Fake implements MangaSource {
  @override
  Future<List<SourceSetting>> getSettingsSchema() async => const [];
}

UnifiedSource _makeBridgeManga({
  required String id,
  required String name,
  required String lang,
  String engineId = 'aniyomi',
  String version = '1.6.61',
  String? latestVersion,
  bool hasUpdate = false,
  bool isInstalled = true,
}) {
  final bridge = fw.ExtensionSource(
    id: id,
    engineId: engineId,
    name: name,
    mediaType: fw.MediaType.manga,
    lang: lang,
    version: version,
    latestVersion: latestVersion,
    hasUpdate: hasUpdate,
    isInstalled: isInstalled,
  );
  if (!isInstalled) {
    return UnifiedSource.fromBridgeSource(bridge);
  }
  return UnifiedSource.fromSourceInfo(
    SourceInfo(
      id: id,
      name: name,
      type: SourceType.extension,
      mediaType: unified.MediaType.MANGA,
      lang: lang,
      engineId: engineId,
    ),
    bridge,
  );
}

void main() {
  group('extension_source_helpers', () {
    test('summarizeExtensionGroup deduplicates shared version and engine', () {
      final all = _makeBridgeManga(id: 'm1_all', name: 'Manga18fx', lang: 'all');
      final en = _makeBridgeManga(id: 'm1_en', name: 'Manga18fx', lang: 'en');

      final summary = summarizeExtensionGroup([all, en]);
      expect(summary.commonVersion, 'v1.6.61');
      expect(summary.commonEngine, 'Aniyomi');
      expect(summary.hasAnyUpdate, isFalse);
    });

    test('summarizeExtensionGroup highlights differing versions & updates', () {
      final all = _makeBridgeManga(
        id: 'm1_all',
        name: 'Manga18fx',
        lang: 'all',
        version: '1.6.60',
        latestVersion: '1.6.61',
        hasUpdate: true,
      );
      final en = _makeBridgeManga(id: 'm1_en', name: 'Manga18fx', lang: 'en');

      final summary = summarizeExtensionGroup([all, en]);
      expect(summary.commonVersion, isNull);
      expect(summary.commonEngine, 'Aniyomi');
      expect(summary.hasAnyUpdate, isTrue);
      expect(formatExtensionVersion(all), 'v1.6.60 → v1.6.61');
    });

    test('isExtensionSourceEnabled respects composite and plain keys', () {
      final source = _makeBridgeManga(id: 's1', name: 'Test', lang: 'en');
      expect(isExtensionSourceEnabled(source, {}), isTrue);
      expect(isExtensionSourceEnabled(source, {'aniyomi:s1'}), isFalse);
      expect(isExtensionSourceEnabled(source, {'s1'}), isFalse);
    });
  });

  group('Modular extension widgets', () {
    testWidgets('ExtensionSection toggles and renders count badge', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var expanded = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => ExtensionSection(
                  title: 'All',
                  count: 2,
                  expanded: expanded,
                  onExpansionChanged: (v) => setState(() => expanded = v),
                  children: const [Text('Child Item')],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('ALL'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Child Item'), findsNothing);

      await tester.tap(find.text('ALL'));
      await tester.pumpAndSettle();

      expect(find.text('Child Item'), findsOneWidget);

      final sectionRect = tester.getRect(find.byType(ExtensionSection));
      final arrowRect = tester.getRect(
        find.byIcon(Icons.keyboard_arrow_down_rounded),
      );
      expect(
        sectionRect.right - arrowRect.right,
        lessThanOrEqualTo(12.0),
      );
    });

    testWidgets('SourcesTab keeps ExtensionSection arrow on the right edge at 405px', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(405, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const inbuilt = SourceInfo(
        id: 'm1_inbuilt',
        name: 'Comick',
        type: SourceType.inbuilt,
        mediaType: unified.MediaType.MANGA,
        lang: 'all',
      );
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          installedMangaSourcesProvider.overrideWith(
            (ref) async => [inbuilt],
          ),
          availableMangaSourcesProvider.overrideWith(
            (ref) async => [inbuilt],
          ),
          mangaSourceProvider(inbuilt).overrideWith(
            (ref) => _FakeMangaSource(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: SourcesTab(
                type: fw.MediaType.manga,
                searchQuery: '',
                langFilter: 'All',
                isInstalled: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sectionRect = tester.getRect(find.byType(ExtensionSection));
      final arrowRect = tester.getRect(
        find.byIcon(Icons.keyboard_arrow_down_rounded),
      );
      final tileRect = tester.getRect(find.byType(ExtensionTile));
      expect(
        tileRect.right - arrowRect.right,
        lessThanOrEqualTo(14.0),
      );
      expect(
        sectionRect.right - arrowRect.right,
        lessThanOrEqualTo(14.0),
      );
    });

    testWidgets('ExtensionTile renders single extension metadata & badges', (
      tester,
    ) async {
      final single = _makeBridgeManga(
        id: 'm_single',
        name: 'MangaDex',
        lang: 'en',
        version: '1.4.0',
        latestVersion: '1.4.2',
        hasUpdate: true,
      );

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          availableMangaSourcesProvider.overrideWith(
            (ref) async => [single.sourceInfo!],
          ),
          mangaSourceProvider(single.sourceInfo!).overrideWith(
            (ref) => _FakeMangaSource(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: ExtensionTile(
                source: single,
                type: fw.MediaType.manga,
                isInstalled: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MangaDex'), findsOneWidget);
      expect(find.text('DEFAULT'), findsOneWidget);
      expect(find.text('Update'), findsOneWidget);
      expect(find.text('v1.4.0 → v1.4.2 • Aniyomi • EN'), findsOneWidget);
    });

    testWidgets(
      'ExtensionGroupTile deduplicates group metadata and renders DEFAULT badge',
      (tester) async {
        final all = _makeBridgeManga(id: 'm1_all', name: 'Manga18fx', lang: 'all');
        final en = _makeBridgeManga(id: 'm1_en', name: 'Manga18fx', lang: 'en');

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            availableMangaSourcesProvider.overrideWith(
              (ref) async => [all.sourceInfo!, en.sourceInfo!],
            ),
            mangaSourceProvider(all.sourceInfo!).overrideWith(
              (ref) => _FakeMangaSource(),
            ),
            mangaSourceProvider(en.sourceInfo!).overrideWith(
              (ref) => _FakeMangaSource(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              builder: (context, child) => AppTranslationScope(child: child!),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ExtensionGroupTile(
                    name: 'Manga18fx',
                    groupSources: [all, en],
                    isExpanded: true,
                    onTap: () {},
                    isInstalled: true,
                    type: fw.MediaType.manga,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Manga18fx'), findsOneWidget);
        expect(find.text('v1.6.61 • Aniyomi • 2/2 enabled'), findsOneWidget);
        expect(find.text('ALL'), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);
        expect(find.text('DEFAULT'), findsOneWidget);
      },
    );
  });
}
