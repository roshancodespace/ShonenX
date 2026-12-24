import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/shell/shell_floating_insets.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/discover_results_grid.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/horizontal_section.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/library/presentation/library_screen.dart';
import 'package:shonenx/features/library/providers/library_view_provider.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class _Tracker extends Fake implements TrackingService {
  @override
  TrackerType get type => TrackerType.anilist;

  @override
  List<MediaType> get supportedMediaTypes => [MediaType.ANIME];
}

void main() {
  for (final width in [400.0, 1280.0]) {
    testWidgets('Discover and Library use Home gutters at width $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final entry = LibraryEntry()
        ..providerId = 'test-show'
        ..title = 'Test Show'
        ..cover = '';
      final controller = ScrollController();
      addTearDown(controller.dispose);

      Future<void> show(Widget body, {double navigationHeight = 68}) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(preferences),
              filteredLibraryProvider.overrideWith((ref) => AsyncData([entry])),
              primaryTrackerProvider.overrideWith((ref) => _Tracker()),
            ],
            child: MaterialApp(
              localizationsDelegates:
                  flutter_l10n.GlobalMaterialLocalizations.delegates,
              supportedLocales: AppLocaleUtils.supportedLocales,
              builder: (context, child) => AppTranslationScope(child: child!),
              home: ShellFloatingInsets(
                insets: EdgeInsets.only(bottom: navigationHeight),
                child: Scaffold(body: body),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      const homeCard = Key('home-card');
      await show(
        HorizontalSection<int>(
          height: 64,
          data: const AsyncData([0]),
          itemBuilder: (_, _) => const SizedBox(key: homeCard, width: 64),
        ),
      );
      final homeGutter = tester.getTopLeft(find.byKey(homeCard)).dx;
      expect(homeGutter, 12);

      EdgeInsets gridPadding() =>
          tester
                  .widget<SliverPadding>(
                    find.byWidgetPredicate(
                      (widget) =>
                          widget is SliverPadding && widget.child is SliverGrid,
                    ),
                  )
                  .padding
              as EdgeInsets;

      final results = DiscoverResultsGrid(
        items: [entry.toUnifiedMedia()],
        hasNextPage: false,
        isLoading: false,
        isLoadingMore: false,
        query: 'Test',
        hasActiveFilters: false,
        scrollController: controller,
        onRetry: () {},
        onResetAll: () {},
      );
      await show(results);
      expect(gridPadding().left, homeGutter);
      expect(gridPadding().right, homeGutter);
      expect(gridPadding().bottom, 92);

      await show(results, navigationHeight: 0);
      expect(gridPadding().bottom, 32);

      await show(const LibraryScreen());
      expect(gridPadding().right, homeGutter);
      expect(gridPadding().bottom, 92);
      if (width >= 840) {
        expect(tester.getTopLeft(find.text('COLLECTIONS')).dx, homeGutter);
        expect(gridPadding().left, 0);
      } else {
        expect(gridPadding().left, homeGutter);
      }
    });
  }
}
