import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

const double _kScreenMargin = 12.0;

const double _kMenuGap = 6.0;

const double _kMenuMinWidth = 160.0;
const double _kMenuMinHeight = 120.0;
const double _kMenuMaxHeightFraction = 0.6;

const double _kEstimatedItemHeight = 48.0;

const int _kMaxStaggeredItems = 8;

const Duration _kOpenDuration = Duration(milliseconds: 220);
const Duration _kCloseDuration = Duration(milliseconds: 160);
const Duration _kFastDuration = Duration(milliseconds: 180);

final Animatable<Offset> _swapSlide = Tween<Offset>(
  begin: const Offset(0, 0.3),
  end: Offset.zero,
);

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

class AppDropdownState<T> extends ConsumerState<AppDropdown<T>>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _selectedItemKey = GlobalKey();

  late final AnimationController _animController;
  late final CurvedAnimation _expandAnim;
  late final Animation<double> _scaleAnim;

  _MenuPlacement _placement = const _MenuPlacement();
  bool _isOpen = false;

  bool get _enabled => widget.onChanged != null && widget.items.isNotEmpty;
  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _animController = AnimationController(
      vsync: this,
      duration: _kOpenDuration,
      reverseDuration: _kCloseDuration,
    );
    _expandAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _scaleAnim = _expandAnim.drive(Tween<double>(begin: 0.94, end: 1.0));
  }

  @override
  void didUpdateWidget(AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isOpen && !_enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_closeMenu());
      });
    }
  }

  @override
  void didChangeMetrics() {
    if (_isOpen) unawaited(_closeMenu());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    _expandAnim.dispose();
    _animController.dispose();
    super.dispose();
  }

  bool get isOpen => _isOpen;

  void openMenu() {
    if (!_enabled || _isOpen) return;
    _openMenu();
  }

  Future<void> closeMenu() => _closeMenu();

  void _toggleMenu() {
    if (!_enabled) return;
    if (_isOpen) {
      unawaited(_closeMenu());
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    _placement = _computePlacement();

    setState(() => _isOpen = true);
    widget.onMenuStateChanged?.call(true);
    _overlayController.show();
    _animController.forward(from: 0.0);

    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelectedItem());
  }

  Future<void> _closeMenu() async {
    if (!_isOpen) return;
    setState(() => _isOpen = false);
    widget.onMenuStateChanged?.call(false);

    await _animController.reverse();

    if (mounted && !_isOpen && _overlayController.isShowing) {
      _overlayController.hide();
    }
  }

  void _revealSelectedItem() {
    final itemContext = _selectedItemKey.currentContext;
    if (!mounted || !_isOpen || itemContext == null) return;
    Scrollable.ensureVisible(itemContext, alignment: 0.5);
  }

  void _select(DropdownMenuItem<T> item) {
    unawaited(_closeMenu());
    item.onTap?.call();
    widget.onChanged?.call(item.value);
  }

  _MenuPlacement _computePlacement() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return const _MenuPlacement();

    final screen = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final origin = box.localToGlobal(Offset.zero);
    final size = box.size;

    final minLeft = safe.left + _kScreenMargin;
    final maxRight = screen.width - safe.right - _kScreenMargin;
    final triggerRight = origin.dx + size.width;
    final alignRight = origin.dx + size.width / 2 > screen.width / 2;

    final availableW = alignRight
        ? triggerRight - minLeft
        : maxRight - origin.dx;
    final maxWidth = math.min(
      math.max(120.0, maxRight - minLeft),
      math.max(_kMenuMinWidth, availableW),
    );

    var dx = 0.0;
    if (alignRight && triggerRight > maxRight) {
      dx = maxRight - triggerRight;
    } else if (!alignRight && origin.dx < minLeft) {
      dx = minLeft - origin.dx;
    }

    final spaceBelow =
        screen.height -
        safe.bottom -
        _kScreenMargin -
        (origin.dy + size.height);
    final spaceAbove = origin.dy - (safe.top + _kScreenMargin);
    final maxAllowed = screen.height * _kMenuMaxHeightFraction;
    final estimatedHeight = math.min(
      widget.items.length * _kEstimatedItemHeight + 16.0,
      maxAllowed,
    );
    final openAbove = spaceBelow < estimatedHeight && spaceAbove > spaceBelow;
    final availableH = openAbove ? spaceAbove : spaceBelow;

    return _MenuPlacement(
      openAbove: openAbove,
      alignRight: alignRight,
      minWidth: math.min(math.max(size.width, _kMenuMinWidth), maxWidth),
      maxWidth: maxWidth,
      maxHeight: math.min(
        maxAllowed,
        math.max(_kMenuMinHeight, availableH - _kMenuGap),
      ),
      dx: dx,
    );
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

    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,
        overlayChildBuilder: (_) => _buildMenu(cs, isExpressive, selectedIndex),
        child: _buildTrigger(cs, isExpressive, selectedIndex),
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
      duration: _kFastDuration,
      child: AnimatedSize(
        duration: _reduceMotion ? Duration.zero : _kFastDuration,
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.centerStart,
        child: Material(
          color: cs.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: _isOpen ? openSide : restingSide,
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
                  AnimatedBuilder(
                    animation: _expandAnim,
                    builder: (_, _) => Transform.rotate(
                      angle: _expandAnim.value * math.pi,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: iconSize,
                        color: Color.lerp(
                          cs.onSurfaceVariant,
                          cs.primary,
                          _expandAnim.value,
                        ),
                      ),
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
      duration: _reduceMotion ? Duration.zero : _kFastDuration,
      layoutBuilder: _swapLayout,
      transitionBuilder: _swapTransition,
      child: KeyedSubtree(key: ValueKey<int>(selectedIndex), child: content),
    );
  }

  Widget _buildMenu(ColorScheme cs, bool isExpressive, int selectedIndex) {
    final p = _placement;
    final items = widget.items;
    final menuRadius = isExpressive ? 22.0 : 12.0;

    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_closeMenu());
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => unawaited(_closeMenu()),
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: p.targetAnchor,
            followerAnchor: p.followerAnchor,
            offset: p.offset,
            child: FadeTransition(
              opacity: _expandAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                alignment: p.followerAnchor,
                child: RepaintBoundary(
                  child: Material(
                    type: MaterialType.transparency,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: p.minWidth,
                        maxWidth: p.maxWidth,
                        maxHeight: p.maxHeight,
                      ),
                      child: IntrinsicWidth(
                        child: Container(
                          padding: EdgeInsets.all(isExpressive ? 6 : 4),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(menuRadius),
                            border: Border.all(
                              color: cs.outlineVariant.withValues(
                                alpha: isExpressive ? 0.25 : 0.2,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: cs.shadow.withValues(alpha: 0.28),
                                blurRadius: isExpressive ? 20 : 14,
                                offset: Offset(0, isExpressive ? 8 : 4),
                              ),
                            ],
                          ),
                          child: Scrollbar(
                            controller: _scrollController,
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              primary: false,
                              physics: const ClampingScrollPhysics(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < items.length; i++) ...[
                                    if (i > 0 && isExpressive)
                                      const SizedBox(height: 3),
                                    _staggered(
                                      i,
                                      _AppDropdownItem<T>(
                                        key: i == selectedIndex
                                            ? _selectedItemKey
                                            : null,
                                        item: items[i],
                                        isSelected:
                                            items[i].value == widget.value,
                                        isExpressive: isExpressive,
                                        radius: isExpressive
                                            ? _itemRadius(i, items.length)
                                            : BorderRadius.circular(8),
                                        onTap: () => _select(items[i]),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _staggered(int index, Widget child) {
    if (index >= _kMaxStaggeredItems || _reduceMotion) return child;

    final start = index * 0.05;
    final progress = _animController.drive(
      CurveTween(
        curve: Interval(start, start + 0.6, curve: Curves.easeOutCubic),
      ),
    );
    final from = Offset(0, _placement.openAbove ? 0.15 : -0.15);

    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: progress.drive(Tween<Offset>(begin: from, end: Offset.zero)),
        child: child,
      ),
    );
  }

  static BorderRadius _itemRadius(int index, int total) {
    const outer = Radius.circular(16);
    const inner = Radius.circular(6);
    if (total <= 1) return const BorderRadius.all(outer);
    if (index == 0) {
      return const BorderRadius.vertical(top: outer, bottom: inner);
    }
    if (index == total - 1) {
      return const BorderRadius.vertical(top: inner, bottom: outer);
    }
    return const BorderRadius.all(inner);
  }
}

Widget _swapLayout(Widget? current, List<Widget> previous) {
  return Stack(
    alignment: AlignmentDirectional.centerStart,
    children: [...previous, if (current != null) current],
  );
}

Widget _swapTransition(Widget child, Animation<double> animation) {
  return FadeTransition(
    opacity: animation,
    child: SlideTransition(position: animation.drive(_swapSlide), child: child),
  );
}

@immutable
class _MenuPlacement {
  final bool openAbove;
  final bool alignRight;
  final double minWidth;
  final double maxWidth;
  final double maxHeight;

  final double dx;

  const _MenuPlacement({
    this.openAbove = false,
    this.alignRight = false,
    this.minWidth = _kMenuMinWidth,
    this.maxWidth = 320.0,
    this.maxHeight = 280.0,
    this.dx = 0.0,
  });

  Alignment get targetAnchor => openAbove
      ? (alignRight ? Alignment.topRight : Alignment.topLeft)
      : (alignRight ? Alignment.bottomRight : Alignment.bottomLeft);

  Alignment get followerAnchor => openAbove
      ? (alignRight ? Alignment.bottomRight : Alignment.bottomLeft)
      : (alignRight ? Alignment.topRight : Alignment.topLeft);

  Offset get offset => Offset(dx, openAbove ? -_kMenuGap : _kMenuGap);
}

class _AppDropdownItem<T> extends StatelessWidget {
  final DropdownMenuItem<T> item;
  final bool isSelected;
  final bool isExpressive;
  final BorderRadius radius;
  final VoidCallback onTap;

  const _AppDropdownItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.isExpressive,
    required this.radius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = item.enabled;

    final bg = isSelected
        ? (isExpressive
              ? cs.primaryContainer
              : cs.primaryContainer.withValues(alpha: 0.65))
        : (isExpressive ? cs.surfaceContainer : Colors.transparent);
    final baseFg = isSelected ? cs.onPrimaryContainer : cs.onSurface;
    final fg = enabled ? baseFg : baseFg.withValues(alpha: 0.38);

    return Semantics(
      selected: isSelected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(color: bg, borderRadius: radius),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: radius,
            hoverColor: fg.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      child: item.child,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.check_rounded, size: 17, color: fg),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
