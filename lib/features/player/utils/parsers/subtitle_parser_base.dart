import 'package:shonenx/features/player/utils/subtitle_cue.dart';

abstract class BaseSubtitleParser {
  const BaseSubtitleParser();

  List<SubtitleCue> parse(String content);

  (Duration, Duration) cueTimes(RegExpMatch match) => (
    parseDuration(match[1], match[2], match[3], match[4]),
    parseDuration(match[5], match[6], match[7], match[8]),
  );

  Duration parseDuration(
    String? hours,
    String? minutes,
    String? seconds,
    String? fraction,
  ) => Duration(
    hours: int.tryParse(hours ?? '') ?? 0,
    minutes: int.tryParse(minutes ?? '') ?? 0,
    seconds: int.tryParse(seconds ?? '') ?? 0,
    milliseconds: int.tryParse(fraction?.padRight(3, '0') ?? '') ?? 0,
  );
}
