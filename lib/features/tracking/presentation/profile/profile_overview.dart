part of 'profile_screen.dart';

class _Overview extends ConsumerWidget {
  const _Overview({
    required this.subject,
    required this.type,
    required this.sections,
    required this.onSection,
    required this.adapter,
  });
  final ProfileSubject subject;
  final TrackerType type;
  final List<ProfileSection> sections;
  final ValueChanged<ProfileSection> onSection;
  final ProfileAdapter adapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final profile = subject.profile;
    final stats =
        profile.animeCount != null ||
        profile.mangaCount != null ||
        profile.episodesWatched != null ||
        profile.minutesWatched != null;
    final favorites = [...?profile.favorites, ...?profile.mangaFavorites];
    final hasShortcuts =
        sections.contains(ProfileSection.people) ||
        sections.contains(ProfileSection.reviews) ||
        sections.contains(ProfileSection.discussions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stats)
          StaggeredFadeIn(
            index: 0,
            delay: const Duration(milliseconds: 35),
            duration: const Duration(milliseconds: 300),
            child: TrackerProfileStatsSection(
              trackerType: type,
              profile: profile,
            ),
          ),
        if (type == TrackerType.local) ...[
          if (stats) const SizedBox(height: 22),
          StaggeredFadeIn(
            index: 1,
            delay: const Duration(milliseconds: 35),
            duration: const Duration(milliseconds: 300),
            child: ref
                .watch(shonenxLocalMetricsProvider)
                .when(
                  data: (metrics) {
                    final rank = TrackerProfileCapabilities.rankForEpisodes(
                      metrics.streamedSessions,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TrackerLocalTelemetryCard(metrics: metrics),
                        const SizedBox(height: 16),
                        AppCardGroup(
                          padding: EdgeInsets.zero,
                          children: [
                            AppCardSurface(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              onTap: () => AppDialog.show(
                                context: context,
                                title: 'ShonenX ranks',
                                child: AppCardGroup(
                                  padding: EdgeInsets.zero,
                                  gap: 3,
                                  children: [
                                    for (final tier
                                        in TrackerProfileCapabilities.rankTiers)
                                      AppCardSurface(
                                        selected: tier.title == rank,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    tier.title,
                                                    style: theme
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    tier.requirement,
                                                    style: theme
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                          color: cs
                                                              .onSurfaceVariant,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (tier.title == rank)
                                              Icon(
                                                Icons.check_circle_rounded,
                                                size: 18,
                                                color: cs.primary,
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'SHONENX RANK',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 1.0,
                                                color: cs.onSurfaceVariant,
                                              ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          rank,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 20,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  loading: () =>
                      const AppProgressIndicator(type: AppProgressType.linear),
                  error: (error, _) => Text(profileError(error)),
                ),
          ),
          const SizedBox(height: 16),
          StaggeredFadeIn(
            index: 2,
            delay: const Duration(milliseconds: 35),
            duration: const Duration(milliseconds: 300),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppActionButtonGroup(
                outlined: false,
                variant: AppActionGroupVariant.surface,
                items: [
                  AppActionItem(
                    icon: Icons.history_rounded,
                    label: 'Watch history',
                    onTap: () =>
                        context.push('/continue/${MediaType.ANIME.id}'),
                  ),
                  AppActionItem(
                    icon: Icons.menu_book_outlined,
                    label: 'Reading history',
                    onTap: () =>
                        context.push('/continue/${MediaType.MANGA.id}'),
                  ),
                  AppActionItem(
                    icon: Icons.video_library_outlined,
                    label: 'Library',
                    onTap: () => context.go('/library'),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (hasShortcuts) ...[
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: AppActionButtonGroup(
              outlined: false,
              variant: AppActionGroupVariant.surface,
              items: [
                if (sections.contains(ProfileSection.people))
                  AppActionItem(
                    icon: Icons.group_outlined,
                    label: 'People',
                    onTap: () => onSection(ProfileSection.people),
                  ),
                if (sections.contains(ProfileSection.reviews))
                  AppActionItem(
                    icon: Icons.rate_review_outlined,
                    label: 'Reviews',
                    onTap: () => onSection(ProfileSection.reviews),
                  ),
                if (sections.contains(ProfileSection.discussions))
                  AppActionItem(
                    icon: Icons.forum_outlined,
                    label: 'Discussions',
                    onTap: () => onSection(ProfileSection.discussions),
                  ),
              ],
            ),
          ),
        ],
        if (sections.contains(ProfileSection.favorites) &&
            favorites.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'FAVORITES',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              AppButton(
                label: 'View all',
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: () => onSection(ProfileSection.favorites),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 114,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: favorites.take(10).length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final image = favorites[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(
                    (GlobalUI.uiRoundness * 0.55).clamp(6.0, 14.0),
                  ),
                  child: SizedBox(
                    width: 76,
                    height: 114,
                    child: SmartImage(imageUrl: image, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
        if (sections.contains(ProfileSection.activity))
          _OverviewActivity(
            key: ValueKey((type, profile.id)),
            subject: subject,
            adapter: adapter,
            onOpen: () => onSection(ProfileSection.activity),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _OverviewActivity extends StatefulWidget {
  const _OverviewActivity({
    super.key,
    required this.subject,
    required this.adapter,
    required this.onOpen,
  });
  final ProfileSubject subject;
  final ProfileAdapter adapter;
  final VoidCallback onOpen;

  @override
  State<_OverviewActivity> createState() => _OverviewActivityState();
}

class _OverviewActivityState extends State<_OverviewActivity> {
  late final _future = widget.adapter.load(
    widget.subject,
    ProfileSection.activity,
    page: 1,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return FutureBuilder(
      future: _future,
      builder: (_, snapshot) {
        final items =
            snapshot.data?.items.take(3).toList() ?? const <ProfileItem>[];
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'RECENT ACTIVITY',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                AppButton(
                  label: 'View all',
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: widget.onOpen,
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppCardGroup(
              padding: EdgeInsets.zero,
              gap: 3,
              children: [
                for (final item in items)
                  AppCardSurface(
                    onTap: widget.onOpen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        if (item.image != null && item.image!.isNotEmpty) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              (GlobalUI.uiRoundness * 0.55).clamp(6.0, 14.0),
                            ),
                            child: SizedBox(
                              width: 36,
                              height: 50,
                              child: SmartImage(
                                imageUrl: item.image!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.body?.replaceAll(RegExp(r'\s+'), ' ') ??
                                    item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (item.subtitle != null &&
                                  item.subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  item.subtitle!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
