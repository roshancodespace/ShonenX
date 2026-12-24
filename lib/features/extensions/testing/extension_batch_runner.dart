import 'dart:async';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';

enum ProbeStatus {
  running,
  passed,
  empty,
  failed,
  timedOut,
  cancelled,
  skipped,
}

class ProbeEvent {
  final String target;
  final String operation;
  final ProbeStatus status;
  final DateTime timestamp;
  final Duration? elapsed;
  final String? detail;

  ProbeEvent(
    this.target,
    this.operation,
    this.status, {
    this.elapsed,
    this.detail,
  }) : timestamp = DateTime.now();

  @override
  String toString() =>
      '${timestamp.toIso8601String()} [$target] $operation: ${status.name}'
      '${elapsed == null ? '' : ' (${elapsed!.inMilliseconds} ms)'}'
      '${detail == null ? '' : '\n$detail'}';
}

class BatchOptions {
  final List<String> queries;
  final int concurrency;
  final int repetitions;
  final bool extended;
  final bool overlapRounds;
  final Duration timeout;

  BatchOptions({
    required this.queries,
    this.concurrency = 2,
    this.repetitions = 1,
    this.extended = false,
    this.overlapRounds = false,
    this.timeout = const Duration(seconds: 30),
  }) : assert(concurrency >= 1 && concurrency <= 4),
       assert(repetitions >= 1 && repetitions <= 3),
       assert(queries.isNotEmpty);
}

/// One run owns its sessions, cancellation tokens and worker queue.
class ExtensionBatchRunner {
  final BatchOptions options;
  final void Function(ProbeEvent) onEvent;
  final Set<CancellationToken> _tokens = {};
  bool _stopped = false;
  int _nextToken = 0;

  ExtensionBatchRunner({required this.options, required this.onEvent});

  bool get stopped => _stopped;

  Future<void> stop() async {
    _stopped = true;
    await Future.wait(_tokens.toList().map(_cancelToken));
  }

  Future<void> _cancelToken(CancellationToken token) async {
    try {
      await token.cancel();
    } catch (error, stack) {
      onEvent(
        ProbeEvent(
          'Runtime',
          'Cancel',
          ProbeStatus.failed,
          detail: '$error\n$stack',
        ),
      );
    }
  }

  Future<T?> probe<T>(
    String target,
    String operation,
    Future<T> Function(CancellationToken) action, {
    String Function(T)? describe,
    bool Function(T)? empty,
  }) async {
    if (stopped) return null;
    final token = CancellationToken(
      'workbench_${DateTime.now().microsecondsSinceEpoch}_${_nextToken++}',
    );
    _tokens.add(token);
    final watch = Stopwatch()..start();
    onEvent(ProbeEvent(target, operation, ProbeStatus.running));
    var expired = false;
    final timer = Timer(options.timeout, () {
      expired = true;
      onEvent(
        ProbeEvent(
          target,
          operation,
          ProbeStatus.timedOut,
          elapsed: watch.elapsed,
          detail: 'Deadline exceeded; waiting for the runtime to settle.',
        ),
      );
      unawaited(_cancelToken(token));
    });
    try {
      // Do not release the worker slot while an uncancellable host call is pending.
      final value = await action(token);
      if (expired || stopped) return null;
      onEvent(
        ProbeEvent(
          target,
          operation,
          empty?.call(value) == true ? ProbeStatus.empty : ProbeStatus.passed,
          elapsed: watch.elapsed,
          detail: describe?.call(value),
        ),
      );
      return value;
    } catch (error, stack) {
      if (!expired && !stopped) {
        onEvent(
          ProbeEvent(
            target,
            operation,
            ProbeStatus.failed,
            elapsed: watch.elapsed,
            detail: '$error\n$stack',
          ),
        );
      }
      return null;
    } finally {
      timer.cancel();
      _tokens.remove(token);
      if (stopped && !expired) {
        onEvent(
          ProbeEvent(
            target,
            operation,
            ProbeStatus.cancelled,
            elapsed: watch.elapsed,
          ),
        );
      }
    }
  }

