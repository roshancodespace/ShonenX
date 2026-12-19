import 'package:shonenx/features/settings/presentation/settings_routes.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/presentation/profile/profile_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/app_init.dart';
import 'package:shonenx/core/router/complex_extra_codec.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/presentation/details_screen.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_media_type_gate.dart';
import 'package:shonenx/features/onboarding/onboarding_screen.dart';
import 'package:shonenx/features/discovery/presentation/home_screen.dart';
import 'package:shonenx/features/splash/presentation/splash_screen.dart';
import 'package:shonenx/features/calendar/presentation/calendar_screen.dart';
import 'package:shonenx/features/discovery/presentation/discover_screen.dart';
import 'package:shonenx/features/downloads/presentation/downloads_screen.dart';
import 'package:shonenx/features/history/presentation/continue_history_screen.dart';
import 'package:shonenx/features/library/presentation/library_screen.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/presentation/player_screen.dart';
import 'package:shonenx/features/player/presentation/widgets/android_mpv_player_gate.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/reader/presentation/reader_screen.dart';
import 'package:shonenx/shared/models/unified_media.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _libraryNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'library');
final _searchNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'search');
final _downloadsNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'downloads',
);

final startupUriProvider = Provider.autoDispose<Uri?>((ref) => null);

final routerProvider = Provider.autoDispose<GoRouter>((ref) {
  final startupUri = ref.watch(startupUriProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: startupUri?.toString() ?? '/splash',
    debugLogDiagnostics: kDebugMode,
    extraCodec: const ComplexExtraCodec(),
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri.toString()}')),
    ),
    redirect: (context, state) {
      final uri = state.uri;
      final scheme = uri.scheme.toLowerCase();
      final host = uri.host.toLowerCase();

      if (((scheme == 'aniyomi' ||
                  scheme == 'tachiyomi' ||
                  scheme == 'mihon' ||
                  scheme == 'mangayomi' ||
                  scheme.contains('cloudstream') ||
                  scheme == 'kotatsu' ||
                  scheme == 'sora' ||
                  scheme == 'shonenx') &&
              (host == 'add-repo' ||
                  host == 'add-repository' ||
                  host == 'extension-store' ||
                  scheme == 'cloudstreamrepo' ||
                  uri.queryParameters.containsKey('url'))) ||
          uri.path.contains('add-repo')) {
        String? url = uri.queryParameters['url'];
        String? managerId;
        String? type;

        if (scheme == 'aniyomi') {
          managerId = 'aniyomi';
          type = 'anime';
        } else if (scheme == 'tachiyomi' || scheme == 'mihon') {
          managerId = 'aniyomi';
          type = 'manga';
        } else if (scheme == 'mangayomi') {
          managerId = 'mangayomi';
        } else if (scheme.contains('cloudstream')) {
          managerId = 'cloudstream';
          if (url == null &&
              host.isNotEmpty &&
              host != 'add-repo' &&
              host != 'add-repository') {
            url = uri.toString().replaceFirst(
              RegExp(
                r'^cloudstreamrepo://|^cloudstream://',
                caseSensitive: false,
              ),
              '',
            );
            if (!url.startsWith('http://') && !url.startsWith('https://')) {
              url = 'https://$url';
            }
          }
        } else if (scheme == 'kotatsu') {
          managerId = 'kotatsu';
          type = 'manga';
        } else if (scheme == 'sora') {
          managerId = 'sora';
          type = 'novel';
        } else if (scheme == 'shonenx' && host == 'add-repo') {
          managerId = uri.queryParameters['manager'] ?? 'aniyomi';
          type = uri.queryParameters['type'];
        }

        final targetUri = Uri(
          path: '/settings/extensions',
          queryParameters: {
            if (url != null && url.isNotEmpty && url != '()') 'autoAddUrl': url,
            if (managerId != null) 'autoAddManager': managerId,
            if (type != null) 'autoAddType': type,
          },
        );
        final target = targetUri.toString();

        if (!AppInit.isBridgeInitialized) {
          AppInit.pendingDeepLink = target;
          return '/splash';
        }
        AppInit.pendingDeepLink = target;
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(path: '/home', builder: (context, state) => HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _searchNavigatorKey,
            routes: [
              GoRoute(
                path: '/discover',
                builder: (context, state) =>
                    _buildDiscoverScreen(context, state),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _libraryNavigatorKey,
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _downloadsNavigatorKey,
            routes: [
              GoRoute(
                path: '/downloads',
                builder: (context, state) => const DownloadsScreen(),
              ),
            ],
          ),
        ],
      ),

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
      GoRoute(path: '/filtered_discover', builder: _buildDiscoverScreen),
      GoRoute(
        path: '/details/:mediaType',
        builder: (context, state) {
          final mediaType = MediaType.values.firstWhere(
            (e) => e.id == state.pathParameters['mediaType'],
          );
          final tag = state.uri.queryParameters['tag'];

          UnifiedMedia media;
          int initialTabIndex = 0;
          Object? autoPlayMode;

          if (state.extra is Map) {
            final map = state.extra as Map;
            media = map['media'] as UnifiedMedia;
            initialTabIndex = (map['initialTabIndex'] as int?) ?? 0;
            autoPlayMode = map['autoPlayMode'];
          } else {
            media = state.extra as UnifiedMedia;
          }

          Widget details(
            UnifiedMedia resolvedMedia, [
            VoidCallback? onChangeMediaType,
          ]) => DetailsScreen(
            media: resolvedMedia,
            mediaType: media.needsTypeSelection
                ? resolvedMedia.type
                : mediaType,
            tag: tag ?? 'details',
            initialTabIndex: initialTabIndex,
            autoPlayMode: autoPlayMode,
            onChangeMediaType: onChangeMediaType,
          );
          if (media.needsTypeSelection) {
            return SourceMediaTypeGate(
              key: ValueKey((media.sourceId, media.providerId ?? media.id)),
              media: media,
              builder: details,
            );
          }
          return details(media);
        },
      ),
      GoRoute(
        path: '/player',
        builder: (context, state) {
          final mode = state.extra as PlayerMode;
          return AndroidMpvPlayerGate(child: PlayerScreen(mode: mode));
        },
      ),
      GoRoute(
        path: '/reader',
        builder: (context, state) {
          final mode = state.extra as ReaderMode;
          final key = switch (mode) {
            ReaderModeOnline() => ValueKey(mode.episode.id),
            ReaderModeOffline() => ValueKey(mode.filePath),
          };
          return ReaderScreen(key: key, mode: mode);
        },
      ),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => const CalendarScreen(),
      ),
      settingsRoute(),
      GoRoute(
        path: '/category/:name',
        builder: (context, state) {
          final rawName = state.pathParameters['name'] ?? '';
          final category = Uri.decodeComponent(rawName);
          final type = MediaType.values.firstWhere(
            (e) => e.id == state.uri.queryParameters['type'],
            orElse: () => MediaType.ANIME,
          );

          return DiscoverScreen(type: type, category: category);
        },
      ),
      GoRoute(
        path: '/continue/:mediaType',
        builder: (context, state) {
          final mediaType = MediaType.values.firstWhere(
            (e) => e.id == state.pathParameters['mediaType'],
            orElse: () => MediaType.ANIME,
          );
          return ContinueHistoryScreen(initialType: mediaType);
        },
        routes: [
          GoRoute(
            path: 'item',
            builder: (context, state) {
              final mediaType = MediaType.values.firstWhere(
                (e) => e.id == state.pathParameters['mediaType'],
                orElse: () => MediaType.ANIME,
              );
              final mediaId = state.uri.queryParameters['mediaId'] ?? '';
              return ContinueHistoryItemsScreen(
                type: mediaType,
                mediaId: mediaId,
              );
            },
          ),
        ],
      ),
    ],
  );
});

