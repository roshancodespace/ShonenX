import 'package:collection/collection.dart';
import 'package:shonenx/features/player/utils/subtitle_cue.dart';

class SubtitleTimeline {
  final List<int> _boundaries;
  final _CueNode? _root;
  bool _hasWindow = false;
  int? _from;
  int? _until;
  List<SubtitleCue> _active = const [];

  factory SubtitleTimeline(List<SubtitleCue> cues) {
    final ordered =
        cues.indexed.where((entry) => entry.$2.start < entry.$2.end).toList()
          ..sort((a, b) {
            final time = a.$2.start.compareTo(b.$2.start);
            return time == 0 ? a.$1.compareTo(b.$1) : time;
          });
    final boundaries = <int>{
      for (final (_, cue) in ordered) ...[
        cue.start.inMicroseconds,
        cue.end.inMicroseconds,
      ],
    }.toList()..sort();
    return SubtitleTimeline._(
      boundaries,
      _CueNode.build(ordered, 0, ordered.length),
    );
  }

  SubtitleTimeline._(this._boundaries, this._root);

  List<SubtitleCue> at(Duration position) {
    final time = position.inMicroseconds;
    if (_hasWindow &&
        (_from == null || time >= _from!) &&
        (_until == null || time < _until!)) {
      return _active;
    }
    return _lookup(time);
  }

  List<SubtitleCue> _lookup(int time) {
    _hasWindow = true;
    final next = lowerBound(_boundaries, time + 1);
    _from = next > 0 ? _boundaries[next - 1] : null;
    _until = next < _boundaries.length ? _boundaries[next] : null;
    final active = <SubtitleCue>[];
    _root?.collect(time, active);
    return _active = active;
  }
}

class _CueNode {
  final SubtitleCue cue;
  final int start;
  final int end;
  final int maxEnd;
  final _CueNode? left;
  final _CueNode? right;

  _CueNode(this.cue, this.left, this.right)
    : start = cue.start.inMicroseconds,
      end = cue.end.inMicroseconds,
      maxEnd = [
        cue.end.inMicroseconds,
        if (left != null) left.maxEnd,
        if (right != null) right.maxEnd,
      ].reduce((a, b) => a > b ? a : b);

  static _CueNode? build(List<(int, SubtitleCue)> cues, int first, int last) {
    if (first == last) return null;
    final middle = (first + last) ~/ 2;
    return _CueNode(
      cues[middle].$2,
      build(cues, first, middle),
      build(cues, middle + 1, last),
    );
  }

  void collect(int time, List<SubtitleCue> result) {
    if (time >= maxEnd) return;
    left?.collect(time, result);
    if (time < start) return;
    if (time < end) result.add(cue);
    right?.collect(time, result);
  }
}
