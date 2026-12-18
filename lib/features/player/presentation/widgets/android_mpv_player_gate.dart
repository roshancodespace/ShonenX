import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/engine/media_kit/mpv_engine_service.dart';
import 'package:shonenx/features/player/providers/mpv_engine_provider.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';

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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Video Engine Required'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.downloading_rounded,
                    size: 56,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Download MPV Video Engine',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'MediaKit (libmpv${spec != null ? ' • ${spec.abi}' : ''}) is downloaded on demand to keep the app lightweight.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (mpvState.status == MpvEngineStatus.checking) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(
                      'Checking video engine...',
                      style: theme.textTheme.bodySmall,
                    ),
                  ] else if (mpvState.status == MpvEngineStatus.downloading ||
                      mpvState.status == MpvEngineStatus.extracting) ...[
                    LinearProgressIndicator(value: mpvState.progress),
                    const SizedBox(height: 12),
                    Text(
                      mpvState.status == MpvEngineStatus.extracting
                          ? 'Extracting libmpv...'
                          : _formatDownloadProgress(
                              mpvState.downloadedBytes,
                              mpvState.totalBytes,
                            ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    if (mpvState.status == MpvEngineStatus.error &&
                        mpvState.errorMessage != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          mpvState.errorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                          ),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: notifier.downloadEngine,
                        icon: const Icon(Icons.download_rounded),
                        label: Text(
                          mpvState.status == MpvEngineStatus.error
                              ? 'Retry Download'
                              : 'Download Engine',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          ref
                              .read(playerPrefsProvider.notifier)
                              .changePlayer(PlayerType.betterPlayer);
                        },
                        child: const Text('Use BetterPlayer Instead'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDownloadProgress(int received, int total) {
    final receivedMb = (received / (1024 * 1024)).toStringAsFixed(1);
    if (total > 0) {
      final totalMb = (total / (1024 * 1024)).toStringAsFixed(1);
      final pct = ((received / total) * 100).clamp(0, 100).toStringAsFixed(0);
      return '$receivedMb MB / $totalMb MB ($pct%)';
    }
    return '$receivedMb MB downloaded';
  }
}
