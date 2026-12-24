
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/engine/media_kit/mpv_engine_service.dart';
import 'package:shonenx/features/player/providers/mpv_engine_provider.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

/// Ensures the Android `libmpv.so` engine is downloaded before mounting [child]
/// when [PlayerType.mediakit] is active.
class AndroidMpvPlayerGate extends ConsumerWidget {
  final Widget child;

  const AndroidMpvPlayerGate({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!Platform.isAndroid) return child;

    final playerType = ref.watch(
      playerPrefsProvider.select((p) => p.playerType),
    );
    if (playerType != PlayerType.mediakit) return child;

    final mpvState = ref.watch(mpvEngineProvider);
    if (mpvState.isReady) return child;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spec = MpvEngineService.instance.currentSpec;
    final notifier = ref.read(mpvEngineProvider.notifier);

    final isChecking = mpvState.status == MpvEngineStatus.checking;
    final isDownloading = mpvState.status == MpvEngineStatus.downloading;
    final isExtracting = mpvState.status == MpvEngineStatus.extracting;
    final isBusy = isDownloading || isExtracting;
    final isError = mpvState.status == MpvEngineStatus.error;

    return AppScaffold(
      title: context.t.player.videoEngineRequired,
      body: SafeArea(
        child: AppEmptyState(
          icon: isError
              ? Icons.error_outline_rounded
              : isBusy
              ? Icons.downloading_rounded
              : Icons.play_circle_outline_rounded,
          title: isChecking
              ? 'Checking Video Engine'
              : isBusy
              ? (isExtracting ? 'Extracting libmpv…' : 'Downloading MediaKit…')
              : 'MediaKit Engine Required',
          subtitle: isChecking
              ? 'Checking if libmpv is installed on this device.'
              : isBusy
              ? _formatDownloadProgress(
                  mpvState.downloadedBytes,
                  mpvState.totalBytes,
                  isExtracting: isExtracting,
                )
              : 'MediaKit (libmpv${spec != null ? ' • ${spec.abi}' : ''}) is downloaded on demand to keep the app lightweight. Download it once or switch to BetterPlayer.',
          action: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isChecking) ...[
                  const Center(
                    child: AppProgressIndicator(
                      type: AppProgressType.circular,
                      size: 32,
                    ),
                  ),
                ] else if (isBusy) ...[
                  AppProgressIndicator(
                    type: AppProgressType.linear,
                    value: isExtracting ? null : mpvState.progress,
                    height: 4,
                  ),
                ] else ...[
                  if (isError && mpvState.errorMessage != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(
                            alpha: 0.85,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            mpvState.errorMessage!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ],
                  AppButton(
                    label: isError ? 'Retry Download' : 'Download Engine',
                    icon: Icons.download_rounded,
                    variant: AppButtonVariant.primary,
                    isExpanded: true,
                    onPressed: notifier.downloadEngine,
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: context.t.player.useBetterPlayerInstead,
                    icon: Icons.swap_horiz_rounded,
                    variant: AppButtonVariant.tonal,
                    isExpanded: true,
                    onPressed: () {
                      ref
                          .read(playerPrefsProvider.notifier)
                          .changePlayer(PlayerType.betterPlayer);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDownloadProgress(
    int received,
    int total, {
    required bool isExtracting,
  }) {
    if (isExtracting) {
      return 'Unpacking native library, this only takes a moment.';
    }
    final receivedMb = (received / (1024 * 1024)).toStringAsFixed(1);
    if (total > 0) {
      final totalMb = (total / (1024 * 1024)).toStringAsFixed(1);
      final pct = ((received / total) * 100).clamp(0, 100).toStringAsFixed(0);
      return '$receivedMb MB / $totalMb MB ($pct%)';
    }
    return '$receivedMb MB downloaded';
  }
}
