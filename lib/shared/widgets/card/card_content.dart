import 'package:flutter/widgets.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class CardContent {
  final UnifiedMedia media;
  final double width;
  final double height;
  final bool isActive;
  final bool isWideMode;
  final bool showRatings;
  final bool showYear;
  final bool showGenres;
  final String? subtitle;
  final double? progress;
  final String? progressText;
  final String? heroTag;
  final String? badgeLabel;
  final Widget? topLeftBadge;
  final Widget? topRightBadge;
  final Widget? bottomLeftBadge;
  final Widget? bottomRightBadge;

  const CardContent({
    required this.media,
    required this.width,
    required this.height,
    required this.isActive,
    required this.isWideMode,
    required this.showRatings,
    required this.showYear,
    required this.showGenres,
    this.subtitle,
    this.progress,
    this.progressText,
    this.heroTag,
    this.badgeLabel,
    this.topLeftBadge,
    this.topRightBadge,
    this.bottomLeftBadge,
    this.bottomRightBadge,
  });

  String? get landscapeArtwork {
    final banner = media.banner;
    return banner != null && banner.trim().isNotEmpty ? banner : media.cover;
  }

  String? get artworkLabel =>
      badgeLabel ?? (media.type == MediaType.NOVEL ? 'Novel' : media.format);

  String? get year => showYear ? media.year?.toString() : null;

  String? get status {
    final value = media.status;
    return value != null && value.isNotEmpty ? value : null;
  }

  List<String> get genres => showGenres ? media.genres ?? const [] : const [];

  String? get customSubtitle {
    final value = subtitle;
    return value != null && value.isNotEmpty ? value : null;
  }

  bool get hasMetadata =>
      customSubtitle != null ||
      year != null ||
      status != null ||
      genres.isNotEmpty;

  String? get rating {
    final score = media.score;
    if (!showRatings || score == null || score <= 0) return null;
    return (score > 10 ? score / 10 : score).toStringAsFixed(1);
  }

  String? get progressLabel {
    final value = progress;
    return progressText ??
        (value == null ? null : '${(value.clamp(0.0, 1.0) * 100).toInt()}%');
  }
}
