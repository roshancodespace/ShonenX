import 'package:flutter/widgets.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';

enum TrackedStatus {
  watching('Watching'),
  planning('Plan to Watch'),
  completed('Completed'),
  paused('Paused'),
  dropped('Dropped'),
  unknown('Unknown');

  final String displayName;
  const TrackedStatus(this.displayName);

  String get id => name;

  String getLabel([bool isManga = false]) {
    if (isManga) {
      if (this == TrackedStatus.watching) return 'Reading';
      if (this == TrackedStatus.planning) return 'Plan to Read';
    }
    return displayName;
  }

  String getLabelForMedia(MediaType? mediaType) {
    return getLabel(
      mediaType == MediaType.MANGA || mediaType == MediaType.NOVEL,
    );
  }

  String getLocalizedLabel(BuildContext context, [bool isManga = false]) {
    final t = context.t;
    switch (this) {
      case TrackedStatus.watching:
        return isManga ? t.tracking.statusReading : t.tracking.statusWatching;
      case TrackedStatus.planning:
        return isManga
            ? t.tracking.statusPlanToRead
            : t.tracking.statusPlanToWatch;
      case TrackedStatus.completed:
        return t.tracking.statusCompleted;
      case TrackedStatus.paused:
        return t.tracking.statusOnHold;
      case TrackedStatus.dropped:
        return t.tracking.statusDropped;
      case TrackedStatus.unknown:
        return t.common.unknown;
    }
  }

  String getLocalizedLabelForMedia(BuildContext context, MediaType? mediaType) {
    return getLocalizedLabel(
      context,
      mediaType == MediaType.MANGA || mediaType == MediaType.NOVEL,
    );
  }
}
