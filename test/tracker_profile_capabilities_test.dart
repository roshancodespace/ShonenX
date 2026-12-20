import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/engine/trackers/anilist/anilist_profile_adapter.dart';
import 'package:shonenx/features/tracking/engine/trackers/kitsu/kitsu_profile_adapter.dart';
import 'package:shonenx/features/tracking/engine/trackers/simkl/simkl_profile_adapter.dart';
import 'package:shonenx/features/tracking/engine/trackers/trakt/trakt_profile_adapter.dart';

const viewer = (
  profile: TrackerProfile(id: '123', username: 'viewer'),
  isViewer: true,
  viewerId: '123',
);

const visitor = (
  profile: TrackerProfile(id: '456', username: 'visitor'),
  isViewer: false,
  viewerId: '123',
);

class _Http implements HTTP {
  int status = 200;
  Object? payload;
  String? lastUrl;
  Map<String, String>? responseHeaders;

  @override
  Future<HttpResponse> get(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Duration? cacheDuration = Duration.zero,
    bool suppressLogs = false,
    bool forceRefresh = false,
    String? Function(String)? cacheInterceptor,
  }) async {
    lastUrl = url;
    return HttpResponse(
      status,
      Uint8List.fromList(utf8.encode(jsonEncode(payload))),
      headers: responseHeaders,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Http http;
  late TraktProfileAdapter trakt;

  setUp(() {
    http = _Http();
    trakt = TraktProfileAdapter(http, () async => {});
  });

  test('navigation and previews follow each tracker’s actual sections', () {
    final anilist = AnilistProfileAdapter(http, () async => null);
    final kitsu = KitsuProfileAdapter(http, () async => null);
    final simkl = SimklProfileAdapter(http, () async => {}, (_) async => []);
    expect(anilist.navigationSections(viewer), contains(ProfileSection.notifications));
    expect(anilist.navigationSections(visitor), isNot(contains(ProfileSection.notifications)));
    expect(kitsu.navigationSections(viewer), isNot(contains(ProfileSection.messages)));
    expect(simkl.navigationSections(viewer), [
      ProfileSection.overview,
      ProfileSection.history,
      ProfileSection.lists,
      ProfileSection.ratings,
      ProfileSection.stats,
    ]);
    expect(simkl.navigationSections(visitor), isEmpty);
    expect(trakt.overviewSections(viewer), [
      ProfileSection.stats,
      ProfileSection.history,
    ]);
    expect(trakt.navigationSections(viewer), isNot(contains(ProfileSection.activity)));
    expect(trakt.filters(ProfileSection.people, visitor), isNot(contains('Blocked')));
  });

  test('unsupported sections and filters are never sent to Trakt', () async {
    await expectLater(
      trakt.loadSection(viewer, ProfileSection.messages, page: 1),
      throwsUnsupportedError,
    );
    await expectLater(
      trakt.loadSection(visitor, ProfileSection.people, page: 1, filter: 'Blocked'),
      throwsUnsupportedError,
    );
    expect(http.lastUrl, isNull);
  });

  test('Trakt exact username search rejects malformed and mismatched users', () async {
    Future<ProfilePage> find() => trakt.loadSection(
      viewer, ProfileSection.people, page: 1, filter: 'Search', query: 'frost',
    );
    http.status = 404;
    expect((await find()).items, isEmpty);
    http.status = 200;
    http.payload = {'username': 'frost'};
    expect((await find()).items, isEmpty);
    http.payload = {'username': 'other', 'ids': {'slug': 'other'}};
    expect((await find()).items, isEmpty);
    http.payload = {'username': 'Frost', 'ids': {'slug': 'frost'}};
    final result = await find();
    expect(result.items.single.userId, 'frost');
    expect(result.items.single.title, 'Frost');
  });

  test('Trakt history and stats use real endpoints', () async {
    http.payload = {
      'movies': {'watched': 4, 'minutes': 420},
      'unknown': {},
    };
    final stats = await trakt.loadSection(viewer, ProfileSection.stats, page: 1);
    expect(http.lastUrl, endsWith('/users/me/stats'));
    expect(stats.items.single.title, 'Movies');
    expect(stats.items.single.subtitle, contains('4 watched'));

    http.payload = [];
    http.responseHeaders = {'x-pagination-page-count': '2'};
    final history = await trakt.loadSection(viewer, ProfileSection.history, page: 1);
    expect(http.lastUrl, endsWith('/users/me/history'));
    expect(history.hasNextPage, isTrue);
  });
}
