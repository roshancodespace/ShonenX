import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_editor_preview.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';

const _palette = [
  0xffffffff,
  0xffe6b9ff,
  0xffffc477,
  0xff79dfd1,
  0xff80bfff,
];

Future<void> _showAnchoredPopover({
  required BuildContext context,
  required Offset anchor,
  required ShellTheme shellTheme,
  required Widget Function(BuildContext context, StateSetter setMenuState) builder,
  double width = 300,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close menu',
    barrierColor: Colors.black.withValues(alpha: 0.18),
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (dialogContext, _, _) {
      final size = MediaQuery.sizeOf(dialogContext);
      final pad = MediaQuery.paddingOf(dialogContext);
      const margin = 12.0;
      const gap = 14.0;
      final clampedW = width.clamp(240.0, size.width - pad.horizontal - margin * 2);
      final left = (anchor.dx - clampedW / 2).clamp(
        pad.left + margin,
        (size.width - pad.right - clampedW - margin)
            .clamp(pad.left + margin, size.width),
      );
      final spaceAbove = anchor.dy - pad.top - margin - gap;
      final spaceBelow = size.height - pad.bottom - anchor.dy - margin - gap;
      final openAbove = spaceAbove > spaceBelow;
      final maxHeight = (openAbove ? spaceAbove : spaceBelow)
          .clamp(180.0, size.height - pad.vertical - margin * 2);

      return Stack(
        children: [
          Positioned(
            left: left,
            top: openAbove ? null : anchor.dy + gap,
            bottom: openAbove ? size.height - anchor.dy + gap : null,
            width: clampedW,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Material(
                type: MaterialType.transparency,
                child: ShellIsland(
                  theme: shellTheme,
                  layoutMode: ShellLayoutMode.floating,
                  edge: ShellEdge.bottom,
                  cornerRadiusOverride: 22,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: SingleChildScrollView(
                    child: StatefulBuilder(builder: builder),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

Future<void> showPlayerControlMenu({
  required BuildContext context,
  required Offset anchor,
  required ShellTheme shellTheme,
  required PlayerControl control,
  required PlayerLayout Function() readLayout,
  required ValueChanged<PlayerLayout> onEdit,
  required void Function(PlayerControl control, PlayerRegion region, PlayerControl? before) onMove,
  required void Function(PlayerControl control, PlayerControlStyle style) onStyle,
}) {
  return _showAnchoredPopover(
    context: context,
    anchor: anchor,
    shellTheme: shellTheme,
    width: 304,
    builder: (ctx, setMenuState) {
      final cs = Theme.of(ctx).colorScheme;
      final layout = readLayout().editable();
      final region = layout.regionOf(control);
      if (region == null) return const SizedBox.shrink();
      final style = layout.styleFor(control);
      final items = layout.inRegion(region);
      final index = items.indexOf(control);
      final isSpecial = PlayerLayoutEditorPreview.specialControls.contains(control);
      final boxes = layout.containersIn(region);
      final boxIndex = layout.containerIndexOf(control);
      final box = boxIndex >= 0 ? boxes[boxIndex] : null;
      final group = box?.style ?? PlayerGroupStyle.separate;
      final canSplit = box != null && box.items.length > 1;
      final canMergePrev = boxIndex > 0;
      final canMergeNext = boxIndex >= 0 && boxIndex < boxes.length - 1;
      final canHide = !PlayerLayout.requiredControls.contains(control);

      void update(VoidCallback fn) {
        fn();
        setMenuState(() {});
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      control.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      boxes.length > 1
                          ? '${region.label} · Group ${boxIndex + 1}/${boxes.length}'
                          : region.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _MiniIconBtn(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Move earlier',
                onPressed: index > 0
                    ? () => update(() => onMove(control, region, items[index - 1]))
                    : null,
              ),
              _MiniIconBtn(
                icon: Icons.arrow_forward_rounded,
                tooltip: 'Move later',
                onPressed: index < items.length - 1
                    ? () => update(
                          () => onMove(
                            control,
                            region,
                            index + 2 < items.length ? items[index + 2] : null,
                          ),
                        )
                    : null,
              ),
              if (canHide)
                _MiniIconBtn(
                  icon: Icons.visibility_off_outlined,
                  tooltip: 'Hide control',
                  onPressed: () {
                    onEdit(layout.remove(control));
                    Navigator.of(ctx).pop();
                  },
                ),
              _MiniIconBtn(
                icon: Icons.close_rounded,
                tooltip: 'Close',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
          const _MenuDivider(),
          const _SectionLabel('Position'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final r in PlayerRegion.values)
                AppChip(
                  label: r.label.replaceAll('Above timeline · ', 'Above '),
                  selected: r == region,
                  showBorder: false,
                  showCheckmark: false,
                  onSelected: (_) => update(() => onMove(control, r, null)),
                ),
            ],
          ),
          if (!isSpecial) ...[
            const SizedBox(height: 12),
            const _SectionLabel('Style'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final shape in PlayerControlShape.values)
                  AppChip(
                    label: switch (shape) {
                      PlayerControlShape.flat => 'Flat',
                      PlayerControlShape.circle => 'Circle',
                      PlayerControlShape.rounded => 'Round',
                      PlayerControlShape.outline => 'Outline',
                    },
                    selected: style.shape == shape,
                    showBorder: false,
                    showCheckmark: false,
                    onSelected: (_) => update(
                      () => onStyle(control, style.copyWith(shape: shape)),
                    ),
                  ),
                AppChip(
                  label: 'Label',
                  selected: style.label,
                  showBorder: false,
                  showCheckmark: false,
                  onSelected: (v) => update(
                    () => onStyle(control, style.copyWith(label: v)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _SlimSlider(
              label: 'Size',
              value: style.size,
              min: 16,
              max: 48,
              suffix: 'px',
              onChanged: (v) => update(
                () => onStyle(control, style.copyWith(size: v)),
              ),
            ),
            const SizedBox(height: 8),
            _ColorDots(
              selectedColor: style.color ?? 0xffffffff,
              onChanged: (color) => update(
                () => onStyle(control, style.copyWith(color: color)),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const _SectionLabel('Container'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in PlayerGroupStyle.values)
                AppChip(
                  label: switch (g) {
                    PlayerGroupStyle.separate => 'Apart',
                    PlayerGroupStyle.pill => 'Pill',
                    PlayerGroupStyle.outline => 'Outline',
                  },
                  selected: group == g,
                  showBorder: false,
                  showCheckmark: false,
                  onSelected: (_) => update(() {
                    if (boxIndex >= 0) {
                      onEdit(layout.setContainerStyle(region, boxIndex, g));
                    }
                  }),
                ),
            ],
          ),
          if (canSplit || canMergePrev || canMergeNext) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (canSplit)
                  AppChip(
                    label: 'Pop out',
                    icon: Icons.open_in_new_rounded,
                    showBorder: false,
                    showCheckmark: false,
                    onTap: () => update(() => onEdit(layout.splitControl(control))),
                  ),
                if (canMergePrev)
                  AppChip(
                    label: 'Merge ←',
                    showBorder: false,
                    showCheckmark: false,
                    onTap: () => update(
                      () => onEdit(layout.mergeContainer(region, boxIndex, -1)),
                    ),
                  ),
                if (canMergeNext)
                  AppChip(
                    label: 'Merge →',
                    showBorder: false,
                    showCheckmark: false,
                    onTap: () => update(
                      () => onEdit(layout.mergeContainer(region, boxIndex, 1)),
                    ),
                  ),
              ],
            ),
          ],
        ],
      );
    },
  );
}

Future<void> showPlayerTimelineMenu({
  required BuildContext context,
  required Offset anchor,
  required ShellTheme shellTheme,
  required PlayerLayout Function() readLayout,
  required ValueChanged<PlayerLayout> onEdit,
}) {
  return _showAnchoredPopover(
    context: context,
    anchor: anchor,
    shellTheme: shellTheme,
    width: 280,
    builder: (ctx, setMenuState) {
      final cs = Theme.of(ctx).colorScheme;
      final layout = readLayout().editable();
      void update(VoidCallback fn) {
        fn();
        setMenuState(() {});
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Timeline & overlay',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              AppChip(
                label: 'Expressive',
                selected: layout.expressiveTimeline,
                showBorder: false,
                showCheckmark: false,
                onSelected: (v) => update(
                  () => onEdit(layout.copyWith(expressiveTimeline: v)),
                ),
              ),
            ],
          ),
          const _MenuDivider(),
          _SlimSlider(
            label: 'Height',
            value: layout.seekHeight,
            min: 2,
            max: 12,
            suffix: 'px',
            onChanged: (v) => update(
              () => onEdit(layout.copyWith(seekHeight: v)),
            ),
          ),
          const SizedBox(height: 4),
          _SlimSlider(
            label: 'Shade',
            value: layout.overlayStrength * 100,
            min: 40,
            max: 100,
            suffix: '%',
            onChanged: (v) => update(
              () => onEdit(layout.copyWith(overlayStrength: v / 100)),
            ),
          ),
          const SizedBox(height: 12),
          const _SectionLabel('Accent'),
          const SizedBox(height: 6),
          _ColorDots(
            selectedColor: layout.accent ?? 0xffffffff,
            onChanged: (v) => update(
              () => onEdit(layout.copyWith(accent: v)),
            ),
          ),
        ],
      );
    },
  );
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 10),
    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
  );
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon, size: 17),
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
    onPressed: onPressed,
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.9,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _SlimSlider extends StatelessWidget {
  const _SlimSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(
          width: 46,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 28,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: cs.primary,
                inactiveTrackColor: cs.onSurface.withValues(alpha: 0.16),
                thumbColor: cs.onSurface,
                overlayColor: cs.primary.withValues(alpha: 0.2),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            '${value.round()}$suffix',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorDots extends StatelessWidget {
  const _ColorDots({
    required this.selectedColor,
    required this.onChanged,
  });

  final int selectedColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = [
      ..._palette,
      if (!_palette.contains(selectedColor)) selectedColor,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < colors.length; i++)
          Padding(
            padding: EdgeInsets.only(right: i == colors.length - 1 ? 0 : 8),
            child: GestureDetector(
              onTap: () => onChanged(colors[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Color(colors[i]),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selectedColor == colors[i]
                        ? cs.primary
                        : cs.onSurface.withValues(alpha: 0.22),
                    width: selectedColor == colors[i] ? 2 : 1,
                  ),
                ),
                child: selectedColor == colors[i]
                    ? Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: ThemeData.estimateBrightnessForColor(
                                  Color(colors[i]),
                                ) ==
                                Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
