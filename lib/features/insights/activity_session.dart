import 'package:isar_community/isar.dart';

part 'activity_session.g.dart';

@collection
class ActivitySession {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String key;
  late String sessionId;
  late String mediaKey;
  late String mediaType;
  String? originJson;
  String? externalIdsJson;
  String? itemId;
  int? season;
  double? itemNumber;
  late String title;
  String? cover;
  List<String> genres = [];
  late String localDay;
  late DateTime startedAt;
  late DateTime endedAt;
  int activeDurationMs = 0;
  int contentConsumedMs = 0;
  int pagesRead = 0;
  bool completed = false;

  Map<String, dynamic> toBackupMap() => {
    'key': key,
    'sessionId': sessionId,
    'mediaKey': mediaKey,
    'mediaType': mediaType,
    'originJson': originJson,
    'externalIdsJson': externalIdsJson,
    'itemId': itemId,
    'season': season,
    'itemNumber': itemNumber,
    'title': title,
    'cover': cover,
    'genres': genres,
    'localDay': localDay,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': endedAt.toUtc().toIso8601String(),
    'activeDurationMs': activeDurationMs,
    'contentConsumedMs': contentConsumedMs,
    'pagesRead': pagesRead,
    'completed': completed,
  };

  factory ActivitySession.fromBackupMap(Map<String, dynamic> map) =>
      ActivitySession()
        ..key = map['key'] as String
        ..sessionId = map['sessionId'] as String
        ..mediaKey = map['mediaKey'] as String
        ..mediaType = map['mediaType'] as String
        ..originJson = map['originJson'] as String?
        ..externalIdsJson = map['externalIdsJson'] as String?
        ..itemId = map['itemId'] as String?
        ..season = map['season'] as int?
        ..itemNumber = (map['itemNumber'] as num?)?.toDouble()
        ..title = map['title'] as String
        ..cover = map['cover'] as String?
        ..genres = List<String>.from(map['genres'] as List? ?? [])
        ..localDay = map['localDay'] as String
        ..startedAt = DateTime.parse(map['startedAt'] as String)
        ..endedAt = DateTime.parse(map['endedAt'] as String)
        ..activeDurationMs = map['activeDurationMs'] as int
        ..contentConsumedMs = map['contentConsumedMs'] as int
        ..pagesRead = map['pagesRead'] as int
        ..completed = map['completed'] as bool;

  ActivitySession();
}
