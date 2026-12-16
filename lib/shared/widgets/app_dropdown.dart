import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';

class AppDropdown<T> extends ConsumerStatefulWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final DropdownButtonBuilder? selectedItemBuilder;
  final String hint;
  final bool isExpanded;
  final bool compact;
  final IconData? leadingIcon;
  final bool highlighted;
  final Widget? customTrigger;
  final bool openOnTap;
  final ValueChanged<bool>? onMenuStateChanged;

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    this.onChanged,
    this.selectedItemBuilder,
    this.hint = 'Choose an option',
    this.isExpanded = false,
    this.compact = false,
    this.leadingIcon,
    this.highlighted = false,
    this.customTrigger,
    this.openOnTap = true,
    this.onMenuStateChanged,
  });

  @override
  AppDropdownState<T> createState() => AppDropdownState<T>();
}

class _Look {
  const _Look(this.expressive);

  final bool expressive;

  double get menuRadius => expressive ? 22 : 12;
  double get menuPadding => expressive ? 6 : 4;
  double get triggerRadius => expressive ? 24 : 12;
  double get itemGap => expressive ? 3 : 0;
  double get itemInset => expressive ? 12 : 8;
}

class _MenuEntrance extends StatelessWidget {
  const _MenuEntrance({
    required this.index,
    required this.enabled,
    required this.child,
  });

  final int index;
  final bool enabled;
  final Widget child;

  static const _baseMs = 170;
  static const _staggerMs = 22;
  static const _maxStaggered = 8;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final delay = math.min(index, _maxStaggered) * _staggerMs;
    final total = _baseMs + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 8),
          child: child,
        ),
      ),
    );
  }
}

class AppDropdownState<T> extends ConsumerState<AppDropdown<T>> {
  final _controller = MenuController();
  final _selectedItemKey = GlobalKey();
  double _triggerWidth = 0;

  bool get isOpen => _controller.isOpen;
  bool get _enabled => widget.onChanged != null && widget.items.isNotEmpty;
  bool get _animate => !MediaQuery.disableAnimationsOf(context);
  Duration get _motionDuration =>
      _animate ? const Duration(milliseconds: 180) : Duration.zero;

