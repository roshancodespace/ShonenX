import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class SourceAvatarIcon extends StatelessWidget {
  final SourceInfo source;
  final double size;
  final Color? color;

  const SourceAvatarIcon({
    super.key,
    required this.source,
    this.size = 16,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tint =
        color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    if (source.type == SourceType.metadata) {
      final tracker = TrackerType.tryFromId(source.id);
      if (tracker != null) {
        return tracker.getIconWidget(size: size, color: tint);
      }
    }
    final fallbackIcon = switch (source.type) {
      SourceType.inbuilt => Icons.home_rounded,
      SourceType.metadata => Icons.movie_outlined,
      SourceType.extension => Icons.extension_rounded,
    };

    if (source.iconUrl != null && source.iconUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SmartImage(
          imageUrl: source.iconUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              Icon(fallbackIcon, size: size, color: tint),
        ),
      );
    }
    return Icon(fallbackIcon, size: size, color: tint);
  }
}
