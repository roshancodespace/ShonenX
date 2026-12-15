import 'package:flutter/widgets.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';

import 'card_content.dart';
import 'styles/cinematic_card.dart';
import 'styles/classic_card.dart';
import 'styles/compact_card.dart';
import 'styles/editorial_card.dart';
import 'styles/expressive_card.dart';
import 'styles/frosted_card.dart';
import 'styles/liquid_glass_card.dart';
import 'styles/material_card.dart';
import 'styles/minimal_card.dart';
import 'styles/neon_card.dart';
import 'styles/plain_cover_card.dart';
import 'styles/wide_banner_card.dart';

class CardRenderer extends StatelessWidget {
  final MediaCardStyle style;
  final CardContent content;

  const CardRenderer({super.key, required this.style, required this.content});

  @override
  Widget build(BuildContext context) {
    final Widget card = switch (style) {
      MediaCardStyle.classic => ClassicCard(content: content),
      MediaCardStyle.minimal => MinimalCard(content: content),
      MediaCardStyle.expressive => ExpressiveCard(content: content),
      MediaCardStyle.material => MaterialCard(content: content),
      MediaCardStyle.cinematic => CinematicCard(content: content),
      MediaCardStyle.neon => NeonCard(content: content),
      MediaCardStyle.compact => CompactCard(content: content),
      MediaCardStyle.editorial => EditorialCard(content: content),
      MediaCardStyle.wideBanner => WideBannerCard(content: content),
      MediaCardStyle.frosted => FrostedCard(content: content),
      MediaCardStyle.liquidGlass => LiquidGlassCard(content: content),
      MediaCardStyle.plainCover => PlainCoverCard(content: content),
    };

    return RepaintBoundary(
      child: SizedBox(
        width: content.width,
        height: content.height,
        child: card,
      ),
    );
  }
}
