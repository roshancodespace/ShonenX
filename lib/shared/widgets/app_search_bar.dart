import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

class AppSearchBar extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final VoidCallback onBackPressed;
  final VoidCallback onClearPressed;
  final VoidCallback? onFilterPressed;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool hasFilters;
  final String? filterBadge;
  final String hintText;
  final bool autofocus;
  final bool enabled;
  final bool readOnly;
  final Widget? leading;
  final List<AppActionItem>? trailingActions;
  final FocusNode? focusNode;
  final double height;
  final EdgeInsetsGeometry margin;
  final bool isExpanded;
  final double? expandedWidth;
  final VoidCallback? onExpand;
  final double gap;
  final double? outerRadius;
  final double? innerRadius;
  final Color? backgroundColor;
  final Color? focusedBackgroundColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final int maxLength;
  final TextInputType? keyboardType;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final String? backTooltip;
  final String? clearTooltip;
  final String? filterTooltip;
  final String? searchTooltip;
  final bool enableHaptics;

  const AppSearchBar({
    super.key,
    required this.controller,
    required this.onBackPressed,
    required this.onClearPressed,
    this.onFilterPressed,
    this.onSubmitted,
    this.onChanged,
    this.onTap,
    this.hasFilters = false,
    this.filterBadge,
    this.hintText = 'Search anime or manga...',
    this.autofocus = true,
    this.enabled = true,
    this.readOnly = false,
    this.leading,
    this.trailingActions,
    this.focusNode,
    this.height = 52,
    this.margin = EdgeInsets.zero,
    this.isExpanded = true,
    this.expandedWidth,
    this.onExpand,
    this.gap = 2.0,
    this.outerRadius,
    this.innerRadius,
    this.backgroundColor,
    this.focusedBackgroundColor,
    this.borderColor,
    this.focusedBorderColor,
    this.maxLength = 200,
    this.keyboardType,
    this.textStyle,
    this.hintStyle,
    this.backTooltip,
    this.clearTooltip,
    this.filterTooltip,
    this.searchTooltip,
    this.enableHaptics = true,
  });

  @override
  ConsumerState<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends ConsumerState<AppSearchBar> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);

  FocusNode? _internalFocusNode;
  late final ValueNotifier<bool> _focusNotifier;
  late List<TextInputFormatter> _inputFormatters;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNotifier = ValueNotifier<bool>(_effectiveFocusNode.hasFocus);
    _inputFormatters = [LengthLimitingTextInputFormatter(widget.maxLength)];
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.maxLength != oldWidget.maxLength) {
      _inputFormatters = [LengthLimitingTextInputFormatter(widget.maxLength)];
    }
    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null && _internalFocusNode != null) {
        _internalFocusNode!.removeListener(_handleFocusChange);
        _internalFocusNode!.dispose();
        _internalFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _focusNotifier.value = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    _focusNotifier.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    final focused = _effectiveFocusNode.hasFocus;
    if (_focusNotifier.value != focused) {
      _focusNotifier.value = focused;
    }
  }

  void _triggerHaptic() {
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;

    final outerR = widget.outerRadius ?? (isClassic ? 12.0 : widget.height / 2);
    final innerR = widget.innerRadius ?? (isClassic ? 4.0 : 8.0);
    final hasFilter = widget.onFilterPressed != null;
    final hasTrailingActions =
        widget.trailingActions != null && widget.trailingActions!.isNotEmpty;
    final hasRightSegment = hasFilter || hasTrailingActions;

    return Padding(
      padding: widget.margin,
      child: ValueListenableBuilder<bool>(
        valueListenable: _focusNotifier,
        builder: (context, isFocused, _) {
          final bgColor = isFocused
              ? (widget.focusedBackgroundColor ??
                    (isClassic
                        ? colors.surfaceContainerLow
                        : colors.surfaceContainerHighest))
              : (widget.backgroundColor ??
                    (isClassic
                        ? colors.surfaceContainerLow
                        : colors.surfaceContainerHigh));

          final borderColor = isFocused
              ? (widget.focusedBorderColor ??
                    colors.primary.withValues(alpha: isClassic ? 0.95 : 0.85))
              : (widget.borderColor ??
                    (isClassic
                        ? colors.outlineVariant.withValues(alpha: 0.5)
                        : Colors.transparent));
          final borderWidth = isFocused ? 1.5 : 1.0;

          final content = !widget.isExpanded
              ? _SearchSegmentButton(
                  key: const ValueKey('collapsed'),
                  width: widget.height,
                  height: widget.height,
                  color: bgColor,
                  borderColor: borderColor,
                  borderWidth: borderWidth,
                  borderRadius: BorderRadius.circular(outerR),
                  pressedRadius: BorderRadius.circular(
                    isClassic ? outerR : (widget.height * 0.28).clamp(10, 16),
                  ),
                  tooltip: widget.searchTooltip,
                  onTap: widget.onExpand == null
                      ? null
                      : () {
                          _triggerHaptic();
                          widget.onExpand!();
                        },
                  child: Icon(
                    Icons.search_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                )
              : SizedBox(
                  key: const ValueKey('expanded'),
                  width: widget.expandedWidth,
                  height: widget.height,
                  child: Row(
                    children: [
                      _SearchSegmentButton(
                        width: widget.height,
                        height: widget.height,
                        color: bgColor,
                        borderColor: borderColor,
                        borderWidth: borderWidth,
                        borderRadius: BorderRadiusDirectional.horizontal(
                          start: Radius.circular(outerR),
                          end: Radius.circular(innerR),
                        ),
                        pressedRadius: BorderRadius.circular(
                          isClassic ? outerR : 14.0,
                        ),
                        tooltip: widget.leading == null
                            ? widget.backTooltip
                            : null,
                        onTap: widget.leading != null
                            ? null
                            : () {
                                _triggerHaptic();
                                widget.onBackPressed();
                              },
                        child:
                            widget.leading ??
                            Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                      SizedBox(width: widget.gap),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: _morphCurve,
                          height: widget.height,
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(innerR),
                              right: Radius.circular(
                                hasRightSegment ? innerR : outerR,
                              ),
                            ),
                            border: borderColor == Colors.transparent
                                ? null
                                : Border.all(
                                    color: borderColor,
                                    width: borderWidth,
                                    strokeAlign: BorderSide.strokeAlignInside,
                                  ),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              Expanded(
                                child: TextField(
                                  controller: widget.controller,
                                  focusNode: _effectiveFocusNode,
                                  autofocus: widget.autofocus,
                                  enabled: widget.enabled,
                                  readOnly: widget.readOnly,
                                  keyboardType: widget.keyboardType,
                                  textInputAction: TextInputAction.search,
                                  style:
                                      widget.textStyle ??
                                      theme.textTheme.bodyLarge,
                                  decoration: InputDecoration(
                                    hintText: widget.hintText,
                                    hintStyle:
                                        widget.hintStyle ??
                                        theme.textTheme.bodyLarge?.copyWith(
                                          color: colors.onSurfaceVariant
                                              .withValues(alpha: 0.7),
                                        ),
                                    border: InputBorder.none,
                                    filled: false,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                  onTap: widget.onTap,
                                  onChanged: widget.onChanged,
                                  onSubmitted: widget.onSubmitted,
                                  inputFormatters: _inputFormatters,
                                ),
                              ),
                              ValueListenableBuilder<TextEditingValue>(
                                valueListenable: widget.controller,
                                builder: (context, value, _) {
                                  final hasText = value.text.isNotEmpty;
                                  return AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 160),
                                    switchInCurve: _morphCurve,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: (child, animation) =>
                                        FadeTransition(
                                          opacity: animation,
                                          child: ScaleTransition(
                                            scale: animation,
                                            child: child,
                                          ),
                                        ),
                                    child: hasText
                                        ? IconButton(
                                            key: const ValueKey('clear'),
                                            tooltip: widget.clearTooltip,
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 20,
                                            ),
                                            color: colors.onSurfaceVariant,
                                            onPressed: () {
                                              _triggerHaptic();
                                              widget.onClearPressed();
                                            },
                                          )
                                        : const SizedBox.shrink(
                                            key: ValueKey('empty'),
                                          ),
                                  );
                                },
                              ),
                              if (!hasRightSegment) const SizedBox(width: 6),
                            ],
                          ),
                        ),
                      ),
                      if (hasTrailingActions) ...[
                        SizedBox(width: widget.gap),
                        AppActionButtonGroup(
                          items: widget.trailingActions!,
                          outlined: isClassic || isFocused,
                          variant: (isClassic || isFocused)
                              ? AppActionGroupVariant.outlined
                              : AppActionGroupVariant.surface,
                          height: widget.height,
                          gap: widget.gap,
                          outerRadius: hasFilter ? innerR : outerR,
                          innerRadius: innerR,
                          backgroundColor: bgColor,
                          foregroundColor: colors.onSurfaceVariant,
                          borderColor: borderColor,
                          enableHaptics: widget.enableHaptics,
                        ),
                      ],
                      if (hasFilter) ...[
                        SizedBox(width: widget.gap),
                        _SearchSegmentButton(
                          width: widget.height,
                          height: widget.height,
                          color: widget.hasFilters
                              ? colors.primaryContainer
                              : bgColor,
                          borderColor: borderColor,
                          borderWidth: borderWidth,
                          borderRadius: BorderRadiusDirectional.horizontal(
                            start: Radius.circular(innerR),
                            end: Radius.circular(outerR),
                          ),
                          pressedRadius: BorderRadius.circular(
                            isClassic ? outerR : 14.0,
                          ),
                          tooltip: widget.filterTooltip,
                          onTap: () {
                            _triggerHaptic();
                            widget.onFilterPressed!();
                          },
                          child: Badge(
                            label: widget.filterBadge != null
                                ? Text(widget.filterBadge!)
                                : null,
                            isLabelVisible:
                                widget.filterBadge != null || widget.hasFilters,
                            smallSize: widget.filterBadge == null ? 8 : null,
                            backgroundColor: colors.primary,
                            textColor: colors.onPrimary,
                            child: Icon(
                              Icons.tune_rounded,
                              color: widget.hasFilters
                                  ? colors.onPrimaryContainer
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );

          return AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: _morphCurve,
            alignment: Alignment.centerRight,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: _morphCurve,
              switchOutCurve: Curves.easeInCubic,
              child: content,
            ),
          );
        },
      ),
    );
  }
}

