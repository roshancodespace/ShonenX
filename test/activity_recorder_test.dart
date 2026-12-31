import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/insights/activity_recorder.dart';
import 'package:shonenx/features/insights/activity_session.dart';

const video = ActivityItem(
  mediaKey: 'anime:123',
  mediaType: 'anime',
  title: 'Video',
  itemNumber: 1,
);
const manga = ActivityItem(
  mediaKey: 'manga:123',
  mediaType: 'manga',
  title: 'Manga',
  itemNumber: 1,
);
const novel = ActivityItem(
  mediaKey: 'novel:123',
  mediaType: 'novel',
  title: 'Novel',
  itemNumber: 1,
);

class _Harness {
  DateTime now = DateTime(2026, 12, 28, 12);
  int tick = 0;
  int generation = 0;
  bool enabled = true;
  final rows = <String, ActivitySession>{};
  late final recorder = ActivityRecorder(
    save: (row, _) => rows[row.key] = row,
    generation: () => generation,
    canRecord: () => enabled,
    now: () => now,
    elapsedMs: () => tick,
  );

  void advance(int ms) {
    tick += ms;
    now = now.add(Duration(milliseconds: ms));
  }

  void position(int ms, {double speed = 1}) =>
      recorder.video(positionMs: ms, playing: true, speed: speed);

  void read(int page, int total, {bool manga = true}) => recorder.reading(
    visible: [page],
    total: total,
    manga: manga,
    atEnd: page == total - 1,
  );

  int get duration =>
      rows.values.fold(0, (total, row) => total + row.activeDurationMs);
}

void main() {
  test('paused playback and seeks do not increase duration', () {
    final h = _Harness();
    h.recorder.select(video);
    h.position(0);
    h.advance(1000);
    h.position(2000, speed: 2);
    h.recorder.pause();
    h.advance(10000);
    h.position(2000);
    h.recorder.seek();
    h.advance(1000);
    h.position(59000);
    h.advance(1000);
    h.position(60000);
    h.recorder.videoEnded(60000, 60000);
    expect(h.duration, 2000);
    expect(
      h.rows.values.fold<int>(0, (sum, row) => sum + row.contentConsumedMs),
      3000,
    );
    expect(h.rows.values.any((row) => row.completed), isFalse);
  });

  test('checkpoints replace the same row and split local midnight', () {
    final h = _Harness()..now = DateTime(2026, 12, 28, 23, 59, 59);
    h.recorder.select(video);
    h.position(0);
    h.advance(2000);
    h.position(2000);
    h.recorder.flush();
    expect(h.rows.length, 2);
    expect(h.rows.values.map((row) => row.localDay), [
      '2026-12-28',
      '2026-12-29',
    ]);
    expect(h.rows.values.map((row) => row.activeDurationMs), [1000, 1000]);
    h.advance(1000);
    h.position(3000);
    h.recorder.flush();
    expect(h.rows.length, 2);
    expect(h.rows.values.map((row) => row.sessionId).toSet().length, 1);
    expect(h.duration, 3000);
  });

  test('natural completion and rewatch are separate sessions', () {
    final h = _Harness();
    for (var i = 0; i < 2; i++) {
      h.recorder.select(video);
      h.position(0);
      h.advance(1000);
      h.position(1000);
      h.recorder.videoEnded(1000, 1000);
    }
    expect(h.rows.values.where((row) => row.completed).length, 2);
    expect(h.rows.values.map((row) => row.sessionId).toSet().length, 2);
  });

  test('reading counts observed pages and requires actual coverage', () {
    final h = _Harness();
    h.recorder.select(manga);
    h.read(2, 3);
    h.advance(1000);
    h.read(2, 3);
    h.recorder.finish();
    expect(h.rows.values.single.pagesRead, 1);
    expect(h.rows.values.single.completed, isFalse);
    h.recorder.select(manga);
    for (var i = 0; i < 3; i++) {
      h.read(i, 3);
      h.advance(1000);
    }
    h.read(2, 3);
    h.recorder.finish();
    expect(h.rows.values.last.pagesRead, 3);
    expect(h.rows.values.last.completed, isTrue);

    h.recorder.select(novel);
    h.read(0, 1, manga: false);
    h.advance(1000);
    h.read(0, 1, manga: false);
    h.recorder.finish();
    expect(h.rows.values.last.pagesRead, 0);
    expect(h.rows.values.last.completed, isTrue);
  });

  test('disabled recorder cannot create a session', () {
    final h = _Harness()..enabled = false;
    h.recorder.select(video);
    h.position(0);
    h.advance(1000);
    h.position(1000);
    h.recorder.videoEnded(1000, 1000);
    h.recorder.finish();
    expect(h.rows, isEmpty);
  });

  test('debug state reflects activity, checkpoints and privacy', () {
    final h = _Harness();
    expect(h.recorder.debugState, isNull);
    h.recorder.select(video);
    h.position(0);
    h.advance(1000);
    h.position(2000, speed: 2);
    final active = h.recorder.debugState!;
    expect(active.activeDurationMs, 1000);
    expect(active.contentConsumedMs, 2000);
    expect(active.pending, isTrue);
    expect(active.sampling, isTrue);
    expect(active.checkpointAge, isNull);
    h.recorder.pause();
    final paused = h.recorder.debugState!;
    expect(paused.sampling, isFalse);
    expect(paused.pending, isFalse);
    expect(paused.checkpointAge, Duration.zero);
    h.enabled = false;
    expect(h.recorder.debugState, isNull);
    h.enabled = true;
    h.generation++;
    expect(h.recorder.debugState, isNull);
  });

  test('clearing activity invalidates unflushed checkpoints', () {
    final h = _Harness();
    h.recorder.select(video);
    h.position(0);
    h.advance(1000);
    h.position(1000);
    h.generation++;
    h.recorder.finish();
    expect(h.rows, isEmpty);
    h.recorder.select(video);
    h.position(1000);
    h.advance(1000);
    h.position(2000);
    h.recorder.finish();
    expect(h.duration, 1000);
  });
}
