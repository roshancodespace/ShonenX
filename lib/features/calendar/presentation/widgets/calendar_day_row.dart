import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shonenx/features/calendar/domain/models/calendar_entry.dart';
import 'package:shonenx/features/calendar/domain/models/calendar_source.dart';
import 'package:shonenx/features/calendar/presentation/widgets/calendar_airing_card.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/horizontal_section.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

class CalendarDayRow extends ConsumerWidget {
  final DateTime date;
  final List<CalendarEntry> entries;
  final bool isLoading;
  final CalendarSource? source;

  const CalendarDayRow({
    super.key,
    required this.date,
    required this.entries,
    this.isLoading = false,
    this.source,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final cardStyle = ref.watch(uiPrefsProvider.select((s) => s.cardStyle));
    final isWide = ref.watch(
      uiPrefsProvider.select((s) => s.isMediaCardWide(cardStyle.name)),
    );

    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    final asyncData = isLoading
        ? const AsyncLoading<List<CalendarEntry>>()
        : AsyncData(entries);

    final localeStr = Localizations.localeOf(context).toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: HorizontalSection<CalendarEntry>(
        height: cardStyle.getLayout(isWideMode: isWide).height,
        titleWidget: Row(
          children: [
            if (isToday)
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              DateFormat('EEEE', localeStr).format(date),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: isToday ? cs.primary : cs.onSurface,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              DateFormat('MMM d', localeStr).format(date),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant.withValues(alpha: 0.72),
              ),
            ),
            if (isToday) ...[
              const SizedBox(width: 8),
              Text(
                context.t.calendar.today,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: cs.primary,
                ),
              ),
            ],
            const Spacer(),
            Text(
              isLoading
                  ? 'Loading...'
                  : entries.isNotEmpty
                  ? '${entries.length} ${entries.length == 1 ? 'release' : 'releases'}'
                  : 'No releases',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isToday
                    ? cs.primary
                    : cs.onSurfaceVariant.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        headerPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 4.0,
        ),
        listPadding: const EdgeInsets.symmetric(horizontal: 12.0),
        data: asyncData,
        skeletonCount: 8,
        skeletonItemBuilder: (context, index) {
          return CalendarAiringCard(
            entry: CalendarEntry(
              id: 'skeleton_$index',
              mediaId: 'skeleton_$index',
              title: 'Loading Anime Title Here',
              englishTitle: 'Loading Anime Title Here',
              episode: index + 1,
              totalEpisodes: 12,
              airingAt: DateTime.now().add(Duration(hours: index * 2)),
              genres: const ['Action'],
              score: 8.5,
              source: source ?? CalendarSource.anilist,
            ),
            style: cardStyle,
          );
        },
        emptyWidget: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          child: Row(
            children: [
              Expanded(
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  context.t.calendar.noReleasesScheduled,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.45),
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.14),
                ),
              ),
            ],
          ),
        ),
        itemBuilder: (context, entry) {
          return CalendarAiringCard(
            key: ValueKey('${entry.source.name}_${entry.id}'),
            entry: entry,
            style: cardStyle,
          );
        },
      ),
    );
  }
}
