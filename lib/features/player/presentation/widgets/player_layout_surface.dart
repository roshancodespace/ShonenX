import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

typedef PlayerControlMove = void Function(
  PlayerControl control, PlayerRegion region, PlayerControl? before,
);

class PlayerLayoutSurface extends StatefulWidget {
  const PlayerLayoutSurface({
    super.key,
    required this.layout,
    required this.actions,
    required this.specials,
    required this.timeline,
    this.selected,
    this.onSelect,
    this.onSelectAt,
    this.onMove,
  });

  final PlayerLayout layout;
  final Map<PlayerControl, AppActionItem> actions;
  final Map<PlayerControl, Widget> specials;
  final Widget timeline;
  final PlayerControl? selected;
  final ValueChanged<PlayerControl>? onSelect;
  final void Function(PlayerControl control, Offset globalPosition)? onSelectAt;
  final PlayerControlMove? onMove;

  @override
  State<PlayerLayoutSurface> createState() => _PlayerLayoutSurfaceState();
}

class _PlayerLayoutSurfaceState extends State<PlayerLayoutSurface> {
  final _dragging = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _dragging.dispose();
    super.dispose();
  }

  bool get _editing => widget.onMove != null;

  void _endDrag() => _dragging.value = false;

  BorderRadius _selectionRadius(PlayerControl control, PlayerControlStyle style) {
    if (widget.specials.containsKey(control)) {
      return switch (control) {
        PlayerControl.title || PlayerControl.time => BorderRadius.circular(10),
        _ => BorderRadius.circular(999),
      };
    }
    return BorderRadius.circular(
      style.shape == PlayerControlShape.rounded ? 14.0 : 999.0,
    );
  }

  Widget _control(PlayerControl control, PlayerRegion region) {
    final action = widget.actions[control];
    final style = widget.layout.styleFor(control);
    final special = widget.specials[control];
    final radius = style.shape == PlayerControlShape.rounded ? 12.0 : 999.0;
    final color = style.color == null ? Colors.white : Color(style.color!);

    final child = special ?? AppActionButtonGroup(
      height: (style.size + 16).clamp(42.0, 62.0),
      iconSize: style.size,
      outerRadius: radius,
      innerRadius: radius,
      pressedRadius: 12,
      variant: style.shape == PlayerControlShape.outline
          ? AppActionGroupVariant.outlined
          : AppActionGroupVariant.surface,
      backgroundColor: switch (style.shape) {
        PlayerControlShape.flat || PlayerControlShape.outline => Colors.transparent,
        _ => Colors.black54,
      },
      borderColor: color.withValues(alpha: 0.45),
      foregroundColor: color,
      items: [
        AppActionItem(
          icon: action!.icon,
          activeIcon: action.activeIcon,
          label: style.label ? action.label ?? control.label : null,
          tooltip: action.tooltip ?? control.label,
          badge: action.badge,
          enabled: action.enabled,
          isActive: action.isActive,
          isSelected: action.isSelected,
          onTap: action.onTap,
          onLongPress: action.onLongPress,
        ),
      ],
    );

    if (!_editing) return child;
    final ringRadius = _selectionRadius(control, style);

    return DragTarget<PlayerControl>(
      onWillAcceptWithDetails: (details) => details.data != control,
      onAcceptWithDetails: (details) {
        _endDrag();
        widget.onMove!(details.data, region, control);
      },
      builder: (context, candidates, _) => _EditableControl(
        control: control,
        ringRadius: ringRadius,
        isSelected: widget.selected == control,
        isTarget: candidates.isNotEmpty,
        onDragStarted: () => _dragging.value = true,
        onDragEnded: _endDrag,
        onTapAt: (pos) {
          if (widget.onSelectAt != null) {
            widget.onSelectAt!(control, pos);
          } else {
            widget.onSelect?.call(control);
          }
        },
        child: child,
      ),
    );
  }

  Widget _containerBox(
    PlayerRegion region,
    PlayerContainer container,
    int containerIndex,
  ) {
    final controls = container.items
        .where((c) => widget.actions.containsKey(c) || widget.specials.containsKey(c))
        .toList();
    if (controls.isEmpty) return const SizedBox.shrink();
    final style = container.style;
    final isGrouped = style != PlayerGroupStyle.separate;
    final radius = BorderRadius.circular(isGrouped ? 999 : 14);
    final gap = isGrouped ? 0.0 : 4.0;

    Widget inner = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < controls.length; i++) ...[
          if (i > 0 && gap > 0) SizedBox(width: gap),
          _control(controls[i], region),
        ],
      ],
    );

    if (isGrouped) {
      inner = DecoratedBox(
        decoration: BoxDecoration(
          color: style == PlayerGroupStyle.pill
              ? Colors.black.withValues(alpha: 0.52)
              : null,
          borderRadius: radius,
          border: style == PlayerGroupStyle.outline
              ? Border.all(color: Colors.white.withValues(alpha: 0.28), width: 1)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: inner,
        ),
      );
    }

    if (!_editing) return inner;
    return DragTarget<PlayerControl>(
      key: ValueKey('container_${region.name}_$containerIndex'),
      onAcceptWithDetails: (details) {
        _endDrag();
        widget.onMove!(details.data, region, null);
      },
      builder: (context, candidates, _) {
        final primary = Theme.of(context).colorScheme.primary;
        final isHovered = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: isHovered ? primary.withValues(alpha: 0.16) : Colors.transparent,
            borderRadius: radius,
            border: Border.all(
              color: isHovered ? primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: inner,
        );
      },
    );
  }

  Widget _region(PlayerRegion region, {bool end = false}) {
    final boxes = widget.layout.containersIn(region);
    final visibleBoxes = [
      for (var i = 0; i < boxes.length; i++)
        if (boxes[i].items.any((c) => widget.actions.containsKey(c) || widget.specials.containsKey(c)))
          (i, boxes[i]),
    ];

    final contents = visibleBoxes.isEmpty
        ? (!_editing
              ? const SizedBox.shrink()
              : ValueListenableBuilder<bool>(
                  valueListenable: _dragging,
                  builder: (_, dragging, _) => AnimatedOpacity(
                    opacity: dragging ? 1.0 : 0.45,
                    duration: const Duration(milliseconds: 140),
                    child: const SizedBox(
                      width: 44,
                      height: 36,
                      child: Center(
                        child: Icon(Icons.add_rounded, size: 18, color: Colors.white60),
                      ),
                    ),
                  ),
                ))
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < visibleBoxes.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _containerBox(region, visibleBoxes[i].$2, visibleBoxes[i].$1),
              ],
            ],
          );

    if (!_editing) return contents;
    return DragTarget<PlayerControl>(
      key: ValueKey(region),
      onAcceptWithDetails: (details) {
        _endDrag();
        widget.onMove!(details.data, region, null);
      },
      builder: (context, candidates, _) {
        final primary = Theme.of(context).colorScheme.primary;
        final isHovered = candidates.isNotEmpty;
        final isEmpty = visibleBoxes.isEmpty;
        final radius = BorderRadius.circular(isEmpty ? 999 : 18);
        return ValueListenableBuilder<bool>(
          valueListenable: _dragging,
          builder: (_, dragging, _) => AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: visibleBoxes.length > 1 && dragging
                ? const EdgeInsets.all(2)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: isHovered
                  ? primary.withValues(alpha: 0.14)
                  : (dragging
                        ? Colors.white.withValues(alpha: 0.05)
                        : (isEmpty
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.transparent)),
              borderRadius: radius,
              border: Border.all(
                color: isHovered
                    ? primary.withValues(alpha: 0.7)
                    : (dragging
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.transparent),
                width: 1.5,
              ),
            ),
            child: contents,
          ),
        );
      },
    );
  }

  Widget _pair(PlayerRegion start, PlayerRegion end) {
    final hasStart = widget.layout
        .inRegion(start)
        .any((c) => widget.actions.containsKey(c) || widget.specials.containsKey(c));
    final hasEnd = widget.layout
        .inRegion(end)
        .any((c) => widget.actions.containsKey(c) || widget.specials.containsKey(c));
    if (!hasStart && !hasEnd && !_editing) return const SizedBox.shrink();
    final showStart = hasStart || _editing;
    final showEnd = hasEnd || _editing;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Row(
            mainAxisAlignment: showStart && showEnd
                ? MainAxisAlignment.spaceBetween
                : (showStart
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.end),
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showStart) _region(start),
              if (showStart && showEnd) const SizedBox(width: 12),
              if (showEnd) _region(end, end: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shade(Alignment begin, Alignment end) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: [
            Colors.black.withValues(alpha: 0.88 * widget.layout.overlayStrength),
            Colors.transparent,
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: 104,
        child: _shade(Alignment.topCenter, Alignment.bottomCenter),
      ),
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        height: 168,
        child: _shade(Alignment.bottomCenter, Alignment.topCenter),
      ),
      Positioned(
        top: 12,
        left: 16,
        right: 16,
        child: _pair(PlayerRegion.topStart, PlayerRegion.topEnd),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _region(PlayerRegion.center),
        ),
      ),
      Positioned(
        bottom: MediaQuery.paddingOf(context).bottom + 12,
        left: 16,
        right: 16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pair(PlayerRegion.aboveStart, PlayerRegion.aboveEnd),
            const SizedBox(height: 6),
            widget.timeline,
            const SizedBox(height: 4),
            _pair(PlayerRegion.bottomStart, PlayerRegion.bottomEnd),
          ],
        ),
      ),
    ],
  );
}