  @override
  void didUpdateWidget(AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (isOpen && !_enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_enabled) _controller.close();
      });
    }
  }

  void openMenu() {
    if (!_enabled || isOpen) return;
    _controller.open();
  }

  Future<void> closeMenu() async => _controller.close();

  void _toggleMenu() => isOpen ? _controller.close() : openMenu();

  void _onOpen() {
    final width = context.size?.width ?? 0;
    setState(() => _triggerWidth = width);
    widget.onMenuStateChanged?.call(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !isOpen) return;
      final item = _selectedItemKey.currentContext;
      if (item == null) return;
      final menuScroll = Scrollable.maybeOf(item);
      final itemRenderObject = item.findRenderObject();
      if (menuScroll != null && itemRenderObject != null) {
        // Keep the reveal inside the menu, even when the trigger is in a tab.
        menuScroll.position.ensureVisible(itemRenderObject, alignment: 0.5);
      }
    });
  }

  void _onClose() {
    if (mounted) setState(() {});
    widget.onMenuStateChanged?.call(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  void _select(DropdownMenuItem<T> item) {
    item.onTap?.call();
    widget.onChanged?.call(item.value);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final look = _Look(
      ref.watch(uiPrefsProvider.select((p) => p.settingsStyle)) ==
          SettingsStyle.expressive,
    );
    final selectedIndex = widget.items.indexWhere(
      (i) => i.value == widget.value,
    );
    final screen = MediaQuery.sizeOf(context);
    final horizontalMargin = ((screen.width - _triggerWidth) / 2).clamp(
      0.0,
      12.0,
    );
    final maxWidth = screen.width - 2 * horizontalMargin;
    final minWidth = math.min(maxWidth, math.max(160.0, _triggerWidth));
    final animate = _animate;

    return PopScope(
      canPop: !isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _controller.close();
      },
      child: MenuAnchor(
        controller: _controller,
        onOpen: _onOpen,
        onClose: _onClose,
        consumeOutsideTap: true,
        crossAxisUnconstrained: false,
        alignmentOffset: const Offset(0, 6),
        reservedPadding: EdgeInsets.symmetric(
          horizontal: horizontalMargin,
          vertical: 12,
        ),
        clipBehavior: Clip.antiAlias,
        style: MenuStyle(
          visualDensity: VisualDensity.standard,
          minimumSize: WidgetStatePropertyAll(Size(minWidth, 0)),
          maximumSize: WidgetStatePropertyAll(
            Size(maxWidth, screen.height * 0.6),
          ),
          padding: WidgetStatePropertyAll(EdgeInsets.all(look.menuPadding)),
          backgroundColor: WidgetStatePropertyAll(cs.surfaceContainerHigh),
          elevation: const WidgetStatePropertyAll(3),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(look.menuRadius),
              side: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
        ),
        menuChildren: List.generate(widget.items.length * 2 - 1, (n) {
          if (n.isOdd) return SizedBox(height: look.itemGap);
          final i = n ~/ 2;
          return _MenuEntrance(
            index: i,
            enabled: animate,
            child: _buildItem(cs, look, i, selectedIndex, minWidth),
          );
        }),
        child: _buildTrigger(cs, look, selectedIndex),
      ),
    );
  }

  Widget _buildItem(
    ColorScheme cs,
    _Look look,
    int index,
    int selectedIndex,
    double minWidth,
  ) {
    final item = widget.items[index];
    final isSelected = index == selectedIndex;
    final radius = look.expressive
        ? AppCardPosition.at(
            index,
            widget.items.length,
          ).radiusFor(outer: 16, inner: 6)
        : BorderRadius.circular(8);

    final Color background = isSelected
        ? cs.primaryContainer.withValues(alpha: look.expressive ? 1 : 0.65)
        : look.expressive
        ? cs.surfaceContainer
        : Colors.transparent;

    return Semantics(
      key: isSelected ? _selectedItemKey : null,
      selected: isSelected,
      child: MenuItemButton(
        onPressed: item.enabled ? () => _select(item) : null,
        trailingIcon: isSelected
            ? const Icon(Icons.check_rounded, size: 17)
            : null,
        style: MenuItemButton.styleFrom(
          visualDensity: VisualDensity.standard,
          shape: RoundedRectangleBorder(borderRadius: radius),
          minimumSize: Size(math.max(0, minWidth - look.itemInset), 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          backgroundColor: background,
          foregroundColor: isSelected ? cs.onPrimaryContainer : cs.onSurface,
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        child: DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: item.child,
        ),
      ),
    );
  }

  Widget _buildTrigger(ColorScheme cs, _Look look, int selectedIndex) {
    final custom = widget.customTrigger;
    if (custom != null) {
      if (!widget.openOnTap) return custom;
      return Semantics(
        button: true,
        enabled: _enabled,
        expanded: isOpen,
        child: InkWell(
          onTap: _enabled ? _toggleMenu : null,
          borderRadius: BorderRadius.circular(999),
          child: custom,
        ),
      );
    }

    final radius = BorderRadius.circular(look.triggerRadius);
    final side = isOpen
        ? BorderSide(color: cs.primary.withValues(alpha: 0.7), width: 1.5)
        : look.expressive
        ? BorderSide.none
        : BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3));
    final label = _buildSelectedDisplay(cs, selectedIndex);
    final icon = widget.leadingIcon;
    final iconSize = widget.compact ? 16.0 : 20.0;

    return Semantics(
      button: true,
      enabled: _enabled,
      expanded: isOpen,
      child: AnimatedOpacity(
        opacity: _enabled ? 1.0 : 0.55,
        duration: _motionDuration,
        child: AnimatedSize(
          duration: _motionDuration,
          curve: Curves.easeOutCubic,
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: _motionDuration,
            curve: Curves.easeOutCubic,
            decoration: ShapeDecoration(
              color: widget.highlighted
                  ? cs.secondaryContainer
                  : cs.surfaceContainerHighest,
              shape: RoundedRectangleBorder(borderRadius: radius),
            ),
            foregroundDecoration: ShapeDecoration(
              shape: RoundedRectangleBorder(borderRadius: radius, side: side),
            ),
            child: Material(
              type: MaterialType.transparency,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: radius),
              child: InkWell(
                onTap: _enabled ? _toggleMenu : null,
                borderRadius: radius,
                child: Padding(
                  padding: widget.compact
                      ? const EdgeInsets.fromLTRB(11, 6, 8, 6)
                      : const EdgeInsets.fromLTRB(16, 11, 12, 11),
                  child: Row(
                    mainAxisSize: widget.isExpanded
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: iconSize,
                          color: widget.highlighted
                              ? cs.onSecondaryContainer
                              : cs.primary,
                        ),
                        SizedBox(width: widget.compact ? 6 : 8),
                      ],
                      if (widget.isExpanded)
                        Expanded(child: label)
                      else
                        Flexible(child: label),
                      SizedBox(width: widget.compact ? 4 : 8),
                      AnimatedRotation(
                        turns: isOpen ? 0.5 : 0,
                        duration: _motionDuration,
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: iconSize,
                          color: isOpen
                              ? cs.primary
                              : widget.highlighted
                              ? cs.onSecondaryContainer
                              : cs.onSurfaceVariant,
                        ),
                      ),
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

  Widget _buildSelectedDisplay(ColorScheme cs, int selectedIndex) {
    final fontSize = widget.compact ? 12.5 : 14.0;
    final textStyle = Theme.of(context).textTheme.labelLarge;

    Widget? custom;
    final builder = widget.selectedItemBuilder;
    if (builder != null && selectedIndex >= 0) {
      final built = builder(context);
      if (selectedIndex < built.length) custom = built[selectedIndex];
    }

    final Widget content =
        custom ??
        (selectedIndex >= 0
            ? DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle?.copyWith(
                  color: widget.highlighted
                      ? cs.onSecondaryContainer
                      : cs.onSurface,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                ),
                child: widget.items[selectedIndex].child,
              )
            : Text(
                widget.hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                ),
              ));

    return AnimatedSwitcher(
      duration: _motionDuration,
      child: KeyedSubtree(key: ValueKey<int>(selectedIndex), child: content),
    );
  }
}
