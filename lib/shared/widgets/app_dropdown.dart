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
    this.customTrigger,
    this.openOnTap = true,
    this.onMenuStateChanged,
  });

  @override
  AppDropdownState<T> createState() => AppDropdownState<T>();
}

class AppDropdownState<T> extends ConsumerState<AppDropdown<T>> {
  final _controller = MenuController();
  final _selectedItemKey = GlobalKey();
  double _triggerWidth = 0;

  bool get isOpen => _controller.isOpen;
  bool get _enabled => widget.onChanged != null && widget.items.isNotEmpty;
  Duration get _motionDuration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180);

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
    if (_enabled && !isOpen) _controller.open();
  }

  Future<void> closeMenu() async => _controller.close();

  void _toggleMenu() {
    if (isOpen) {
      _controller.close();
    } else {
      openMenu();
    }
  }

  void _onOpen() {
    setState(() => _triggerWidth = context.size?.width ?? 0);
    widget.onMenuStateChanged?.call(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final item = _selectedItemKey.currentContext;
      if (mounted && isOpen && item != null) {
        Scrollable.ensureVisible(item, alignment: 0.5);
      }
    });
  }

  void _onClose() {
    setState(() {});
    widget.onMenuStateChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isExpressive =
        ref.watch(uiPrefsProvider.select((p) => p.settingsStyle)) ==
        SettingsStyle.expressive;
    final selectedIndex = widget.items.indexWhere(
      (i) => i.value == widget.value,
    );
    final screen = MediaQuery.sizeOf(context);
    final maxWidth = math.max(0.0, screen.width - 24);
    final minWidth = math.min(maxWidth, math.max(160.0, _triggerWidth));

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
        reservedPadding: const EdgeInsets.all(12),
        clipBehavior: Clip.antiAlias,
        style: MenuStyle(
          minimumSize: WidgetStatePropertyAll(Size(minWidth, 0)),
          maximumSize: WidgetStatePropertyAll(
            Size(maxWidth, screen.height * 0.6),
          ),
          padding: WidgetStatePropertyAll(EdgeInsets.all(isExpressive ? 6 : 4)),
          backgroundColor: WidgetStatePropertyAll(cs.surfaceContainerHigh),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isExpressive ? 22 : 12),
              side: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.25),
              ),
            ),
          ),
        ),
        menuChildren: [
          for (var i = 0; i < widget.items.length; i++) ...[
            if (i > 0 && isExpressive) const SizedBox(height: 3),
            _buildItem(cs, i, selectedIndex, isExpressive, minWidth),
          ],
        ],
        child: _buildTrigger(cs, isExpressive, selectedIndex),
      ),
    );
  }

  Widget _buildItem(
    ColorScheme cs,
    int index,
    int selectedIndex,
    bool isExpressive,
    double minWidth,
  ) {
    final item = widget.items[index];
    final isSelected = index == selectedIndex;
    final radius = isExpressive
        ? AppCardPosition.at(
            index,
            widget.items.length,
          ).radiusFor(outer: 16, inner: 6)
        : BorderRadius.circular(8);
    return Semantics(
      key: isSelected ? _selectedItemKey : null,
      selected: isSelected,
      child: MenuItemButton(
        onPressed: item.enabled
            ? () {
                item.onTap?.call();
                widget.onChanged?.call(item.value);
              }
            : null,
        trailingIcon: isSelected
            ? const Icon(Icons.check_rounded, size: 17)
            : null,
        style: MenuItemButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          minimumSize: Size(
            math.max(0, minWidth - (isExpressive ? 12 : 8)),
            44,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          backgroundColor: isSelected
              ? cs.primaryContainer.withValues(alpha: isExpressive ? 1 : 0.65)
              : isExpressive
              ? cs.surfaceContainer
              : Colors.transparent,
          foregroundColor: isSelected ? cs.onPrimaryContainer : cs.onSurface,
          textStyle: TextStyle(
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

  Widget _buildTrigger(ColorScheme cs, bool isExpressive, int selectedIndex) {
    final custom = widget.customTrigger;
    if (custom != null) {
      if (!widget.openOnTap) return custom;
      return InkWell(
        onTap: _enabled ? _toggleMenu : null,
        borderRadius: BorderRadius.circular(999),
        child: custom,
      );
    }

    final radius = BorderRadius.circular(isExpressive ? 24.0 : 12.0);
    final restingSide = isExpressive
        ? BorderSide.none
        : BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3));
    final openSide = BorderSide(
      color: cs.primary.withValues(alpha: 0.7),
      width: 1.5,
    );

    final iconSize = widget.compact ? 16.0 : 20.0;
    final label = _buildSelectedDisplay(cs, selectedIndex);

    return AnimatedOpacity(
      opacity: _enabled ? 1.0 : 0.55,
      duration: _motionDuration,
      child: AnimatedSize(
        duration: _motionDuration,
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.centerStart,
        child: Material(
          color: cs.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: isOpen ? openSide : restingSide,
          ),
          clipBehavior: Clip.antiAlias,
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
                  if (widget.isExpanded)
                    Expanded(child: label)
                  else
                    Flexible(child: label),
                  SizedBox(width: widget.compact ? 4 : 8),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: _motionDuration,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: iconSize,
                      color: isOpen ? cs.primary : cs.onSurfaceVariant,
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

  Widget _buildSelectedDisplay(ColorScheme cs, int selectedIndex) {
    final fontSize = widget.compact ? 12.5 : 14.0;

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
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                ),
                child: widget.items[selectedIndex].child,
              )
            : Text(
                widget.hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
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
