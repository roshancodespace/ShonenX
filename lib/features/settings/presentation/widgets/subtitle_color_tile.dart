import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';

class SubtitleColorTile extends StatefulWidget {
  final String title;
  final int currentValue;
  final List<int> options;
  final ValueChanged<int> onChanged;

  const SubtitleColorTile({
    super.key,
    required this.title,
    required this.currentValue,
    required this.options,
    required this.onChanged,
  });

  @override
  State<SubtitleColorTile> createState() => _SubtitleColorTileState();
}

class _SubtitleColorTileState extends State<SubtitleColorTile> {
  bool _expanded = false;
  late TextEditingController _hexController;

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(
      text: _formatHex(widget.currentValue),
    );
  }

  @override
  void didUpdateWidget(covariant SubtitleColorTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentValue != widget.currentValue) {
      final formatted = _formatHex(widget.currentValue);
      if (_hexController.text.toUpperCase() != formatted) {
        _hexController.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _formatHex(int value) =>
      value.toRadixString(16).padLeft(8, '0').toUpperCase();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = Color(widget.currentValue);
    final alphaPercent = ((color.a * 100).round()).clamp(0, 100);
    final isOff = widget.currentValue == 0x00000000;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isOff
                          ? 'Off'
                          : '#${_formatHex(widget.currentValue)} · $alphaPercent%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final colorValue in widget.options)
                    _ColorSwatchDot(
                      colorValue: colorValue,
                      selected: widget.currentValue == colorValue,
                      onTap: () => widget.onChanged(colorValue),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              AppActionButtonGroup(
                height: 30,
                variant: AppActionGroupVariant.tonal,
                items: [
                  AppActionItem(
                    icon: Icons.colorize_rounded,
                    tooltip: 'Custom color',
                    isSelected: _expanded,
                    onTap: () => setState(() => _expanded = !_expanded),
                  ),
                ],
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _InlineHsvAlphaPicker(
                      color: isOff ? const Color(0xFFFFFFFF) : color,
                      hexController: _hexController,
                      onChanged: (c) => widget.onChanged(c.toARGB32()),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchDot extends StatelessWidget {
  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  const _ColorSwatchDot({
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final transparent = colorValue == 0x00000000;
    final optColor = Color(colorValue);
    final checkColor = transparent
        ? cs.onSurface
        : (optColor.computeLuminance() > 0.5 ? Colors.black : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: transparent ? cs.surfaceContainerHighest : optColor,
          border: Border.all(
            color: selected
                ? cs.primary
                : cs.outlineVariant.withValues(alpha: 0.45),
            width: selected ? 2.2 : 1,
          ),
        ),
        child: selected
            ? Icon(Icons.check_rounded, size: 13, color: checkColor)
            : transparent
            ? Icon(Icons.close_rounded, size: 12, color: cs.onSurfaceVariant)
            : null,
      ),
    );
  }
}

class _InlineHsvAlphaPicker extends StatefulWidget {
  final Color color;
  final TextEditingController hexController;
  final ValueChanged<Color> onChanged;

  const _InlineHsvAlphaPicker({
    required this.color,
    required this.hexController,
    required this.onChanged,
  });

  @override
  State<_InlineHsvAlphaPicker> createState() => _InlineHsvAlphaPickerState();
}

class _InlineHsvAlphaPickerState extends State<_InlineHsvAlphaPicker> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.color);
  }

  @override
  void didUpdateWidget(covariant _InlineHsvAlphaPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color.toARGB32() != widget.color.toARGB32()) {
      final incoming = HSVColor.fromColor(widget.color);
      _hsv = _hsv.saturation == 0 || incoming.saturation > 0
          ? incoming
          : incoming.withHue(_hsv.hue);
    }
  }

  void _emit(HSVColor next) {
    setState(() => _hsv = next);
    widget.onChanged(next.toColor());
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pureHue = HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const height = 104.0;
            final dx = (_hsv.saturation * width).clamp(0.0, width);
            final dy = ((1 - _hsv.value) * height).clamp(0.0, height);

            void updateSv(Offset pos) {
              final s = (pos.dx / width).clamp(0.0, 1.0);
              final v = (1 - (pos.dy / height)).clamp(0.0, 1.0);
              _emit(_hsv.withSaturation(s).withValue(v));
            }

            return GestureDetector(
              onPanDown: (d) => updateSv(d.localPosition),
              onPanUpdate: (d) => updateSv(d.localPosition),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: height,
                  width: width,
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: Size(width, height),
                        painter: _SvBoxPainter(hueColor: pureHue),
                      ),
                      Positioned(
                        left: (dx - 9).clamp(0.0, width - 18),
                        top: (dy - 9).clamp(0.0, height - 18),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _hsv.withAlpha(1).toColor(),
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        _GradientBar(
          ratio: _hsv.hue / 360,
          colors: const [
            Color(0xFFFF0000),
            Color(0xFFFFFF00),
            Color(0xFF00FF00),
            Color(0xFF00FFFF),
            Color(0xFF0000FF),
            Color(0xFFFF00FF),
            Color(0xFFFF0000),
          ],
          thumbColor: pureHue,
          onChanged: (r) => _emit(_hsv.withHue((r * 360).clamp(0.0, 360.0))),
        ),
        const SizedBox(height: 8),
        _GradientBar(
          ratio: _hsv.alpha,
          colors: [_hsv.withAlpha(0).toColor(), _hsv.withAlpha(1).toColor()],
          thumbColor: _hsv.toColor(),
          onChanged: (r) => _emit(_hsv.withAlpha(r.clamp(0.0, 1.0))),
        ),
        const SizedBox(height: 10),
        AppTextField(
          controller: widget.hexController,
          maxLength: 8,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            counterText: '',
            prefixText: '#',
            isDense: true,
            labelText: context.l10n.subtitleHexCodeLabel,
            filled: true,
            fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (val) {
            if (val.length == 8) {
              final parsed = int.tryParse(val, radix: 16);
              if (parsed != null) widget.onChanged(Color(parsed));
            }
          },
        ),
      ],
    );
  }
}

class _GradientBar extends StatelessWidget {
  final double ratio;
  final List<Color> colors;
  final Color thumbColor;
  final ValueChanged<double> onChanged;

  const _GradientBar({
    required this.ratio,
    required this.colors,
    required this.thumbColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const height = 16.0;
        final x = (ratio.clamp(0.0, 1.0) * (width - height));

        void update(Offset pos) => onChanged((pos.dx / width).clamp(0.0, 1.0));

        return GestureDetector(
          onPanDown: (d) => update(d.localPosition),
          onPanUpdate: (d) => update(d.localPosition),
          child: SizedBox(
            height: height,
            width: width,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(colors: colors),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                ),
                Positioned(
                  left: x,
                  child: Container(
                    width: height,
                    height: height,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: thumbColor,
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SvBoxPainter extends CustomPainter {
  final Color hueColor;

  const _SvBoxPainter({required this.hueColor});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white, hueColor],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _SvBoxPainter oldDelegate) =>
      oldDelegate.hueColor != hueColor;
}
