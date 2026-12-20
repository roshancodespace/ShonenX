import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/shared/models/unified_media.dart';

export 'profile_adapter.dart';

class LibraryProfileAdapter extends ProfileAdapter {
  LibraryProfileAdapter(this.tracker);

  final TrackingService tracker;

  @override
  bool get hasLocalOverview => tracker.type == TrackerType.local;

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    if (subject.isViewer && mediaTypes.isNotEmpty) ProfileSection.lists,
  };

  List<MediaType> get mediaTypes => tracker.supportedMediaTypes;

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) => [
    if (section == ProfileSection.lists)
      for (final type in mediaTypes)
        for (final status in TrackedStatus.values.where(
          (s) => s != TrackedStatus.unknown,
        ))
          '${type.pluralDisplayName} · ${status.getLabelForMedia(type)}',
  ];

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) async {
    final options = filters(section, subject);
    if (options.isEmpty) return const ProfilePage();
    final index = options.indexOf(filter ?? '').clamp(0, options.length - 1);
    final statuses = TrackedStatus.values
        .where((s) => s != TrackedStatus.unknown)
        .toList();
    final type = mediaTypes[index ~/ statuses.length];
    final entries = await tracker.fetchUserLibrary(
      status: statuses[index % statuses.length],
      mediaType: type,
      page: page,
    );
    return ProfilePage(
      items: entries.map(libraryProfileItem).toList(),
      hasNextPage: entries.length >= 50,
    );
  }
}

ProfileItem libraryProfileItem(LibraryEntry entry) => ProfileItem(
  title: entry.title,
  image: entry.cover,
  subtitle: [
    if (entry.episodesWatched > 0)
      '${entry.episodesWatched}${entry.episodes == null ? '' : ' / ${entry.episodes}'}',
    if (entry.score != null && entry.score! > 0) '★ ${entry.score}',
  ].join('  ·  '),
  media: entry.toUnifiedMedia(),
);
