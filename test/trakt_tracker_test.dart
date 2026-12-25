import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/trackers/trakt/trakt_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

typedef _Handler = HttpResponse Function(
  String method,
  String url,
  Map<String, String>? queryParameters,
  Object? body,
);

class _FakeHttp implements HTTP {
  _FakeHttp(this.handler);

  final _Handler handler;
  final List<({String method, String url, Map<String, String>? query, Object? body})>
      requests = [];

  HttpResponse _record(
    String method,
    String url, {
    Map<String, String>? queryParameters,
    Object? body,
  }) {
    requests.add((
      method: method,
      url: url,
      query: queryParameters,
      body: body,
    ));
    return handler(method, url, queryParameters, body);
  }

  @override
  Future<HttpResponse> get(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Duration? cacheDuration = Duration.zero,
    bool suppressLogs = false,
    bool forceRefresh = false,
    String? Function(String)? cacheInterceptor,
  }) async => _record('GET', url, queryParameters: queryParameters);

  @override
  Future<HttpResponse> post(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    Duration? cacheDuration,
    bool suppressLogs = false,
    String? Function(String)? cacheInterceptor,
  }) async => _record('POST', url, queryParameters: queryParameters, body: body);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthTokens extends AuthTokensNotifier {
  @override
  Future<Map<TrackerType, String>> build() async => {
    TrackerType.trakt: 'test-token',
  };

  @override
  Future<String?> refreshIfNeeded(TrackerType type, {bool force = false}) async =>
      'test-token';
}

HttpResponse _jsonResponse(Object data, {int statusCode = 200}) => HttpResponse(
  statusCode,
  Uint8List.fromList(utf8.encode(jsonEncode(data))),
);

void main() {
  Future<TraktTracker> createTracker(_FakeHttp http) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        httpClientProvider.overrideWithValue(http),
        authTokensProvider.overrideWith(_FakeAuthTokens.new),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    return container.read(Provider((ref) => TraktTracker(ref)));
  }

  test('fetchUserListItem requests extended=full, skips specials, and tolerates ratings error', () async {
    final http = _FakeHttp((method, url, query, body) {
      if (url.endsWith('/sync/watched/shows')) {
        return _jsonResponse([
          {
            'show': {
              'ids': {'trakt': 101, 'slug': 'sample-show'},
              'aired_episodes': 2,
            },
            'seasons': [
              {
                'number': 0,
                'episodes': [
                  {'number': 1},
                ],
              },
              {
                'number': 1,
                'episodes': [
                  {'number': 1},
                  {'number': 2},
                ],
              },
            ],
          },
        ]);
      }
      if (url.endsWith('/sync/watchlist/shows')) return _jsonResponse([]);
      if (url.endsWith('/sync/ratings/shows')) {
        return _jsonResponse({'error': 'server'}, statusCode: 500);
      }
      throw StateError('Unexpected $method $url');
    });

    final tracker = await createTracker(http);
    final item = await tracker.fetchUserListItem(
      mediaId: '101',
      mediaType: MediaType.ANIME,
    );

    expect(item, isNotNull);
    expect(item!.progress, 2.0);
    expect(item.status, TrackedStatus.completed);
    expect(item.score, isNull);
    final watchedReq = http.requests.firstWhere(
      (r) => r.url.endsWith('/sync/watched/shows'),
    );
    expect(watchedReq.query?['extended'], 'full');
  });

  test('fetchUserListItem propagates errors instead of returning null', () async {
    final http = _FakeHttp((method, url, query, body) {
      return _jsonResponse({'error': 'unauthorized'}, statusCode: 401);
    });

    final tracker = await createTracker(http);
    await expectLater(
      tracker.fetchUserListItem(mediaId: '101', mediaType: MediaType.ANIME),
      throwsA(isA<HttpException>()),
    );
  });

  test('updateListItem rejects adding a show with watching status and zero progress/score', () async {
    final http = _FakeHttp((method, url, query, body) => _jsonResponse([]));
    final tracker = await createTracker(http);

    await expectLater(
      tracker.updateListItem(
        media: UnifiedMedia(id: '101', type: MediaType.ANIME),
        trackingId: '101',
        status: TrackedStatus.watching,
        progress: 0,
        score: 0,
      ),
      throwsA(isA<StateError>()),
    );
    expect(http.requests, isEmpty);
  });

  test('updateListItem skips watchlist remove when item is not on watchlist', () async {
    final http = _FakeHttp((method, url, query, body) {
      if (url.endsWith('/sync/watchlist/shows')) return _jsonResponse([]);
      if (url.endsWith('/shows/101/seasons')) {
        return _jsonResponse([
          {
            'number': 1,
            'episodes': [
              {
                'number': 1,
                'ids': {'trakt': 9001},
              },
            ],
          },
        ]);
      }
      if (url.endsWith('/sync/history')) {
        return _jsonResponse({
          'added': {'episodes': 1},
        });
      }
      throw StateError('Unexpected $method $url');
    });

    final tracker = await createTracker(http);
    await tracker.updateListItem(
      media: UnifiedMedia(id: '101', type: MediaType.ANIME),
      trackingId: '101',
      status: TrackedStatus.watching,
      progress: 1,
      score: 0,
    );

    expect(
      http.requests.any((r) => r.url.endsWith('/sync/watchlist/remove')),
      isFalse,
    );
    expect(
      http.requests.any((r) => r.url.endsWith('/sync/history')),
      isTrue,
    );
  });
}
