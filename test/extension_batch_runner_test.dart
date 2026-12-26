import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/extensions/testing/extension_batch_runner.dart';
import 'package:shonenx/features/extensions/testing/extension_batch_installation.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';

class _Session extends ExtensionSession {
  @override
  final ExtensionSource source;
  final Future<MediaPage> Function(CancellationToken?) searchAction;
  final List<String> calls;

  _Session(this.source, this.searchAction, this.calls);

  @override
  Future<MediaPage> search(
    String query,
    int page, {
    List<dynamic> filters = const [],
    CancellationToken? cancellationToken,
  }) {
    calls.add('search');
    return searchAction(cancellationToken);
  }

  @override
  Future<MediaDetail> getDetail(
    MediaItem item, {
    CancellationToken? cancellationToken,
  }) async {
    calls.add('detail');
    return MediaDetail(
      item: item,
      episodes: const [MediaEpisode(url: 'episode', name: 'Episode')],
    );
  }

  @override
  Future<List<VideoStream>> getVideoList(
    MediaEpisode episode, {
    CancellationToken? cancellationToken,
  }) async {
    calls.add('video');
    return const [
      VideoStream(url: 'https://example.test/stream', quality: 'HD'),
    ];
  }

  @override
  Future<List<PageImage>> getPageList(
    MediaEpisode episode, {
    CancellationToken? cancellationToken,
  }) async {
    calls.add('pages');
    return const [PageImage(index: 0, url: 'https://example.test/page')];
  }

  @override
  Future<String> getChapterText(
    MediaEpisode episode, {
    CancellationToken? cancellationToken,
  }) async {
    calls.add('text');
    return 'Chapter';
  }

  @override
  Future<MediaPage> getPopular(
    int page, {
    CancellationToken? cancellationToken,
  }) async => _page;
  @override
  Future<MediaPage> getLatest(
    int page, {
    CancellationToken? cancellationToken,
  }) async => _page;
  @override
  Future<void> dispose() async {
    calls.add('dispose');
  }
}

const _page = MediaPage(
  items: [MediaItem(url: 'item', title: 'Item')],
);
ExtensionSource _source(String id, MediaType type) =>
    ExtensionSource(id: id, engineId: 'test', name: id, mediaType: type);

