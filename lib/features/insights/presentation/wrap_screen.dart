import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';

import '../insights_summary.dart';
import 'wrap_art.dart';
import 'wrap_chapters.dart';
import 'wrap_timeline.dart';

class WrapScreen extends ConsumerStatefulWidget {
  const WrapScreen({super.key, required this.summary, required this.preview});
  final InsightsSummary summary;
  final bool preview;

  @override
  ConsumerState<WrapScreen> createState() => _WrapScreenState();
}

class _WrapScreenState extends ConsumerState<WrapScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _timeline = WrapTimeline(wrapScenes(widget.summary));
  late final Ticker _ticker;
  final _capture = ScreenshotController();
  Duration _lastTick = Duration.zero;
  bool _shareTitles = false;
  bool _sharing = false;

  bool get _incognito =>
      !widget.preview && ref.read(securityPrefsProvider).incognitoMode;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _timeline.addListener(_syncTicker);
    WidgetsBinding.instance.addObserver(this);
    if (!widget.preview) {
      ref.listenManual(
        securityPrefsProvider.select((prefs) => prefs.incognitoMode),
        (_, hidden) {
          if (hidden) _timeline.pause();
        },
        fireImmediately: true,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timeline.setReducedMotion(MediaQuery.disableAnimationsOf(context));
    _syncTicker();
  }

  void _syncTicker() {
    if (_timeline.moving && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!_timeline.moving && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    final delta = (elapsed - _lastTick).inMicroseconds / 1000000;
    _lastTick = elapsed;
    _timeline.advance(delta.clamp(0.0, .1));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _timeline.pause();
  }

  void _go(int index) {
    if (!_sharing) _timeline.goTo(index);
  }

  void _replay() {
    if (!_sharing) _timeline.replay();
  }

  Future<void> _share() async {
    if (_sharing ||
        _incognito ||
        !_timeline.finale ||
        _timeline.transitioning) {
      return;
    }
    _timeline.pause();
    setState(() => _sharing = true);
    try {
      final bytes = await _capture.capture(pixelRatio: 3);
      if (bytes == null) throw StateError('Could not capture recap');
      if (!mounted || _incognito) return;
      const filename = 'ShonenX-Wrap.png';
      if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
        final path = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Wrap recap',
          fileName: filename,
          type: FileType.custom,
          allowedExtensions: ['png'],
        );
        if (path != null && mounted && !_incognito) {
          await File(path).writeAsBytes(bytes);
          if (mounted) AppSnackbar.success(context, 'Recap saved');
        }
      } else {
        final box = context.findRenderObject() as RenderBox?;
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile.fromData(bytes, mimeType: 'image/png', name: filename),
            ],
            fileNameOverrides: [filename],
            sharePositionOrigin: box == null
                ? null
                : box.localToGlobal(Offset.zero) & box.size,
          ),
        );
      }
    } catch (error) {
      if (mounted) AppSnackbar.error(context, 'Could not export recap: $error');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timeline.removeListener(_syncTicker);
    _ticker.dispose();
    _timeline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (!widget.preview && ref.watch(securityPrefsProvider).incognitoMode) {
      return Scaffold(
        appBar: AppBar(title: const Text('Wrap')),
        body: const Center(child: Text('Wrap is hidden in incognito mode.')),
      );
    }

    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _go(_timeline.index - 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _go(_timeline.index + 1),
          const SingleActivator(LogicalKeyboardKey.space): () {
            if (!_sharing) _timeline.toggle();
          },
        },
        child: Focus(
          autofocus: true,
          child: AnimatedBuilder(
            animation: _timeline,
            builder: (_, child) => ColoredBox(
              color: Color.lerp(
                wrapPalette(cs, _timeline.previous).background,
                wrapPalette(cs, _timeline.scene).background,
                wrapEase(_timeline.transition),
              )!,
              child: child!,
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      _header(cs),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onHorizontalDragEnd: (details) {
                            final velocity = details.primaryVelocity ?? 0;
                            if (velocity.abs() > 120) {
                              _go(_timeline.index + (velocity < 0 ? 1 : -1));
                            }
                          },
                          child: ClipRect(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                RepaintBoundary(
                                  child: CustomPaint(
                                    painter: WrapBlackHolePainter(
                                      timeline: _timeline,
                                      colors: cs,
                                    ),
                                  ),
                                ),
                                WrapCoverLayer(
                                  timeline: _timeline,
                                  titles: widget.summary.favoriteTitles,
                                ),
                                AnimatedBuilder(
                                  animation: _timeline,
                                  builder: (_, _) => _scenes(cs),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _footer(cs),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _foreground(ColorScheme cs) => Color.lerp(
    wrapPalette(cs, _timeline.previous).foreground,
    wrapPalette(cs, _timeline.scene).foreground,
    wrapEase(_timeline.transition),
  )!;

  Widget _header(ColorScheme cs) => AnimatedBuilder(
    animation: _timeline,
    builder: (_, _) {
      final foreground = _foreground(cs);
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < _timeline.scenes.length; i++)
                  Expanded(
                    flex: _timeline.scenes[i].seconds,
                    child: Semantics(
                      button: true,
                      label: 'Go to ${_timeline.scenes[i].name}',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _go(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 9,
                          ),
                          child: LinearProgressIndicator(
                            value: i < _timeline.index
                                ? 1
                                : i == _timeline.index
                                ? _timeline.progress
                                : 0,
                            color: foreground,
                            backgroundColor: foreground.withValues(alpha: .15),
                            minHeight: 3,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Text(
                  'Wrap',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                  ),
                ),
                if (widget.preview) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Sample',
                    style: TextStyle(color: foreground.withValues(alpha: .7)),
                  ),
                ],
                const Spacer(),
                if (!_timeline.reducedMotion)
                  IconButton(
                    tooltip: _timeline.playing ? 'Pause' : 'Play',
                    color: foreground,
                    onPressed: _sharing ? null : _timeline.toggle,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: Icon(
                        _timeline.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(_timeline.playing),
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: 'Close Wrap',
                  color: foreground,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _footer(ColorScheme cs) => AnimatedBuilder(
    animation: _timeline,
    builder: (_, _) {
      final color = _foreground(cs);
      final finale = _timeline.finale;
      final ready = !_timeline.transitioning && !_sharing;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Row(
          children: [
            IconButton(
              tooltip: finale ? 'Replay Wrap' : 'Previous chapter',
              color: color,
              onPressed: _sharing || (!finale && _timeline.index == 0)
                  ? null
                  : finale
                  ? _replay
                  : () => _go(_timeline.index - 1),
              icon: AnimatedSwitcher(
                duration: _timeline.reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 450),
                child: Icon(
                  finale ? Icons.replay_rounded : Icons.arrow_back_rounded,
                  key: ValueKey(finale),
                ),
              ),
            ),
            const Spacer(),
            AnimatedSwitcher(
              duration: _timeline.reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 450),
              child: finale
                  ? AppButton(
                      key: const ValueKey('export'),
                      label: 'Export',
                      icon: Icons.share_outlined,
                      backgroundColor: color,
                      foregroundColor: wrapPalette(
                        cs,
                        WrapScene.finale,
                      ).background,
                      onPressed: ready ? _share : null,
                      isLoading: _sharing,
                    )
                  : IconButton(
                      key: const ValueKey('next'),
                      tooltip: 'Next chapter',
                      color: color,
                      onPressed: () => _go(_timeline.index + 1),
                      icon: const Icon(Icons.arrow_forward_rounded),
                    ),
            ),
          ],
        ),
      );
    },
  );

  Widget _scenes(ColorScheme cs) {
    final t = _timeline.transition;
    Widget scene(
      WrapScene scene,
      double age,
      double opacity,
      double dx, {
      required bool inactive,
    }) {
      final palette = wrapPalette(cs, scene);
      return IgnorePointer(
        key: ValueKey(scene),
        ignoring: inactive,
        child: ExcludeSemantics(
          excluding: inactive,
          child: Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(dx, 0),
              child: WrapChapter(
                key: ValueKey(scene),
                scene: scene,
                summary: widget.summary,
                color: palette.foreground,
                reveal: _timeline.reducedMotion
                    ? 1
                    : wrapEase(age / WrapTimeline.transitionSeconds),
                finale: scene == WrapScene.finale
                    ? _recap()
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
    }

    final entering = wrapEase((t - .12) / .88);
    final leaving = 1 - wrapEase(t / .66);
    final direction = _timeline.index < _timeline.previousIndex ? -1.0 : 1.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (t < .66 && _timeline.previous != _timeline.scene)
          scene(
            _timeline.previous,
            _timeline.previousAge,
            leaving,
            -18 * (1 - leaving) * direction,
            inactive: true,
          ),
        scene(
          _timeline.scene,
          _timeline.age,
          _timeline.index == 0 && _timeline.previousIndex == 0
              ? wrapEase(_timeline.reveal)
              : entering,
          (1 - entering) * 18 * direction,
          inactive: _timeline.transitioning,
        ),
      ],
    );
  }

  Widget _recap() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Screenshot(
                controller: _capture,
                child: WrapRecapCard(
                  summary: widget.summary,
                  preview: widget.preview,
                  showTitles: _shareTitles,
                ),
              ),
              const SizedBox(height: 10),
              if (widget.summary.favoriteTitles.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Switch(
                      value: _shareTitles,
                      onChanged: _sharing
                          ? null
                          : (value) => setState(() => _shareTitles = value),
                    ),
                    const SizedBox(width: 8),
                    const Flexible(
                      child: Text(
                        'Include top title',
                        style: TextStyle(color: Color(0xfff4f0eb)),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
