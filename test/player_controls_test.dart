import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_list_panel.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/progress_bar.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

class _Engine extends Fake implements VideoEngine {
  @override
  final ValueNotifier<Duration> positionNotifier = ValueNotifier(Duration.zero);
  @override
  final durationNotifier = ValueNotifier(const Duration(seconds: 60));
  @override
  final bufferNotifier = ValueNotifier(Duration.zero);

  final seeks = <Duration>[];

  @override
  Future<void> seekTo(Duration position) async => seeks.add(position);
}

void main() {
  testWidgets('the progress bar seeks once and preserves fractional seconds', (
    tester,
  ) async {
    final engine = _Engine();
    await _mount(tester, ProgressBar(aniSkips: const [], engine: engine));

    final slider = tester.widget<AppSlider>(find.byType(AppSlider));
    slider.onChangeStart!(2.75);
    slider.onChanged!(2.75);
    expect(engine.seeks, isEmpty);
    slider.onChangeEnd!(2.75);
    await tester.pump();

    expect(engine.seeks, [const Duration(milliseconds: 2750)]);
    expect(tester.widget<AppSlider>(find.byType(AppSlider)).value, 2.75);

    engine.positionNotifier.value = const Duration(milliseconds: 500);
    await tester.pump();
    expect(tester.widget<AppSlider>(find.byType(AppSlider)).value, 2.75);

    engine.positionNotifier.value = const Duration(milliseconds: 2750);
    await tester.pump();
    expect(tester.widget<AppSlider>(find.byType(AppSlider)).value, 2.75);

    engine.positionNotifier.value = const Duration(seconds: 3);
    await tester.pump();
    expect(tester.widget<AppSlider>(find.byType(AppSlider)).value, 3);
  });

  testWidgets('the episode panel selects local episodes without a source', (
    tester,
  ) async {
    const first = UnifiedEpisode(
      id: 'first',
      number: 1,
      title: 'First episode',
    );
    const second = UnifiedEpisode(
      id: 'second',
      number: 2,
      title: 'Second episode',
    );
    UnifiedEpisode? selected;

    await _mount(
      tester,
      EpisodeListPanel.offline(
        episodes: const [first, second],
        currentEpisodeId: first.id,
        onLocalEpisodeTap: (episode) => selected = episode,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(first.title!), findsOneWidget);
    await tester.tap(find.text(second.title!));
    expect(selected, second);
  });
}

Future<void> _mount(WidgetTester tester, Widget child) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}
