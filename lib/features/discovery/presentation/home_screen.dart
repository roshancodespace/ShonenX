import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/source_feed_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/features/discovery/presentation/widgets/continue/continue_media_row.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/horizontal_section.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/library_row.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/widgets/github_star_banner.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final activeSections = ref.watch(homeFeedSectionsProvider);
    final shellInsets = ShellFloatingInsets.of(context);

    return AppScaffold(
      body: RefreshIndicator(
        edgeOffset: shellInsets.top,
        onRefresh: () async {
          for (final section in activeSections) {
            if (section.isDiscovery) {
              ref.invalidate(homeSectionFeedProvider(section));
            } else if (section.isLibraryStatus &&
                section.homeSection?.libraryStatus != null &&
                section.homeSection?.targetTracker != TrackerType.local) {
              ref
                  .read(
                    cloudLibraryProvider((
                      status: section.homeSection!.libraryStatus!,
                      trackerType: section.homeSection!.targetTracker,
                      mediaType: section.mediaType,
                    )).notifier,
                  )
                  .refresh();
            }
          }
        },
        child: CustomScrollView(
          scrollCacheExtent: ScrollCacheExtent.pixels(500),
          slivers: [
            if (shellInsets.top > 0)
              SliverToBoxAdapter(child: SizedBox(height: shellInsets.top)),

            const GithubStarBanner.sliver(),

            if (activeSections.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: Text(context.t.home.noActiveSections)),
                ),
              )
            else ...[
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final section = activeSections[index];
                    return _KeepAliveSection(
                      key: ValueKey(section.id),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: _buildSectionWidget(context, ref, section),
                      ),
                    );
                  },
                  findChildIndexCallback: (Key key) {
                    if (key is ValueKey<String>) {
                      final index = activeSections.indexWhere(
                        (s) => s.id == key.value,
                      );
                      return index == -1 ? null : index;
                    }
                    return null;
                  },
                  childCount: activeSections.length,
                ),
              ),
            ],

            if (!activeSections.any((s) => s.isDiscovery))
              SliverToBoxAdapter(
                child: AppEmptyState(
                  icon: Icons.explore_off_rounded,
                  title: context.t.home.noActiveSections,
                  action: AppButton(
                    label: context.t.home.settingsTitle,
                    onPressed: () => context.pushSettingsHome(),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(height: AppPageInsets.bottomOf(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionWidget(
    BuildContext context,
    WidgetRef ref,
    HomeFeedSection section,
  ) {
    final localizedTitle = section.getLocalizedTitle(context);
    switch (section.type) {
      case HomeSectionType.continueMedia:
        return ContinueMediaRow(title: localizedTitle, type: section.mediaType);

      case HomeSectionType.libraryStatus:
        final hs = section.homeSection;
        if (hs == null || hs.libraryStatus == null) {
          return const SizedBox.shrink();
        }
        final activeTracker = hs.targetTracker != null
            ? ref
                  .watch(availableTrackersProvider)
                  .firstWhere((t) => t.type == hs.targetTracker!)
            : ref.watch(primaryTrackerProvider);

        return LibraryRow(
          title: localizedTitle,
          status: hs.libraryStatus!,
          targetTracker: activeTracker.type,
          targetMediaType: section.mediaType,
        );

      case HomeSectionType.discovery:
        final style = ref.watch(uiPrefsProvider.select((p) => p.cardStyle));
        final isWide = ref.watch(
          uiPrefsProvider.select((p) => p.isMediaCardWide(style.name)),
        );
        final feedData = ref.watch(homeSectionFeedProvider(section));
        final source = section.sourceInfo;
        void retrySource() => ref.invalidate(homeSectionFeedProvider(section));

        void searchSource() => context.pushDiscover(
          source: source?.key,
          type: section.mediaType,
          title: source?.name,
        );

        return HorizontalSection<UnifiedMedia>(
          titleWidget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizedTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (source != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SourceAvatarIcon(source: source, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      source.name,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
            ],
          ),
          height: style.getLayout(isWideMode: isWide).height,
          onMoreTap: () => context.pushDiscover(
            category: section.homeSection?.catalogId,
            type: section.mediaType,
            source: source?.key,
            title: section.title,
          ),
          data: feedData,
          compactStatus: source != null,
          emptyWidget: source == null
              ? null
              : SourceFeedStatus(onRetry: retrySource, onSearch: searchSource),
          errorBuilder: (context, error, st) => SourceFeedStatus(
            failure: SourceRequestFailure.from(
              error,
              sourceName: source?.name,
              baseUrl: source?.baseUrl,
            ),
            onRetry: retrySource,
            onSearch: searchSource,
          ),
          skeletonItemBuilder: (context, index) {
            return MediaCard(
              media: UnifiedMedia(
                id: 'skeleton-${section.id}-$index',
                type: MediaType.ANIME,
                title: const MediaTitle(english: 'Placeholder Title'),
                cover: '',
                format: 'TV',
                score: 8.5,
                year: 2026,
              ),
              tag: 'skeleton-${section.id}-$index',
              style: style,
              onTap: () {},
            );
          },
          itemBuilder: (context, item) {
            return MediaCard(
              media: item,
              tag: '${section.id}-${item.id}',
              style: style,
              onTap: () => context.pushDetails(
                mediaType: item.type,
                media: item,
                tag: '${section.id}-${item.id}',
              ),
            );
          },
        );
    }
  }
}

class _KeepAliveSection extends StatefulWidget {
  final Widget child;
  const _KeepAliveSection({super.key, required this.child});

  @override
  State<_KeepAliveSection> createState() => _KeepAliveSectionState();
}

class _KeepAliveSectionState extends State<_KeepAliveSection>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
