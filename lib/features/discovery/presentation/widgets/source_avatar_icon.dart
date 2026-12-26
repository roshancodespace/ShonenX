import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class SourceAvatarIcon extends StatelessWidget {
  final SourceInfo source;
  final double size;

  const SourceAvatarIcon({super.key, required this.source, this.size = 16});

  @override
  Widget build(BuildContext context) {
    if (source.type == SourceType.metadata) {
      final tracker = TrackerType.tryFromId(source.id);
      if (tracker != null) return tracker.getIconWidget(size: size);
    }
    final fallbackIcon = source.type == SourceType.inbuilt
        ? Icons.home_rounded
        : Icons.extension_rounded;
    final color = Theme.of(context).colorScheme.primary;

    if (source.iconUrl != null && source.iconUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SmartImage(
          imageUrl: source.iconUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              Icon(fallbackIcon, size: size, color: color),
        ),
      );
    }
    return Icon(fallbackIcon, size: size, color: color);
  }
}