class _EditableControl extends StatefulWidget {
  const _EditableControl({
    required this.control,
    required this.ringRadius,
    required this.isSelected,
    required this.isTarget,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onTapAt,
    required this.child,
  });

  final PlayerControl control;
  final BorderRadius ringRadius;
  final bool isSelected;
  final bool isTarget;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnded;
  final ValueChanged<Offset> onTapAt;
  final Widget child;

  @override
  State<_EditableControl> createState() => _EditableControlState();
}

class _EditableControlState extends State<_EditableControl> {
  bool _hovered = false;
  bool _pressed = false;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final scale = _pressed ? 0.94 : (_hovered && !_dragging ? 1.05 : 1.0);
    final fillColor = widget.isSelected
        ? primary.withValues(alpha: 0.16)
        : (_hovered
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.transparent);
    final borderColor = widget.isSelected
        ? primary
        : (_hovered ? Colors.white.withValues(alpha: 0.28) : Colors.transparent);

    return Stack(
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.none,
      children: [
        MouseRegion(
          cursor: _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: LongPressDraggable<PlayerControl>(
            key: ValueKey(widget.control),
            data: widget.control,
            onDragStarted: () {
              setState(() => _dragging = true);
              widget.onDragStarted();
            },
            onDragEnd: (_) {
              if (mounted) setState(() => _dragging = false);
              widget.onDragEnded();
            },
            onDraggableCanceled: (_, _) {
              if (mounted) setState(() => _dragging = false);
              widget.onDragEnded();
            },
            feedback: Material(
              type: MaterialType.transparency,
              child: Transform.scale(
                scale: 1.08,
                child: Opacity(opacity: 0.92, child: widget.child),
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.2, child: widget.child),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapCancel: () => setState(() => _pressed = false),
              onTapUp: (details) {
                setState(() => _pressed = false);
                widget.onTapAt(details.globalPosition);
              },
              child: AnimatedScale(
                scale: scale,
                duration: Duration(milliseconds: _pressed ? 80 : 140),
                curve: Curves.easeOutCubic,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: widget.ringRadius,
                    border: Border.all(color: borderColor, width: 2),
                  ),
                  child: IgnorePointer(child: widget.child),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: -3,
          top: 4,
          bottom: 4,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: widget.isTarget ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 120),
              child: AnimatedScale(
                scale: widget.isTarget ? 1.0 : 0.5,
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOutCubic,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
