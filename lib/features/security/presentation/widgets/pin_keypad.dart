import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';

class PinKeypad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback? onBiometricPressed;
  final bool showBiometricButton;
  final double buttonSize;

  const PinKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onDeletePressed,
    this.onBiometricPressed,
    this.showBiometricButton = false,
    this.buttonSize = 72,
  });

  Widget _buildDigitButton(BuildContext context, String digit) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(buttonSize * 0.34);

    return AppFocusHover(
      scaleFactor: 0.96,
      onTap: () {
        HapticFeedback.lightImpact();
        onDigitPressed(digit);
      },
      builder: (context, isFocused, isHovered) {
        final active = isFocused || isHovered;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: active ? cs.primaryContainer : cs.surfaceContainerHigh,
          ),
          alignment: Alignment.center,
          child: Text(
            digit,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w600,
              color: active ? cs.onPrimaryContainer : cs.onSurface,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required Color bg,
    required Color activeBg,
    required Color fg,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    final radius = BorderRadius.circular(buttonSize * 0.34);

    return AppFocusHover(
      scaleFactor: 0.96,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      onLongPress: onLongPress != null
          ? () {
              HapticFeedback.mediumImpact();
              onLongPress();
            }
          : null,
      builder: (context, isFocused, isHovered) {
        final active = isFocused || isHovered;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: active ? activeBg : bg,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 26, color: fg),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDigitButton(context, '1'),
              _buildDigitButton(context, '2'),
              _buildDigitButton(context, '3'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDigitButton(context, '4'),
              _buildDigitButton(context, '5'),
              _buildDigitButton(context, '6'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDigitButton(context, '7'),
              _buildDigitButton(context, '8'),
              _buildDigitButton(context, '9'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (showBiometricButton && onBiometricPressed != null)
                _buildActionButton(
                  context: context,
                  icon: Icons.fingerprint_rounded,
                  bg: cs.primaryContainer.withValues(alpha: 0.6),
                  activeBg: cs.primaryContainer,
                  fg: cs.primary,
                  onTap: onBiometricPressed!,
                )
              else
                SizedBox(width: buttonSize, height: buttonSize),
              _buildDigitButton(context, '0'),
              _buildActionButton(
                context: context,
                icon: Icons.backspace_outlined,
                bg: cs.surfaceContainerLow,
                activeBg: cs.surfaceContainerHighest,
                fg: cs.onSurfaceVariant,
                onTap: onDeletePressed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
