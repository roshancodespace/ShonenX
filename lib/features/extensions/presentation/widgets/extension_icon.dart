import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class ExtensionIcon extends StatelessWidget {
  final String? iconUrl;
  final double size;
  final double radius;
  final IconData fallbackIcon;

  const ExtensionIcon({
    super.key,
    required this.iconUrl,
    this.size = 40,
    this.radius = 10,
    this.fallbackIcon = Icons.extension_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasUrl = iconUrl != null && iconUrl!.trim().isNotEmpty;

    final fallback = Center(
      child: Icon(
        fallbackIcon,
        size: size * 0.54,
        color: cs.onSurfaceVariant,
      ),
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      child: hasUrl
          ? SmartImage(
              imageUrl: iconUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}
