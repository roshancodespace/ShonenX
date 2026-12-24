import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shonenx/features/calendar/providers/calendar_prefs_provider.dart';
import 'package:shonenx/features/calendar/providers/calendar_schedule_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_sidebar.dart';
import 'package:shonenx/shared/widgets/app_group.dart';

class CalendarWeekHeader extends ConsumerWidget {
  final int selectedDayIndex;
  final List<int>? dayCounts;
  final ValueChanged<int>? onDayTap;
  final bool isSidebar;

  const CalendarWeekHeader({
    super.key,
    required this.selectedDayIndex,
    this.dayCounts,
    this.onDayTap,
    this.isSidebar = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekStart = ref.watch(selectedWeekStartProvider);
    final weekEnd = weekStart.add(const Duration(days: 6));
    final prefs = ref.watch(calendarPrefsProvider);
    final types = ref.watch(calendarMediaTypesProvider);
    final prefsNotifier = ref.read(calendarPrefsProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final now = DateTime.now();
    final currentWeekMonday = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );
    final isCurrentWeek =
        weekStart.year == currentWeekMonday.year &&
        weekStart.month == currentWeekMonday.month &&
        weekStart.day == currentWeekMonday.day;

    final localeStr = Localizations.localeOf(context).toString();
    final startStr = DateFormat('MMM d', localeStr).format(weekStart);
    final endStr = weekStart.month == weekEnd.month
        ? DateFormat('d, yyyy', localeStr).format(weekEnd)
        : DateFormat('MMM d, yyyy', localeStr).format(weekEnd);

    final weekRangeRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$startStr – $endStr',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: cs.onSurface,
                ),
              ),
              if (isCurrentWeek)
                Text(
                  context.t.calendar.thisWeek,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: cs.primary,
                  ),
                ),
            ],
          ),
        ),
        AppActionButtonGroup(
          height: 34,
          outlined: false,
          items: [
            AppActionItem(
              icon: Icons.chevron_left_rounded,
              tooltip: context.t.calendar.previousWeek,
              onTap: () =>
                  ref.read(selectedWeekStartProvider.notifier).previousWeek(),
            ),
            AppActionItem(
              icon: Icons.chevron_right_rounded,
              tooltip: context.t.calendar.nextWeek,
              onTap: () =>
                  ref.read(selectedWeekStartProvider.notifier).nextWeek(),
            ),
          ],
        ),
      ],
    );

    final filterChips = <Widget>[
      if (types.length > 1) ...[
        for (final type in types)
          AppChip(
            label: type.displayName,
            selected: prefs.mediaType == type,
            showCheckmark: false,
            showBorder: false,
            onTap: () => prefsNotifier.setMediaType(type),
          ),
      ],
      AppChip(
        label: context.t.details.inLibrary,
        icon: prefs.onlyInLibrary
            ? Icons.bookmark_rounded
            : Icons.bookmark_border_rounded,
        selected: prefs.onlyInLibrary,
        showCheckmark: false,
        showBorder: false,
        onTap: () => prefsNotifier.setOnlyInLibrary(!prefs.onlyInLibrary),
      ),
      AppChip(
        label: context.t.calendar.hideAired,
        icon: prefs.hideAired
            ? Icons.visibility_off_rounded
            : Icons.visibility_outlined,
        selected: prefs.hideAired,
        showCheckmark: false,
        showBorder: false,
        onTap: () => prefsNotifier.setHideAired(!prefs.hideAired),
      ),
    ];

    if (isSidebar) {
      return AppSidebar(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            weekRangeRow,
            const SizedBox(height: 16),
            AppSidebarSection.items(
              title: 'DAYS',
              items: List.generate(7, (index) {
                final day = weekStart.add(Duration(days: index));
                final isToday = DateUtils.isSameDay(day, now);
                return AppSidebarTile(
                  title: DateFormat('EEEE', localeStr).format(day),
                  subtitle: DateFormat('MMM d', localeStr).format(day),
                  icon: isToday
                      ? Icons.today_rounded
                      : Icons.calendar_today_outlined,
                  count: dayCounts?[index],
                  selected: index == selectedDayIndex,
                  highlighted: isToday,
                  onTap: onDayTap == null ? null : () => onDayTap!(index),
                );
              }),
            ),
            const SizedBox(height: 16),
            AppSidebarSection(
              title: context.t.calendar.filters,
              child: AppGroup.chips(
                spacing: 6,
                runSpacing: 6,
                children: filterChips,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: AppPageInsets.sides.copyWith(top: AppPageInsets.top, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          weekRangeRow,
          const SizedBox(height: 10),
          AppCardGroup(
            direction: Axis.horizontal,
            padding: EdgeInsets.zero,
            gap: 3,
            outerRadius: 18,
            innerRadius: 6,
            pressedRadius: 12,
            selectedRadius: 18,
            children: List.generate(7, (index) {
              final day = weekStart.add(Duration(days: index));
              final isSelected = index == selectedDayIndex;
              final isToday =
                  day.year == now.year &&
                  day.month == now.month &&
                  day.day == now.day;
              final count = (dayCounts != null && index < dayCounts!.length)
                  ? dayCounts![index]
                  : 0;

              return AppCardSurface(
                selected: isSelected,
                selectedColor: cs.primaryContainer,
                color: cs.surfaceContainerLow.withValues(alpha: 0.65),
                enableHaptics: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                onTap: onDayTap != null ? () => onDayTap!(index) : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('E', localeStr).format(day).toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: isSelected
                            ? cs.onPrimaryContainer
                            : isToday
                            ? cs.primary
                            : cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${day.day}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: isSelected || isToday
                            ? FontWeight.w800
                            : FontWeight.w700,
                        color: isSelected
                            ? cs.onPrimaryContainer
                            : isToday
                            ? cs.primary
                            : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: count > 0
                            ? (isSelected
                                  ? cs.onPrimaryContainer
                                  : cs.primary.withValues(alpha: 0.7))
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < filterChips.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  filterChips[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
