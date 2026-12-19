import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/core/shell/shell_floating_insets.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/app_split_button.dart';

enum _TestDownload { single, failing, batch }

class DebugDownloadButton extends ConsumerStatefulWidget {
  const DebugDownloadButton({super.key});

  @override
  ConsumerState<DebugDownloadButton> createState() =>
      _DebugDownloadButtonState();
}

class _DebugDownloadButtonState extends ConsumerState<DebugDownloadButton> {
  static const _testUrl =
      'https://avtshare01.rz.tu-ilmenau.de/avt-vqdb-uhd-1/test_1/segments/bigbuck_bunny_8bit_15000kbps_1080p_60.0fps_h264.mp4';

  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: ShellFloatingInsets.of(context).bottom),
      child: SizedBox(
        height: 56,
        child: AppSplitButton<_TestDownload>(
          label: 'Test',
          icon: Icons.add_rounded,
          isLoading: _busy,
          onPressed: () => _addDownloads(_TestDownload.single),
          onSelected: _addDownloads,
          items: const [
            AppSplitButtonItem(
              value: _TestDownload.single,
              label: 'Add Test Download',
            ),
            AppSplitButtonItem(
              value: _TestDownload.failing,
              label: 'Fail Download on Purpose',
            ),
            AppSplitButtonItem(
              value: _TestDownload.batch,
              label: 'Start 10 Random Downloads',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addDownloads(_TestDownload mode) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final manager = ref.read(downloadManagerProvider.notifier);
      final customPath = ref.read(downloadPrefsProvider).value?.downloadPath;
      final path = customPath == null || customPath.isEmpty
          ? await ref
                .read(downloadPrefsProvider.notifier)
                .getDefaultDownloadPath()
          : customPath;
      await Directory(path).create(recursive: true);

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final count = mode == _TestDownload.batch ? 10 : 1;
      final random = Random();
      for (var episode = 1; episode <= count && mounted; episode++) {
        final id = random.nextInt(9999);
        final (fileName, mediaId, url) = switch (mode) {
          _TestDownload.single => (
            'TestVideo_$timestamp.mp4',
            'test_media',
            _testUrl,
          ),
          _TestDownload.failing => (
            'FailTest_$timestamp.mp4',
            'test_fail_media',
            'https://invalid.local/nonexistent_$timestamp.mp4',
          ),
          _TestDownload.batch => (
            'BatchTest_${timestamp}_${episode}_$id.mp4',
            'test_batch_$id',
            _testUrl,
          ),
        };
        await manager.startDownload(
          DownloadTask()
            ..url = url
            ..mediaId = mediaId
            ..episodeNumber = episode.toDouble()
            ..fileName = fileName
            ..savePath = p.join(path, fileName),
        );
      }

      if (mounted) {
        AppSnackbar.info(context, switch (mode) {
          _TestDownload.single => 'Started test download',
          _TestDownload.failing => 'Started failing test download',
          _TestDownload.batch => 'Queued $count random test downloads',
        });
      }
    } catch (error) {
      if (mounted) {
        AppSnackbar.info(context, 'Could not queue test downloads: $error');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
