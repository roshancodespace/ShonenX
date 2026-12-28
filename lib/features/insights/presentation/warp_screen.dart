import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';

import '../insights_summary.dart';
import 'insights_visuals.dart';

class WarpScreen extends ConsumerStatefulWidget {
  const WarpScreen({
    super.key,
    required this.summary,
    required this.preview,
    required this.now,
  });
  final InsightsSummary summary;
  final bool preview;
  final DateTime now;

  @override
  ConsumerState<WarpScreen> createState() => _WarpScreenState();
}

class _WarpScreenState extends ConsumerState<WarpScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _scenes = warpScenes(widget.summary);
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..addStatusListener(_onStatus);
  final _capture = ScreenshotController();
  int _index = 0;
  bool _playing = true;
  bool _reducedMotion = false;
  bool _started = false;
  bool _shareTitles = false;
  bool _sharing = false;

  WarpScene get _scene => _scenes[_index];
  bool get _finale => _scene == WarpScene.finale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!_started || reduced != _reducedMotion) {
      _started = true;
      _reducedMotion = reduced;
      if (reduced) {
        _playing = false;
        _clock.stop();
      } else if (_playing && !_finale) {
        _clock.forward();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && mounted && _playing) {
      setState(() => _playing = false);
      _clock.stop();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        mounted &&
        !_finale &&
        _playing) {
      _go(_index + 1);
    }
  }

  void _go(int index) {
    if (index < 0 || index >= _scenes.length || _sharing) return;
    _clock.stop();
    setState(() => _index = index);
    _clock.value = 0;
    if (_playing && !_reducedMotion && !_finale) _clock.forward();
  }

  void _togglePlayback() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _clock.forward(from: _clock.isCompleted ? 0 : null);
    } else {
      _clock.stop();
    }
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await _capture.capture(pixelRatio: 3);
      if (bytes == null) throw StateError('Could not capture recap');
      if (!mounted) return;
      const filename = 'ShonenX-Warp.png';
      if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
        final path = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Warp recap',
          fileName: filename,
          type: FileType.custom,
          allowedExtensions: ['png'],
        );
        if (path != null) {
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
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (!widget.preview && ref.watch(securityPrefsProvider).incognitoMode) {
      _clock.stop();
      return Scaffold(
        appBar: AppBar(title: const Text('Warp')),
        body: const Center(child: Text('Warp is hidden in incognito mode.')),
      );
    }
    final (background, foreground) = switch (_scene) {
      WarpScene.time => (cs.primaryContainer, cs.onPrimaryContainer),
      WarpScene.favourites => (cs.surface, cs.onSurface),
      WarpScene.rhythm => (cs.secondaryContainer, cs.onSecondaryContainer),
      WarpScene.world => (cs.tertiaryContainer, cs.onTertiaryContainer),
      WarpScene.finale => (cs.surface, cs.onSurface),
    };
    final scene = _scene;
    final duration = _reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 420);
    return Scaffold(
      body: AnimatedContainer(
        duration: duration,
        color: background,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Row(
                      children: [
                        for (var i = 0; i < _scenes.length; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: AnimatedBuilder(
                                animation: _clock,
                                builder: (_, _) => LinearProgressIndicator(
                                  value:
                                      i < _index ||
                                          (i == _index &&
                                              (_finale || _reducedMotion))
                                      ? 1
                                      : i == _index
                                      ? _clock.value
                                      : 0,
                                  color: foreground,
                                  backgroundColor: foreground.withValues(
                                    alpha: .16,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                  minHeight: 4,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'WARP',
                          style: TextStyle(
                            color: foreground,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),
                        if (widget.preview)
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Text(
                              'Sample',
                              style: TextStyle(color: foreground, fontSize: 12),
                            ),
                          ),
                        const Spacer(),
                        if (!_finale && !_reducedMotion)
                          IconButton(
                            tooltip: _playing ? 'Pause recap' : 'Resume recap',
                            color: foreground,
                            onPressed: _togglePlayback,
                            icon: Icon(
                              _playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                          ),
                        if (!_finale)
                          IconButton(
                            tooltip: 'Skip to recap card',
                            color: foreground,
                            onPressed: () => _go(_scenes.length - 1),
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        IconButton(
                          tooltip: 'Close Warp',
                          color: foreground,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(.06, .02),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: SizedBox.expand(
                        key: ValueKey(scene),
                        child: LayoutBuilder(
                          builder: (context, constraints) =>
                              SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: math.max(
                                      0.0,
                                      constraints.maxHeight - 24,
                                    ),
                                  ),
                                  child: Center(
                                    child: DefaultTextStyle.merge(
                                      style: TextStyle(
                                        color: foreground,
                                        fontSize: 16,
                                      ),
                                      child: _sceneContent(
                                        scene,
                                        foreground,
                                        constraints.maxWidth,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        AppButton(
                          label: _finale ? 'Replay' : 'Back',
                          icon: _finale
                              ? Icons.replay_rounded
                              : Icons.arrow_back_rounded,
                          variant: AppButtonVariant.tonal,
                          onPressed: _index == 0 && !_finale
                              ? null
                              : () => _go(_finale ? 0 : _index - 1),
                        ),
                        const Spacer(),
                        if (!_finale)
                          AppButton(
                            label: 'Next',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: () => _go(_index + 1),
                          )
                        else
                          AppButton(
                            label: 'Export image',
                            icon: Icons.share_outlined,
                            onPressed: _sharing ? null : _share,
                            isLoading: _sharing,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sceneContent(WarpScene scene, Color foreground, double width) {
    final summary = widget.summary;
    final cs = Theme.of(context).colorScheme;
    final large = width > 620;
    final size = large ? 100.0 : 71.0;
    switch (scene) {
      case WarpScene.time:
        return _TimeScene(
          summary: summary,
          foreground: foreground,
          color: cs.primary,
          size: size,
          animate: !_reducedMotion,
        );
      case WarpScene.favourites:
        return _FavouritesScene(
          summary: summary,
          foreground: foreground,
          wide: large,
        );
      case WarpScene.rhythm:
        return _RhythmScene(
          summary: summary,
          now: widget.now,
          foreground: foreground,
          size: size,
        );
      case WarpScene.world:
        return _WorldScene(summary: summary, foreground: foreground);
      case WarpScene.finale:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Screenshot(
                controller: _capture,
                child: _RecapCard(
                  summary: summary,
                  preview: widget.preview,
                  showTitles: _shareTitles,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Switch(
                  value: _shareTitles,
                  onChanged: _sharing
                      ? null
                      : (value) => setState(() => _shareTitles = value),
                ),
                const Text('Include titles in export'),
              ],
            ),
          ],
        );
    }
  }
}

TextStyle _display(Color foreground, double size) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w900,
  letterSpacing: -size * .055,
  height: .97,
  color: foreground,
);

class _TimeScene extends StatelessWidget {
  const _TimeScene({
    required this.summary,
    required this.foreground,
    required this.color,
    required this.size,
    required this.animate,
  });
  final InsightsSummary summary;
  final Color foreground;
  final Color color;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          summary.period.label,
          style: TextStyle(
            fontSize: 19,
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text('In motion.', style: _display(foreground, size * .76)),
      ],
    );
    final composition = AspectRatio(
      aspectRatio: 1.12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              duration: animate
                  ? const Duration(milliseconds: 1400)
                  : Duration.zero,
              curve: Curves.easeOutBack,
              tween: Tween(begin: 0, end: 1),
              builder: (_, value, _) => Transform.scale(
                scale: .68 + .32 * value,
                child: CustomPaint(
                  painter: WarpShapePainter(
                    color: color.withValues(alpha: .24),
                    phase: value * .3,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  duration: animate
                      ? const Duration(milliseconds: 1300)
                      : Duration.zero,
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, _) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      activityDuration((summary.durationMs * value).round()),
                      style: _display(foreground, size),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'spent watching and reading',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final details = Wrap(
      spacing: 24,
      runSpacing: 12,
      children: [
        _SceneNumber(
          value: activityDuration(summary.watchingMs),
          label: 'Watching',
          foreground: foreground,
        ),
        _SceneNumber(
          value: activityDuration(summary.readingMs),
          label: 'Reading',
          foreground: foreground,
        ),
      ],
    );
    if (size > 80) {
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [heading, const SizedBox(height: 32), details],
            ),
          ),
          Expanded(child: composition),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        heading,
        const SizedBox(height: 16),
        composition,
        const SizedBox(height: 12),
        details,
      ],
    );
  }
}

class _FavouritesScene extends StatelessWidget {
  const _FavouritesScene({
    required this.summary,
    required this.foreground,
    required this.wide,
  });
  final InsightsSummary summary;
  final Color foreground;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final titles = summary.favoriteTitles.take(3).toList();
    final hero = titles.first;
    final art = AspectRatio(
      aspectRatio: 1.12,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final w = constraints.maxWidth;
          final animate = !MediaQuery.disableAnimationsOf(context);
          Widget cover(int index, double angle) =>
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .8, end: 1),
                duration: animate
                    ? Duration(milliseconds: 600 + index * 150)
                    : Duration.zero,
                curve: Curves.easeOutBack,
                builder: (_, value, child) => Transform.rotate(
                  angle: angle * value,
                  child: Transform.scale(scale: value, child: child),
                ),
                child: InsightCover(title: titles[index], radius: 24),
              );
          return Stack(
            alignment: Alignment.center,
            children: [
              if (titles.length > 1)
                Positioned(
                  left: w * .02,
                  top: h * .13,
                  width: w * .36,
                  height: h * .74,
                  child: cover(1, -.13),
                ),
              if (titles.length > 2)
                Positioned(
                  right: w * .02,
                  top: h * .13,
                  width: w * .36,
                  height: h * .74,
                  child: cover(2, .13),
                ),
              Positioned(width: w * .52, height: h * .95, child: cover(0, 0)),
            ],
          );
        },
      ),
    );
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Your favourites', style: _display(foreground, wide ? 60 : 46)),
        const SizedBox(height: 24),
        Text(
          'Your top title',
          style: TextStyle(
            fontSize: 14,
            color: foreground.withValues(alpha: .75),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hero.session.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: _display(foreground, wide ? 50 : 40),
        ),
        const SizedBox(height: 10),
        Text(
          '${activityDuration(hero.durationMs)} spent here',
          style: TextStyle(fontSize: 18, color: foreground),
        ),
      ],
    );
    if (wide) {
      return Row(
        children: [
          Expanded(child: art),
          const SizedBox(width: 24),
          Expanded(child: detail),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Your favourites', style: _display(foreground, 46)),
        const SizedBox(height: 20),
        art,
        const SizedBox(height: 20),
        Text(
          'Your top title',
          style: TextStyle(
            fontSize: 14,
            color: foreground.withValues(alpha: .75),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hero.session.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: _display(foreground, 40),
        ),
        const SizedBox(height: 10),
        Text(
          '${activityDuration(hero.durationMs)} spent here',
          style: TextStyle(fontSize: 18, color: foreground),
        ),
      ],
    );
  }
}

class _RhythmScene extends StatelessWidget {
  const _RhythmScene({
    required this.summary,
    required this.now,
    required this.foreground,
    required this.size,
  });
  final InsightsSummary summary;
  final DateTime now;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Your rhythm', style: _display(foreground, size * .67)),
        const SizedBox(height: 32),
        ActivityCalendar(summary: summary, now: now, color: foreground),
        const SizedBox(height: 34),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 750),
          curve: Curves.easeOutCubic,
          builder: (_, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, (1 - value) * 20),
              child: child,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${summary.longestStreak} days',
                style: _display(foreground, size),
              ),
              const SizedBox(height: 8),
              const Text('Your longest active streak'),
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (summary.preferredTime != null)
          _SceneNumber(
            value: summary.preferredTime!,
            label: 'When you most often started sessions',
            foreground: foreground,
          ),
        if (summary.mostActiveDay != null) ...[
          const SizedBox(height: 14),
          _SceneNumber(
            value: DateFormat.MMMd().format(summary.mostActiveDay!),
            label: 'Your busiest day',
            foreground: foreground,
          ),
        ],
      ],
    );
  }
}

