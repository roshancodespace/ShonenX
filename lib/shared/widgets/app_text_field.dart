import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

class AppTextField extends ConsumerWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final InputDecoration? decoration;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextStyle? style;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final bool autofocus;
  final bool readOnly;
  final bool? showCursor;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool expands;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final MaxLengthEnforcement? maxLengthEnforcement;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final AutovalidateMode? autovalidateMode;
  final ScrollPhysics? scrollPhysics;
  final EdgeInsets scrollPadding;
  final bool compact;
  final bool filled;
  final double? borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.decoration,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.autofocus = false,
    this.readOnly = false,
    this.showCursor,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.expands = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onTap,
    this.onEditingComplete,
    this.onSubmitted,
    this.onFieldSubmitted,
    this.onSaved,
    this.validator,
    this.inputFormatters,
    this.enabled = true,
    this.autovalidateMode,
    this.scrollPhysics,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.compact = false,
    this.filled = true,
    this.borderRadius,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;

    final base = decoration ?? const InputDecoration();
    final isBorderless = base.border == InputBorder.none;
    final radius = borderRadius ?? (isClassic ? 10.0 : 16.0);

    OutlineInputBorder outline(Color color, {double width = 1.0}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );

    final effectiveDecoration = isBorderless
        ? base.copyWith(
            labelText: base.labelText ?? labelText,
            hintText: base.hintText ?? hintText,
            helperText: base.helperText ?? helperText,
            errorText: base.errorText ?? errorText,
            prefixIcon: base.prefixIcon ?? prefixIcon,
            suffixIcon: base.suffixIcon ?? suffixIcon,
            prefixText: base.prefixText ?? prefixText,
            suffixText: base.suffixText ?? suffixText,
          )
        : base.copyWith(
            labelText: base.labelText ?? labelText,
            hintText: base.hintText ?? hintText,
            helperText: base.helperText ?? helperText,
            errorText: base.errorText ?? errorText,
            prefixIcon: base.prefixIcon ?? prefixIcon,
            suffixIcon: base.suffixIcon ?? suffixIcon,
            prefixText: base.prefixText ?? prefixText,
            suffixText: base.suffixText ?? suffixText,
            filled: base.filled ?? filled,
            fillColor:
                base.fillColor ??
                cs.surfaceContainerHighest.withValues(
                  alpha: isClassic ? 0.35 : 0.48,
                ),
            isDense: base.isDense ?? compact,
            contentPadding:
                base.contentPadding ??
                contentPadding ??
                (compact
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                    : const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
            border:
                base.border ??
                outline(
                  cs.outlineVariant.withValues(alpha: isClassic ? 0.55 : 0.28),
                ),
            enabledBorder:
                base.enabledBorder ??
                outline(
                  cs.outlineVariant.withValues(alpha: isClassic ? 0.55 : 0.28),
                ),
            focusedBorder:
                base.focusedBorder ?? outline(cs.primary, width: 1.8),
            errorBorder: base.errorBorder ?? outline(cs.error),
            focusedErrorBorder:
                base.focusedErrorBorder ?? outline(cs.error, width: 1.8),
            disabledBorder:
                base.disabledBorder ??
                outline(cs.outlineVariant.withValues(alpha: 0.18)),
          );

    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      decoration: effectiveDecoration,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      autofocus: autofocus,
      readOnly: readOnly,
      showCursor: showCursor,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      expands: expands,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      maxLengthEnforcement: maxLengthEnforcement,
      onChanged: onChanged,
      onTap: onTap,
      onEditingComplete: onEditingComplete,
      onFieldSubmitted: onFieldSubmitted ?? onSubmitted,
      onSaved: onSaved,
      validator: validator,
      inputFormatters: inputFormatters,
      enabled: enabled,
      autovalidateMode: autovalidateMode,
      scrollPhysics: scrollPhysics,
      scrollPadding: scrollPadding,
    );
  }
}
