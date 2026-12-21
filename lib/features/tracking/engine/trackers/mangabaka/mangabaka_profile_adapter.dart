import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

import 'mangabaka_metadata.dart';
import 'mangabaka_tracker.dart';

class MangaBakaProfileAdapter extends ProfileAdapter {
  MangaBakaProfileAdapter(this.tracker);
  final MangaBakaTracker tracker;

  static final _statuses = TrackedStatus.values
      .where((s) => s != TrackedStatus.unknown)
      .toList();

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    if (subject.isViewer) ProfileSection.lists,
  };

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) => [
    if (section == ProfileSection.lists) ...[
      'All',
      for (final status in _statuses) status.getLabel(false),
    ],
  ];

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) async {
    final status = _statuses
        .where((s) => s.getLabel(false) == filter)
        .firstOrNull;
    final body = await tracker.libraryPage(page: page, status: status);
    return ProfilePage(
      items: [
        for (final row in (body['data'] as List).whereType<Map>())
          if (row['entry'] is Map && row['series'] is Map)
            _item(mangaBakaMedia(row['series'] as Map), row['entry'] as Map),
      ],
      hasNextPage: body['pagination']?['next'] != null,
    );
  }

  ProfileItem _item(UnifiedMedia media, Map entry) {
    final tracked = MangaBakaTracker.listItem(entry);
    return ProfileItem(
      title: media.title.getPreferedTitle,
      image: media.cover,
      media: media,
      subtitle: [
        tracked.status.getLabel(false),
        if (tracked.progress > 0) '${tracked.progress} chapters',
        if (tracked.score != null) '★ ${tracked.score}',
      ].join(' · '),
    );
  }
}
