import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';

abstract class ProfileAdapter {
  bool get supportsPeople => false;
  Set<ProfileSection> sections(ProfileSubject subject);

  bool get hasLocalOverview => false;

  /// Only sections implemented by this adapter can contribute previews.
  List<ProfileSection> overviewSections(ProfileSubject subject) {
    final supported = sections(subject);
    return [
      if (!subject.profile.hasStatistics &&
          supported.contains(ProfileSection.stats))
        ProfileSection.stats,
      if (supported.contains(ProfileSection.activity))
        ProfileSection.activity
      else if (supported.contains(ProfileSection.history))
        ProfileSection.history,
    ];
  }

  List<ProfileSection> navigationSections(ProfileSubject subject) {
    final supported = sections(subject);
    final profile = subject.profile;
    final hasFavorites = supported.contains(ProfileSection.favorites) &&
        ((profile.favorites?.isNotEmpty ?? false) ||
            (profile.mangaFavorites?.isNotEmpty ?? false));
    return [
      if (hasLocalOverview ||
          profile.hasStatistics ||
          hasFavorites ||
          overviewSections(subject).isNotEmpty)
        ProfileSection.overview,
      ...supported.where((section) => section != ProfileSection.overview),
    ];
  }

  Future<ProfilePage> loadSection(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) {
    if (!sections(subject).contains(section)) {
      return Future.error(UnsupportedError('Unsupported profile section'));
    }
    final options = filters(section, subject);
    if (filter != null && !options.contains(filter)) {
      return Future.error(UnsupportedError('Unsupported profile filter'));
    }
    return load(
      subject,
      section,
      page: page,
      filter: filter ?? options.firstOrNull,
      query: query,
    );
  }

  List<String> filters(ProfileSection section, ProfileSubject subject) =>
      const [];

  ({String label, String? filter})? search(
    ProfileSection section,
    ProfileSubject subject,
  ) => filters(section, subject).contains('Search')
      ? (label: 'Search users by username', filter: 'Search')
      : null;

  Future<TrackerProfile> loadPerson(String id) => Future.error(
    UnsupportedError('This tracker does not offer public profiles'),
  );

  Future<List<ProfileAction>> headerActions(ProfileSubject subject) async =>
      const [];

  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  });
}
