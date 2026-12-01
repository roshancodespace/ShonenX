import 'dart:async';
import 'dart:math' as math;

import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';

class MediaMatchService {
  final MediaSource _mediaSource;
  final MediaType _type;

  static const double _strongMatchThreshold = 0.92;
  static final _stripPunctAndSpace = RegExp(r'[\p{P}\p{S}\s]+', unicode: true);
  static final _whitespace = RegExp(r'\s+');

  MediaMatchService(this._mediaSource, this._type);

  Future<UnifiedMedia?> findBestMatch(MediaTitle mediaTitle) async {
    final queries = _uniqueNonEmpty([
      mediaTitle.getPreferedTitle,
      mediaTitle.english,
      mediaTitle.romaji,
      mediaTitle.native,
    ]);
    if (queries.isEmpty) return null;

    final targets = _uniqueNormalized([
      mediaTitle.getPreferedTitle,
      mediaTitle.english,
      mediaTitle.romaji,
      mediaTitle.native,
    ]);

    UnifiedMedia? bestMatch;
    double bestScore = -1.0;

    for (final query in queries) {
      final results = await _mediaSource.search(query, _type);
      for (final item in results) {
        final score = _scoreMedia(item, targets);
        if (score > bestScore) {
          bestScore = score;
          bestMatch = item;
        }
      }
      if (bestScore >= _strongMatchThreshold) {
        return bestMatch;
      }
    }

    return bestMatch;
  }

  List<String> _uniqueNonEmpty(List<String?> raw) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in raw) {
      final trimmed = item?.trim();
      if (trimmed == null || trimmed.isEmpty) continue;
      if (seen.add(trimmed.toLowerCase())) {
        out.add(trimmed);
      }
    }
    return out;
  }

  List<({String compact, Set<String> tokens})> _uniqueNormalized(
    List<String?> raw,
  ) {
    final seen = <String>{};
    final out = <({String compact, Set<String> tokens})>[];
    for (final item in raw) {
      final trimmed = item?.trim();
      if (trimmed == null || trimmed.isEmpty) continue;
      final compact = _normalizeCompact(trimmed);
      if (compact.isEmpty || !seen.add(compact)) continue;
      out.add((compact: compact, tokens: _tokenize(trimmed)));
    }
    return out;
  }

  String _normalizeCompact(String s) =>
      s.toLowerCase().replaceAll(_stripPunctAndSpace, '');

  Set<String> _tokenize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[\p{P}\p{S}]+', unicode: true), ' ')
      .split(_whitespace)
      .where((t) => t.isNotEmpty)
      .toSet();

  double _scoreMedia(
    UnifiedMedia media,
    List<({String compact, Set<String> tokens})> targets,
  ) {
    final candidates = _uniqueNormalized([
      media.title.english,
      media.title.romaji,
      media.title.native,
      media.title.getPreferedTitle,
    ]);

    var maxScore = 0.0;
    for (final cand in candidates) {
      for (final tgt in targets) {
        final score = _similarity(cand, tgt);
        if (score > maxScore) maxScore = score;
      }
    }
    return maxScore;
  }

  double _similarity(
    ({String compact, Set<String> tokens}) a,
    ({String compact, Set<String> tokens}) b,
  ) {
    if (a.compact == b.compact) return 1.0;

    final dice = _bigramDice(a.compact, b.compact);
    final tokenJaccard = _jaccard(a.tokens, b.tokens);

    var containment = 0.0;
    if (a.compact.contains(b.compact) || b.compact.contains(a.compact)) {
      final minLen = math.min(a.compact.length, b.compact.length);
      final maxLen = math.max(a.compact.length, b.compact.length);
      containment = 0.6 + 0.35 * (minLen / maxLen);
    }

    return math.max(containment, math.max(dice, tokenJaccard));
  }

  double _bigramDice(String a, String b) {
    if (a.length < 2 || b.length < 2) return a == b ? 1.0 : 0.0;
    final aBigrams = <String, int>{};
    for (var i = 0; i < a.length - 1; i++) {
      final bg = a.substring(i, i + 2);
      aBigrams[bg] = (aBigrams[bg] ?? 0) + 1;
    }
    var intersection = 0;
    for (var i = 0; i < b.length - 1; i++) {
      final bg = b.substring(i, i + 2);
      final count = aBigrams[bg] ?? 0;
      if (count > 0) {
        aBigrams[bg] = count - 1;
        intersection++;
      }
    }
    return (2.0 * intersection) / ((a.length - 1) + (b.length - 1));
  }

  double _jaccard(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    final intersection = a.intersection(b).length;
    final union = a.union(b).length;
    return union == 0 ? 0.0 : intersection / union;
  }
}
