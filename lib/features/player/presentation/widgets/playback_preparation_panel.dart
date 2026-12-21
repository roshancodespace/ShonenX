import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' show TorrentStats;
import 'package:shonenx/features/player/domain/playback_preparation.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class PlaybackPreparationPanel extends StatefulWidget {
  const PlaybackPreparationPanel({
    super.key,
    required this.state,
    required this.controller,
    required this.onEpisodes,
  });

  final PlayerState state;
  final PlayerController controller;
  final VoidCallback? onEpisodes;

  @override
  State<PlaybackPreparationPanel> createState() => _PlaybackPreparationPanelState();
}

class _PlaybackPreparationPanelState extends State<PlaybackPreparationPanel> {
  Timer? _delay;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _updateVisibility();
  }

  @override
  void didUpdateWidget(covariant PlaybackPreparationPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.isLoading != widget.state.isLoading) _updateVisibility();
  }

  void _updateVisibility() {
    _delay?.cancel();
    _visible = false;
    if (widget.state.isLoading) {
      _delay = Timer(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    super.dispose();
  }

  void _chooseStream() {
    final state = widget.state;
    final controller = widget.controller;
    AppSheet.show(
      context: context,
      title: 'Other streams',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final server in state.servers.where((s) => s != state.activeServer))
            ListTile(
              leading: const Icon(Icons.dns_outlined),
              title: Text(server.name),
              subtitle: Text(server.type.displayName),
              onTap: () {
                Navigator.of(context, rootNavigator: true).pop();
                controller.changeServer(server);
              },
            ),
          for (final stream in state.streams.where((s) => s != state.activeStream))
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(stream.quality),
              onTap: () {
                Navigator.of(context, rootNavigator: true).pop();
                controller.changeStream(stream);
              },
            ),
        ],
      ),
    );
  }

  Future<void> _setupAddon() async {
    final controller = widget.controller;
    await context.push('/settings/addons');
    if (mounted && await controller.isTorrentAddonInstalled() && mounted) {
      await controller.retryPlayback();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final controller = widget.controller;
    final failure = state.failure ??
        (state.error == null ? null : const PlaybackFailure(PlaybackFailureKind.unknown));

    if (failure == null && (!_visible || !state.isLoading)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final hasAlternatives = state.servers.any((s) => s != state.activeServer) ||
        state.streams.any((s) => s != state.activeStream);
    final (title, message) = switch (failure?.kind) {
      PlaybackFailureKind.missingAddon => ('TorrServer required', 'Install the addon to play this torrent.'),
      PlaybackFailureKind.unsupportedAddon => ('Torrent playback unavailable', 'This device does not support TorrServer.'),
      PlaybackFailureKind.noServers => ('No servers available', 'The source returned no servers for this episode.'),
      PlaybackFailureKind.noStreams => ('No streams available', 'This server returned no playable streams.'),
      PlaybackFailureKind.timeout => ('Connection timed out', 'Try again or choose another stream.'),
      PlaybackFailureKind.torrentUnavailable => ('Torrent unavailable', 'The server could not prepare this torrent. It may have too few peers.'),
      PlaybackFailureKind.torrentFiles => ('No matching video', 'A playable episode could not be selected from this torrent.'),
      PlaybackFailureKind.cancelled => ('Playback cancelled', 'You can try again.'),
      PlaybackFailureKind.offlineFile => ('File unavailable', 'The downloaded file could not be found.'),
      PlaybackFailureKind.unknown => ('Unable to play', 'The stream could not be opened.'),
      null => (switch (state.phase) {
        PlaybackPhase.findingServers => 'Finding servers',
        PlaybackPhase.findingStreams => 'Fetching streams',
        PlaybackPhase.extractingQualities => 'Checking qualities',
        PlaybackPhase.startingTorrent => 'Starting TorrServer',
        PlaybackPhase.addingTorrent => 'Connecting to torrent',
        PlaybackPhase.findingTorrentFiles => 'Finding torrent files',
        PlaybackPhase.openingPlayer => 'Opening player',
      }, null),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (failure == null)
                        const AppProgressIndicator(type: AppProgressType.circular, size: 22, strokeWidth: 2)
                      else
                        Icon(Icons.info_outline_rounded, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                    ],
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                  ValueListenableBuilder<TorrentStats?>(
                    valueListenable: controller.torrentStats,
                    builder: (_, stats, _) => stats == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TorrentStatusSummary(stats: stats),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (failure == null)
                        AppButton(label: 'Cancel', variant: AppButtonVariant.text, onPressed: controller.cancelPreparation)
                      else ...[
                        if (failure.kind == PlaybackFailureKind.missingAddon)
                          AppButton(label: 'Set up TorrServer', icon: Icons.extension_outlined, onPressed: _setupAddon)
                        else if (failure.kind != PlaybackFailureKind.unsupportedAddon)
                          AppButton(label: 'Retry', icon: Icons.refresh_rounded, onPressed: controller.retryPlayback),
                        if (hasAlternatives)
                          AppButton(label: 'Other streams', variant: AppButtonVariant.tonal, onPressed: _chooseStream),
                        if (widget.onEpisodes != null)
                          AppButton(label: 'Episodes', variant: AppButtonVariant.text, onPressed: widget.onEpisodes),
                        if (failure.detail != null)
                          AppButton(
                            label: 'Details',
                            variant: AppButtonVariant.text,
                            onPressed: () => AppSheet.show(
                              context: context,
                              title: 'Playback details',
                              child: SelectableText(failure.detail!),
                            ),
                          ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TorrentStatusSummary extends StatelessWidget {
  const TorrentStatusSummary({super.key, required this.stats});

  final TorrentStats stats;

  @override
  Widget build(BuildContext context) {
    final speed = stats.downloadBytesPerSecond;
    final progress = stats.preloadProgress;
    final labels = [
      if (stats.peers != null) '${stats.peers} peers',
      if (stats.seeders != null) '${stats.seeders} seeds',
      if (speed != null) speed >= 1024 * 1024
          ? '${(speed / (1024 * 1024)).toStringAsFixed(1)} MiB/s'
          : '${(speed / 1024).round()} KiB/s',
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labels.isNotEmpty) Text(labels.join('  ·  '), style: Theme.of(context).textTheme.bodySmall),
        if (progress != null && progress < 1) ...[
          const SizedBox(height: 6),
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 4),
          Text('Preloading ${(progress * 100).round()}%', style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}
