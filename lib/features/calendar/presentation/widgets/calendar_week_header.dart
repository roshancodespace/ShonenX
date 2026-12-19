import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shonenx/features/calendar/providers/calendar_prefs_provider.dart';
import 'package:shonenx/features/calendar/providers/calendar_schedule_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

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
                  'THIS WEEK',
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
              tooltip: 'Previous Week',
              onTap: () =>
                  ref.read(selectedWeekStartProvider.notifier).previousWeek(),
            ),
            AppActionItem(
              icon: Icons.chevron_right_rounded,
              tooltip: 'Next Week',
              onTap: () =>
                  ref.read(selectedWeekStartProvider.notifier).nextWeek(),
            ),
          ],
        ),
      ],
    );

    final filterChips = <Widget>[
      if (prefs.source.supportedMediaTypes.length > 1) ...[
        for (final type in prefs.source.supportedMediaTypes)
          AppChip(
            label: type.displayName,
            selected: prefs.mediaType == type,
            showCheckmark: false,
            showBorder: false,
            onTap: () => prefsNotifier.setMediaType(type),
          ),
      ],
      AppChip(
        label: 'In Library',
        icon: prefs.onlyInLibrary
            ? Icons.bookmark_rounded
            : Icons.bookmark_border_rounded,
        selected: prefs.onlyInLibrary,
        showCheckmark: false,
        showBorder: false,
        onTap: () => prefsNotifier.setOnlyInLibrary(!prefs.onlyInLibrary),
      ),
      AppChip(
        label: 'Hide Aired',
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
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppPageInsets.horizontal,
          top: AppPageInsets.top,
          bottom: AppPageInsets.bottomOf(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            weekRangeRow,
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: List.generate(7, (index) {
                    final day = weekStart.add(Duration(days: index));
                    final isSelected = index == selectedDayIndex;
                    final isToday =
                        day.year == now.year &&
                        day.month == now.month &&
                        day.day == now.day;
                    final count =
                        (dayCounts != null && index < dayCounts!.length)
                        ? dayCounts![index]
                        : null;

                    return AppCardSurface(
                      selected: isSelected,
                      selectedColor: cs.primaryContainer.withValues(
                        alpha: 0.78,
                      ),
                      enableHaptics: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      onTap: onDayTap != null ? () => onDayTap!(index) : null,
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isToday
                                  ? cs.primary
                                  : isSelected
                                  ? cs.onPrimaryContainer.withValues(alpha: 0.6)
                                  : Colors.transparent,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('EEEE', localeStr).format(day),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: isSelected || isToday
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? cs.onPrimaryContainer
                                        : isToday
                                        ? cs.primary
                                        : cs.onSurface,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM d', localeStr).format(day),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isSelected
                                        ? cs.onPrimaryContainer.withValues(
                                            alpha: 0.78,
                                          )
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (count != null)
                            Text(
                              '$count',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: isSelected
                                    ? cs.onPrimaryContainer
                                    : count > 0
                                    ? cs.onSurfaceVariant
                                    : cs.onSurfaceVariant.withValues(
                                        alpha: 0.4,
                                      ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'FILTERS',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: filterChips),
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
