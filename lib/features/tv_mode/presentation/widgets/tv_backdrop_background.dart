import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/tv_mode/presentation/screens/tv_home_screen.dart';
import 'package:shonenx/shared/widgets/cached_blurred_image.dart';

class TvBackdropBackground extends ConsumerWidget {
  final double blurSigma;

  const TvBackdropBackground({super.key, this.blurSigma = 16.0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backdropUrl = ref.watch(tvFocusedBackdropProvider);

    if (backdropUrl == null || backdropUrl.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: SizedBox.expand(
              key: ValueKey(backdropUrl),
              child: Opacity(
                opacity: 0.2,
                child: CachedBlurredImage(
                  imageUrl: backdropUrl,
                  fit: BoxFit.cover,
                  sigma: blurSigma,
                  cacheWidth: 240,
                  maxWidthDiskCache: 1280,
                  fallback: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
