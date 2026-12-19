import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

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

final desktopFullScreenNotifier = ValueNotifier<bool>(false);

const _barHeight = 36.0;
const _buttonWidth = 46.0;
const _macTrafficLightsWidth = 72.0;

class AppWindowFrame extends ConsumerWidget {
  final Widget child;

  const AppWindowFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(showCustomTitleBarProvider)) return child;

    final framed = Column(
      children: [
        const AppTitleBar(),
        Expanded(child: child),
      ],
    );

    if (!Platform.isLinux) return framed;
    return DragToResizeArea(child: framed);
  }
}

class AppTitleBar extends StatefulWidget {
  const AppTitleBar({super.key});

  @override
  State<AppTitleBar> createState() => _AppTitleBarState();
}

class _AppTitleBarState extends State<AppTitleBar> with WindowListener {
  bool _isMaximized = false;
  bool _isFullScreen = false;
  bool _isSyncingFullScreen = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    desktopFullScreenNotifier.addListener(_onFullScreenNotifierChanged);
    _syncState();
  }

  @override
  void dispose() {
    desktopFullScreenNotifier.removeListener(_onFullScreenNotifierChanged);
    windowManager.removeListener(this);
    super.dispose();
  }

  void _onFullScreenNotifierChanged() {
    _setFullScreen(desktopFullScreenNotifier.value);
  }

  Future<void> _syncState() async {
    final (maximized, fullScreen) = await (
      windowManager.isMaximized(),
      windowManager.isFullScreen(),
    ).wait;
    if (!mounted) return;
    desktopFullScreenNotifier.value = fullScreen;
    setState(() {
      _isMaximized = maximized;
      _isFullScreen = fullScreen;
    });
  }

  Future<void> _syncFullScreen() async {
    if (_isSyncingFullScreen) return;
    _isSyncingFullScreen = true;
    try {
      final fullScreen = await windowManager.isFullScreen();
      if (!mounted) return;
      _setFullScreen(fullScreen);
    } finally {
      _isSyncingFullScreen = false;
    }
  }

  void _setMaximized(bool value) {
    if (mounted && _isMaximized != value) {
      setState(() => _isMaximized = value);
    }
  }

  void _setFullScreen(bool value) {
    if (desktopFullScreenNotifier.value != value) {
      desktopFullScreenNotifier.value = value;
    }
    if (mounted && _isFullScreen != value) {
      setState(() => _isFullScreen = value);
    }
  }

  @override
  void onWindowMaximize() {
    _setMaximized(true);
    _syncFullScreen();
  }

  @override
  void onWindowUnmaximize() {
    _setMaximized(false);
    _syncFullScreen();
  }

  @override
  void onWindowRestore() => _syncFullScreen();

  @override
  void onWindowResize() {
    if (_isFullScreen) _syncFullScreen();
  }

  @override
  void onWindowEnterFullScreen() => _setFullScreen(true);

  @override
  void onWindowLeaveFullScreen() => _setFullScreen(false);

  Future<void> _toggleMaximize() =>
      _isMaximized ? windowManager.unmaximize() : windowManager.maximize();

  @override
  Widget build(BuildContext context) {
    if (_isFullScreen) return const SizedBox.shrink();

    final isMac = Platform.isMacOS;
    final colors = Theme.of(context).colorScheme;

    final title = Text(
      'ShonenX',
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: colors.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );

    return Material(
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