  Future<void> runSources(
    List<ExtensionSource> sources,
    ExtensionSession Function(ExtensionSource) openSession, {
    void Function(ExtensionSource)? onSourceCompleted,
  }) async {
    final jobs = <(ExtensionSource, List<int>)>[
      for (final source in sources)
        if (options.overlapRounds)
          for (var round = 1; round <= options.repetitions; round++)
            (source, [round])
        else
          (source, List.generate(options.repetitions, (i) => i + 1)),
    ];
    final remaining = <String, int>{};
    for (final (source, _) in jobs) {
      remaining.update(
        source.uniqueKey,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    var next = 0;
    Future<void> worker() async {
      while (!stopped && next < jobs.length) {
        final (source, rounds) = jobs[next++];
        await _runSource(source, rounds, openSession);
        final count = remaining.update(source.uniqueKey, (count) => count - 1);
        if (count == 0 && !stopped) onSourceCompleted?.call(source);
      }
    }

    await Future.wait(List.generate(options.concurrency, (_) => worker()));
    for (final (source, rounds) in jobs.skip(next)) {
      onEvent(
        ProbeEvent(
          '${source.name} · ${source.lang} · ${source.uniqueKey}',
          'Rounds ${rounds.join(', ')}',
          ProbeStatus.skipped,
          detail: 'Run stopped before this source started.',
        ),
      );
    }
  }

  Future<void> _runSource(
    ExtensionSource source,
    List<int> rounds,
    ExtensionSession Function(ExtensionSource) openSession,
  ) async {
    final target = '${source.name} · ${source.lang} · ${source.uniqueKey}';
    for (final round in rounds) {
      if (stopped) break;
      final prefix = 'Run $round';
      final session = await probe(
        target,
        '$prefix / Open session',
        (_) async => openSession(source),
      );
      if (session == null) continue;
      try {
        for (final query in options.queries) {
          if (stopped) break;
          final step = '$prefix / Search "$query"';
          final page = await probe(
            target,
            step,
            (token) => session.search(query, 1, cancellationToken: token),
            empty: (page) => page.items.isEmpty,
            describe: (page) =>
                '${page.items.length} results; next=${page.hasNextPage}',
          );
          if (page != null && page.items.isNotEmpty) {
            final item = page.items.first;
            final detail = await probe(
              target,
              '$step / Details',
              (token) => session.getDetail(item, cancellationToken: token),
              empty: (detail) => detail.episodes.isEmpty,
              describe: (detail) =>
                  '${detail.episodes.length} episodes/chapters',
            );
            if (detail != null && detail.episodes.isNotEmpty) {
              final episode = detail.episodes.first;
              switch (source.mediaType) {
                case MediaType.anime:
                case MediaType.video:
                  await probe(
                    target,
                    '$step / Video list',
                    (token) =>
                        session.getVideoList(episode, cancellationToken: token),
                    empty: (videos) =>
                        videos.isEmpty ||
                        videos.every((v) => v.url.trim().isEmpty),
                    describe: (videos) => '${videos.length} streams',
                  );
                case MediaType.manga:
                  await probe(
                    target,
                    '$step / Page list',
                    (token) =>
                        session.getPageList(episode, cancellationToken: token),
                    empty: (pages) =>
                        pages.isEmpty ||
                        pages.every((p) => p.effectiveUrl.trim().isEmpty),
                    describe: (pages) => '${pages.length} pages',
                  );
                case MediaType.novel:
                  await probe(
                    target,
                    '$step / Chapter text',
                    (token) => session.getChapterText(
                      episode,
                      cancellationToken: token,
                    ),
                    empty: (text) => text.trim().isEmpty,
                    describe: (text) => '${text.length} characters',
                  );
              }
            } else if (!stopped) {
              onEvent(
                ProbeEvent(
                  target,
                  '$step / Content',
                  ProbeStatus.skipped,
                  detail: 'No episode or chapter available.',
                ),
              );
            }
          } else if (!stopped) {
            onEvent(
              ProbeEvent(
                target,
                '$step / Details and content',
                ProbeStatus.skipped,
                detail: 'No search result available.',
              ),
            );
          }
          if (options.extended && page?.hasNextPage == true) {
            await probe(
              target,
              '$step / Page 2',
              (token) => session.search(query, 2, cancellationToken: token),
              empty: (page) => page.items.isEmpty,
              describe: (page) => '${page.items.length} results',
            );
          }
        }
        if (options.extended) {
          if (source.supportsPopular) {
            await probe(
              target,
              '$prefix / Popular',
              (token) => session.getPopular(1, cancellationToken: token),
              empty: (page) => page.items.isEmpty,
              describe: (page) => '${page.items.length} items',
            );
          }
          if (source.supportsLatest) {
            await probe(
              target,
              '$prefix / Latest',
              (token) => session.getLatest(1, cancellationToken: token),
              empty: (page) => page.items.isEmpty,
              describe: (page) => '${page.items.length} items',
            );
          }
          await probe(
            target,
            '$prefix / Filters',
            (_) => session.getFilterList(),
            describe: (filters) => '${filters.length} filters',
          );
          await probe(
            target,
            '$prefix / Preferences',
            (_) => session.getPreferences(),
            describe: (prefs) => '${prefs.length} preferences',
          );
        }
      } finally {
        try {
          await session.dispose();
          onEvent(
            ProbeEvent(target, '$prefix / Dispose session', ProbeStatus.passed),
          );
        } catch (error, stack) {
          onEvent(
            ProbeEvent(
              target,
              '$prefix / Dispose session',
              ProbeStatus.failed,
              detail: '$error\n$stack',
            ),
          );
        }
      }
    }
  }
}
