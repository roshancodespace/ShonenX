import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/insights/activity_session.dart';
import 'package:shonenx/features/insights/insights_repository.dart';

void main() {
  test(
    'legacy history survives the activity schema upgrade and clear',
    () async {
      final config = File('.dart_tool/package_config.json').absolute;
      final packages =
          jsonDecode(config.readAsStringSync())['packages'] as List;
      final isarPackage = packages.firstWhere(
        (package) => package['name'] == 'isar_community_flutter_libs',
      );
      final packageRoot = Directory.fromUri(
        config.uri.resolve(isarPackage['rootUri'] as String),
      );
      final nativeLibrary = packageRoot.uri
          .resolve('linux/libisar.so')
          .toFilePath();
      await Isar.initializeIsarCore(libraries: {Abi.current(): nativeLibrary});
      final directory = await Directory.systemTemp.createTemp(
        'shonenx-activity',
      );
      Isar? db;
      try {
        db = await Isar.open(
          [HistoryEntrySchema],
          directory: directory.path,
          inspector: false,
        );
        final history = HistoryEntry()
          ..mediaType = 'anime'
          ..mediaId = 'legacy'
          ..mediaTitle = 'Legacy'
          ..itemNumber = 1
          ..progress = 12000
          ..total = 60000;
        final oldDb = db;
        await oldDb.writeTxn(() => oldDb.historyEntrys.put(history));
        await oldDb.close();

        final upgraded = await Isar.open(
          [HistoryEntrySchema, ActivitySessionSchema],
          directory: directory.path,
          inspector: false,
        );
        db = upgraded;
        expect(await upgraded.historyEntrys.count(), 1);
        expect(await upgraded.activitySessions.count(), 0);
        final row = ActivitySession()
          ..key = 'session:0'
          ..sessionId = 'session'
          ..mediaKey = 'qualified'
          ..mediaType = 'anime'
          ..title = 'Title'
          ..localDay = '2026-12-28'
          ..startedAt = DateTime(2026, 12, 28)
          ..endedAt = DateTime(2026, 12, 28, 0, 0, 1)
          ..activeDurationMs = 1000;
        await upgraded.writeTxn(() => upgraded.activitySessions.putByKey(row));
        await upgraded.writeTxn(
          () => upgraded.activitySessions.putByKey(
            ActivitySession.fromBackupMap(row.toBackupMap())
              ..activeDurationMs = 2000,
          ),
        );
        expect(await upgraded.activitySessions.count(), 1);
        expect(
          (await upgraded.activitySessions.getByKey(row.key))!.activeDurationMs,
          2000,
        );
        await InsightsRepository(upgraded, enabled: true).clear();
        expect(await upgraded.activitySessions.count(), 0);
        expect(await upgraded.historyEntrys.count(), 1);
      } finally {
        await db?.close(deleteFromDisk: true);
        await directory.delete(recursive: true);
      }
    },
    skip: !Platform.isLinux,
  );
}
