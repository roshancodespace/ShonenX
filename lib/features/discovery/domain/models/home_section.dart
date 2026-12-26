import 'dart:convert';

import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/models/unified_media.dart';

enum HomeSectionType { discovery, continueMedia, libraryStatus }

class HomeSection {
  final String id;
  final String title;
  final HomeSectionType type;
  final bool disabled;
  final bool customTitle;
  final TrackedStatus? libraryStatus;
  final TrackerType? targetTracker;
  final MediaType? targetMediaType;
  final TrackerCategory? trackerCategory;
  final String? addonCatalogRef;
  final String? sourceKey;
  final String? catalogId;

  const HomeSection({
    required this.id,
    required this.title,
    required this.type,
    this.disabled = false,
    this.customTitle = false,
    this.libraryStatus,
    this.targetTracker,
    this.targetMediaType,
    this.trackerCategory,
    this.addonCatalogRef,
    this.sourceKey,
    this.catalogId,
  });

  HomeSection copyWith({
    String? id,
    String? title,
    HomeSectionType? type,
    bool? disabled,
    bool? customTitle,
    TrackedStatus? libraryStatus,
    TrackerType? targetTracker,
    MediaType? targetMediaType,
    TrackerCategory? trackerCategory,
    String? addonCatalogRef,
    String? sourceKey,
    String? catalogId,
    bool clearTargetTracker = false,
    bool clearTrackerCategory = false,
  }) {
    return HomeSection(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      disabled: disabled ?? this.disabled,
      customTitle: customTitle ?? this.customTitle,
      libraryStatus: libraryStatus ?? this.libraryStatus,
      targetTracker: clearTargetTracker
          ? null
          : (targetTracker ?? this.targetTracker),
      targetMediaType: targetMediaType ?? this.targetMediaType,
      trackerCategory: clearTrackerCategory
          ? null
          : (trackerCategory ?? this.trackerCategory),
      addonCatalogRef: addonCatalogRef ?? this.addonCatalogRef,
      sourceKey: sourceKey ?? this.sourceKey,
      catalogId: catalogId ?? this.catalogId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'disabled': disabled,
      if (customTitle) 'customTitle': true,
      'libraryStatus': libraryStatus?.name,
      'targetTracker': targetTracker?.id,
      'targetMediaType': targetMediaType?.id,
      'trackerCategory': trackerCategory?.id,
      if (addonCatalogRef != null) 'addonCatalogRef': addonCatalogRef,
      if (sourceKey != null) 'sourceKey': sourceKey,
      if (catalogId != null) 'catalogId': catalogId,
    };
  }

  factory HomeSection.fromMap(Map<String, dynamic> map) {
    final typeString = map['type'] as String;
    var parsedType = HomeSectionType.discovery;

    MediaType? parsedMediaType = map['targetMediaType'] != null
        ? MediaType.values.firstWhere(
            (e) => e.id == map['targetMediaType'],
            orElse: () => MediaType.ANIME,
          )
        : null;

    TrackerCategory? parsedCategory = map['trackerCategory'] != null
        ? TrackerCategory.tryFromId(map['trackerCategory'] as String)
        : null;

    // Legacy Migration
    if (typeString == 'continueWatching') {
      parsedType = HomeSectionType.continueMedia;
      parsedMediaType ??= MediaType.ANIME;
    } else if (typeString == 'continueReading') {
      parsedType = HomeSectionType.continueMedia;
      parsedMediaType ??= MediaType.MANGA;
    } else if (typeString == 'cloudLibraryStatus' ||
        typeString == 'localLibraryStatus') {
      parsedType = HomeSectionType.libraryStatus;
    } else if (typeString == 'trending') {
      parsedType = HomeSectionType.discovery;
      parsedCategory ??= TrackerCategory.trending;
    } else {
      parsedType = HomeSectionType.values.firstWhere(
        (e) => e.name == typeString,
        orElse: () => HomeSectionType.discovery,
      );
    }

    if (parsedType == HomeSectionType.discovery && map['catalogId'] == null) {
      parsedCategory ??= TrackerCategory.trending;
    }

    final status = TrackedStatus.values
        .where((status) => status.name == map['libraryStatus'])
        .firstOrNull;
    final title = map['title'] as String;
    final legacyCustomTitle =
        parsedType == HomeSectionType.libraryStatus &&
        status != null &&
        title != status.getLabelForMedia(parsedMediaType);

    return HomeSection(
      id: map['id'] as String,
      title: title,
      type: parsedType,
      disabled: map['disabled'] ?? false,
      customTitle: map['customTitle'] as bool? ?? legacyCustomTitle,
      libraryStatus:
          status ??
          (map['libraryStatus'] != null ? TrackedStatus.unknown : null),
      targetTracker: map['targetTracker'] != null
          ? TrackerType.tryFromId(map['targetTracker'])
          : null,
      targetMediaType: parsedMediaType,
      trackerCategory: parsedCategory,
      addonCatalogRef: map['addonCatalogRef'] as String?,
      sourceKey: map['sourceKey'] as String?,
      catalogId: map['catalogId'] as String?,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory HomeSection.fromJson(String source) =>
      HomeSection.fromMap(jsonDecode(source));
}
