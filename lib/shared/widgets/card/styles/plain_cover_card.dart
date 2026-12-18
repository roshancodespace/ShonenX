import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

import '../card_content.dart';
import '../parts/card_badges.dart';
import '../parts/card_thumbnail.dart';

class PlainCoverCard extends StatelessWidget {
  final CardContent content;

  const PlainCoverCard({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(GlobalUI.uiRoundness);

    return AnimatedContainer(
      duration: Durations.short4,
      width: content.width,
      height: content.height,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: content.isActive
              ? cs.primary
              : cs.primary.withValues(alpha: 0),
          width: 2.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CardThumbnail(
            imageUrl: content.isWideMode
                ? content.landscapeArtwork
                : (content.media.cover ?? content.media.banner),
            width: content.width,
            height: content.height,
            borderRadius: radius,
            heroTag: content.heroTag,
            isActive: content.isActive,
          ),
          CardCornerBadges(
            topLeft: content.topLeftBadge,
            topRight: content.topRightBadge,
            bottomLeft: content.bottomLeftBadge,
            bottomRight: content.bottomRightBadge,
          ),
        ],
      ),
    );
  }
}
