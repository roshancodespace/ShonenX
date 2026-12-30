class StreamCleaner {
  static final RegExp _sizeRegex = RegExp(
    r'\[?\(?(\d+(?:\.\d+)?\s*(?:GB|MB|GiB|MiB|KB|kb|mb|gb))\)?\]?',
    caseSensitive: false,
  );

  /// Extracts clean standardized resolution (e.g. '4K', '1440p', '1080p', '720p', '480p', '360p', '240p', or 'Auto').
  static String extractResolution(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Auto';
    final trimmed = raw.trim();
    final lower = trimmed.toLowerCase();
    if (lower == 'auto') return 'Auto';

    // Direct matches
    if (lower == '4k' || lower == '2160p' || lower == '2160') return '4K';
    if (lower == '1440p' || lower == '1440' || lower == '2k') return '1440p';
    if (lower == '1080p' || lower == '1080' || lower == 'fhd') return '1080p';
    if (lower == '720p' || lower == '720' || lower == 'hd') return '720p';
    if (lower == '480p' || lower == '480' || lower == 'sd') return '480p';
    if (lower == '360p' || lower == '360') return '360p';
    if (lower == '240p' || lower == '240') return '240p';

    // Check inside brackets/parentheses first: e.g. (4K), [1080p], (2160p)
    final bracketMatch = RegExp(
      r'[\(\[]\s*(4k|2160p?|uhd|2k|1440p?|qhd|1080p?|fhd|720p?|hd|480p?|sd|360p?|240p?)\s*[\)\]]',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (bracketMatch != null) {
      final res = _normalizeResolutionWord(bracketMatch.group(1)!);
      if (res != null) return res;
    }

    // Word boundary matches
    final wordMatch = RegExp(
      r'\b(4k|2160p?|uhd|2k|1440p?|qhd|1080p?|fhd|720p?|hd|480p?|sd|360p?|240p?)\b',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (wordMatch != null) {
      final res = _normalizeResolutionWord(wordMatch.group(1)!);
      if (res != null) return res;
    }

    // Embedded numeric pattern e.g. .2160p. or -1080p-
    final numMatch = RegExp(r'[\._\-](\d{3,4})p?[\._\-]').firstMatch(trimmed);
    if (numMatch != null) {
      final num = int.tryParse(numMatch.group(1)!);
      if (num != null) {
        if (num >= 2160) return '4K';
        if (num >= 1440) return '1440p';
        if (num >= 1080) return '1080p';
        if (num >= 720) return '720p';
        if (num >= 480) return '480p';
        if (num >= 360) return '360p';
        if (num >= 240) return '240p';
      }
    }

    if (trimmed.length <= 10 &&
        !trimmed.contains('/') &&
        !trimmed.contains('.') &&
        !trimmed.contains('[')) {
      return trimmed;
    }

    return 'Auto';
  }

  static String? _normalizeResolutionWord(String word) {
    final lower = word.toLowerCase().trim();
    if (lower.contains('4k') ||
        lower.contains('2160') ||
        lower.contains('uhd')) {
      return '4K';
    }
    if (lower.contains('2k') ||
        lower.contains('1440') ||
        lower.contains('qhd')) {
      return '1440p';
    }
    if (lower.contains('1080') || lower.contains('fhd')) return '1080p';
    if (lower.contains('720') || lower.contains('hd')) return '720p';
    if (lower.contains('480') || lower.contains('sd')) return '480p';
    if (lower.contains('360')) return '360p';
    if (lower.contains('240')) return '240p';
    return null;
  }

  /// Extracts file size if present in string (e.g. "13.13 GB" from "[13.13 GB]").
  static String? extractSize(String? raw) {
    if (raw == null) return null;
    final match = _sizeRegex.firstMatch(raw);
    return match?.group(1)?.trim();
  }

  static String cleanStreamTitle(String? raw, {String? explicitSize}) {
    final label = raw?.trim() ?? '';
    final title = label.isEmpty ? 'Auto' : label;
    if (explicitSize != null &&
        explicitSize.isNotEmpty &&
        !title.contains(explicitSize)) {
      return '$title ($explicitSize)';
    }
    return title;
  }

  static String cleanQualityLabel(String? raw, {String? explicitSize}) =>
      cleanStreamTitle(raw, explicitSize: explicitSize);

  /// Sanitizes any preference string to guarantee that long filenames or urls
  /// are never stored into the user's default quality setting.
  static String sanitizeDefaultQuality(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Auto';
    final trimmed = raw.trim();
    if (trimmed.toLowerCase() == 'auto') return 'Auto';

    const knownQualities = {
      'Auto',
      '4K',
      '1440p',
      '1080p',
      '720p',
      '480p',
      '360p',
      '240p',
    };
    if (knownQualities.contains(trimmed)) return trimmed;

    final extracted = extractResolution(trimmed);
    if (extracted != 'Auto') return extracted;

    // Allow clean short custom resolutions like "540p", "8K"
    if (trimmed.length <= 8 &&
        !trimmed.contains(' ') &&
        !trimmed.contains('/') &&
        !trimmed.contains('[') &&
        !trimmed.contains('.')) {
      return trimmed;
    }

    return 'Auto';
  }
}
