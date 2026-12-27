import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

typedef PlayerControlMove = void Function(
  PlayerControl control, PlayerRegion region, PlayerControl? before,
);

class PlayerLayoutSurface extends StatelessWidget {
  const PlayerLayoutSurface({
    super.key, required this.layout, required this.actions,
    required this.specials, required this.timeline,
    this.selected, this.onSelect, this.onMove,
  });

  final PlayerLayout layout;
  final Map<PlayerControl, AppActionItem> actions;
  final Map<PlayerControl, Widget> specials;
  final Widget timeline;
  final PlayerControl? selected;
  final ValueChanged<PlayerControl>? onSelect;
  final PlayerControlMove? onMove;

  Widget _control(PlayerControl control, PlayerRegion region) {
    final action = actions[control];
    final style = layout.styleFor(control);
    final special = specials[control];
    final radius = style.shape == PlayerControlShape.rounded ? 12.0 : 100.0;
    final color = style.color == null ? Colors.white : Color(style.color!);
    final child = special ?? AppActionButtonGroup(
      height: (style.size + 16).clamp(44.0, 64.0),
      iconSize: style.size,
      outerRadius: radius,
      innerRadius: radius,
      pressedRadius: 12,
      variant: style.shape == PlayerControlShape.outline
          ? AppActionGroupVariant.outlined : AppActionGroupVariant.surface,
      backgroundColor: switch (style.shape) {
        PlayerControlShape.flat || PlayerControlShape.outline => Colors.transparent,
        _ => Colors.black54,
      },
      borderColor: color.withValues(alpha: 0.6),
      foregroundColor: color,
      items: [
        AppActionItem(
          icon: action!.icon, activeIcon: action.activeIcon,
          label: style.label ? action.label ?? control.label : null,
          tooltip: action.tooltip ?? control.label,
          badge: action.badge, enabled: action.enabled,
          isActive: action.isActive, isSelected: action.isSelected,
          onTap: action.onTap, onLongPress: action.onLongPress,
        ),
      ],
    );
    if (onMove == null) return child;
    return DragTarget<PlayerControl>(
      onWillAcceptWithDetails: (details) => details.data != control,
      onAcceptWithDetails: (details) => onMove!(details.data, region, control),
      builder: (context, candidates, _) => LongPressDraggable<PlayerControl>(
        key: ValueKey(control),
        data: control,
        feedback: Material(type: MaterialType.transparency,
          child: Opacity(opacity: 0.85, child: child)),
        childWhenDragging: Opacity(opacity: 0.25, child: child),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect?.call(control),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: selected == control || candidates.isNotEmpty
                  ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
                  : null,
            ),
            child: IgnorePointer(child: child),
          ),
        ),
      ),
    );
  }

  Widget _region(PlayerRegion region, {bool end = false}) {
    final controls = layout.inRegion(region)
        .where((c) => actions.containsKey(c) || specials.containsKey(c)).toList();
    final group = layout.groups[region] ?? PlayerGroupStyle.separate;
    Widget contents = controls.isEmpty
        ? (onMove == null ? const SizedBox.shrink() : const SizedBox(
            width: 44, height: 44, child: Icon(Icons.add, color: Colors.white54)))
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: end,
            child: Row(mainAxisSize: MainAxisSize.min,
              children: [for (final c in controls) _control(c, region)]),
          );
    if (controls.isNotEmpty && group != PlayerGroupStyle.separate) {
      contents = DecoratedBox(
        decoration: BoxDecoration(
          color: group == PlayerGroupStyle.pill ? Colors.black54 : null,
          borderRadius: BorderRadius.circular(32),
          border: group == PlayerGroupStyle.outline ? Border.all(color: Colors.white38) : null,
        ),
        child: contents,
      );
    }
    if (onMove == null) return contents;
    return DragTarget<PlayerControl>(
      key: ValueKey(region),
      onAcceptWithDetails: (details) => onMove!(details.data, region, null),
      builder: (context, candidates, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: candidates.isNotEmpty ? Colors.white24 : null,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: candidates.isNotEmpty ? Colors.white : Colors.white24),
        ),
        child: contents,
      ),
    );
  }

  Widget _pair(PlayerRegion start, PlayerRegion end) {
    final hasStart = layout.inRegion(start).any((c) => actions.containsKey(c) || specials.containsKey(c));
    final hasEnd = layout.inRegion(end).any((c) => actions.containsKey(c) || specials.containsKey(c));
    if (!hasStart && !hasEnd && onMove == null) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (hasStart || onMove != null)
          Flexible(flex: 5, child: Align(alignment: Alignment.centerLeft, child: _region(start))),
        if (hasEnd || onMove != null)
          Flexible(flex: 6, child: Align(alignment: Alignment.centerRight, child: _region(end, end: true))),
      ],
    );
  }

  Widget _shade(Alignment begin, Alignment end) => IgnorePointer(
    child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
      begin: begin, end: end,
      colors: [Colors.black.withValues(alpha: 0.92 * layout.overlayStrength), Colors.transparent],
    ))),
  );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned(top: 0, left: 0, right: 0, height: 100,
        child: _shade(Alignment.topCenter, Alignment.bottomCenter)),
      Positioned(bottom: 0, left: 0, right: 0, height: 160,
        child: _shade(Alignment.bottomCenter, Alignment.topCenter)),
      Positioned(top: 8, left: 12, right: 12,
        child: _pair(PlayerRegion.topStart, PlayerRegion.topEnd)),
      Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
        child: _region(PlayerRegion.center))),
      Positioned(bottom: MediaQuery.paddingOf(context).bottom + 8, left: 12, right: 12,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _pair(PlayerRegion.aboveStart, PlayerRegion.aboveEnd),
          timeline,
          _pair(PlayerRegion.bottomStart, PlayerRegion.bottomEnd),
        ])),
    ],
  );
}
