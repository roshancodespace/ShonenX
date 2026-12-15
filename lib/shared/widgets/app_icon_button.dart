import 'package:material_ui/material_ui.dart';

class AppIconButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double size;
  final double radius;
  final String? tooltip;

  const AppIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 36,
    this.radius = 12.0,
    this.tooltip,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = widget.backgroundColor ?? Colors.transparent;
    final fg = widget.foregroundColor ?? cs.onSurface;

    Widget button = Material(
      color: bg,
      borderRadius: BorderRadius.circular(widget.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onPressed,
        onFocusChange: (v) {
          if (_focused != v) setState(() => _focused = v);
        },
        focusColor: cs.primary.withValues(alpha: 0.12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: _focused
                ? Border.all(
                    color: cs.primary,
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  )
                : null,
          ),
          child: IconTheme(
            data: IconThemeData(color: fg, size: widget.size * 0.55),
            child: widget.icon,
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }

    return button;
  }
}
