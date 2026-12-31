import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';

import 'activity_session.dart';

class ActivityItem {
  final String mediaKey;
  final String mediaType;
  final String title;
  final String? cover;
  final List<String> genres;
  final String? originJson;
  final String? externalIdsJson;
  final String? itemId;
  final int? season;
  final double? itemNumber;

  const ActivityItem({
    required this.mediaKey,
    required this.mediaType,
    required this.title,
    this.cover,
    this.genres = const [],
    this.originJson,
    this.externalIdsJson,
    this.itemId,
    this.season,
    this.itemNumber,
  });

  factory ActivityItem.media(UnifiedMedia media, UnifiedEpisode episode) =>
      ActivityItem(
        mediaKey: media.storageKey,
        mediaType: media.type.id,
        title: media.title.getPreferedTitle,
        cover: media.cover,
        genres: media.genres ?? const [],
        originJson: media.detailsRef?.encode(),
        externalIdsJson: jsonEncode(media.externalIds.toMap()),
        itemId: episode.id,
        season: episode.season,
        itemNumber: episode.number,
      );

  factory ActivityItem.local({
    required String path,
    required String mediaType,
    required String title,
    UnifiedEpisode? episode,
  }) => ActivityItem(
    mediaKey: 'local:${sha256.convert(utf8.encode(path))}',
    mediaType: mediaType,
    title: title,
    itemNumber: episode?.number,
    season: episode?.season,
  );

  Object get identity => (mediaKey, mediaType, season, itemNumber, itemId);
}

typedef ActivityDebugState = ({
  ActivityItem item,
  String sessionId,
  int activeDurationMs,
  int contentConsumedMs,
  int pagesRead,
  bool completed,
  bool sampling,
  bool pending,
  Duration? checkpointAge,
});

class ActivityRecorder {
  ActivityRecorder({
    required this.save,
    required this.generation,
    this.canRecord = _alwaysRecord,
    DateTime Function()? now,
    int Function()? elapsedMs,
  }) : _now = now ?? DateTime.now,
       _elapsedMs = elapsedMs ?? (() => _clock.elapsedMilliseconds);

  static bool _alwaysRecord() => true;
  static final _clock = Stopwatch()..start();
  static final _random = Random.secure();
  final DateTime Function() _now;
  final int Function() _elapsedMs;
  final void Function(ActivitySession, int) save;
  final int Function() generation;
  final bool Function() canRecord;

  ActivityItem? _item;
  String? _sessionId;
  ActivitySession? _row;
  int _generation = -1;
  int _segment = 0;
  int? _lastTick;
  int? _lastPosition;
  int? _lastAdvancing;
  int _lastCheckpoint = 0;
  int _videoConsumed = 0;
  int _activeDuration = 0;
  int? _lastActivity;
  bool _hasCheckpoint = false;
  final List<(int, int)> _coverage = [];
  bool _videoSkipped = false;
  bool _completed = false;
  bool _dirty = false;
  final Set<int> _observed = {};
  Set<int> _readingVisible = {};
  bool _readingAtEnd = false;
  bool _newSegment = false;

  ActivityDebugState? get debugState {
    final item = _item;
    final sessionId = _sessionId;
    if (!canRecord() ||
        _generation != generation() ||
        item == null ||
        sessionId == null) {
      return null;
    }
    final elapsed = _elapsedMs();
    final lastActivity = _lastActivity;
    return (
      item: item,
      sessionId: sessionId,
      activeDurationMs: _activeDuration,
      contentConsumedMs: _videoConsumed,
      pagesRead: item.mediaType == 'manga' ? _observed.length : 0,
      completed: _completed,
      sampling:
          _lastTick != null &&
          lastActivity != null &&
          elapsed - lastActivity <= 3000,
      pending: _dirty,
      checkpointAge: _hasCheckpoint
          ? Duration(milliseconds: elapsed - _lastCheckpoint)
          : null,
    );
  }

  void select(ActivityItem? item) {
    if (!canRecord()) return;
    if (_generation != generation()) {
      _reset();
      _generation = generation();
    }
    if (_item?.identity == item?.identity) return;
    finish();
    _item = item;
    if (item != null) {
      _sessionId = List.generate(
        16,
        (_) => _random.nextInt(256),
      ).map((n) => n.toRadixString(16).padLeft(2, '0')).join();
    }
  }

  void video({
    required int positionMs,
    required bool playing,
    required double speed,
  }) {
    if (!canRecord() || _item == null) return;
    if (!playing) {
      pause();
      return;
    }
    final tick = _elapsedMs();
    final elapsed = tick - (_lastTick ?? tick);
    final delta = positionMs - (_lastPosition ?? positionMs);
    _lastTick = tick;
    _lastPosition = positionMs;
    if (elapsed <= 0 || elapsed > 3000 || delta <= 0) return;
    if (delta > elapsed * speed + 250) {
      _videoSkipped = true;
      return;
    }
    final active = min(elapsed, (delta / max(speed, 0.1)).round());
    if (active <= 0) return;
    _lastAdvancing = tick;
    _videoConsumed += delta;
    _cover(positionMs - delta, positionMs);
    _add(active, delta);
  }

