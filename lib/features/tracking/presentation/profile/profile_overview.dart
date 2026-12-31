part of 'profile_screen.dart';

class _Overview extends ConsumerWidget {
  const _Overview({
    super.key,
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
    final stats = profile.hasStatistics;
    final favorites = [...?profile.favorites, ...?profile.mangaFavorites];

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
        if (adapter.hasLocalOverview) ...[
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
                      metrics.completedVideoItems,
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
        if (sections.contains(ProfileSection.favorites) &&
            favorites.isNotEmpty) ...[
          const SizedBox(height: 20),
          StaggeredFadeIn(
            index: 2,
            delay: const Duration(milliseconds: 35),
            duration: const Duration(milliseconds: 300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  height: 118,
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
                          width: 78,
                          height: 118,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              SmartImage(imageUrl: image, fit: BoxFit.cover),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () =>
                                      onSection(ProfileSection.favorites),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
        for (final section in adapter.overviewSections(subject))
          _OverviewPreview(
            key: ValueKey(section),
            subject: subject,
            adapter: adapter,
            section: section,
            onOpen: () => onSection(section),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _OverviewPreview extends ConsumerStatefulWidget {
  const _OverviewPreview({
    super.key,
    required this.subject,
    required this.adapter,
    required this.onOpen,
    required this.section,
  });
  final ProfileSubject subject;
  final ProfileAdapter adapter;
  final VoidCallback onOpen;
  final ProfileSection section;

  @override
  ConsumerState<_OverviewPreview> createState() => _OverviewPreviewState();
}

class _OverviewPreviewState extends ConsumerState<_OverviewPreview> {
  late Future<ProfilePage> _future = _load();

  Future<ProfilePage> _load() => widget.adapter.loadSection(
    widget.subject,
    widget.section,
    page: 1,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final prefs = ref.watch(contentPrefsProvider);
    return FutureBuilder(
      future: _future,
      builder: (_, snapshot) {
        final items =
            snapshot.data?.items
                .where((item) => allowsProfileItem(item, prefs))
                .take(3)
                .toList() ??
            const <ProfileItem>[];
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 24),
            child: AppProgressIndicator(type: AppProgressType.linear),
          );
        }
        if (snapshot.hasError) {
          return AppEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Couldn’t load ${widget.section.label.toLowerCase()}',
            subtitle: profileError(snapshot.error!),
            action: AppButton(
              label: 'Retry',
              onPressed: () => setState(() => _future = _load()),
            ),
          );
        }
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text('No ${widget.section.label.toLowerCase()} yet'),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.section == ProfileSection.stats
                        ? 'STATISTICS'
                        : 'RECENT ${widget.section.label.toUpperCase()}',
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
                                item.showSpoiler
                                    ? 'Spoiler · View details'
                                    : item.body?.replaceAll(RegExp(r'\s+'), ' ') ??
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
