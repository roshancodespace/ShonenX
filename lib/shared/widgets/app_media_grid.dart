import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AppMediaGrid extends ConsumerWidget {
  final int itemCount;
  final Widget Function(BuildContext context, int index, MediaCardStyle style)
  itemBuilder;
  final bool isLoading;
  final bool isLoadingMore;
  final bool showLoadingIndicator;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;
  final EdgeInsetsGeometry padding;
  final String skeletonTagPrefix;

  const AppMediaGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.showLoadingIndicator = true,
    this.scrollController,
    this.physics,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 136),
    this.skeletonTagPrefix = 'skeleton',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(uiPrefsProvider.select((s) => s.cardStyle));
    final isWideMode = ref.watch(
      uiPrefsProvider.select((s) => s.isMediaCardWide(style.name)),
    );
    final scale = ref.watch(themePrefsProvider.select((s) => s.uiScaleFactor));
    final layout = style.getScaledLayout(scale, isWideMode: isWideMode);

    final gridDelegate = SliverGridDelegateWithMinCrossAxisExtent(
      minCrossAxisExtent: layout.width,
      childAspectRatio: layout.aspectRatio,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    );

    if (isLoading) {
      return Column(
        children: [
          if (showLoadingIndicator)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: AppProgressIndicator(type: AppProgressType.linear),
            ),
          Expanded(
            child: Skeletonizer(
              enabled: true,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: padding,
                gridDelegate: gridDelegate,
                itemCount: 12,
                itemBuilder: (context, index) => MediaCard(
                  media: UnifiedMedia(
                    id: '$skeletonTagPrefix-$index',
                    type: MediaType.ANIME,
                    title: const MediaTitle(english: 'Placeholder Title'),
                    format: 'TV',
                    score: 8.5,
                    year: 2026,
                  ),
                  tag: '$skeletonTagPrefix-$index',
                  style: style,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      controller: scrollController,
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: keyboardDismissBehavior,
      slivers: [
        SliverPadding(
          padding: padding,
          sliver: SliverGrid(
            gridDelegate: gridDelegate,
            delegate: SliverChildBuilderDelegate(
              (context, index) => itemBuilder(context, index, style),
              childCount: itemCount,
            ),
          ),
        ),
        if (isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: AppProgressIndicator(
                    type: AppProgressType.circular,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
