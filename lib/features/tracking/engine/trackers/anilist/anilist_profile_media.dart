part of 'anilist_profile_adapter.dart';

const _listStates = [
  'CURRENT',
  'PLANNING',
  'COMPLETED',
  'DROPPED',
  'PAUSED',
  'REPEATING',
];

mixin _AnilistMedia on ProfileAdapter implements _AnilistProfileApi {
  Future<ProfilePage> loadLists(
    ProfileSubject subject,
    int page,
    String? filter,
    String query,
  ) async {
    final manga = filter == 'Manga';
    final data = await _request(
      'query(\$id:Int!,\$type:MediaType!,\$chunk:Int!){'
      'MediaListCollection(userId:\$id,type:\$type,chunk:\$chunk,perChunk:50){hasNextChunk'
      ' lists {name isCustomList entries {id status score(format:POINT_100) progress'
      ' progressVolumes repeat notes private'
      ' startedAt {year month day} completedAt {year month day} media{$_mediaFields}}}}}',
      {
        'id': int.parse(subject.profile.id),
        'type': manga ? 'MANGA' : 'ANIME',
        'chunk': page,
      },
    );
    final collection = data['MediaListCollection'] as _Json;
    final items = <ProfileItem>[];
    for (final list in _maps(collection['lists'])) {
      for (final entry in _maps(list['entries'])) {
        final media = _media(entry['media']);
        if (media == null) continue;
        final title = media.title.getPreferedTitle;
        if (query.isNotEmpty &&
            !title.toLowerCase().contains(query.toLowerCase())) {
          continue;
        }
        final progress = entry['progress'] as int? ?? 0;
        items.add(
          ProfileItem(
            title: title,
            subtitle: [
              list['name'] as String? ?? _label(entry['status']),
              if (progress > 0) '$progress ${manga ? 'chapters' : 'episodes'}',
              if ((entry['score'] as num? ?? 0) > 0)
                '★ ${entry['score']} / 100',
              if (entry['private'] == true) 'Private',
            ].join(' · '),
            image: media.cover,
            media: media,
            body: subject.isViewer ? entry['notes'] as String? : null,
            actions: [if (subject.isViewer) _editListItem(entry, manga)],
          ),
        );
      }
    }
    return ProfilePage(
      items: items,
      hasNextPage: collection['hasNextChunk'] == true,
    );
  }

  ProfileAction _editListItem(_Json entry, bool manga) => profileAction(
    ProfileActionKind.edit,
    'Edit list entry',
    (values) => _request(
      r'''mutation($id:Int!,$status:MediaListStatus!,$progress:Int,$volumes:Int,
        $score:Int,$repeat:Int,$notes:String,$private:Boolean,$started:FuzzyDateInput,
        $completed:FuzzyDateInput){
        SaveMediaListEntry(id:$id,status:$status,progress:$progress,progressVolumes:$volumes,
          scoreRaw:$score,repeat:$repeat,notes:$notes,private:$private,
          startedAt:$started,completedAt:$completed){id}
      }''',
      {
        'id': entry['id'],
        'status': values['status'],
        'progress': _number(values['progress']),
        if (manga) 'volumes': _number(values['volumes']),
        'score': _number(values['score'], max: 100),
        'repeat': _number(values['repeat']),
        'notes': values['notes'],
        'private': values['visibility'] == 'Private',
        'started': _parseFuzzyDate(values['started']),
        'completed': _parseFuzzyDate(values['completed']),
      },
    ),
    [
      ProfileField(
        'status',
        'Status',
        value: entry['status'] as String,
        options: _listStates,
      ),
      ProfileField(
        'progress',
        manga ? 'Chapters read' : 'Episodes watched',
        value: '${entry['progress'] ?? 0}',
        number: true,
      ),
      if (manga)
        ProfileField(
          'volumes',
          'Volumes read',
          value: '${entry['progressVolumes'] ?? 0}',
          number: true,
        ),
      ProfileField(
        'score',
        'Score (0–100)',
        value: '${(entry['score'] as num? ?? 0).round()}',
        number: true,
      ),
      ProfileField(
        'repeat',
        manga ? 'Rereads' : 'Rewatches',
        value: '${entry['repeat'] ?? 0}',
        number: true,
      ),
      ProfileField(
        'notes',
        'Notes',
        value: entry['notes'] as String? ?? '',
        multiline: true,
        maxLength: 6000,
      ),
      ProfileField(
        'visibility',
        'Visibility',
        value: entry['private'] == true ? 'Private' : 'Public',
        options: const ['Public', 'Private'],
      ),
      ProfileField(
        'started',
        'Start date (YYYY-MM-DD)',
        value: _fuzzyDate(entry['startedAt']),
      ),
      ProfileField(
        'completed',
        'Finish date (YYYY-MM-DD)',
        value: _fuzzyDate(entry['completedAt']),
      ),
    ],
  );

  Future<ProfilePage> loadFavorites(
    ProfileSubject subject,
    int page,
    String? filter,
    String query,
  ) async {
    final category = (filter ?? 'Anime').toLowerCase();
    final mediaCategory = category == 'anime' || category == 'manga';
    final scalar = switch (category) {
      'anime' || 'manga' => category,
      'characters' => 'character',
      'studios' => 'studio',
      _ => 'staff',
    };
    final fields = mediaCategory
        ? _mediaFields
        : switch (category) {
            'studios' => 'id name siteUrl',
            _ => 'id name { full } image { large } siteUrl',
          };
    if (query.isNotEmpty && subject.isViewer) {
      final field = mediaCategory ? 'media' : category;
      final data = await _request(
        'query(\$page:Int!,\$search:String!){Page(page:\$page,perPage:$_pageSize){'
        'pageInfo{hasNextPage} $field(search:\$search${mediaCategory ? ',type:${category.toUpperCase()}' : ''})'
        '{$fields isFavourite}}}',
        {'page': page, 'search': query},
      );
      final result = data['Page'] as _Json;
      return ProfilePage(
        items: [
          for (final row in _maps(result[field]))
            _favoriteRow(row, mediaCategory, [
              profileAction(
                row['isFavourite'] == true
                    ? ProfileActionKind.unfavorite
                    : ProfileActionKind.favorite,
                row['isFavourite'] == true ? 'Remove favorite' : 'Add favorite',
                (_) => _toggleFavorite(scalar, row['id'] as int),
              ),
            ]),
        ],
        hasNextPage: result['pageInfo']['hasNextPage'] == true,
      );
    }
    final data = await _request(
      'query(\$id:Int!,\$page:Int!){User(id:\$id){favourites{'
      '$category(page:\$page,perPage:$_pageSize){pageInfo{hasNextPage} edges{favouriteOrder node{$fields}}}}}}',
      {'id': int.parse(subject.profile.id), 'page': page},
    );
    final result = data['User']?['favourites']?[category] as _Json?;
    final edges = _maps(result?['edges']);
    return ProfilePage(
      items: [
        for (var index = 0; index < edges.length; index++)
          _favoriteItem(edges, index, scalar, mediaCategory, subject.isViewer),
      ],
      hasNextPage: result?['pageInfo']?['hasNextPage'] == true,
    );
  }

  ProfileItem _favoriteItem(
    List<_Json> edges,
    int index,
    String field,
    bool mediaCategory,
    bool editable,
  ) {
    final edge = edges[index];
    final row = edge['node'] as _Json;
    return _favoriteRow(row, mediaCategory, [
      if (editable)
        profileAction(
          ProfileActionKind.unfavorite,
          'Remove favorite',
          (_) => _toggleFavorite(field, row['id'] as int),
        ),
      if (editable && index > 0)
        _reorderFavorite(field, edges, index, index - 1, true),
      if (editable && index + 1 < edges.length)
        _reorderFavorite(field, edges, index, index + 1, false),
    ]);
  }

  ProfileItem _favoriteRow(
    _Json row,
    bool mediaCategory,
    List<ProfileAction> actions,
  ) {
    final media = mediaCategory ? _media(row) : null;
    final name = row['name'];
    return ProfileItem(
      title:
          media?.title.getPreferedTitle ??
          (name is Map ? name['full'] : name)?.toString() ??
          'Favorite',
      image: media?.cover ?? row['image']?['large'] as String?,
      url: row['siteUrl'] as String?,
      media: media,
      actions: actions,
    );
  }

  Future<_Json> _toggleFavorite(String field, int id) => _request(
    'mutation(\$id:Int!){ToggleFavourite(${field}Id:\$id){__typename}}',
    {'id': id},
  );

  ProfileAction _reorderFavorite(
    String field,
    List<_Json> edges,
    int fromIndex,
    int toIndex,
    bool up,
  ) => profileAction(
    up ? ProfileActionKind.moveUp : ProfileActionKind.moveDown,
    up ? 'Move up' : 'Move down',
    (_) {
      final reordered = [...edges];
      final moved = reordered.removeAt(fromIndex);
      reordered.insert(toIndex, moved);
      return _request(
        'mutation(\$ids:[Int!]!,\$order:[Int!]!){'
        'UpdateFavouriteOrder(${field}Ids:\$ids,${field}Order:\$order){__typename}}',
        {
          'ids': [for (final edge in reordered) edge['node']['id']],
          'order': [for (var i = 0; i < reordered.length; i++) i + 1],
        },
      );
    },
  );

  Future<ProfilePage> loadStats(ProfileSubject subject, String? filter) async {
    final manga = filter == 'Manga';
    final kind = manga ? 'manga' : 'anime';
    const metrics = 'count meanScore';
    final data = await _request(
      'query(\$id:Int!){User(id:\$id){statistics{$kind{'
      '$metrics ${manga ? 'chaptersRead volumesRead' : 'minutesWatched episodesWatched'}'
      ' formats{format $metrics} statuses{status $metrics} scores{score count}'
      ' releaseYears{releaseYear $metrics} genres(limit:15){genre $metrics}'
      ' tags(limit:15){tag{name} $metrics} staff(limit:15){staff{name{full}} $metrics}'
      '${manga ? '' : ' studios(limit:15){studio{name} $metrics} voiceActors(limit:15){voiceActor{name{full}} $metrics}'}'
      '}}}}',
      {'id': int.parse(subject.profile.id)},
    );
    final stats = data['User']?['statistics']?[kind] as _Json?;
    if (stats == null) return const ProfilePage();
    final hours = ((stats['minutesWatched'] as num? ?? 0) / 60).toStringAsFixed(
      0,
    );
    List<ProfileStatEntry> entriesFor(
      String key,
      String field, {
      required bool ascendingKey,
      int limit = 5,
    }) {
      final rows = [..._maps(stats[key])];
      if (rows.isEmpty) return const [];
      if (ascendingKey) {
        rows.sort(
          (a, b) =>
              ((a[field] as num?) ?? 0).compareTo((b[field] as num?) ?? 0),
        );
      } else {
        rows.sort(
          (a, b) =>
              ((b['count'] as num?) ?? 0).compareTo((a['count'] as num?) ?? 0),
        );
      }
      return [
        for (final row in rows.take(limit))
          (
            label: _statName(row[field]),
            value: (row['count'] as num?) ?? 0,
            meta: row['meanScore'] == null ? null : '${row['meanScore']}★',
          ),
      ];
    }

    return ProfilePage(
      items: [
        ProfileItem(
          title: '${manga ? 'Manga' : 'Anime'} overview',
          statKind: ProfileStatKind.summary,
          statEntries: [
            (label: 'Titles', value: (stats['count'] as num?) ?? 0, meta: null),
            (
              label: 'Mean score',
              value: (stats['meanScore'] as num?) ?? 0,
              meta: 'score',
            ),
            if (manga) ...[
              (
                label: 'Chapters',
                value: (stats['chaptersRead'] as num?) ?? 0,
                meta: null,
              ),
              (
                label: 'Volumes',
                value: (stats['volumesRead'] as num?) ?? 0,
                meta: null,
              ),
            ] else ...[
              (
                label: 'Episodes',
                value: (stats['episodesWatched'] as num?) ?? 0,
                meta: null,
              ),
              (
                label: 'Hours',
                value: num.tryParse(hours) ?? 0,
                meta: '${hours}h',
              ),
            ],
          ],
        ),
        for (final (key, label, field, isChart) in const [
          ('scores', 'Score distribution', 'score', true),
          ('releaseYears', 'Release years', 'releaseYear', true),
          ('formats', 'Formats', 'format', false),
          ('statuses', 'List status', 'status', false),
          ('genres', 'Genres', 'genre', false),
          ('tags', 'Tags', 'tag', false),
          ('studios', 'Studios', 'studio', false),
          ('staff', 'Staff', 'staff', false),
          ('voiceActors', 'Voice actors', 'voiceActor', false),
        ])
          if (_maps(stats[key]).isNotEmpty)
            ProfileItem(
              title: label,
              subtitle: isChart
                  ? null
                  : entriesFor(
                      key,
                      field,
                      ascendingKey: false,
                      limit: 2,
                    ).map((e) => '${e.label} (${e.value})').join(' · '),
              statKind: isChart ? ProfileStatKind.columns : null,
              statEntries: isChart
                  ? entriesFor(key, field, ascendingKey: true, limit: 10)
                  : const [],
              detail: (_) async {
                final rows = [..._maps(stats[key])];
                if (isChart) {
                  rows.sort(
                    (a, b) => ((b[field] as num?) ?? 0).compareTo(
                      (a[field] as num?) ?? 0,
                    ),
                  );
                } else {
                  rows.sort(
                    (a, b) => ((b['count'] as num?) ?? 0).compareTo(
                      (a['count'] as num?) ?? 0,
                    ),
                  );
                }
                return ProfilePage(
                  items: [
                    for (final row in rows)
                      ProfileItem(
                        title: _statName(row[field]),
                        subtitle:
                            '${row['count']} titles${row['meanScore'] == null ? '' : ' · ${row['meanScore']} mean score'}',
                      ),
                  ],
                );
              },
            ),
      ],
    );
  }
}

