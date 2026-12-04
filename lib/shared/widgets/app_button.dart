import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

enum AppButtonVariant { primary, tonal, outlined, text, destructive }

enum AppButtonSize { small, medium, large }

enum AppButtonShape { round, square }

class AppButton extends ConsumerStatefulWidget {
  final String label;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final AppButtonShape shape;
  final bool isLoading;
  final bool isExpanded;
  final double? borderRadius;
  final double? pressedBorderRadius;
  final double? height;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final TextStyle? textStyle;
  final String? tooltip;
  final String? semanticLabel;
  final bool enableHaptics;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.shape = AppButtonShape.round,
    this.isLoading = false,
    this.isExpanded = false,
    this.borderRadius,
    this.pressedBorderRadius,
    this.height,
    this.iconSize,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.textStyle,
    this.tooltip,
    this.semanticLabel,
    this.enableHaptics = true,
  });

  @override
  ConsumerState<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends ConsumerState<AppButton> {
  static const Curve _morphCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve _scaleCurve = Cubic(0.34, 1.2, 0.3, 1.0);

  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) {
      setState(() => _pressed = value);
    }
  }

  void _handleTap() {
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onPressed?.call();
  }

  double _resolveRadius(bool isClassic, double height) {
    if (isClassic) {
      return widget.borderRadius ?? 10.0;
    }
    if (widget.borderRadius != null) {
      if (_pressed) {
        return widget.pressedBorderRadius ??
            (widget.borderRadius! * 0.65).clamp(6.0, 24.0);
      }
      return widget.borderRadius!;
    }
    if (widget.shape == AppButtonShape.square) {
      final rest = (height * 0.32).clamp(10.0, 16.0);
      return _pressed
          ? (widget.pressedBorderRadius ?? (height * 0.2).clamp(6.0, 10.0))
          : rest;
    }
    return _pressed
        ? (widget.pressedBorderRadius ?? (height * 0.28).clamp(8.0, 14.0))
        : (height / 2);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;
    final enabled = widget.onPressed != null && !widget.isLoading;

    final (
      defaultHeight,
      hPad,
      fontSize,
      defaultIconSize,
    ) = switch (widget.size) {
      AppButtonSize.small => (34.0, 14.0, 12.5, 16.0),
      AppButtonSize.medium => (44.0, 20.0, 14.0, 18.0),
      AppButtonSize.large => (54.0, 26.0, 15.0, 20.0),
    };

    final effectiveHeight = widget.height ?? defaultHeight;
    final effectiveIconSize = widget.iconSize ?? defaultIconSize;

    final (defaultBg, defaultFg, defaultBorder) = switch (widget.variant) {
      AppButtonVariant.primary => (cs.primary, cs.onPrimary, null),
      AppButtonVariant.tonal => (
        cs.secondaryContainer,
        cs.onSecondaryContainer,
        null,
      ),
      AppButtonVariant.outlined => (
        Colors.transparent,
        cs.primary,
        cs.outlineVariant,
      ),
      AppButtonVariant.text => (Colors.transparent, cs.primary, null),
      AppButtonVariant.destructive => (
        isClassic ? cs.error : cs.errorContainer,
        isClassic ? cs.onError : cs.onErrorContainer,
        null,
      ),
    };

    final baseBg = widget.backgroundColor ?? defaultBg;
    final fg = widget.foregroundColor ?? defaultFg;
    final borderColor = widget.borderColor ?? defaultBorder;

    final effectiveBg = enabled
        ? baseBg
        : (baseBg == Colors.transparent
              ? Colors.transparent
              : cs.onSurface.withValues(alpha: 0.12));
    final effectiveFg = enabled ? fg : cs.onSurface.withValues(alpha: 0.38);

    final overlayAlpha = !enabled
        ? 0.0
        : (_pressed ? 0.14 : (_hovered ? 0.08 : 0.0));
    final fill = overlayAlpha == 0.0
        ? effectiveBg
        : (effectiveBg == Colors.transparent
              ? effectiveFg.withValues(alpha: overlayAlpha)
              : Color.alphaBlend(
                  effectiveFg.withValues(alpha: overlayAlpha),
                  effectiveBg,
                ));

    final radius = _resolveRadius(isClassic, effectiveHeight);

    final staticLeading =
        widget.leading ??
        (widget.icon != null
            ? Icon(widget.icon, size: effectiveIconSize, color: effectiveFg)
            : null);

    final leadingWidget = widget.isLoading
        ? SizedBox(
            key: const ValueKey('loading'),
            width: effectiveIconSize,
            height: effectiveIconSize,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
              color: effectiveFg,
            ),
          )
        : (staticLeading != null
              ? KeyedSubtree(key: const ValueKey('icon'), child: staticLeading)
              : null);

    Widget content = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: enabled ? (_) => _setPressed(true) : null,
      onPointerUp: enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: (!isClassic && _pressed) ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: _scaleCurve,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: _morphCurve,
          constraints: BoxConstraints(minHeight: effectiveHeight),
          padding: widget.padding ?? EdgeInsets.symmetric(horizontal: hPad),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: _focused
                ? Border.all(
                    color: widget.variant == AppButtonVariant.primary
                        ? cs.onSurface
                        : cs.primary,
                    width: 2,
                  )
                : borderColor != null
                ? Border.all(
                    color: enabled
                        ? borderColor
                        : cs.onSurface.withValues(alpha: 0.12),
                  )
                : null,
          ),
          child: AppFocusHover(
            onTap: enabled ? _handleTap : null,
            onLongPress: enabled ? widget.onLongPress : null,
            canRequestFocus: enabled,
            scaleFactor: 1.0,
            onHoverChange: enabled
                ? (v) {
                    if (_hovered != v) setState(() => _hovered = v);
                  }
                : null,
            onFocusChange: enabled
                ? (v) {
                    if (_focused != v) setState(() => _focused = v);
                  }
                : null,
            child: Row(
              mainAxisSize: widget.isExpanded
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingWidget != null) ...[
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: _morphCurve,
                    child: leadingWidget,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        widget.textStyle ??
                        TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          color: effectiveFg,
                          letterSpacing: 0.1,
                        ),
                  ),
                ),
                if (widget.trailing != null) ...[
                  const SizedBox(width: 6),
                  IconTheme(
                    data: IconThemeData(
                      color: effectiveFg,
                      size: effectiveIconSize,
                    ),
                    child: widget.trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    content = Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      child: content,
    );

    if (widget.tooltip != null) {
      content = Tooltip(message: widget.tooltip!, child: content);
    }

    return widget.isExpanded
        ? SizedBox(width: double.infinity, child: content)
        : content;
  }
}
