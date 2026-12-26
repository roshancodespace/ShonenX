import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

const _anilist = SourceInfo(
  id: 'anilist',
  name: 'AniList',
  type: SourceType.metadata,
  mediaType: MediaType.ANIME,
);

const _mangabaka = SourceInfo(
  id: 'mangabaka',
  name: 'MangaBaka',
  type: SourceType.metadata,
  mediaType: MediaType.MANGA,
);

void main() {
  for (final style in SettingsStyle.values) {
    testWidgets('source icons follow selection and theme in ${style.name}', (
      tester,
    ) async {
      for (final brightness in Brightness.values) {
        final cs = ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: brightness,
        );

        for (final selected in [false, true]) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [settingsStyleProvider.overrideWithValue(style)],
              child: MaterialApp(
                theme: ThemeData(colorScheme: cs),
                home: Scaffold(
                  body: SelectionCardGroup(
                    children: [
                      SelectionCardTile(
                        title: 'AniList',
                        leading: const SourceAvatarIcon(source: _anilist),
                        isSelected: selected,
                      ),
                      SelectionCardTile(
                        title: 'MangaBaka',
                        leading: const SourceAvatarIcon(source: _mangabaka),
                        isSelected: selected,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final expected = selected
              ? (style.isExpressive ? cs.onPrimaryContainer : cs.primary)
              : cs.onSurfaceVariant;
          expect(
            tester.widget<SvgPicture>(find.byType(SvgPicture)).colorFilter,
            ColorFilter.mode(expected, BlendMode.srcIn),
          );
          expect(
            tester.widget<Icon>(find.byIcon(Icons.menu_book_rounded)).color,
            expected,
          );
        }
      }
    });
  }

  testWidgets(
    'tracker icons inherit chip colors and honor explicit overrides',
    (tester) async {
      final cs = ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.dark,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsStyleProvider.overrideWithValue(SettingsStyle.expressive),
          ],
          child: MaterialApp(
            theme: ThemeData(colorScheme: cs),
            home: Scaffold(
              body: Column(
                children: [
                  AppChip(
                    label: 'AniList',
                    selected: true,
                    avatar: TrackerType.anilist.getIconWidget(),
                  ),
                  const SourceAvatarIcon(
                    source: _anilist,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final icons = tester.widgetList<SvgPicture>(find.byType(SvgPicture));
      expect(icons.map((icon) => icon.colorFilter), [
        ColorFilter.mode(cs.onPrimaryContainer, BlendMode.srcIn),
        const ColorFilter.mode(Colors.orange, BlendMode.srcIn),
      ]);
    },
  );
}