void main() {
  test('batch prefers one English or universal Aniyomi/Mihon variant', () {
    ExtensionSource apk(
      String id,
      String lang,
      String package, {
      String engine = 'aniyomi',
      MediaType type = MediaType.manga,
    }) => ExtensionSource(
      id: id,
      engineId: engine,
      name: id,
      lang: lang,
      mediaType: type,
      metadata: {'pkgName': package},
    );
    final sources = [
      apk('fr', 'fr', 'multi.package'),
      apk('all', 'all', 'multi.package'),
      apk('en', 'en', 'multi.package'),
      apk('en-us', 'en-US', 'multi.package'),
      apk('universal', 'all', 'universal.package'),
      apk('ja', 'ja', 'japanese.package'),
      apk('mihon-fr', 'fr', 'mihon.package', engine: 'mihon'),
      apk('mihon-en', 'en', 'mihon.package', engine: 'mihon'),
      apk('anime', 'en', 'multi.package', type: MediaType.anime),
    ];
    expect(selectBatchSources(sources).map((s) => s.id), [
      'en',
      'universal',
      'mihon-en',
      'anime',
    ]);
    expect(selectBatchSources(sources, allLanguages: true), sources);
  });

  test('batch preserves distinct providers in a non-APK package', () {
    const first = ExtensionSource(
      id: 'one',
      engineId: 'cloudstream',
      name: 'One',
      mediaType: MediaType.video,
      metadata: {'jarName': 'shared'},
    );
    final second = first.copyWith(id: 'two', name: 'Two');
    expect(selectBatchSources([first, second, first]), [first, second]);
  });

  test(
    'cleanup excludes existing packages and unrelated installs, including language variants',
    () async {
      ExtensionSource apk(String id, String package) => ExtensionSource(
        id: id,
        engineId: 'aniyomi',
        name: id,
        mediaType: MediaType.manga,
        metadata: {'pkgName': package},
      );
      final old = apk('old-en', 'old.package');
      final oldVariant = apk('old-fr', 'old.package');
      final fresh = apk('new-en', 'new.package');
      final freshVariant = apk('new-fr', 'new.package');
      final unrelated = apk('unrelated', 'unrelated.package');
      final ledger = TestInstalls();
      ledger.capture(
        before: [old],
        attempted: [oldVariant, fresh],
        after: [old, oldVariant, fresh, freshVariant, unrelated],
      );
      expect(ledger.temporary, hasLength(1));
      expect(ledger.temporary.single.id, fresh.id);
      expect(ledger.unchanged(freshVariant, fresh), isTrue);
      expect(ledger.unchanged(fresh.copyWith(version: '2'), fresh), false);
      expect(ledger.unchanged(old, fresh), false);
    },
  );

  test('Kotatsu parser selections do not share an uninstall unit', () async {
    final a = const ExtensionSource(
      id: 'a',
      engineId: 'kotatsu',
      name: 'A',
      mediaType: MediaType.manga,
      metadata: {'jarName': 'plugin'},
    );
    final b = a.copyWith(id: 'b');
    expect(sameBatchInstallUnit(a, b), false);
  });

  test('overlapping rounds share the global worker limit', () async {
    var active = 0;
    var peak = 0;
    final gate = Completer<void>();
    final twoStarted = Completer<void>();
    final runner = ExtensionBatchRunner(
      options: BatchOptions(
        queries: ['query'],
        concurrency: 2,
        repetitions: 3,
        overlapRounds: true,
      ),
      onEvent: (_) {},
    );
    final run = runner.runSources(
      [_source('same', MediaType.video)],
      (source) => _Session(source, (_) async {
        active++;
        if (active > peak) peak = active;
        if (active == 2 && !twoStarted.isCompleted) twoStarted.complete();
        await gate.future;
        active--;
        return _page;
      }, []),
    );
    await twoStarted.future;
    expect(peak, 2);
    gate.complete();
    await run;
    expect(peak, 2);
  });

  test(
    'routes media types through their matching content operation and disposes each round',
    () async {
      final calls = <String>[];
      final events = <TestEvent>[];
      final runner = ExtensionBatchRunner(
        options: BatchOptions(
          queries: ['query'],
          concurrency: 2,
          repetitions: 2,
        ),
        onEvent: events.add,
      );
      await runner.runSources([
        _source('anime', MediaType.anime),
        _source('manga', MediaType.manga),
        _source('novel', MediaType.novel),
      ], (source) => _Session(source, (_) async => _page, calls));
      for (final method in ['video', 'pages', 'text']) {
        expect(calls.where((c) => c == method), hasLength(2));
      }
      expect(calls.where((c) => c == 'dispose'), hasLength(6));
      expect(events.where((e) => e.status == TestStatus.failed), isEmpty);
    },
  );

  test(
    'empty search is not a runtime failure and downstream content is skipped',
    () async {
      final calls = <String>[];
      final events = <TestEvent>[];
      final runner = ExtensionBatchRunner(
        options: BatchOptions(queries: ['missing']),
        onEvent: events.add,
      );
      await runner.runSources(
        [_source('empty', MediaType.video)],
        (source) =>
            _Session(source, (_) async => const MediaPage(items: []), calls),
      );
      expect(events.any((e) => e.status == TestStatus.empty), isTrue);
      expect(events.any((e) => e.status == TestStatus.skipped), isTrue);
      expect(calls, ['search', 'dispose']);
    },
  );

  test(
    'timeout cancels the token and retains the worker slot until the host settles',
    () async {
      final events = <TestEvent>[];
      final first = Completer<MediaPage>();
      final cancelled = Completer<void>();
      final calls = <String>[];
      final runner = ExtensionBatchRunner(
        options: BatchOptions(
          queries: ['query'],
          concurrency: 1,
          timeout: const Duration(milliseconds: 30),
        ),
        onEvent: events.add,
      );
      final run = runner.runSources(
        [_source('slow', MediaType.video), _source('next', MediaType.video)],
        (source) => _Session(source, (token) {
          if (source.id == 'next') return Future.value(_page);
          token!.onCancel(() => cancelled.complete());
          return first.future;
        }, calls),
      );
      await cancelled.future;
      expect(calls, ['search']);
      await runner.stop();
      first.complete(_page);
      await run;
      expect(calls, ['search', 'dispose']);
      expect(events.any((e) => e.status == TestStatus.timedOut), isTrue);
      expect(events.any((e) => e.status == TestStatus.skipped), isTrue);
    },
  );

  test('concurrent source failures do not abort other sources', () async {
    final calls = <String>[];
    final events = <TestEvent>[];
    final runner = ExtensionBatchRunner(
      options: BatchOptions(queries: ['query'], concurrency: 2),
      onEvent: events.add,
    );
    await runner.runSources(
      [_source('broken', MediaType.video), _source('healthy', MediaType.video)],
      (source) => _Session(source, (_) async {
        if (source.id == 'broken') throw StateError('broken extension');
        return _page;
      }, calls),
    );
    expect(calls.where((c) => c == 'video'), hasLength(1));
    expect(
      events.any(
        (e) =>
            e.status == TestStatus.failed &&
            e.detail!.contains('broken extension'),
      ),
      isTrue,
    );
    expect(calls.where((c) => c == 'dispose'), hasLength(2));
  });
}
