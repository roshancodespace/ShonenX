
import 'dart:async';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/calendar/domain/models/calendar_entry.dart';
import 'package:shonenx/features/calendar/providers/calendar_schedule_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class CalendarTimelineList extends ConsumerStatefulWidget {
  final DateTime date;
  final List<CalendarEntry> entries;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;

  const CalendarTimelineList({
    super.key,
    required this.date,
    required this.entries,
    this.isLoading = false,
    this.padding,
  });

  @override
  ConsumerState<CalendarTimelineList> createState() =>
      _CalendarTimelineListState();
}

class _CalendarTimelineListState extends ConsumerState<CalendarTimelineList> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final uiRoundness = GlobalUI.uiRoundness;
    final libraryIds = ref.watch(calendarLibraryIdsProvider).value ?? {};
    final localeStr = Localizations.localeOf(context).toString();

    final date = widget.date;
    final isLoading = widget.isLoading;
    final padding = widget.padding;

    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    final sorted = List<CalendarEntry>.from(widget.entries)
      ..sort((a, b) {
        final at = a.airingAt;
        final bt = b.airingAt;
        if (at != null && bt != null) return at.compareTo(bt);
        if (at != null) return -1;
        if (bt != null) return 1;
        return a.displayTitle.compareTo(b.displayTitle);
      });

    final nextUpcoming = sorted.where((e) => !e.isAired).firstOrNull;
    String? nextLabel;
    if (nextUpcoming?.timeUntilAiring case final dur?) {
      if (dur.inDays > 0) {
        nextLabel = 'Next in ${dur.inDays}d';
      } else if (dur.inHours > 0) {
        nextLabel = 'Next in ${dur.inHours}h ${dur.inMinutes % 60}m';
      } else if (dur.inMinutes > 0) {
        nextLabel = 'Next in ${dur.inMinutes}m';
      } else {
        nextLabel = 'Airing now';
      }
    }

    final header = Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                DateFormat('EEEE', localeStr).format(date),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: isToday ? cs.primary : cs.onSurface,
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    context.t.calendar.today2,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            [
              DateFormat('MMMM d, yyyy', localeStr).format(date),
              if (!isLoading)
                '${sorted.length} ${sorted.length == 1 ? 'release' : 'releases'}',
              if (nextLabel != null) nextLabel,
            ].join('  ·  '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    if (isLoading) {
      return ListView(
        padding: padding ?? AppPageInsets.scroll(context),
        children: [
          header,
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: List.generate(
              5,
              (_) => _TimelineSkeletonRow(uiRoundness: uiRoundness),
            ),
          ),
        ],
      );
    }

    if (sorted.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: padding ?? AppPageInsets.scroll(context),
        children: [
          header,
          const SizedBox(height: 24),
          AppEmptyState(
            icon: Icons.event_available_rounded,
            title: context.t.calendar.noReleasesScheduled,
            subtitle: context.t.calendar.nothingMatchesCurrentFiltersDay,
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: padding ?? AppPageInsets.scroll(context),
      children: [
        header,
        StaggeredFadeIn(
          index: 0,
          child: AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              for (final entry in sorted)
                _buildReleaseTile(
                  context: context,
                  entry: entry,
                  isNextUp: nextUpcoming?.id == entry.id,
                  isInLibrary:
                      libraryIds.contains(entry.mediaId.toLowerCase()) ||
                      libraryIds.contains(entry.title.toLowerCase().trim()) ||
                      (entry.englishTitle != null &&
                          libraryIds.contains(
                            entry.englishTitle!.toLowerCase().trim(),
                          )) ||
                      (entry.romajiTitle != null &&
                          libraryIds.contains(
                            entry.romajiTitle!.toLowerCase().trim(),
                          )),
                  uiRoundness: uiRoundness,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReleaseTile({
    required BuildContext context,
    required CalendarEntry entry,
    required bool isNextUp,
    required bool isInLibrary,
    required double uiRoundness,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isAired = entry.isAired;
    final isLive =
        entry.airingAt != null &&
        DateTime.now().difference(entry.airingAt!).inMinutes >= 0 &&
        DateTime.now().difference(entry.airingAt!).inMinutes < 24;
    final timeStr = entry.airingAt != null
        ? DateFormat('HH:mm').format(entry.airingAt!)
        : (entry.broadcastTime ?? '--:--');
    final countdown = isLive ? 'LIVE' : _countdownString(context, entry);
    final posterRadius = (uiRoundness * 0.55).clamp(6.0, 14.0);
    final bannerUrl = entry.bannerUrl ?? entry.coverUrl;

    final metaParts = <String>[
      if (entry.format != null && entry.format!.isNotEmpty)
        entry.format!.toUpperCase(),
      if (entry.genres.isNotEmpty) entry.genres.take(2).join(' · '),
    ];

    return AppCardSurface(
      selected: isNextUp || isLive,
      selectedColor: (isLive ? cs.errorContainer : cs.primaryContainer)
          .withValues(alpha: 0.42),
      enableHaptics: true,
      padding: EdgeInsets.zero,
      onTap: () {
        context.pushDetails(
          media: entry.toUnifiedMedia(),
          mediaType: entry.mediaType,
          tag: 'calendar_${entry.id}',
        );
      },
      child: Stack(
        children: [
          if (bannerUrl != null && bannerUrl.isNotEmpty)
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0.22, 1.0],
                ).createShader(bounds),
                child: Opacity(
                  opacity: isAired && !isLive ? 0.14 : 0.24,
                  child: SmartImage(
                    imageUrl: bannerUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 62,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timeStr,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.7,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isLive
                              ? cs.error
                              : isNextUp
                              ? cs.primary
                              : isAired
                              ? cs.onSurfaceVariant.withValues(alpha: 0.6)
                              : cs.onSurface,
                        ),
                      ),
                      if (isLive)
                        Text(
                          context.t.calendar.airing,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: cs.error,
                          ),
                        )
                      else if (isNextUp)
                        Text(
                          context.t.calendar.next,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: cs.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 46,
                  height: 66,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(posterRadius),
                    child: Hero(
                      tag: 'calendar_${entry.id}',
                      child: SmartImage(
                        imageUrl: entry.coverUrl ?? '',
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: cs.surfaceContainerHighest),
                        errorWidget: (_, __, ___) => Container(
                          color: cs.surfaceContainerHighest,
                          child: Icon(
                            Icons.movie_outlined,
                            size: 18,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.22,
                          color: isAired
                              ? cs.onSurface.withValues(alpha: 0.78)
                              : cs.onSurface,
                        ),
                      ),
                      if (metaParts.isNotEmpty ||
                          (entry.score != null && entry.score! > 0)) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            if (metaParts.isNotEmpty)
                              Flexible(
                                child: Text(
                                  metaParts.join('  ·  '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            if (entry.score != null && entry.score! > 0) ...[
                              if (metaParts.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    '·',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: cs.primary,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                entry.score!.toStringAsFixed(1),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entry.episode != null) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          if (isInLibrary) ...[
                            Icon(
                              Icons.bookmark_rounded,
                              size: 14,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            'EP ${entry.episode}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: isLive
                                  ? cs.error
                                  : isAired
                                  ? cs.onSurfaceVariant
                                  : cs.onSurface,
                            ),
                          ),
                          if (entry.totalEpisodes != null)
                            Text(
                              ' / ${entry.totalEpisodes}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: cs.onSurfaceVariant.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                    ] else if (isInLibrary) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Icon(
                          Icons.bookmark_rounded,
                          size: 16,
                          color: cs.primary,
                        ),
                      ),
                    ],
                    if (countdown.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isLive
                              ? cs.error
                              : isAired
                              ? cs.surfaceContainerHighest.withValues(
                                  alpha: 0.7,
                                )
                              : isNextUp
                              ? cs.primary
                              : cs.primaryContainer.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          countdown,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isLive
                                ? cs.onError
                                : isAired
                                ? cs.onSurfaceVariant
                                : isNextUp
                                ? cs.onPrimary
                                : cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _countdownString(BuildContext context, CalendarEntry entry) {
    final timeUntil = entry.timeUntilAiring;
    if (timeUntil != null) {
      if (timeUntil.inDays > 0) {
        return context.t.calendar.countdownInDays(d: timeUntil.inDays);
      }
      if (timeUntil.inHours > 0) {
        return context.t.calendar.countdownInHoursMinutes(
          h: timeUntil.inHours,
          m: timeUntil.inMinutes % 60,
        );
      }
      if (timeUntil.inMinutes > 0) {
        return context.t.calendar.countdownInMinutes(m: timeUntil.inMinutes);
      }
      return context.t.calendar.countdownNow;
    }
    if (entry.isAired && entry.airingAt != null) {
      final ago = DateTime.now().difference(entry.airingAt!);
      if (ago.inHours < 1) {
        return context.t.calendar.countdownMinutesAgo(
          m: ago.inMinutes.clamp(1, 59),
        );
      }
      if (ago.inHours < 24) {
        return context.t.calendar.countdownHoursAgo(h: ago.inHours);
      }
      return context.t.calendar.countdownAired;
    }
    return '';
  }
}

class _TimelineSkeletonRow extends StatelessWidget {
  final double uiRoundness;

  const _TimelineSkeletonRow({required this.uiRoundness});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final block = cs.surfaceContainerHighest.withValues(alpha: 0.5);

    return AppCardSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 66,
            decoration: BoxDecoration(
              color: block,
              borderRadius: BorderRadius.circular(
                (uiRoundness * 0.55).clamp(6.0, 14.0),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 14,
                  decoration: BoxDecoration(
                    color: block,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 160,
                  height: 11,
                  decoration: BoxDecoration(
                    color: block,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
