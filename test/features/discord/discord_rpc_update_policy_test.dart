import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/presentation/widgets/discord_rpc_prompt_dialog.dart';
import 'package:shonenx/features/discord/providers/discord_provider.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/discord/services/discord_rpc_service.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class _FakeDiscordRpcService extends DiscordRpcService {
  final List<String> calls = [];
  Completer<void>? connectCompleter;
  bool connected = true;

  @override
  bool get isConnected => connected;

  @override
  void setMode(mode) {}

  @override
  void resetPresenceState() {}

  @override
  Future<void> connect([String? token, bool force = false]) async {
    if (connectCompleter != null) {
      await connectCompleter!.future;
    }
  }

  @override
  Future<void> disconnect() async {
    connected = false;
  }

  @override
  Future<void> clearPresence() async {
    calls.add('clear');
  }

  @override
  Future<void> updateBrowsingPresence({
    String? activity,
    String? details,
  }) async {
    calls.add('browsing');
  }

  @override
  Future<void> updateMediaPresence({
    required UnifiedMedia media,
    bool showMediaImage = true,
    bool showButtons = true,
  }) async {
    calls.add('media:${media.id}');
  }

  @override
  Future<void> updateAnimePresence({
    required UnifiedMedia anime,
    required int episodeNumber,
    String? episodeTitle,
    int? positionMs,
    int? durationMs,
    int? timeStampMs,
    int? totalEpisodes,
    bool isPlaying = true,
    bool showEpisodeNumber = true,
    bool showProgress = true,
    bool showMediaImage = true,
    bool showButtons = true,
  }) async {
    calls.add('anime:${anime.id}:$episodeNumber');
  }

  @override
  Future<void> updateMangaPresence({
    required UnifiedMedia manga,
    int? chapterNumber,
    String? chapterTitle,
    int? currentPage,
    int? totalPages,
    int? totalChapters,
    bool showEpisodeNumber = true,
    bool showProgress = true,
    bool showMediaImage = true,
    bool showButtons = true,
  }) async {
    calls.add('manga:${manga.id}:$chapterNumber');
  }
}

class _FakeDiscordNotifier extends DiscordNotifier {
  @override
  DiscordState build() => const DiscordState();
}

UnifiedMedia _media({
  required String id,
  MediaType type = MediaType.ANIME,
  bool? isAdult,
  String title = 'Test Title',
}) {
  return UnifiedMedia(
    id: id,
    type: type,
    title: MediaTitle(english: title),
    isAdult: isAdult,
  );
}

