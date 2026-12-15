part of 'anilist_profile_adapter.dart';

const _activityFields =
    '''
  __typename
  ... on TextActivity {
    id userId text createdAt siteUrl isPinned isLocked isLiked likeCount
    isSubscribed replyCount user { $_userFields }
  }
  ... on ListActivity {
    id userId status progress createdAt siteUrl isPinned isLocked isLiked likeCount
    isSubscribed replyCount user { $_userFields } media { $_mediaFields }
  }
  ... on MessageActivity {
    id messengerId recipientId message createdAt siteUrl isPrivate isLocked
    isLiked likeCount isSubscribed replyCount messenger { $_userFields }
    recipient { id name }
  }
''';

mixin _AnilistActivity on ProfileAdapter implements _AnilistProfileApi {
  Future<ProfilePage> loadActivities(
    ProfileSubject subject,
    ProfileSection section,
    int page,
    String? filter,
  ) async {
    final messages = section == ProfileSection.messages;
    final following = filter == 'Following';
    final type = messages
        ? 'MESSAGE'
        : switch (filter) {
            'Posts' => 'TEXT',
            'Anime updates' => 'ANIME_LIST',
            'Manga updates' => 'MANGA_LIST',
            _ => null,
          };
    final data = await _request(
      'query(\$page:Int!,\$id:Int,\$type:ActivityType,\$following:Boolean){'
      'Page(page:\$page,perPage:$_pageSize){pageInfo{hasNextPage}'
      'activities(userId:\$id,type:\$type,isFollowing:\$following,sort:[PINNED,ID_DESC]){'
      '$_activityFields}}}',
      {
        'page': page,
        if (!following) 'id': int.parse(subject.profile.id),
        if (following) 'following': true,
        if (type != null) 'type': type,
      },
    );
    final result = data['Page'] as _Json;
    final items = _maps(
      result['activities'],
    ).map((row) => _activityItem(row, subject));
    return ProfilePage(
      items: items.toList(),
      actions: [
        if (messages && !subject.isViewer)
          _composeActivity(recipient: int.parse(subject.profile.id)),
        if (!messages && subject.isViewer) _composeActivity(),
      ],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }

  ProfileItem _activityItem(
    _Json row,
    ProfileSubject subject, {
    bool detail = false,
  }) {
    final user = (row['user'] ?? row['messenger']) as _Json?;
    final media = _media(row['media']);
    final body = (row['text'] ?? row['message']) as String?;
    final id = row['id'] as int;
    final likes = row['likeCount'] as int? ?? 0;
    final replies = row['replyCount'] as int? ?? 0;
    final liked = row['isLiked'] == true;
    final subscribed = row['isSubscribed'] == true;
    final pinned = row['isPinned'] == true;
    final message = row['__typename'] == 'MessageActivity';
    final owned =
        user?['id']?.toString() == subject.viewerId && subject.viewerId != null;
    final listSummary = [
      if (row['status'] is String)
        (row['status'] as String).isEmpty
            ? ''
            : '${(row['status'] as String)[0].toUpperCase()}${(row['status'] as String).substring(1)}',
      if (row['progress'] != null) '${row['progress']}',
      if (media?.title.getPreferedTitle != null)
        'of ${media!.title.getPreferedTitle}',
    ].where((value) => value.isNotEmpty).join(' ');

    return ProfileItem(
      title: (media != null && body == null)
          ? media.title.getPreferedTitle
          : (user?['name'] as String? ?? 'AniList activity'),
      subtitle: [
        if (pinned) 'Pinned',
        if (row['isPrivate'] == true) 'Private',
        if (message && row['recipient']?['name'] != null)
          'To ${row['recipient']['name']}',
        if (media != null && body == null && user?['name'] != null)
          user!['name'] as String,
        _date(row['createdAt']),
        if (likes > 0) '$likes likes',
        if (replies > 0) '$replies replies',
      ].where((text) => text.isNotEmpty).join(' · '),
      body: body ?? listSummary,
      image: (media != null && body == null)
          ? (media.cover ?? user?['avatar']?['large'] as String?)
          : (user?['avatar']?['large'] as String?),
      userId: user?['id']?.toString(),
      media: media,
      url: row['siteUrl'] as String?,
      detail: detail ? null : (page) => _activityDetail(id, subject, page),
      actions: [
        _like(id, 'ACTIVITY', liked),
        if (detail && row['isLocked'] != true) _reply(id),
        if (detail)
          profileAction(
            subscribed
                ? ProfileActionKind.unsubscribe
                : ProfileActionKind.subscribe,
            subscribed ? 'Unsubscribe' : 'Subscribe',
            (_) => _request(
              r'mutation($id:Int!,$on:Boolean!){ToggleActivitySubscription(activityId:$id,subscribe:$on){__typename}}',
              {'id': id, 'on': !subscribed},
            ),
          ),
        if (owned && !message)
          profileAction(
            pinned ? ProfileActionKind.unpin : ProfileActionKind.pin,
            pinned ? 'Unpin' : 'Pin to profile',
            (_) => _request(
              r'mutation($id:Int!,$on:Boolean!){ToggleActivityPin(id:$id,pinned:$on){__typename}}',
              {'id': id, 'on': !pinned},
            ),
          ),
        if (owned && body != null)
          _composeActivity(
            id: id,
            body: body,
            recipient: message ? row['recipientId'] as int? : null,
            isPrivate: row['isPrivate'] == true,
          ),
        if (owned) _delete('Activity', id, 'Delete activity'),
      ],
    );
  }

  Future<ProfilePage> _activityDetail(
    int id,
    ProfileSubject subject,
    int page,
  ) async {
    final data = await _request(
      'query(\$id:Int!,\$page:Int!){'
      '${page == 1 ? 'Activity(id:\$id){$_activityFields}' : ''}'
      'Page(page:\$page,perPage:$_pageSize){pageInfo{hasNextPage}'
      'activityReplies(activityId:\$id){id text createdAt isLiked likeCount user{$_userFields}}}}',
      {'id': id, 'page': page},
    );
    final result = data['Page'] as _Json;
    return ProfilePage(
      items: [
        if (page == 1)
          _activityItem(data['Activity'] as _Json, subject, detail: true),
        for (final row in _maps(result['activityReplies']))
          _replyItem(row, id, subject),
      ],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }

  ProfileItem _replyItem(_Json row, int activityId, ProfileSubject subject) {
    final user = row['user'] as _Json?;
    final id = row['id'] as int;
    final text = row['text'] as String? ?? '';
    final owned =
        user?['id']?.toString() == subject.viewerId && subject.viewerId != null;
    return ProfileItem(
      title: user?['name'] as String? ?? 'Reply',
      subtitle: '${_date(row['createdAt'])} · ${row['likeCount'] ?? 0} likes',
      body: text,
      image: user?['avatar']?['large'] as String?,
      userId: user?['id']?.toString(),
      actions: [
        _like(id, 'ACTIVITY_REPLY', row['isLiked'] == true),
        if (owned) _reply(activityId, id: id, body: text),
        if (owned) _delete('ActivityReply', id, 'Delete reply'),
      ],
    );
  }

  ProfileAction _composeActivity({
    int? id,
    int? recipient,
    String body = '',
    bool isPrivate = false,
  }) {
    final isMessage = recipient != null;
    return profileAction(
      id != null
          ? ProfileActionKind.edit
          : (isMessage ? ProfileActionKind.message : ProfileActionKind.post),
      id != null
          ? 'Edit ${isMessage ? 'message' : 'post'}'
          : (isMessage ? 'Send message' : 'Write post'),
      (values) => _request(
        isMessage
            ? r'mutation($id:Int,$recipient:Int!,$text:String!,$private:Boolean!){SaveMessageActivity(id:$id,recipientId:$recipient,message:$text,private:$private){id}}'
            : r'mutation($id:Int,$text:String!){SaveTextActivity(id:$id,text:$text){id}}',
        {
          if (id != null) 'id': id,
          if (isMessage) 'recipient': recipient,
          if (isMessage) 'private': values['visibility'] == 'Private',
          'text': values['text'],
        },
      ),
      [
        ProfileField(
          'text',
          isMessage ? 'Message' : 'Post',
          value: body,
          multiline: true,
          required: true,
        ),
        if (isMessage)
          ProfileField(
            'visibility',
            'Visibility',
            value: isPrivate || id == null ? 'Private' : 'Public',
            options: const ['Private', 'Public'],
          ),
      ],
    );
  }

  ProfileAction _reply(
    int activityId, {
    int? id,
    String body = '',
  }) => profileAction(
    id == null ? ProfileActionKind.reply : ProfileActionKind.edit,
    id == null ? 'Reply' : 'Edit reply',
    (values) => _request(
      r'mutation($id:Int,$activity:Int!,$text:String!){SaveActivityReply(id:$id,activityId:$activity,text:$text){id}}',
      {'id': id, 'activity': activityId, 'text': values['text']},
    ),
    [
      ProfileField(
        'text',
        'Reply',
        value: body,
        multiline: true,
        required: true,
        maxLength: 8000,
      ),
    ],
  );

  ProfileAction _like(int id, String type, bool liked) => profileAction(
    liked ? ProfileActionKind.unlike : ProfileActionKind.like,
    liked ? 'Unlike' : 'Like',
    (_) => _request(
      r'mutation($id:Int!,$type:LikeableType!){ToggleLikeV2(id:$id,type:$type){__typename}}',
      {'id': id, 'type': type},
    ),
  );

  ProfileAction _delete(String type, int id, String label) => profileAction(
    ProfileActionKind.delete,
    label,
    (_) => _request('mutation(\$id:Int!){Delete$type(id:\$id){deleted}}', {
      'id': id,
    }),
  );
}
