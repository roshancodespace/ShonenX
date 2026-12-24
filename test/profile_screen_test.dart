import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/presentation/profile/profile_screen.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class _Tokens extends AuthTokensNotifier {
  @override
  Future<Map<TrackerType, String>> build() async => {
    TrackerType.anilist: 'fake',
    TrackerType.kitsu: 'disabled',
  };
}

class _Tracker implements TrackingService {
  _Tracker(this.type);
  @override
  final TrackerType type;
  @override
  final profileAdapter = _SocialProfile();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SocialProfile extends ProfileAdapter {
  @override
  bool get supportsPeople => true;

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    ProfileSection.people,
    if (subject.isViewer) ProfileSection.notifications,
  };

  @override
  Future<TrackerProfile> loadPerson(String id) async =>
      TrackerProfile(id: id, username: 'Friend');

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) async => ProfilePage(
    items: [
      if (page == 1)
        const ProfileItem(title: 'Open friend', userId: '2')
      else
        const ProfileItem(title: 'Second result'),
    ],
    hasNextPage: page == 1,
  );
}

void main() {
  testWidgets('profile gates sections and keeps the people page on back', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'app_tracking_prefs': jsonEncode({
        'primaryTracker': 'anilist',
        'enabledTrackers': {'anilist': true, 'kitsu': false},
      }),
      'tracker_profiles_data': jsonEncode({
        'anilist': {'id': '1', 'username': 'My account'},
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final anilist = _Tracker(TrackerType.anilist);
    final router = GoRouter(
      initialLocation: '/profile?tracker=anilist',
      routes: [
        GoRoute(
          path: '/profile',
          builder: (context, state) => ProfileScreen(
            key: ValueKey(state.uri),
            initialTracker: TrackerType.tryFromId(
              state.uri.queryParameters['tracker'] ?? '',
            ),
            userId: state.uri.queryParameters['user'],
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authTokensProvider.overrideWith(_Tokens.new),
          availableTrackersProvider.overrideWithValue([
            anilist,
            _Tracker(TrackerType.kitsu),
          ]),
          primaryTrackerProvider.overrideWithValue(anilist),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => AppTranslationScope(child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My account'), findsOneWidget);
    expect(find.byKey(const ValueKey(ProfileSection.notifications)), findsOneWidget);
    expect(find.byKey(const ValueKey(ProfileSection.activity)), findsNothing);
    expect(find.byKey(const ValueKey(ProfileSection.overview)), findsNothing);

    await tester.tap(find.text('AniList').first);
    await tester.pumpAndSettle();
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('Kitsu'), findsNothing);
    await tester.tapAt(const Offset(10, 250));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey(ProfileSection.people)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Second result'), findsOneWidget);

    await tester.tap(find.text('Open friend'));
    await tester.pumpAndSettle();
    expect(find.text('Friend'), findsOneWidget);
    expect(find.byKey(const ValueKey(ProfileSection.notifications)), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Second result'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