Widget _buildDiscoverScreen(BuildContext context, GoRouterState state) {
  final query = state.uri.queryParameters['query'];
  final source = state.uri.queryParameters['source'];
  final type = MediaType.values.firstWhere(
    (e) => e.id == state.uri.queryParameters['type'],
    orElse: () => MediaType.ANIME,
  );
  final genres =
      state.uri.queryParametersAll['genres']
          ?.expand((e) => e.split(','))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList() ??
      [];
  final tags =
      state.uri.queryParametersAll['tags']
          ?.expand((e) => e.split(','))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList() ??
      [];
  final category = state.uri.queryParameters['category'];
  final sortParam = SearchSort.tryFromId(state.uri.queryParameters['sort']);
  final statusParam = SearchStatusFilter.tryFromId(
    state.uri.queryParameters['status'],
  );
  final formatParam = SearchFormatFilter.tryFromId(
    state.uri.queryParameters['format'],
  );

  final initialFilters = <String, List<String>>{
    if (genres.isNotEmpty) 'genre': genres,
    if (tags.isNotEmpty) 'tag': tags,
    if (sortParam != SearchSort.popularity) 'sort': [sortParam.name],
    if (statusParam != SearchStatusFilter.all) 'status': [statusParam.name],
    if (formatParam != SearchFormatFilter.all) 'format': [formatParam.name],
  };

  return DiscoverScreen(
    key: ValueKey(state.uri.toString()),
    initialQuery: query,
    category: category,
    type: type,
    initialFilters: initialFilters,
    source: source,
    customTitle: state.uri.queryParameters['title'],
  );
}