class _WorldScene extends StatelessWidget {
  const _WorldScene({required this.summary, required this.foreground});
  final InsightsSummary summary;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final entries = summary.breakdown.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Your world', style: _display(foreground, 56)),
        const SizedBox(height: 26),
        for (final entry in entries) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.key.label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(entry.value / summary.durationMs * 100).round()}%',
                style: TextStyle(
                  color: foreground,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: entry.value / summary.durationMs),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 950),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => FractionallySizedBox(
              widthFactor: math.max(.02, value),
              alignment: Alignment.centerLeft,
              child: Container(
                height: 28,
                decoration: BoxDecoration(
                  color: mediaColor(cs, entry.key),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        if (summary.favoriteGenres.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Genres you explored'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final genre in summary.favoriteGenres.take(4))
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: foreground.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Text(
                      genre.label,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SceneNumber extends StatelessWidget {
  const _SceneNumber({
    required this.value,
    required this.label,
    required this.foreground,
  });
  final String value;
  final String label;
  final Color foreground;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: TextStyle(
          color: foreground,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
      ),
      Text(
        label,
        style: TextStyle(
          color: foreground.withValues(alpha: .82),
          fontSize: 13,
        ),
      ),
    ],
  );
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({
    required this.summary,
    required this.preview,
    required this.showTitles,
  });
  final InsightsSummary summary;
  final bool preview;
  final bool showTitles;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = cs.onPrimaryContainer;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: cs.primaryContainer,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: WarpShapePainter(
                  color: cs.primary.withValues(alpha: .16),
                  phase: .3,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: fg, fontSize: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SHONENX / WARP',
                      style: TextStyle(
                        color: fg,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      preview ? 'Sample recap' : summary.period.label,
                      style: TextStyle(fontSize: 17, color: fg),
                    ),
                    if (preview) Text(summary.period.label),
                    const SizedBox(height: 8),
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        activityDuration(summary.durationMs),
                        style: _display(fg, 65),
                      ),
                    ),
                    const Text('Time spent'),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _SceneNumber(
                            value: '${summary.uniqueTitles}',
                            label: 'Titles',
                            foreground: fg,
                          ),
                        ),
                        Expanded(
                          child: _SceneNumber(
                            value: '${summary.longestStreak}d',
                            label: 'Streak',
                            foreground: fg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _SceneNumber(
                            value: '${summary.episodes + summary.movies}',
                            label: 'Videos completed',
                            foreground: fg,
                          ),
                        ),
                        Expanded(
                          child: _SceneNumber(
                            value: '${summary.chapters}',
                            label: 'Chapters completed',
                            foreground: fg,
                          ),
                        ),
                      ],
                    ),
                    if (showTitles && summary.favoriteTitles.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Most time spent with',
                        style: TextStyle(color: fg.withValues(alpha: .8)),
                      ),
                      Text(
                        summary.favoriteTitles.first.session.title,
                        style: TextStyle(
                          color: fg,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Your story keeps going.',
                      style: TextStyle(
                        color: fg,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
