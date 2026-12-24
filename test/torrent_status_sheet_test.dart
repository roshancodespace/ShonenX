import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' show TorrentStats;
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/player/presentation/widgets/torrent_status_sheet.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

void main() {
  test('torrent data sizes use appropriate units', () {
    expect(formatTorrentBytes(0), '0 B');
    expect(formatTorrentBytes(1024), '1.0 KiB');
    expect(formatTorrentBytes(1024 * 1024 * 1024), '1.0 GiB');
  });

  testWidgets('torrent details show real zero values and omit unavailable metrics', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsStyleProvider.overrideWithValue(SettingsStyle.classic)],
        child: MaterialApp(
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TorrentStatusDetails(
                stats: TorrentStats(
                  peers: 0,
                  seeders: 2,
                  downloadBytesPerSecond: 1024,
                  loadedBytes: 2048,
                  torrentBytes: 4096,
                  preloadedBytes: 1,
                  preloadSize: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Active peers'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Upload'), findsNothing);
    expect(find.text('50%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
