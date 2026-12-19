import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';
import 'package:shonenx/core/utils/desktop_fullscreen_controller.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

bool _detectTilingWm() {
  if (!Platform.isLinux) return false;

  final env = Platform.environment;
  if (const [
    'HYPRLAND_INSTANCE_SIGNATURE',
    'NIRI_SOCKET',
    'SWAYSOCK',
    'I3SOCK',
  ].any(env.containsKey)) {
    return true;
  }

  final identifiers = [
    env['XDG_CURRENT_DESKTOP'],
    env['XDG_SESSION_DESKTOP'],
    env['DESKTOP_SESSION'],
  ].whereType<String>().join(':').toLowerCase().split(':');

  return identifiers.any(
    const {'hyprland', 'niri', 'sway', 'i3', 'river', 'bspwm', 'dwm'}.contains,
  );
}

class DebugForceCustomTitleBarNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setEnabled(bool value) => state = value;
}

final debugForceCustomTitleBarProvider =
    NotifierProvider<DebugForceCustomTitleBarNotifier, bool>(
      DebugForceCustomTitleBarNotifier.new,
    );

final showCustomTitleBarProvider = Provider.autoDispose<bool>((ref) {
  if (kDebugMode && ref.watch(debugForceCustomTitleBarProvider)) return true;
  return (Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
      !_detectTilingWm();
});

const _barHeight = 36.0;
const _buttonWidth = 46.0;
const _macTrafficLightsWidth = 72.0;

class AppWindowFrame extends ConsumerStatefulWidget {
  final Widget child;

  const AppWindowFrame({super.key, required this.child});

  @override
  ConsumerState<AppWindowFrame> createState() => _AppWindowFrameState();
}

class _AppWindowFrameState extends ConsumerState<AppWindowFrame> {
  @override
  void initState() {
    super.initState();
    if (isDesktopWindow) {
      desktopFullscreenController.addListener(_onFullscreenChanged);
      desktopFullscreenController.attach();
    }
  }

  @override
  void dispose() {
    if (isDesktopWindow) {
      desktopFullscreenController.removeListener(_onFullscreenChanged);
      desktopFullscreenController.detach();
    }
    super.dispose();
  }

  void _onFullscreenChanged() {
    if (mounted && !desktopFullscreenController.value) {
      ref.read(uiPrefsProvider.notifier).clearImmersiveModeOnWindowExit();
    }
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.f11) {
      unawaited(desktopFullscreenController.toggle());
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape &&
        desktopFullscreenController.value) {
      unawaited(desktopFullscreenController.setFullscreen(false));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;
    if (ref.watch(showCustomTitleBarProvider)) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTitleBar(),
          Expanded(child: WindowContentViewport(child: content)),
        ],
      );
      if (Platform.isLinux) {
        content = DragToResizeArea(child: content);
      }
    }
    if (!isDesktopWindow) return content;
    return Focus(
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: content,
    );
  }
}

/// Exposes the content area rather than the full native window size.
class WindowContentViewport extends StatelessWidget {
  const WindowContentViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => MediaQuery(
        data: MediaQuery.of(context).copyWith(size: constraints.biggest),
        child: child,
      ),
    );
  }
}

class AppTitleBar extends StatefulWidget {
  const AppTitleBar({super.key});

  @override
  State<AppTitleBar> createState() => _AppTitleBarState();
}

class _AppTitleBarState extends State<AppTitleBar> with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    if (isDesktopWindow) {
      windowManager.addListener(this);
      unawaited(_syncMaximized());
    }
  }

  @override
  void dispose() {
    if (isDesktopWindow) windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _syncMaximized() async {
    try {
      final maximized = await windowManager.isMaximized();
      if (mounted) setState(() => _isMaximized = maximized);
    } catch (_) {}
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
  }

  @override
  void onWindowRestore() => unawaited(_syncMaximized());

  @override
  void onWindowLeaveFullScreen() => unawaited(_syncMaximized());

  Future<void> _toggleMaximize() =>
      _isMaximized ? windowManager.unmaximize() : windowManager.maximize();

  @override
  Widget build(BuildContext context) {
    final isMac = Platform.isMacOS;
    final colors = Theme.of(context).colorScheme;

    final title = Text(
      'ShonenX',
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: colors.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );

    final bar = Material(
      type: MaterialType.transparency,
      child: SizedBox(
        height: _barHeight,
        child: Row(
          children: [
            if (isMac) const SizedBox(width: _macTrafficLightsWidth),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onDoubleTap: _toggleMaximize,
                child: DragToMoveArea(
                  child: Align(
                    alignment: isMac ? Alignment.center : Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: isMac ? 0 : 14),
                      child: title,
                    ),
                  ),
                ),
              ),
            ),
            if (isMac)
              const SizedBox(width: _macTrafficLightsWidth)
            else ...[
              _WindowButton(
                icon: Icons.remove_rounded,
                onPressed: windowManager.minimize,
              ),
              _WindowButton(
                icon: _isMaximized
                    ? Icons.filter_none_rounded
                    : Icons.crop_square_rounded,
                iconSize: _isMaximized ? 14 : 16,
                onPressed: _toggleMaximize,
              ),
              _WindowButton(
                icon: Icons.close_rounded,
                isClose: true,
                onPressed: windowManager.close,
              ),
            ],
          ],
        ),
      ),
    );
    return ValueListenableBuilder<bool>(
      valueListenable: desktopFullscreenController,
      builder: (context, fullscreen, child) =>
          fullscreen ? const SizedBox.shrink() : child!,
      child: bar,
    );
  }
}

class _WindowButton extends StatefulWidget {
  final IconData icon;
  final double iconSize;
  final bool isClose;
  final VoidCallback onPressed;

  const _WindowButton({
    required this.icon,
    required this.onPressed,
    this.iconSize = 16,
    this.isClose = false,
  });

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final closeHover = widget.isClose && _hovered;

    final background = closeHover
        ? colors.error
        : _hovered
        ? colors.onSurface.withValues(alpha: 0.08)
        : Colors.transparent;
    final foreground = closeHover ? colors.onError : colors.onSurfaceVariant;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: _buttonWidth,
          height: _barHeight,
          color: background,
          alignment: Alignment.center,
          child: Icon(widget.icon, size: widget.iconSize, color: foreground),
        ),
      ),
    );
  }
}
