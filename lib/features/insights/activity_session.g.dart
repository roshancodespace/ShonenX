// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_session.dart';

// coverage:ignore-file
// ignore_for_file: unnecessary_cast, invalid_use_of_protected_member

extension GetActivitySessionCollection on Isar {
  IsarCollection<ActivitySession> get activitySessions => this.collection();
}

const ActivitySessionSchema = CollectionSchema(
  name: r'ActivitySession',
  id: 2294551531891741672,
  properties: {
    r'activeDurationMs': PropertySchema(
      id: 0,
      name: r'activeDurationMs',
      type: IsarType.long,
    ),
    r'completed': PropertySchema(
      id: 1,
      name: r'completed',
      type: IsarType.bool,
    ),
    r'contentConsumedMs': PropertySchema(
      id: 2,
      name: r'contentConsumedMs',
      type: IsarType.long,
    ),
    r'cover': PropertySchema(id: 3, name: r'cover', type: IsarType.string),
    r'endedAt': PropertySchema(
      id: 4,
      name: r'endedAt',
      type: IsarType.dateTime,
    ),
    r'externalIdsJson': PropertySchema(
      id: 5,
      name: r'externalIdsJson',
      type: IsarType.string,
    ),
    r'genres': PropertySchema(
      id: 6,
      name: r'genres',
      type: IsarType.stringList,
    ),
    r'itemId': PropertySchema(id: 7, name: r'itemId', type: IsarType.string),
    r'itemNumber': PropertySchema(
      id: 8,
      name: r'itemNumber',
      type: IsarType.double,
    ),
    r'key': PropertySchema(id: 9, name: r'key', type: IsarType.string),
    r'localDay': PropertySchema(
      id: 10,
      name: r'localDay',
      type: IsarType.string,
    ),
    r'mediaKey': PropertySchema(
      id: 11,
      name: r'mediaKey',
      type: IsarType.string,
    ),
    r'mediaType': PropertySchema(
      id: 12,
      name: r'mediaType',
      type: IsarType.string,
    ),
    r'originJson': PropertySchema(
      id: 13,
      name: r'originJson',
      type: IsarType.string,
    ),
    r'pagesRead': PropertySchema(
      id: 14,
      name: r'pagesRead',
      type: IsarType.long,
    ),
    r'season': PropertySchema(id: 15, name: r'season', type: IsarType.long),
    r'sessionId': PropertySchema(
      id: 16,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'startedAt': PropertySchema(
      id: 17,
      name: r'startedAt',
      type: IsarType.dateTime,
    ),
    r'title': PropertySchema(id: 18, name: r'title', type: IsarType.string),
  },
  estimateSize: _activitySessionEstimateSize,
  serialize: _activitySessionSerialize,
  deserialize: _activitySessionDeserialize,
  deserializeProp: _activitySessionDeserializeProp,
  idName: r'id',
  indexes: {
    r'key': IndexSchema(
      id: -4906094122524121629,
      name: r'key',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'key',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},
  getId: _activitySessionGetId,
  getLinks: _activitySessionGetLinks,
  attach: _activitySessionAttach,
  version: '3.3.2',
);

int _activitySessionEstimateSize(
  ActivitySession object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.cover;
    if (value != null) bytesCount += 3 + value.length * 3;
  }
  {
    final value = object.externalIdsJson;
    if (value != null) bytesCount += 3 + value.length * 3;
  }
  bytesCount += 3 + object.genres.length * 3;
  for (final value in object.genres) {
    bytesCount += value.length * 3;
  }
  {
    final value = object.itemId;
    if (value != null) bytesCount += 3 + value.length * 3;
  }
  bytesCount += 3 + object.key.length * 3;
  bytesCount += 3 + object.localDay.length * 3;
  bytesCount += 3 + object.mediaKey.length * 3;
  bytesCount += 3 + object.mediaType.length * 3;
  {
    final value = object.originJson;
    if (value != null) bytesCount += 3 + value.length * 3;
  }
  bytesCount += 3 + object.sessionId.length * 3;
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _activitySessionSerialize(
  ActivitySession object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.activeDurationMs);
  writer.writeBool(offsets[1], object.completed);
  writer.writeLong(offsets[2], object.contentConsumedMs);
  writer.writeString(offsets[3], object.cover);
  writer.writeDateTime(offsets[4], object.endedAt);
  writer.writeString(offsets[5], object.externalIdsJson);
  writer.writeStringList(offsets[6], object.genres);
  writer.writeString(offsets[7], object.itemId);
  writer.writeDouble(offsets[8], object.itemNumber);
  writer.writeString(offsets[9], object.key);
  writer.writeString(offsets[10], object.localDay);
  writer.writeString(offsets[11], object.mediaKey);
  writer.writeString(offsets[12], object.mediaType);
  writer.writeString(offsets[13], object.originJson);
  writer.writeLong(offsets[14], object.pagesRead);
  writer.writeLong(offsets[15], object.season);
  writer.writeString(offsets[16], object.sessionId);
  writer.writeDateTime(offsets[17], object.startedAt);
  writer.writeString(offsets[18], object.title);
}

ActivitySession _activitySessionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ActivitySession()..id = id;
  object.activeDurationMs = reader.readLong(offsets[0]);
  object.completed = reader.readBool(offsets[1]);
  object.contentConsumedMs = reader.readLong(offsets[2]);
  object.cover = reader.readStringOrNull(offsets[3]);
  object.endedAt = reader.readDateTime(offsets[4]);
  object.externalIdsJson = reader.readStringOrNull(offsets[5]);
  object.genres = reader.readStringList(offsets[6]) ?? [];
  object.itemId = reader.readStringOrNull(offsets[7]);
  object.itemNumber = reader.readDoubleOrNull(offsets[8]);
  object.key = reader.readString(offsets[9]);
  object.localDay = reader.readString(offsets[10]);
  object.mediaKey = reader.readString(offsets[11]);
  object.mediaType = reader.readString(offsets[12]);
  object.originJson = reader.readStringOrNull(offsets[13]);
  object.pagesRead = reader.readLong(offsets[14]);
  object.season = reader.readLongOrNull(offsets[15]);
  object.sessionId = reader.readString(offsets[16]);
  object.startedAt = reader.readDateTime(offsets[17]);
  object.title = reader.readString(offsets[18]);
  return object;
}

P _activitySessionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readStringList(offset) ?? []) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readDoubleOrNull(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readString(offset)) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readLong(offset)) as P;
    case 15:
      return (reader.readLongOrNull(offset)) as P;
    case 16:
      return (reader.readString(offset)) as P;
    case 17:
      return (reader.readDateTime(offset)) as P;
    case 18:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _activitySessionGetId(ActivitySession object) => object.id;

List<IsarLinkBase<dynamic>> _activitySessionGetLinks(ActivitySession object) =>
    [];

void _activitySessionAttach(
  IsarCollection<dynamic> col,
  Id id,
  ActivitySession object,
) {
  object.id = id;
}

extension ActivitySessionByIndex on IsarCollection<ActivitySession> {
  Future<ActivitySession?> getByKey(String key) => getByIndex(r'key', [key]);
  Future<Id> putByKey(ActivitySession object) => putByIndex(r'key', object);
}
