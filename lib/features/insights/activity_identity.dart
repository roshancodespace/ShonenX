import 'dart:convert';

import 'package:shonenx/shared/models/media_identity.dart';
import 'activity_session.dart';

typedef ActivityTitleKey = MediaIdentityKey;

Map<ActivityTitleKey, ActivityTitleKey> activityTitleKeys(
  Iterable<ActivitySession> sessions,
) => mediaIdentityGroups(sessions.map((row) {
  Map<String, dynamic> ids = {};
  try {
    final decoded = jsonDecode(row.externalIdsJson ?? '{}');
    if (decoded is Map<String, dynamic>) ids = decoded;
  } on FormatException {
    // Ignore corrupt legacy identifiers.
  }
  return (type: row.mediaType, key: row.mediaKey, externalIds: ids);
}));