String _statName(dynamic value) {
  if (value is Map) {
    final name = value['name'];
    return name is Map
        ? name['full']?.toString() ?? ''
        : name?.toString() ?? '';
  }
  final text = value?.toString() ?? '';
  return text == text.toUpperCase() ? _label(text) : text;
}

int _number(String? value, {int min = 0, int? max}) {
  if (value == null || value.isEmpty) return min;
  final parsed = int.tryParse(value);
  if (parsed == null || parsed < min || (max != null && parsed > max)) {
    throw FormatException(
      max == null
          ? 'Enter a whole number of at least $min.'
          : 'Enter a whole number from $min to $max.',
    );
  }
  return parsed;
}

String _fuzzyDate(dynamic value) {
  if (value is! Map || value['year'] == null) return '';
  return [
    value['year'],
    value['month'],
    value['day'],
  ].whereType<int>().map((value) => value.toString().padLeft(2, '0')).join('-');
}

_Json _parseFuzzyDate(String? value) {
  if (value == null || value.isEmpty) {
    return {'year': null, 'month': null, 'day': null};
  }
  final match = RegExp(
    r'^(\d{4})(?:-(\d{2})(?:-(\d{2}))?)?$',
  ).firstMatch(value);
  if (match == null) {
    throw const FormatException(
      'Enter a date as YYYY, YYYY-MM, or YYYY-MM-DD.',
    );
  }
  final year = int.parse(match[1]!);
  final month = int.tryParse(match[2] ?? '');
  final day = int.tryParse(match[3] ?? '');
  final date = DateTime(year, month ?? 1, day ?? 1);
  if (date.year != year ||
      date.month != (month ?? 1) ||
      date.day != (day ?? 1)) {
    throw const FormatException('Enter a valid date.');
  }
  return {'year': year, 'month': month, 'day': day};
}
