part of 'anilist_profile_adapter.dart';

const _threadFields =
    '''
  id userId title body siteUrl createdAt replyCount likeCount isLiked isSubscribed
  isLocked user { $_userFields } categories { id name }
''';

const _notificationLabels = {
  'FOLLOWING': 'New followers',
  'ACTIVITY_MESSAGE': 'Profile messages',
  'ACTIVITY_MENTION': 'Activity mentions',
  'ACTIVITY_REPLY': 'Activity replies',
  'ACTIVITY_LIKE': 'Activity likes',
  'ACTIVITY_REPLY_LIKE': 'Reply likes',
  'ACTIVITY_REPLY_SUBSCRIBED': 'Subscribed activity replies',
  'THREAD_SUBSCRIBED': 'Subscribed threads',
  'THREAD_COMMENT_MENTION': 'Forum mentions',
  'THREAD_COMMENT_REPLY': 'Forum replies',
  'THREAD_COMMENT_LIKE': 'Forum comment likes',
  'THREAD_LIKE': 'Forum thread likes',
};

const _reviewFields =
    '''
  id userId mediaId mediaType summary body score rating ratingAmount
  userRating private siteUrl createdAt media { $_mediaFields }
  user { $_userFields }
''';

mixin _AnilistCommunity on _AnilistActivity implements _AnilistProfileApi {
  Future<ProfileAction> _settingsAction(ProfileSubject subject) async {
    final data = await _request(
      r'''query($id:Int!){User(id:$id){about options{
        profileColor titleLanguage airingNotifications activityMergeTime
        notificationOptions { type enabled }
      } mediaListOptions{scoreFormat}}}''',
      {'id': int.parse(subject.profile.id)},
    );
    final user = data['User'] as _Json;
    final options = user['options'] as _Json? ?? {};
    final score =
        user['mediaListOptions']?['scoreFormat'] as String? ?? 'POINT_100';
    final notifications = {
      for (final row in _maps(options['notificationOptions']))
        row['type'] as String: row['enabled'] == true,
    };
    return profileAction(
      ProfileActionKind.settings,
      'Edit AniList profile',
      (values) => _request(
        r'''mutation($bio:String,$color:String,$language:UserTitleLanguage,
          $format:ScoreFormat,$airing:Boolean,$merge:Int,$notifications:[NotificationOptionInput]){
          UpdateUser(about:$bio,profileColor:$color,titleLanguage:$language,scoreFormat:$format,
            airingNotifications:$airing,activityMergeTime:$merge,notificationOptions:$notifications){id}
        }''',
        {
          'bio': values['bio'],
          'color': values['color'],
          'language': values['language'],
          'format': values['format'],
          'airing': values['airing'] == 'On',
          'merge': _number(values['merge'], max: 20160),
          'notifications': [
            for (final type in notifications.keys)
              {
                'type': type,
                'enabled': values[type] == null
                    ? notifications[type]
                    : values[type] == 'On',
              },
          ],
        },
      ),
      [
        ProfileField(
          'bio',
          'Bio',
          value: user['about'] as String? ?? '',
          multiline: true,
        ),
        ProfileField(
          'color',
          'Profile color',
          value: options['profileColor'] as String? ?? 'blue',
          options: const [
            'blue',
            'purple',
            'pink',
            'orange',
            'red',
            'green',
            'gray',
          ],
        ),
        ProfileField(
          'language',
          'Title language',
          value: options['titleLanguage'] as String? ?? 'ROMAJI',
          options: const [
            'ROMAJI',
            'ENGLISH',
            'NATIVE',
            'ROMAJI_STYLISED',
            'ENGLISH_STYLISED',
            'NATIVE_STYLISED',
          ],
        ),
        ProfileField(
          'format',
          'Scoring format',
          value: score,
          options: const [
            'POINT_100',
            'POINT_10_DECIMAL',
            'POINT_10',
            'POINT_5',
            'POINT_3',
          ],
        ),
        ProfileField(
          'airing',
          'Airing notifications',
          value: options['airingNotifications'] == true ? 'On' : 'Off',
          options: const ['On', 'Off'],
        ),
        ProfileField(
          'merge',
          'Merge activity within (minutes)',
          value: '${options['activityMergeTime'] ?? 0}',
          number: true,
        ),
        for (final entry in _notificationLabels.entries)
          if (notifications.containsKey(entry.key))
            ProfileField(
              entry.key,
              entry.value,
              value: notifications[entry.key]! ? 'On' : 'Off',
              options: const ['On', 'Off'],
            ),
      ],
    );
  }

  Future<ProfilePage> loadNotifications(
    ProfileSubject subject,
    int page,
  ) async {
    const user = 'user { $_userFields }';
    final data = await _request(
      'query(\$page:Int!){Viewer{unreadNotificationCount}'
      'Page(page:\$page,perPage:$_pageSize){pageInfo{hasNextPage} notifications{'
      ' __typename'
      ' ... on AiringNotification{id type createdAt episode media{$_mediaFields}}'
      ' ... on FollowingNotification{id type createdAt $user}'
      ' ... on ActivityMessageNotification{id type createdAt activityId $user}'
      ' ... on ActivityMentionNotification{id type createdAt activityId $user}'
      ' ... on ActivityReplyNotification{id type createdAt activityId $user}'
      ' ... on ActivityReplySubscribedNotification{id type createdAt activityId $user}'
      ' ... on ActivityLikeNotification{id type createdAt activityId $user}'
      ' ... on ActivityReplyLikeNotification{id type createdAt activityId $user}'
      ' ... on ThreadCommentMentionNotification{id type createdAt thread { id } $user}'
      ' ... on ThreadCommentReplyNotification{id type createdAt thread { id } $user}'
      ' ... on ThreadCommentSubscribedNotification{id type createdAt thread { id } $user}'
      ' ... on ThreadCommentLikeNotification{id type createdAt thread { id } $user}'
      ' ... on ThreadLikeNotification{id type createdAt thread { id } $user}'
      ' ... on RelatedMediaAdditionNotification{id type createdAt media{$_mediaFields}}'
      ' ... on MediaDataChangeNotification{id type createdAt media{$_mediaFields}}'
      ' ... on MediaMergeNotification{id type createdAt media{$_mediaFields}}'
      ' ... on MediaDeletionNotification{id type createdAt deletedMediaTitle}'
      '}}}',
      {'page': page},
    );
    final result = data['Page'] as _Json;
    final viewer = data['Viewer'] as _Json?;
    final unread = viewer?['unreadNotificationCount'] as int? ?? 0;
    return ProfilePage(
      items: [
        for (final row in _maps(result['notifications']))
          _notificationItem(row, subject),
      ],
      actions: [
        if (unread > 0)
          profileAction(
            ProfileActionKind.markRead,
            'Mark $unread as read',
            (_) => _request(
              '{Page(page:1,perPage:1){notifications(resetNotificationCount:true){__typename}}}',
            ),
          ),
      ],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }

  ProfileItem _notificationItem(_Json row, ProfileSubject subject) {
    final media = _media(row['media']);
    final userName = row['user']?['name'] as String?;
    final typeLabel = _label(
      row['type'] ??
          (row['__typename'] as String).replaceAllMapped(
            RegExp(r'(?<=[a-z])([A-Z])'),
            (match) => '_${match[1]}',
          ),
    );
    final title =
        media?.title.getPreferedTitle ??
        row['deletedMediaTitle'] as String? ??
        userName ??
        typeLabel;
    final subtitle = [
      if (title != typeLabel) typeLabel,
      if (row['episode'] != null) 'Episode ${row['episode']}',
      if (userName != null && title != userName) userName,
      _date(row['createdAt']),
    ].where((part) => part.isNotEmpty).join(' · ');

    return ProfileItem(
      title: title,
      subtitle: subtitle,
      image: row['user']?['avatar']?['large'] as String? ?? media?.cover,
      userId: row['user']?['id']?.toString(),
      media: media,
      detail: row['activityId'] is int
          ? (page) => _activityDetail(row['activityId'] as int, subject, page)
          : (row['thread']?['id'] is int
                ? (page) =>
                      _threadDetail(row['thread']?['id'] as int, subject, page)
                : null),
    );
  }

  Future<ProfilePage> loadReviews(ProfileSubject subject, int page) async {
    final data = await _request(
      'query(\$id:Int!,\$page:Int!){Page(page:\$page,perPage:$_pageSize){'
      'pageInfo{hasNextPage} reviews(userId:\$id,sort:[ID_DESC]){$_reviewFields}}}',
      {'id': int.parse(subject.profile.id), 'page': page},
    );
    final result = data['Page'] as _Json;
    return ProfilePage(
      items: [
        for (final row in _maps(result['reviews'])) _reviewItem(row, subject),
      ],
      actions: [if (subject.isViewer) _reviewAction()],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }

  ProfileItem _reviewItem(
    _Json row,
    ProfileSubject subject, {
    bool detail = false,
  }) {
    final id = row['id'] as int;
    final media = _media(row['media']);
    final owned = row['userId']?.toString() == subject.viewerId;
    return ProfileItem(
      title: media?.title.getPreferedTitle ?? 'Review',
      body: (detail ? row['body'] : row['summary']) as String?,
      subtitle:
          '★ ${row['score']} / 100 · ${row['rating']} of ${row['ratingAmount']} found helpful',
      image: media?.cover,
      media: media,
      url: row['siteUrl'] as String?,
      detail: detail
          ? null
          : (_) async {
              final data = await _request(
                'query(\$id:Int!){Review(id:\$id){$_reviewFields}}',
                {'id': id},
              );
              return ProfilePage(
                items: [
                  _reviewItem(data['Review'] as _Json, subject, detail: true),
                ],
              );
            },
      actions: [
        if (owned) _reviewAction(row),
        if (owned) _delete('Review', id, 'Delete review'),
        if (!owned)
          profileAction(
            ProfileActionKind.rate,
            'Rate review',
            (values) => _request(
              r'mutation($id:Int!,$rating:ReviewRating!){RateReview(reviewId:$id,rating:$rating){id}}',
              {'id': id, 'rating': values['rating']},
            ),
            [
              ProfileField(
                'rating',
                'Was this helpful?',
                value: row['userRating'] as String? ?? 'NO_VOTE',
                options: const ['UP_VOTE', 'DOWN_VOTE', 'NO_VOTE'],
              ),
            ],
          ),
      ],
    );
  }

  ProfileAction _reviewAction([_Json? row]) => profileAction(
    row == null ? ProfileActionKind.post : ProfileActionKind.edit,
    row == null ? 'Write review' : 'Edit review',
    (values) => _request(
      r'''mutation($id:Int,$mediaId:Int,$summary:String!,$body:String!,$score:Int!,$private:Boolean!){
        SaveReview(id:$id,mediaId:$mediaId,summary:$summary,body:$body,score:$score,private:$private){id}
      }''',
      {
        'id': row?['id'],
        'mediaId': row?['mediaId'] ?? _number(values['mediaId'], min: 1),
        'summary': values['summary'],
        'body': values['body'],
        'score': _number(values['score'], max: 100),
        'private': values['visibility'] == 'Private',
      },
    ),
    [
      if (row == null)
        const ProfileField(
          'mediaId',
          'AniList title ID (from the page URL)',
          number: true,
          required: true,
        ),
      ProfileField(
        'summary',
        'Summary (at least 20 characters)',
        value: row?['summary'] as String? ?? '',
        required: true,
        maxLength: 120,
      ),
      ProfileField(
        'body',
        'Review (at least 2,600 characters)',
        value: row?['body'] as String? ?? '',
        required: true,
        multiline: true,
      ),
      ProfileField(
        'score',
        'Score (0–100)',
        value: '${row?['score'] ?? ''}',
        required: true,
        number: true,
      ),
      ProfileField(
        'visibility',
        'Visibility',
        value: row?['private'] == true ? 'Private' : 'Public',
        options: const ['Public', 'Private'],
      ),
    ],
  );

  Future<ProfilePage> loadDiscussions(
    ProfileSubject subject,
    int page,
    String? filter,
  ) async {
    final comments = filter == 'Comments';
    final subscribed = filter == 'Subscribed';
    final query = comments
        ? 'threadComments(userId:\$id,sort:[ID_DESC]){id threadId comment createdAt user{$_userFields} thread{id title}}'
        : 'threads(${subscribed ? 'subscribed:true' : r'userId:$id'},sort:[ID_DESC]){$_threadFields}';
    final data = await _request(
      'query(\$page:Int!${subscribed ? '' : r',$id:Int!'}){Page(page:\$page,perPage:$_pageSize){'
      'pageInfo{hasNextPage} $query}}',
      {'page': page, if (!subscribed) 'id': int.parse(subject.profile.id)},
    );
    final result = data['Page'] as _Json;
    return ProfilePage(
      items: comments
          ? [
              for (final row in _maps(result['threadComments']))
                ProfileItem(
                  title: row['thread']?['title'] as String? ?? 'Forum comment',
                  body: row['comment'] as String?,
                  subtitle: _date(row['createdAt']),
                  detail: (page) =>
                      _threadDetail(row['threadId'] as int, subject, page),
                ),
            ]
          : [
              for (final row in _maps(result['threads']))
                _threadItem(row, subject),
            ],
      actions: [if (subject.isViewer && !comments) _threadAction()],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }

  ProfileItem _threadItem(
    _Json row,
    ProfileSubject subject, {
    bool detail = false,
  }) {
    final id = row['id'] as int;
    final owned = row['userId']?.toString() == subject.viewerId;
    final subscribed = row['isSubscribed'] == true;
    return ProfileItem(
      title: row['title'] as String,
      body: detail ? row['body'] as String? : null,
      subtitle:
          '${row['user']?['name'] ?? ''} · ${row['replyCount'] ?? 0} replies',
      userId: row['userId']?.toString(),
      url: row['siteUrl'] as String?,
      detail: detail ? null : (page) => _threadDetail(id, subject, page),
      actions: [
        if (detail) _like(id, 'THREAD', row['isLiked'] == true),
        if (detail && row['isLocked'] != true) _commentAction(id),
        if (detail)
          profileAction(
            subscribed
                ? ProfileActionKind.unsubscribe
                : ProfileActionKind.subscribe,
            subscribed ? 'Unsubscribe' : 'Subscribe',
            (_) => _request(
              r'mutation($id:Int!,$on:Boolean!){ToggleThreadSubscription(threadId:$id,subscribe:$on){id}}',
              {'id': id, 'on': !subscribed},
            ),
          ),
        if (owned) _threadAction(row),
        if (owned) _delete('Thread', id, 'Delete thread'),
      ],
    );
  }

  Future<ProfilePage> _threadDetail(
    int id,
    ProfileSubject subject,
    int page,
  ) async {
    final data = await _request(
      'query(\$id:Int!,\$page:Int!){${page == 1 ? 'Thread(id:\$id){$_threadFields}' : ''}'
      'Page(page:\$page,perPage:$_pageSize){pageInfo{hasNextPage}'
      'threadComments(threadId:\$id,sort:[ID]){id userId comment createdAt isLiked isLocked likeCount'
      ' user{$_userFields} childComments}}}',
      {'id': id, 'page': page},
    );
    final result = data['Page'] as _Json;
    return ProfilePage(
      items: [
        if (page == 1)
          _threadItem(data['Thread'] as _Json, subject, detail: true),
        for (final row in _maps(result['threadComments']))
          ..._comments(row, id, subject),
      ],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }

  Iterable<ProfileItem> _comments(
    _Json row,
    int thread,
    ProfileSubject subject,
  ) sync* {
    final id = row['id'] as int;
    final owned = row['userId']?.toString() == subject.viewerId;
    yield ProfileItem(
      title: row['user']?['name'] as String? ?? 'Comment',
      body: row['comment'] as String?,
      subtitle: '${_date(row['createdAt'])} · ${row['likeCount'] ?? 0} likes',
      userId: row['userId']?.toString(),
      image: row['user']?['avatar']?['large'] as String?,
      actions: [
        _like(id, 'THREAD_COMMENT', row['isLiked'] == true),
        if (row['isLocked'] != true) _commentAction(thread, parentId: id),
        if (owned) _commentAction(thread, row: row),
        if (owned) _delete('ThreadComment', id, 'Delete comment'),
      ],
    );
    for (final child in _maps(row['childComments'])) {
      if (child['id'] is int) yield* _comments(child, thread, subject);
    }
  }

  ProfileAction _threadAction([_Json? row]) => profileAction(
    row == null ? ProfileActionKind.post : ProfileActionKind.edit,
    row == null ? 'Create thread' : 'Edit thread',
    (values) => _request(
      r'''mutation($id:Int,$title:String!,$body:String!,$categories:[Int]){
        SaveThread(id:$id,title:$title,body:$body,categories:$categories){id}
      }''',
      {
        'id': row?['id'],
        'title': values['title'],
        'body': values['body'],
        if (values['category']?.isNotEmpty ?? false)
          'categories': [_number(values['category'], min: 1)],
      },
    ),
    [
      ProfileField(
        'title',
        'Title',
        value: row?['title'] as String? ?? '',
        required: true,
        maxLength: 120,
      ),
      ProfileField(
        'body',
        'Post',
        value: row?['body'] as String? ?? '',
        required: true,
        multiline: true,
        maxLength: 30000,
      ),
      ProfileField(
        'category',
        'Forum category ID',
        value: _maps(row?['categories']).firstOrNull?['id']?.toString() ?? '',
        number: true,
      ),
    ],
  );

  ProfileAction _commentAction(
    int thread, {
    int? parentId,
    _Json? row,
  }) => profileAction(
    row == null ? ProfileActionKind.reply : ProfileActionKind.edit,
    row == null ? 'Reply' : 'Edit comment',
    (values) => _request(
      r'mutation($id:Int,$thread:Int!,$parent:Int,$text:String!){SaveThreadComment(id:$id,threadId:$thread,parentCommentId:$parent,comment:$text){id}}',
      {
        'id': row?['id'],
        'thread': thread,
        'parent': parentId,
        'text': values['text'],
      },
    ),
    [
      ProfileField(
        'text',
        'Comment',
        value: row?['comment'] as String? ?? '',
        required: true,
        multiline: true,
        maxLength: 12000,
      ),
    ],
  );
}
