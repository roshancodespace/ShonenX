import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

const allAddonsIcon = Icons.layers_outlined;

class SourceAvatarIcon extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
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
    final peers = source.type == SourceType.extension
        ? ref.watch(source.mediaType.availableSourcesProvider).value ?? []
        : const <SourceInfo>[];
    final iconUrl = source.iconUrl;
    final sharedIcon = peers.any(
      (peer) => peer.name != source.name && peer.iconUrl == iconUrl,
    );
    final name = source.name.trim();
    final fallback = source.type == SourceType.extension && name.isNotEmpty
        ? Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              String.fromCharCode(name.runes.first).toUpperCase(),
              style: TextStyle(
                fontSize: size * 0.58,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          )
        : Icon(
            source.type == SourceType.inbuilt
                ? Icons.home_rounded
                : Icons.movie_outlined,
            size: size,
            color: tint,
          );

    if (iconUrl != null && iconUrl.isNotEmpty && !sharedIcon) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SmartImage(
          imageUrl: iconUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => fallback,
        ),
      );
    }
    return fallback;
  }
}
