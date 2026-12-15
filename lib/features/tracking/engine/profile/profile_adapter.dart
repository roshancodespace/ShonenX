import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';

abstract class ProfileAdapter {
  bool get supportsPeople => false;
  Set<ProfileSection> sections(ProfileSubject subject);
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