  void _cover(int start, int end) {
    for (var i = _coverage.length - 1; i >= 0; i--) {
      final (previousStart, previousEnd) = _coverage[i];
      if (previousEnd < start || previousStart > end) continue;
      start = min(start, previousStart);
      end = max(end, previousEnd);
      _coverage.removeAt(i);
    }
    _coverage.add((start, end));
  }

  void seek() {
    _videoSkipped = true;
    pause();
  }

  void videoEnded(int positionMs, int durationMs) {
    if (!canRecord()) return;
    final lastAdvancing = _lastAdvancing;
    final covered = _coverage.fold<int>(
      0,
      (total, range) => total + range.$2 - range.$1,
    );
    if ((!_videoSkipped || covered >= durationMs * 0.8) &&
        !_completed &&
        _videoConsumed >= 1000 &&
        lastAdvancing != null &&
        _elapsedMs() - lastAdvancing <= 3000 &&
        durationMs > 0 &&
        positionMs >= durationMs - 2000) {
      _complete();
    }
    finish();
  }

  void reading({
    required Iterable<int> visible,
    required int total,
    required bool manga,
    required bool atEnd,
  }) {
    if (!canRecord() || _item == null || total <= 0) return;
    final tick = _elapsedMs();
    final elapsed = tick - (_lastTick ?? tick);
    _lastTick = tick;
    if (elapsed > 0 && elapsed <= 3000 && _readingVisible.isNotEmpty) {
      _add(elapsed, 0);
      for (final index in _readingVisible) {
        if (index >= 0 && index < total && _observed.add(index) && manga) {
          _row!.pagesRead++;
          _dirty = true;
        }
      }
      if (_readingAtEnd && _observed.length == total && !_completed)
        _complete();
    }
    _readingVisible = visible.toSet();
    _readingAtEnd = atEnd;
  }

  void _complete() {
    final row = _row;
    if (row == null) return;
    row.completed = true;
    _dirty = true;
    _completed = true;
    flush();
  }

  static String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  ActivitySession _rowFor(DateTime start) {
    final day = _day(start);
    final current = _row;
    if (current != null && current.localDay == day && !_newSegment)
      return current;
    _newSegment = false;
    flush();
    final item = _item!;
    return _row = ActivitySession()
      ..key = '$_sessionId:${_segment++}'
      ..sessionId = _sessionId!
      ..mediaKey = item.mediaKey
      ..mediaType = item.mediaType
      ..originJson = item.originJson
      ..externalIdsJson = item.externalIdsJson
      ..itemId = item.itemId
      ..season = item.season
      ..itemNumber = item.itemNumber
      ..title = item.title
      ..cover = item.cover
      ..genres = item.genres
      ..localDay = day
      ..startedAt = start
      ..endedAt = start;
  }

  void _add(int active, int consumed) {
    final end = _now().toLocal();
    var start = end.subtract(Duration(milliseconds: active));
    var remaining = active;
    var content = consumed;
    while (remaining > 0) {
      final midnight = DateTime(start.year, start.month, start.day + 1);
      final part = min(remaining, midnight.difference(start).inMilliseconds);
      if (part <= 0) break;
      final partContent = part == remaining
          ? content
          : content * part ~/ remaining;
      final row = _rowFor(start);
      row.activeDurationMs += part;
      _activeDuration += part;
      _lastActivity = _elapsedMs();
      _dirty = true;
      row.contentConsumedMs += partContent;
      row.endedAt = start.add(Duration(milliseconds: part));
      remaining -= part;
      content -= partContent;
      start = row.endedAt;
    }
    if (_elapsedMs() - _lastCheckpoint >= 30000) flush();
  }

  void flush() {
    final row = _row;
    if (_dirty &&
        row != null &&
        row.activeDurationMs > 0 &&
        _generation == generation()) {
      save(ActivitySession.fromBackupMap(row.toBackupMap()), _generation);
      _lastCheckpoint = _elapsedMs();
      _hasCheckpoint = true;
      _dirty = false;
    }
  }

  void pause() {
    flush();
    _lastTick = null;
    _lastPosition = null;
    _lastActivity = null;
    _readingVisible = {};
    _readingAtEnd = false;
    _newSegment = true;
  }

  void finish() {
    flush();
    _reset();
  }

  void _reset() {
    _row = null;
    _item = null;
    _sessionId = null;
    _segment = 0;
    _lastTick = null;
    _lastPosition = null;
    _lastAdvancing = null;
    _lastCheckpoint = _elapsedMs();
    _videoConsumed = 0;
    _activeDuration = 0;
    _lastActivity = null;
    _hasCheckpoint = false;
    _coverage.clear();
    _videoSkipped = false;
    _completed = false;
    _dirty = false;
    _observed.clear();
    _readingVisible = {};
    _readingAtEnd = false;
    _newSegment = false;
  }
}
