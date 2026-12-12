import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/card/card_content.dart';
import 'package:shonenx/shared/widgets/card/card_renderer.dart';

void main() {
  testWidgets('each card style mounts its supplied badges and Hero once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final media = UnifiedMedia(
      id: 'media-card',
      type: MediaType.ANIME,
      title: const MediaTitle(english: 'Under the Midnight Sky'),
      format: 'TV',
      year: 2024,
      score: 85,
      genres: ['Action', 'Fantasy'],
      status: 'Completed',
      cover:
          'data:image/png;base64,'
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGNgYGAAAAAEAAH2FzhVAAAAAElFTkSuQmCC',
    );

    for (final style in MediaCardStyle.values) {
      for (final isWideMode in [false, true]) {
        for (final layoutType in ['library', 'watching', 'reading']) {
          final isWatching = layoutType == 'watching';
          final isReading = layoutType == 'reading';
          final layout = style.getBaseLayout(
            isWideMode: isWideMode,
            isContinueWatching: isWatching,
            isContinueReading: isReading,
          );
          final badges = List.generate(
            4,
            (_) => SizedBox.square(key: GlobalKey(), dimension: 12),
          );
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(preferences),
              ],
              child: MaterialApp(
                theme: isWatching ? ThemeData.dark() : ThemeData.light(),
                home: Scaffold(
                  body: Center(
                    child: CardRenderer(
                      style: style,
                      content: CardContent(
                        media: media,
                        width: layout.width,
                        height: layout.height,
                        isActive: isWatching,
                        isWideMode: isWideMode,
                        showRatings: true,
                        showYear: true,
                        showGenres: true,
                        progress: 0.4,
                        progressText: isWatching
                            ? '22 minutes remaining'
                            : '40%',
                        heroTag: 'media-cover',
                        topLeftBadge: badges[0],
                        topRightBadge: badges[1],
                        bottomLeftBadge: badges[2],
                        bottomRightBadge: badges[3],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final mode = '${style.name}, $layoutType (wide: $isWideMode)';
          expect(tester.takeException(), isNull, reason: mode);
          expect(find.byType(Hero), findsOneWidget, reason: mode);
          for (final badge in badges) {
            expect(find.byWidget(badge), findsOneWidget, reason: mode);
          }
        }
      }
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('the liquid glass bubble joins the caption on focus', (
    tester,
  ) async {
    const style = MediaCardStyle.liquidGlass;
    final media = UnifiedMedia(
      id: 'glass-card',
      type: MediaType.ANIME,
      title: const MediaTitle(english: 'Liquid Glass'),
      score: 85,
    );

    for (final wide in [false, true]) {
      final layout = style.getBaseLayout(isWideMode: wide);
      Future<void> showCard({required bool active}) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardRenderer(
                style: style,
                content: CardContent(
                  media: media,
                  width: layout.width,
                  height: layout.height,
                  isActive: active,
                  isWideMode: wide,
                  showRatings: true,
                  showYear: false,
                  showGenres: false,
                ),
              ),
            ),
          ),
        ),
      );

      await showCard(active: false);
      await tester.pump(const Duration(milliseconds: 400));
      final blender = find.byType(LiquidGlassBlender);
      final lenses = find.descendant(
        of: blender,
        matching: find.byType(LiquidGlassLens),
      );
      expect(lenses, findsNWidgets(2));
      expect(
        tester.widget<LiquidGlassBlender>(blender).smoothness,
        greaterThan(0),
      );

      double gap() {
        final caption = tester.getRect(lenses.first);
        final bubble = tester.getRect(lenses.last);
        return wide ? caption.left - bubble.right : caption.top - bubble.bottom;
      }

      expect(gap(), greaterThan(0));
      await showCard(active: true);
      await tester.pump(const Duration(milliseconds: 400));
      expect(gap(), lessThan(0));
    }
  });
}
