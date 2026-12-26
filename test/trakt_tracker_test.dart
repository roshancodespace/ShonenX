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
    expect(watchedReq.query?['extended'], 'full,progress');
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
      if (url.endsWith('/sync/watched/shows')) return _jsonResponse([]);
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
    final historyReq = http.requests.firstWhere(
      (r) => r.url.endsWith('/sync/history'),
    );
    expect(historyReq.body, {
      'shows': [
        {
          'ids': {'trakt': 101},
          'seasons': [
            {
              'number': 1,
              'episodes': [
                {'number': 1},
              ],
            },
          ],
        },
      ],
    });
  });

  test('updateListItem sorts seasons/episodes, skips specials and watched episodes', () async {
    final http = _FakeHttp((method, url, query, body) {
      if (url.endsWith('/shows/101/seasons')) {
        return _jsonResponse([
          {
            'number': 2,
            'episodes': [
              {'number': 2},
              {'number': 1},
            ],
          },
          {
            'number': 0,
            'episodes': [
              {'number': 1},
            ],
          },
          {
            'number': 1,
            'episodes': [
              {'number': 2},
              {'number': 1},
            ],
          },
        ]);
      }
      if (url.endsWith('/sync/watched/shows')) {
        return _jsonResponse([
          {
            'show': {
              'ids': {'trakt': 101},
            },
            'seasons': [
              {
                'number': 1,
                'episodes': [
                  {'number': 1},
                ],
              },
            ],
          },
        ]);
      }
      if (url.endsWith('/sync/history')) {
        return _jsonResponse({
          'added': {'episodes': 2},
        });
      }
      throw StateError('Unexpected $method $url');
    });

    final tracker = await createTracker(http);
    await tracker.updateListItem(
      media: UnifiedMedia(id: '101', type: MediaType.ANIME),
      trackingId: '101',
      progress: 3,
    );

    final historyReq = http.requests.singleWhere(
      (r) => r.url.endsWith('/sync/history'),
    );
    expect(historyReq.body, {
      'shows': [
        {
          'ids': {'trakt': 101},
          'seasons': [
            {
              'number': 1,
              'episodes': [
                {'number': 2},
              ],
            },
            {
              'number': 2,
              'episodes': [
                {'number': 1},
              ],
            },
          ],
        },
      ],
    });
  });

  test('updateListItem chunks history posts over 500 episodes', () async {
    final http = _FakeHttp((method, url, query, body) {
      if (url.endsWith('/shows/101/seasons')) {
        return _jsonResponse([
          {
            'number': 1,
            'episodes': [
              for (var i = 1; i <= 502; i++) {'number': i},
            ],
          },
        ]);
      }
      if (url.endsWith('/sync/watched/shows')) return _jsonResponse([]);
      if (url.endsWith('/sync/history')) {
        final payload = body as Map<String, dynamic>;
        final eps = ((payload['shows'] as List).first['seasons'] as List)
            .first['episodes'] as List;
        return _jsonResponse({
          'added': {'episodes': eps.length},
        });
      }
      throw StateError('Unexpected $method $url');
    });

    final tracker = await createTracker(http);
    await tracker.updateListItem(
      media: UnifiedMedia(id: '101', type: MediaType.ANIME),
      trackingId: '101',
      progress: 502,
    );

    final historyReqs = http.requests
        .where((r) => r.url.endsWith('/sync/history'))
        .toList();
    expect(historyReqs, hasLength(2));
    final firstEps = (((historyReqs[0].body as Map)['shows'] as List)
            .first['seasons'] as List)
        .first['episodes'] as List;
    final secondEps = (((historyReqs[1].body as Map)['shows'] as List)
            .first['seasons'] as List)
        .first['episodes'] as List;
    expect(firstEps, hasLength(500));
    expect(secondEps, hasLength(2));
  });

  test('updateListItem throws when show has no trackable episodes', () async {
    final http = _FakeHttp((method, url, query, body) {
      if (url.endsWith('/shows/101/seasons')) {
        return _jsonResponse([
          {
            'number': 0,
            'episodes': [
              {'number': 1},
            ],
          },
        ]);
      }
      throw StateError('Unexpected $method $url');
    });

    final tracker = await createTracker(http);
    await expectLater(
      tracker.updateListItem(
        media: UnifiedMedia(id: '101', type: MediaType.ANIME),
        trackingId: '101',
        progress: 5,
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('No trackable episodes'),
        ),
      ),
    );
  });

  test('updateListItem surfaces HTTP status and body snippet on failure', () async {
    final http = _FakeHttp((method, url, query, body) {
      if (url.endsWith('/shows/101/seasons')) {
        return _jsonResponse([
          {
            'number': 1,
            'episodes': [
              {'number': 1},
            ],
          },
        ]);
      }
      if (url.endsWith('/sync/watched/shows')) return _jsonResponse([]);
      if (url.endsWith('/sync/history')) {
        return _jsonResponse({'error': 'bad payload'}, statusCode: 422);
      }
      throw StateError('Unexpected $method $url');
    });

    final tracker = await createTracker(http);
    await expectLater(
      tracker.updateListItem(
        media: UnifiedMedia(id: '101', type: MediaType.ANIME),
        trackingId: '101',
        progress: 1,
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          allOf(contains('422'), contains('bad payload')),
        ),
      ),
    );
  });

  test('updateListItem throws when Trakt returns added 0 with not_found episodes or shows', () async {
    for (final notFound in [
      {
        'episodes': [
          {'number': 1},
        ],
      },
      {
        'shows': [
          {
            'ids': {'trakt': 101},
          },
        ],
      },
    ]) {
      final http = _FakeHttp((method, url, query, body) {
        if (url.endsWith('/shows/101/seasons')) {
          return _jsonResponse([
            {
              'number': 1,
              'episodes': [
                {'number': 1},
              ],
            },
          ]);
        }
        if (url.endsWith('/sync/watched/shows')) return _jsonResponse([]);
        if (url.endsWith('/sync/history')) {
          return _jsonResponse(
            {
              'added': {'episodes': 0},
              'not_found': notFound,
            },
            statusCode: 201,
          );
        }
        throw StateError('Unexpected $method $url');
      });

      final tracker = await createTracker(http);
      await expectLater(
        tracker.updateListItem(
          media: UnifiedMedia(id: '101', type: MediaType.ANIME),
          trackingId: '101',
          progress: 1,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('could not find'),
          ),
        ),
      );
    }
  });
}
