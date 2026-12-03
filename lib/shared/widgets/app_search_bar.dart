import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

class AppSearchBar extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final VoidCallback onBackPressed;
  final VoidCallback onClearPressed;
  final VoidCallback? onFilterPressed;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool hasFilters;
  final String hintText;
  final bool autofocus;
  final Widget? leading;
  final FocusNode? focusNode;
  final double height;
  final EdgeInsetsGeometry margin;
  final bool isExpanded;
  final double? expandedWidth;
  final VoidCallback? onExpand;

  const AppSearchBar({
    super.key,
    required this.controller,
    required this.onBackPressed,
    required this.onClearPressed,
    this.onFilterPressed,
    this.onSubmitted,
    this.onChanged,
    this.hasFilters = false,
    this.hintText = 'Search anime or manga...',
    this.autofocus = true,
    this.leading,
    this.focusNode,
    this.height = 52,
    this.margin = EdgeInsets.zero,
    this.isExpanded = true,
    this.expandedWidth,
    this.onExpand,
  });

  @override
  ConsumerState<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends ConsumerState<AppSearchBar> {
  FocusNode? _internalFocusNode;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null && _internalFocusNode != null) {
        _internalFocusNode!.removeListener(_handleFocusChange);
        _internalFocusNode!.dispose();
        _internalFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;
    final isFocused = _effectiveFocusNode.hasFocus;

    final radius = isClassic ? 12.0 : widget.height / 2;
    final bgColor = isClassic
        ? colors.surfaceContainerLow
        : (isFocused
              ? colors.surfaceContainerHighest
              : colors.surfaceContainerHigh);
    final borderColor = isFocused
        ? colors.primary.withValues(alpha: isClassic ? 0.9 : 0.6)
        : (isClassic
              ? colors.outlineVariant.withValues(alpha: 0.5)
              : Colors.transparent);

    final innerRadius = isClassic ? 4.0 : 6.0;
    final hasFilter = widget.onFilterPressed != null;

    final Widget content = !widget.isExpanded
        ? Material(
            key: const ValueKey('collapsed'),
            color: bgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onExpand,
              child: SizedBox(
                width: widget.height,
                height: widget.height,
                child: Icon(
                  Icons.search_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        : SizedBox(
            key: const ValueKey('expanded'),
            width: widget.expandedWidth,
            height: widget.height,
            child: Row(
              children: [
                Material(
                  color: bgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(radius),
                      right: Radius.circular(innerRadius),
                    ),
                    side: BorderSide(color: borderColor),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: widget.leading != null
                      ? SizedBox(
                          width: widget.height,
                          height: widget.height,
                          child: Center(child: widget.leading!),
                        )
                      : InkWell(
                          onTap: widget.onBackPressed,
                          child: SizedBox(
                            width: widget.height,
                            height: widget.height,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Container(
                    height: widget.height,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(innerRadius),
                        right: Radius.circular(
                          hasFilter ? innerRadius : radius,
                        ),
                      ),
                      border: Border.all(
                        color: borderColor,
                        width: isFocused ? 1.5 : 1,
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
                            textInputAction: TextInputAction.search,
                            style: theme.textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: widget.hintText,
                              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurfaceVariant.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              border: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                            ),
                            onChanged: widget.onChanged,
                            onSubmitted: widget.onSubmitted,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(200),
                            ],
                          ),
                        ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: widget.controller,
                          builder: (context, value, _) {
                            if (value.text.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              color: colors.onSurfaceVariant,
                              onPressed: widget.onClearPressed,
                            );
                          },
                        ),
                        if (!hasFilter) const SizedBox(width: 6),
                      ],
                    ),
                  ),
                ),
                if (hasFilter) ...[
                  const SizedBox(width: 2),
                  Material(
                    color: widget.hasFilters
                        ? colors.primaryContainer
                        : bgColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(innerRadius),
                        right: Radius.circular(radius),
                      ),
                      side: BorderSide(color: borderColor),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: widget.onFilterPressed,
                      child: SizedBox(
                        width: widget.height,
                        height: widget.height,
                        child: Icon(
                          Icons.tune_rounded,
                          color: widget.hasFilters
                              ? colors.onPrimaryContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

    return Padding(
      padding: widget.margin,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.centerRight,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: content,
        ),
      ),
    );
  }
}
