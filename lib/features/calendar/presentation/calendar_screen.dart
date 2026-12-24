import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/calendar/domain/models/calendar_source.dart';
import 'package:shonenx/features/calendar/presentation/widgets/calendar_source_selector.dart';
import 'package:shonenx/features/calendar/presentation/widgets/calendar_timeline_list.dart';
import 'package:shonenx/features/calendar/presentation/widgets/calendar_week_header.dart';
import 'package:shonenx/features/calendar/providers/calendar_prefs_provider.dart';
import 'package:shonenx/features/calendar/providers/calendar_schedule_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  bool _isSearchOpen = false;
  late final TextEditingController _searchController;
  late int _selectedDayIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
    _pageController = PageController(initialPage: _selectedDayIndex);
    _searchController = TextEditingController(
      text: ref.read(calendarSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _selectDay(int index) {
    if (_selectedDayIndex == index) return;
    setState(() => _selectedDayIndex = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prefs = ref.watch(calendarPrefsProvider);
    final types = ref.watch(calendarMediaTypesProvider);
    final weekStart = ref.watch(selectedWeekStartProvider);
    final weekScheduleAsync = ref.watch(filteredWeekScheduleProvider);
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;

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

    final dayCounts = weekScheduleAsync.whenOrNull(
      data: (weekMap) => List.generate(7, (index) {
        final dayDate = weekStart.add(Duration(days: index));
        final dayKey = DateTime(dayDate.year, dayDate.month, dayDate.day);
        return weekMap[dayKey]?.length ?? 0;
      }),
    );

    void refreshSchedule() {
      if (types.isEmpty) return;
      ref.invalidate(
        calendarWeekScheduleProvider((
          source: prefs.source,
          weekStart: weekStart,
          mediaType: prefs.mediaType,
        )),
      );
    }

    Widget buildDayTimeline(int dayIndex, {EdgeInsetsGeometry? padding}) {
      if (types.isEmpty) {
        return AppEmptyState(
          icon: Icons.event_busy_rounded,
          title: context.t.calendar.noCompatibleMediaTypes,
          subtitle: context.t.calendar.chooseAnotherCalendarProviderEnable,
        );
      }
      final dayDate = weekStart.add(Duration(days: dayIndex));
      final dayKey = DateTime(dayDate.year, dayDate.month, dayDate.day);

      return weekScheduleAsync.when(
        loading: () => CalendarTimelineList(
          date: dayDate,
          entries: const [],
          isLoading: true,
          padding: padding,
        ),
        error: (err, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: context.t.calendar.failedToLoadSchedule,
          subtitle:
              'Could not fetch airing schedule from ${prefs.source.displayName}.',
          action: AppButton(
            label: context.t.common.retry,
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.tonal,
            onPressed: refreshSchedule,
          ),
        ),
        data: (weekMap) {
          final dayEntries = weekMap[dayKey] ?? [];
          return RefreshIndicator(
            onRefresh: () async => refreshSchedule(),
            child: CalendarTimelineList(
              date: dayDate,
              entries: dayEntries,
              padding: padding,
            ),
          );
        },
      );
    }

    return AppScaffold(
      title: context.t.calendar.airingCalendar,
      actions: [
        AppDropdown<CalendarSource>(
          value: prefs.source,
          isExpanded: false,
          items: CalendarSource.values
              .map(
                (source) => DropdownMenuItem<CalendarSource>(
                  value: source,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      source.trackerType.getIconWidget(
                        size: 16,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        source.displayName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (source) {
            if (source != null) {
              ref.read(calendarPrefsProvider.notifier).setSource(source);
            }
          },
        ),
        const SizedBox(width: 8),
        AppActionButtonGroup(
          height: 36,
          outlined: false,
          items: [
            if (!isCurrentWeek)
              AppActionItem(
                icon: Icons.today_rounded,
                tooltip: context.t.calendar.thisWeek2,
                onTap: () {
                  ref
                      .read(selectedWeekStartProvider.notifier)
                      .jumpToCurrentWeek();
                  _selectDay((DateTime.now().weekday - 1).clamp(0, 6));
                },
              ),
            AppActionItem(
              icon: _isSearchOpen ? Icons.close_rounded : Icons.search_rounded,
              tooltip: _isSearchOpen ? 'Close Search' : 'Search Anime',
              isActive: _isSearchOpen,
              onTap: () {
                setState(() {
                  _isSearchOpen = !_isSearchOpen;
                  if (!_isSearchOpen) {
                    _searchController.clear();
                    ref.read(calendarSearchQueryProvider.notifier).setQuery('');
                  }
                });
              },
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
      body: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _isSearchOpen
                ? Padding(
                    padding: AppPageInsets.sides.copyWith(
                      top: AppPageInsets.top,
                      bottom: 6,
                    ),
                    child: AppSearchBar(
                      controller: _searchController,
                      hintText: context.t.calendar.searchAnimeRelease,
                      height: 46,
                      onChanged: (val) => ref
                          .read(calendarSearchQueryProvider.notifier)
                          .setQuery(val),
                      onBackPressed: () {
                        setState(() {
                          _isSearchOpen = false;
                          _searchController.clear();
                          ref
                              .read(calendarSearchQueryProvider.notifier)
                              .setQuery('');
                        });
                      },
                      onClearPressed: () {
                        _searchController.clear();
                        ref
                            .read(calendarSearchQueryProvider.notifier)
                            .setQuery('');
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: isWideScreen
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 330,
                        child: CalendarWeekHeader(
                          isSidebar: true,
                          selectedDayIndex: _selectedDayIndex,
                          dayCounts: dayCounts,
                          onDayTap: _selectDay,
                        ),
                      ),
                      const SizedBox(width: AppPageInsets.paneGap),
                      Expanded(
                        child: buildDayTimeline(
                          _selectedDayIndex,
                          padding: AppPageInsets.scroll(
                            context,
                            besideSidebar: true,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      CalendarWeekHeader(
                        selectedDayIndex: _selectedDayIndex,
                        dayCounts: dayCounts,
                        onDayTap: _selectDay,
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: 7,
                          onPageChanged: (index) {
                            if (_selectedDayIndex != index) {
                              setState(() => _selectedDayIndex = index);
                            }
                          },
                          itemBuilder: (context, index) =>
                              buildDayTimeline(index),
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
