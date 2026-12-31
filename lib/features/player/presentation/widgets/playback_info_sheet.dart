import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class PlaybackInfoSheet extends StatefulWidget {
  final VideoEngine engine;
  const PlaybackInfoSheet({super.key, required this.engine});

  static Future<void> show(BuildContext context, VideoEngine engine) async {
    await AppSheet.show(
      context: context,
      title: 'Playback information',
      child: PlaybackInfoSheet(engine: engine),
    );
  }

  @override
  State<PlaybackInfoSheet> createState() => _PlaybackInfoSheetState();
}

class _PlaybackInfoSheetState extends State<PlaybackInfoSheet> {
  Map<String, String> _details = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    final engine = widget.engine;
    final info = <String, String>{
      'Engine': engine is VideoEngineFeatures
          ? (engine as VideoEngineFeatures).engineName
          : 'Unknown',
      'Status': engine.statusNotifier.value.name,
    };
    if (engine is VideoFrameGeometry) {
      final size = (engine as VideoFrameGeometry).videoSizeNotifier.value;
      if (!size.isEmpty) {
        info['Resolution'] = '${size.width.round()} × ${size.height.round()}';
      }
    }
    final duration = engine.durationNotifier.value;
    final position = engine.positionNotifier.value;
    final buffer = engine.bufferNotifier.value;
    if (duration > Duration.zero && buffer >= position) {
      info['Buffered ahead'] =
          '${((buffer - position).inMilliseconds / 1000).toStringAsFixed(1)} s';
    }
    if (engine is VideoEngineFeatures) {
      try {
        info.addAll(
          await (engine as VideoEngineFeatures).playbackDetails().timeout(
            const Duration(seconds: 5),
          ),
        );
      } catch (_) {
        info['Engine details'] = 'Unavailable';
      }
    }
    if (mounted)
      setState(() {
        _details = info;
        _loading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final entry in _details.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.value,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Refresh',
            icon: Icons.refresh,
            isLoading: _loading,
            variant: AppButtonVariant.tonal,
            onPressed: _refresh,
          ),
        ],
      ),
    );
  }
}
