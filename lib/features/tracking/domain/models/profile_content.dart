import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/shared/models/unified_media.dart';

enum ProfileSection {
  overview('Overview'),
  activity('Activity'),
  lists('Lists'),
  favorites('Favorites'),
  stats('Stats'),
  people('People'),
  reviews('Reviews'),
  discussions('Discussions'),
  notifications('Notifications'),
  messages('Messages'),
  history('History'),
  ratings('Ratings');

  const ProfileSection(this.label);
  final String label;
}

enum ProfileActionKind {
  follow,
  unfollow,
  like,
  unlike,
  pin,
  unpin,
  subscribe,
  unsubscribe,
  post,
  message,
  reply,
  edit,
  delete,
  favorite,
  unfavorite,
  moveUp,
  moveDown,
  approve,
  decline,
  block,
  unblock,
  rate,
  settings,
  markRead,
  add,
}

class ProfileField {
  const ProfileField(
    this.key,
    this.label, {
    this.value = '',
    this.options = const [],
    this.multiline = false,
    this.number = false,
    this.required = false,
    this.maxLength,
  });

  final String key;
  final String label;
  final String value;
  final List<String> options;
  final bool multiline;
  final bool number;
  final bool required;
  final int? maxLength;
}

typedef ProfileAction = ({
  ProfileActionKind kind,
  String label,
  Future<void> Function(Map<String, String> values) run,
  List<ProfileField> fields,
});

ProfileAction profileAction(
  ProfileActionKind kind,
  String label,
  Future<void> Function(Map<String, String>) run, [
  List<ProfileField> fields = const [],
]) => (kind: kind, label: label, run: run, fields: fields);

enum ProfileStatKind { summary, bars, columns }

typedef ProfileStatEntry = ({String label, num value, String? meta});

class ProfileItem {
  const ProfileItem({
    required this.title,
    this.subtitle,
    this.body,
    this.image,
    this.userId,
    this.media,
    this.url,
    this.showSpoiler = false,
    this.detail,
    this.actions = const [],
    this.statKind,
    this.statEntries = const [],
  });

  final String title;
  final String? subtitle;
  final String? body;
  final String? image;
  final String? userId;
  final UnifiedMedia? media;
  final String? url;
  final bool showSpoiler;
  final Future<ProfilePage> Function(int page)? detail;
  final List<ProfileAction> actions;
  final ProfileStatKind? statKind;
  final List<ProfileStatEntry> statEntries;
}

class ProfilePage {
  const ProfilePage({
    this.items = const [],
    this.actions = const [],
    this.hasNextPage = false,
  });

  final List<ProfileItem> items;
  final List<ProfileAction> actions;
  final bool hasNextPage;
}

typedef ProfileSubject = ({
  TrackerProfile profile,
  bool isViewer,
  String? viewerId,
});
