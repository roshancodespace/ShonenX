import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';

class _DownloadPrefs extends DownloadPrefsNotifier {
  @override
  Future<DownloadPrefs> build() async => const DownloadPrefs(downloadPath: '/');
}

class _Repository extends Fake implements DownloadRepository {
  final startup = Completer<List<DownloadTask>>();
  final queuedIds = <int>[];

  @override
  Future<List<DownloadTask>> getUnfinishedTasks() => startup.future;

  @override
  Future<void> putTask(DownloadTask task) async => queuedIds.add(task.id);

  @override
  Future<DownloadTask?> getTaskById(int id) async => null;
}

void main() {
  test(
    'a batch can queue downloads without a Downloads screen listener',
    () async {
      final repository = _Repository();
      final container = ProviderContainer.test(
        overrides: [
          downloadRepositoryProvider.overrideWithValue(repository),
          downloadPrefsProvider.overrideWith(_DownloadPrefs.new),
        ],
      );
      final manager = container.read(downloadManagerProvider.notifier);
      final first = manager.startDownload(
        DownloadTask()
          ..id = 1
          ..isManga = true,
      );

      await container.pump();
      expect(repository.queuedIds, isEmpty);
      repository.startup.complete([]);
      await first;

      await container.pump();
      await manager.startDownload(
        DownloadTask()
          ..id = 2
          ..isManga = true,
      );

      expect(repository.queuedIds, [1, 2]);
      expect(container.read(downloadManagerProvider.notifier), same(manager));
    },
  );
}
