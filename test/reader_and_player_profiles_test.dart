import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/features/reader/novel/novel_reader_prefs.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/models/performance_profile.dart';

void main() {
  test('performance presets leave unrelated settings intact', () {
    final reader = const ReaderPrefState(direction: ReaderDirection.rtl)
        .withPerformanceProfile(PerformanceProfile.efficient);
    expect(reader.direction, ReaderDirection.rtl);
    expect(reader.preloadPagesCount, 1);
    expect(reader.performanceProfile, PerformanceProfile.efficient);

    final player = const MediaKitPrefs(hwdec: 'auto-safe')
        .withPerformanceProfile(PerformanceProfile.performance);
    expect(player.hwdec, 'auto-safe');
    expect(player.maxBuffer, const Duration(seconds: 60));
    expect(player.performanceProfile, PerformanceProfile.performance);
  });

  test('novel overrides keep unspecified defaults', () {
    final prefs = const NovelReaderPrefs(fontSize: 22, serif: true)
        .withOverrides({'lineHeight': 2.0});
    expect(prefs.fontSize, 22);
    expect(prefs.serif, isTrue);
    expect(prefs.lineHeight, 2.0);
  });
}