Future<ProviderContainer> _makeContainer({
  required DiscordRpcUpdatePolicy policy,
  required _FakeDiscordRpcService service,
  required DiscordRpcPromptHandler promptHandler,
}) async {
  SharedPreferences.setMockInitialValues({
    'discord_rpc_enabled': true,
    'discord_rpc_custom_settings': jsonEncode(
      DiscordRpcCustomSettings(updatePolicy: policy).toJson(),
    ),
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      discordProvider.overrideWith(_FakeDiscordNotifier.new),
      discordRpcServiceFactoryProvider.overrideWithValue((_) => service),
      discordRpcPromptHandlerProvider.overrideWithValue(promptHandler),
    ],
  );
  // Keep autoDispose provider alive for the test.
  final sub = container.listen(discordRpcProvider, (_, _) {});
  addTearDown(() {
    sub.close();
    container.dispose();
  });
  // Let initial _initConnection finish.
  await Future<void>.delayed(Duration.zero);
  service.calls.clear();
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DiscordRpcNotifier update policies', () {
    test('alwaysUpdate broadcasts without prompting', () async {
      final service = _FakeDiscordRpcService();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.alwaysUpdate,
        service: service,
        promptHandler: (_) async {
          prompts++;
          return DiscordRpcPromptDecision.allow;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final adult = _media(id: '1', isAdult: true);
      await notifier.updateMediaPresence(adult);
      await notifier.updateAnimePresence(anime: adult, episodeNumber: 1);

      expect(prompts, 0);
      expect(service.calls, ['media:1', 'anime:1:1']);
    });

    test('ignoreAdult blocks 18+ without prompting and reverts stale broadcast',
        () async {
      final service = _FakeDiscordRpcService();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.ignoreAdult,
        service: service,
        promptHandler: (_) async {
          prompts++;
          return DiscordRpcPromptDecision.allow;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final safe = _media(id: '10', isAdult: false);
      final unknown = _media(id: '20');
      final resolvedAdult = _media(id: '20', isAdult: true);

      await notifier.updateMediaPresence(safe);
      await notifier.updateMediaPresence(unknown);
      await notifier.updateMediaPresence(resolvedAdult);
      // Stale object with null isAdult should still be blocked after adult was seen.
      await notifier.updateAnimePresence(anime: unknown, episodeNumber: 2);

      expect(prompts, 0);
      expect(service.calls, ['media:10', 'media:20', 'browsing']);
    });

    test('askAdultOnly prompts only for 18+ and caches allow per session',
        () async {
      final service = _FakeDiscordRpcService();
      final requested = <DiscordRpcPromptRequest>[];
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAdultOnly,
        service: service,
        promptHandler: (req) async {
          requested.add(req);
          return DiscordRpcPromptDecision.allow;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final safe = _media(id: '1', isAdult: false);
      final adult = _media(id: '2', isAdult: true);

      await notifier.updateMediaPresence(safe);
      await notifier.updateMediaPresence(adult);
      await notifier.updateAnimePresence(anime: adult, episodeNumber: 3);

      expect(requested.length, 1);
      expect(requested.single.isAdult, isTrue);
      expect(requested.single.media.id, '2');
      expect(service.calls, ['media:1', 'media:2', 'anime:2:3']);
    });

    test('askAdultOnly deny blocks broadcast and reverts previously shown media',
        () async {
      final service = _FakeDiscordRpcService();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAdultOnly,
        service: service,
        promptHandler: (_) async {
          prompts++;
          return DiscordRpcPromptDecision.deny;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final unknown = _media(id: '42');
      final resolvedAdult = _media(id: '42', isAdult: true);

      await notifier.updateMediaPresence(unknown);
      await notifier.updateMediaPresence(resolvedAdult);
      // Subsequent player update and stale object exit should stay blocked with no re-prompt.
      await notifier.updateAnimePresence(anime: resolvedAdult, episodeNumber: 1);
      await notifier.updateMediaPresence(unknown);

      expect(prompts, 1);
      expect(service.calls, ['media:42', 'browsing']);
    });

    test('askAlways prompts for non-adult media across details, player, and reader',
        () async {
      final service = _FakeDiscordRpcService();
      final requested = <DiscordRpcPromptRequest>[];
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAlways,
        service: service,
        promptHandler: (req) async {
          requested.add(req);
          return req.media.id == 'ok'
              ? DiscordRpcPromptDecision.allow
              : DiscordRpcPromptDecision.deny;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final allowedAnime = _media(id: 'ok', isAdult: false);
      final deniedManga = _media(
        id: 'no',
        type: MediaType.MANGA,
        isAdult: false,
      );

      await notifier.updateMediaPresence(allowedAnime);
      await notifier.updateAnimePresence(anime: allowedAnime, episodeNumber: 4);
      await notifier.updateMangaPresence(manga: deniedManga, chapterNumber: 9);
      await notifier.updateMediaPresence(deniedManga);

      expect(requested.map((r) => r.media.id).toList(), ['ok', 'no']);
      expect(requested.first.activityLabel, 'Viewing Anime Details');
      expect(requested.last.activityLabel, 'Reading Chapter 9');
      expect(service.calls, ['media:ok', 'anime:ok:4']);
    });

    test('askAlways deduplicates concurrent prompts for the same media',
        () async {
      final service = _FakeDiscordRpcService();
      final gate = Completer<DiscordRpcPromptDecision>();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAlways,
        service: service,
        promptHandler: (_) {
          prompts++;
          return gate.future;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final media = _media(id: 'dup', isAdult: false);

      final f1 = notifier.updateMediaPresence(media);
      final f2 = notifier.updateMediaPresence(media);
      await Future<void>.delayed(Duration.zero);
      expect(prompts, 1);

      gate.complete(DiscordRpcPromptDecision.allow);
      await Future.wait([f1, f2]);

      expect(prompts, 1);
      expect(service.calls, ['media:dup', 'media:dup']);
    });

    test('unavailable prompt fails closed without caching denial', () async {
      final service = _FakeDiscordRpcService();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAlways,
        service: service,
        promptHandler: (_) async {
          prompts++;
          return prompts == 1
              ? DiscordRpcPromptDecision.unavailable
              : DiscordRpcPromptDecision.allow;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final media = _media(id: 'retry', isAdult: false);

      await notifier.updateMediaPresence(media);
      expect(service.calls, isEmpty);

      await notifier.updateMediaPresence(media);
      expect(prompts, 2);
      expect(service.calls, ['media:retry']);
    });

    test('changing policy resets cached decisions and invalidates in-flight prompt',
        () async {
      final service = _FakeDiscordRpcService();
      final gate = Completer<DiscordRpcPromptDecision>();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAlways,
        service: service,
        promptHandler: (_) {
          prompts++;
          return prompts == 1
              ? gate.future
              : Future.value(DiscordRpcPromptDecision.allow);
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      final media = _media(id: 'epoch', isAdult: false);

      final inflight = notifier.updateMediaPresence(media);
      await Future<void>.delayed(Duration.zero);
      expect(prompts, 1);

      await notifier.updateCustomSettings(
        const DiscordRpcCustomSettings(
          updatePolicy: DiscordRpcUpdatePolicy.askAdultOnly,
        ),
      );
      gate.complete(DiscordRpcPromptDecision.allow);
      await inflight;

      expect(service.calls.where((c) => c == 'media:epoch'), isEmpty);

      // Switching back to askAlways prompts fresh again.
      await notifier.updateCustomSettings(
        const DiscordRpcCustomSettings(
          updatePolicy: DiscordRpcUpdatePolicy.askAlways,
        ),
      );
      await notifier.updateMediaPresence(media);
      expect(prompts, 2);
      expect(service.calls.last, 'media:epoch');
    });

    test('does not prompt when feature toggle is disabled', () async {
      final service = _FakeDiscordRpcService();
      var prompts = 0;
      final container = await _makeContainer(
        policy: DiscordRpcUpdatePolicy.askAlways,
        service: service,
        promptHandler: (_) async {
          prompts++;
          return DiscordRpcPromptDecision.allow;
        },
      );

      final notifier = container.read(discordRpcProvider.notifier);
      await notifier.updateCustomSettings(
        const DiscordRpcCustomSettings(
          updatePolicy: DiscordRpcUpdatePolicy.askAlways,
          enableDetailsPresence: false,
        ),
      );
      service.calls.clear();

      await notifier.updateMediaPresence(_media(id: 'off', isAdult: false));
      expect(prompts, 0);
      expect(service.calls, isEmpty);
    });
  });

  group('showDiscordRpcPromptDialog', () {
    testWidgets('returns true on Share and false on Don\'t Share',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      bool? lastResult;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async {
                      lastResult = await showDiscordRpcPromptDialog(
                        context,
                        DiscordRpcPromptRequest(
                          media: _media(
                            id: '99',
                            title: 'Sample Adult Show',
                            isAdult: true,
                          ),
                          activityLabel: 'Watching Episode 1',
                          isAdult: true,
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Share 18+ Content?'), findsOneWidget);
      expect(find.text('18+ Adult'), findsOneWidget);
      expect(find.text('Sample Adult Show'), findsOneWidget);

      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Don't Share"));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);
    });
  });
}
