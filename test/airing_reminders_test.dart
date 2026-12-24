import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/notifications/domain/airing_reminders.dart';
import 'package:shonenx/features/notifications/domain/models/airing_schedule.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/features/notifications/presentation/widgets/notification_subscription_sheet.dart';
import 'package:shonenx/features/notifications/providers/notification_subscriptions_provider.dart';
import 'package:shonenx/features/notifications/providers/upcoming_airing_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class _Subscriptions extends NotificationSubscriptionsNotifier {
  NotificationSubscription? saved;
  String? savedRoute;

  @override
  Map<String, NotificationSubscription> build() => {};

  @override
  Future<bool> saveSubscription(
    NotificationSubscription subscription, {
    List<AiringSchedule>? schedules,
    String? route,
  }) async {
    saved = subscription;
    savedRoute = route;
    return true;
  }
}

void main() {
  test('next, specific and season follow the published future releases', () {
    final now = DateTime(2026, 12, 16, 12);
    final next = AiringSchedule(
      episode: 4,
      airingAt: now.add(const Duration(minutes: 10)),
    );
    final target = AiringSchedule(
      episode: 6,
      airingAt: now.add(const Duration(days: 14)),
    );
    final schedules = [
      target,
      next,
      AiringSchedule(episode: 3, airingAt: now),
      target,
    ];
    List<int> planned(SubscriptionMode mode, {int? episode}) =>
        selectAiringReleases(
          mode: mode,
          schedules: schedules,
          now: now,
          targetEpisode: episode,
        ).map((release) => release.episode).toList();

    expect(planned(SubscriptionMode.nextOnly), [4]);
    expect(planned(SubscriptionMode.targetEpisode, episode: 6), [6]);
    expect(planned(SubscriptionMode.targetEpisode, episode: 5), isEmpty);
    expect(planned(SubscriptionMode.entireSeason), [4, 6]);
    expect(airingReminderTime(next, 15, now), next.airingAt);
  });

  testWidgets('desktop preview exposes and saves a specific release', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final subscriptions = _Subscriptions();
    final next = DateTime.now().add(const Duration(days: 1));
    final target = next.add(const Duration(days: 7));
    final media = UnifiedMedia(
      id: 'airing-test',
      type: MediaType.ANIME,
      origin: const MediaRef.tracker('anilist', 'airing-test'),
      title: const MediaTitle(english: 'Airing Test'),
      nextEpisode: 4,
      airingAt: next,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          notificationSubscriptionsProvider.overrideWith(() => subscriptions),
          upcomingAiringProvider(airingQueryFor(media)).overrideWith(
            (ref) async => [AiringSchedule(episode: 5, airingAt: target)],
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    NotificationSubscriptionSheet.show(context, media),
                child: const Text('Reminder options'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Reminder options'));
    await tester.pumpAndSettle();
    expect(find.text('Next episode'), findsOneWidget);
    expect(find.text('Every episode'), findsOneWidget);

    await tester.tap(find.text('Specific episode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose an episode'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Episode 5 ·'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15 min before'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reminders'));
    await tester.pumpAndSettle();

    expect(subscriptions.saved?.mode, SubscriptionMode.targetEpisode);
    expect(subscriptions.saved?.upcomingIdentifier, 'ep_5');
    expect(subscriptions.saved?.upcomingTime, target);
    expect(subscriptions.saved?.offsetMinutes, 15);
    final route = Uri.parse(subscriptions.savedRoute!);
    expect(route.path, '/media');
    expect(MediaRef.decode(route.queryParameters['origin']), media.origin);
    expect(route.queryParameters['type'], MediaType.ANIME.id);
  });
}
