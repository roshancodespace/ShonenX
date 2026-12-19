import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/domain/subtitle_prefs.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/providers/custom_subtitle_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_prefs_provider.dart';
import 'package:shonenx/features/player/utils/subtitle_parser.dart';
import 'package:shonenx/features/player/utils/subtitle_timeline.dart';

const _vtt =
    '\ufeffWEBVTT\r\n\r\n'
    'NOTE skip this block\r\n'
    '00:00.000 --> 00:01.000\r\n'
    'Ignored\r\n\r\n'
    'STYLE\r\n'
    '::cue(.sign) { color: #fe0; }\r\n\r\n'
    'top-sign\r\n'
    '00:01.000 --> 00:03.000 line:10%,start position:20%,line-left size:40% align:left\r\n'
    '<i.sign>A &amp; B</i>\r\n  Second&nbsp;line\r\n\r\n'
    '00:01.000 --> 00:04.000\r\n'
    'Dialogue';

void main() {
  test('default subtitle fill and outline use the app font and fallbacks', () {
    const appStyle = TextStyle(
      fontFamily: 'AppFont',
      fontFamilyFallback: ['FallbackFont'],
    );
    const prefs = SubtitlePrefs();
    final styles = [
      getSubtitleTextStyle(prefs, 24, appStyle: appStyle),
      getSubtitleStrokeStyle(prefs, 24, appStyle: appStyle)!,
      getSubtitleStrokeStyleInShadowForm(prefs, 24, appStyle: appStyle),
    ];
    for (final style in styles) {
      expect(style.fontFamily, 'AppFont');
      expect(style.fontFamilyFallback, ['FallbackFont']);
      expect(style.fontSize, 24);
      expect(style.fontWeight, FontWeight.w700);
    }
  });

  test('WebVTT keeps timing, spacing, markup, and cue box settings', () {
    final cues = SubtitleParser.parseString(_vtt);
    expect(cues, hasLength(2));
    final cue = cues.first;
    expect(cue.text, 'A & B\n  Second\u00a0line');
    expect(cue.runs.first.style.fontStyle, FontStyle.italic);
    expect(cue.runs.first.style.color, const Color(0xffffee00));
    expect(cue.vtt!.linePercent, 0.1);
    expect(cue.vtt!.position, 0.2);
    expect(cue.vtt!.size, 0.4);
    expect(cue.vtt!.align, TextAlign.left);
    expect(cue.withText('Translation').vtt, same(cue.vtt));
  });

  test('SRT sorts cues and decodes literal markup without stripping it', () {
    final cues = SubtitleParser.parseString(r'''
2
00:00:09,000 --> 00:00:10,000
Later

1
00:00:01,500 --> 00:00:02,000
{\an8}<b>&lt;sign&gt;</b><br>New line
''');
    expect(cues.first.start, const Duration(milliseconds: 1500));
    expect(cues.first.alignment, Alignment.topCenter);
    expect(cues.first.text, '<sign>\nNew line');
    expect(cues.first.runs.first.style.fontWeight, FontWeight.bold);
  });

  test(
    'ASS and SSA preserve named alignment, position and dialogue commas',
    () {
      final cues = SubtitleParser.parseString(r'''
[Script Info]
PlayResX: 640
PlayResY: 360
[V4 Styles]
Format: Name, Alignment, Italic
Style: Sign, 5, -1
[Events]
Format: Marked, Start, End, Style, Text
Dialogue: Marked=0,0:00:01.00,0:00:05.00,Sign,{\pos(160,36)}Hello, world\NSecond
Dialogue: Marked=0,0:00:01.00,0:00:05.00,Sign,{\p1}m 0 0 l 10 10
''');
      final cue = cues.single;
      expect(cue.alignment, Alignment.topLeft);
      expect(cue.position, const Offset(0.25, 0.1));
      expect(cue.text, 'Hello, world\nSecond');
      expect(cue.runs.single.style.fontStyle, FontStyle.italic);
    },
  );

  test(
    'timeline handles long overlaps, exact boundaries, and reverse seeks',
    () {
      const long = SubtitleCue(
        start: Duration.zero,
        end: Duration(minutes: 5),
        text: 'Long',
      );
      final short = [
        for (var i = 1; i <= 90; i++)
          SubtitleCue(
            start: Duration(seconds: i),
            end: Duration(seconds: i + 1),
            text: 'Cue $i',
          ),
      ];
      final timeline = SubtitleTimeline([...short.reversed, long]);
      final active = timeline.at(const Duration(seconds: 90));
      expect(active, [long, short.last]);
      expect(timeline.at(const Duration(milliseconds: 90500)), same(active));
      expect(timeline.at(const Duration(seconds: 91)), [long]);
      expect(timeline.at(const Duration(minutes: 5)), isEmpty);
      expect(timeline.at(const Duration(seconds: 1)), [long, short.first]);
    },
  );

  testWidgets('overlay positions a top sign inside letterboxed video', (
    tester,
  ) async {
    final engine = _TestEngine();
    addTearDown(engine.positionNotifier.dispose);
    addTearDown(engine.videoSizeNotifier.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          subtitlePrefsProvider.overrideWith(_TestPrefs.new),
          customSubtitleProvider.overrideWith(
            (ref) async => SubtitleParser.parseString(_vtt),
          ),
        ],
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(children: [CustomSubtitleOverlay(engine: engine)]),
          ),
        ),
      ),
    );
    await tester.pump();
    Finder cue(String text) => find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText() == text,
    );
    final sign = cue('A & B\n  Second\u00a0line');
    final dialogue = cue('Dialogue');
    expect(tester.getTopLeft(sign), const Offset(160, 140));
    expect(tester.getSize(sign).width, 320);
    expect(tester.getBottomLeft(dialogue).dy, 476);

    engine.positionNotifier.value = const Duration(seconds: 3);
    await tester.pump();
    expect(sign, findsNothing);
    expect(dialogue, findsOneWidget);
  });
}

class _TestPrefs extends SubtitlePrefsNotifier {
  @override
  SubtitlePrefs build() => const SubtitlePrefs(outlineSize: 0);
}

class _TestEngine implements VideoEngine, VideoFrameGeometry {
  @override
  final ValueNotifier<Duration> positionNotifier = ValueNotifier(
    const Duration(seconds: 2),
  );

  @override
  final ValueNotifier<Size> videoSizeNotifier = ValueNotifier(
    const Size(800, 400),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
