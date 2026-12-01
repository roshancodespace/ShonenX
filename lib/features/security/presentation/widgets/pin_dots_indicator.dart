import 'package:material_ui/material_ui.dart';

class PinDotsIndicator extends StatelessWidget {
  final int pinLength;
  final int enteredLength;
  final bool hasError;
  final String? errorText;

  const PinDotsIndicator({
    super.key,
    this.pinLength = 4,
    required this.enteredLength,
    this.hasError = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(pinLength, (index) {
            final isFilled = index < enteredLength;
            final dotColor = hasError
                ? cs.error
                : (isFilled ? cs.primary : cs.surfaceContainerHighest);

            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: isFilled ? 16 : 14,
              height: isFilled ? 16 : 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
              ),
            );
          }),
        ),
        if (errorText != null && errorText!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            errorText!,
            style: TextStyle(
              color: cs.error,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