class _SearchSegmentButton extends StatefulWidget {
  final double width;
  final double height;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final BorderRadiusGeometry borderRadius;
  final BorderRadiusGeometry pressedRadius;
  final String? tooltip;
  final VoidCallback? onTap;
  final Widget child;

  const _SearchSegmentButton({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    required this.borderColor,
    this.borderWidth = 1.0,
    required this.borderRadius,
    required this.pressedRadius,
    this.tooltip,
    this.onTap,
    required this.child,
  });

  @override
  State<_SearchSegmentButton> createState() => _SearchSegmentButtonState();
}

class _SearchSegmentButtonState extends State<_SearchSegmentButton> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = _pressed && widget.onTap != null
        ? widget.pressedRadius
        : widget.borderRadius;
    final resolvedRadius = effectiveRadius.resolve(Directionality.of(context));

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: _morphCurve,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: effectiveRadius,
        border: widget.borderColor == Colors.transparent
            ? null
            : Border.all(
                color: widget.borderColor,
                width: widget.borderWidth,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: widget.onTap == null
            ? Center(child: widget.child)
            : InkWell(
                onTap: widget.onTap,
                borderRadius: resolvedRadius,
                onHighlightChanged: (v) {
                  if (_pressed != v) setState(() => _pressed = v);
                },
                child: Center(child: widget.child),
              ),
      ),
    );

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: widget.tooltip == null
          ? content
          : Tooltip(message: widget.tooltip!, child: content),
    );
  }
}
