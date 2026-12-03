import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';
import '../../../../widgets/home/home_bottom_nav.dart';
import 'controllers/activity_controller.dart';
import 'widgets/activity_card.dart';
import 'widgets/activity_header.dart';
import 'widgets/day_selector.dart';
import 'widgets/period_activity_charts.dart';
import 'widgets/period_selector.dart';
import 'widgets/sort_dropdown.dart';
import 'widgets/week_navigator.dart';
import 'widgets/week_summary_card.dart';
import '../domain/models/activity_entry.dart';

/// Single Activity History screen driven entirely by ThemeExtension tokens.
/// Recreates both Light and Dark modes faithfully from reference mockups.
class ActivityHistoryScreen extends ConsumerStatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onBackToHome;

  const ActivityHistoryScreen({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
    this.onBackToHome,
  });

  @override
  ConsumerState<ActivityHistoryScreen> createState() =>
      _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends ConsumerState<ActivityHistoryScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else if (widget.onTabSelected != null) {
      widget.onTabSelected!(0); // Switch to Home tab
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activityState = ref.watch(activityControllerProvider);
    final controller = ref.read(activityControllerProvider.notifier);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.light,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      child: Scaffold(
        backgroundColor: colors.background,
        body: Container(
          decoration: BoxDecoration(
            color: colors.hasGradientBackground ? null : colors.background,
            gradient: colors.hasGradientBackground
                ? LinearGradient(
                    colors: [colors.background, colors.backgroundGradientEnd],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                // Scrollable content with floating header
                FloatingScrollHeaderLayout(
                  headerHeight: 88,
                  header: ActivityHeader(
                    onBack: _handleBack,
                    onSearch: () {
                      _showSearchBottomSheet(context);
                    },
                  ),
                  bodyBuilder: (context, topInset) => CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: topInset)),

                      // 2. Period Segmented Control (Day | Week | Month | Year)
                      SliverToBoxAdapter(
                        child: PeriodSelector(
                          selectedPeriod: activityState.selectedPeriod,
                          onPeriodSelected: controller.selectPeriod,
                        ),
                      ),

                      if (activityState.searchQuery.isNotEmpty) ...[
                        const SliverToBoxAdapter(child: SizedBox(height: 10)),
                        SliverToBoxAdapter(
                          child: _buildActiveSearchBanner(
                            colors: colors,
                            query: activityState.searchQuery,
                            onClear: () => controller.setSearchQuery(''),
                          ),
                        ),
                      ],

                      const SliverToBoxAdapter(child: SizedBox(height: 16)),

                      // 3-5. Period-specific Summary Hero, Navigator & Breakdown Section
                      ..._buildPeriodContentSlivers(
                        state: activityState,
                        controller: controller,
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 20)),

                      // 6. Activity Section Header + Sort Dropdown
                      SliverToBoxAdapter(
                        child: SortDropdownHeader(
                          title: _activitySectionTitle(activityState),
                          selectedSort: activityState.sortOrder,
                          onSortChanged: controller.setSortOrder,
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 10)),

                      // 7. Activity Cards List
                      if (activityState.activities.isEmpty)
                        SliverToBoxAdapter(
                          child: _buildEmptyState(colors, activityState),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final activity = activityState.activities[index];
                              return TweenAnimationBuilder<double>(
                                key: ValueKey(activity.id),
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration:
                                    Duration(milliseconds: 320 + index * 90),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value,
                                    child: Transform.translate(
                                      offset: Offset(0, 14 * (1 - value)),
                                      child: child,
                                    ),
                                  );
                                },
                                child: ActivityCard(
                                  activity: activity,
                                  onTap: () {
                                    _showActivityDetailsModal(
                                      context,
                                      activity,
                                    );
                                  },
                                ),
                              );
                            },
                            childCount: activityState.activities.length,
                          ),
                        ),

                      // Bottom padding to clear floating nav bar
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: widget.showBottomNav
                              ? 84
                              : MediaQuery.paddingOf(context).bottom + 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // 8. Custom Floating Bottom Nav (if enabled)
                if (widget.showBottomNav)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: HomeBottomNav(
                      selectedIndex: 1, // Activity tab is active
                      onTabSelected: (index) {
                        if (widget.onTabSelected != null) {
                          widget.onTabSelected!(index);
                        } else if (index == 0) {
                          _handleBack();
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPeriodContentSlivers({
    required ActivityState state,
    required ActivityNotifier controller,
  }) {
    switch (state.selectedPeriod) {
      case 'Day':
        final daySummary = state.daySummary;
        return [
          SliverToBoxAdapter(
            child: WeekSummaryCard(
              summary: daySummary.asSummary,
              title: daySummary.formattedTitle,
              dateRangeText: daySummary.formattedFullDate,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: WeekNavigator(
              dateRangeText: daySummary.formattedNavDate,
              onPrevious: controller.previousPeriod,
              onNext: controller.nextPeriod,
              previousTooltip: 'Previous day',
              nextTooltip: 'Next day',
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: PeriodBarChartCard(
              title: 'Hourly Breakdown',
              subtitle: '${daySummary.asSummary.formattedSteps} steps',
              entries: daySummary.hourlyBuckets,
              emptyHint: 'No hourly steps recorded for this day yet',
            ),
          ),
        ];

      case 'Month':
        final monthSummary = state.monthSummary;
        final bestDayLabel = monthSummary.bestDayDate != null
            ? DateFormat('MMM d').format(monthSummary.bestDayDate!)
            : 'No steps yet';
        return [
          SliverToBoxAdapter(
            child: WeekSummaryCard(
              summary: monthSummary.asSummary,
              title: monthSummary.formattedTitle,
              dateRangeText: monthSummary.formattedRange,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: WeekNavigator(
              dateRangeText: monthSummary.formattedMonthYear,
              onPrevious: controller.previousPeriod,
              onNext: controller.nextPeriod,
              previousTooltip: 'Previous month',
              nextTooltip: 'Next month',
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: PeriodKpiStrip(
              items: [
                (
                  label: 'Active Days',
                  value:
                      '${monthSummary.activeDays}/${monthSummary.daysInMonth}',
                  hint: 'Days walked',
                  icon: Icons.event_available_rounded,
                ),
                (
                  label: 'Daily Avg',
                  value: NumberFormat('#,###')
                      .format(monthSummary.averageDailySteps),
                  hint: 'steps / active day',
                  icon: Icons.trending_up_rounded,
                ),
                (
                  label: 'Best Day',
                  value: NumberFormat('#,###').format(monthSummary.bestDaySteps),
                  hint: bestDayLabel,
                  icon: Icons.emoji_events_rounded,
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: MonthCalendarCard(
              summary: monthSummary,
              selectedDate: state.selectedDay,
              onDaySelected: controller.selectDay,
            ),
          ),
        ];

      case 'Year':
        final yearSummary = state.yearSummary;
        final isCompact = MediaQuery.of(context).size.width < 360;
        final entries = yearSummary.months
            .map(
              (m) => PeriodBarEntry(
                label: m.shortLabel,
                fullLabel: m.fullLabel,
                steps: m.steps,
                isHighlighted: m.isHighlighted,
              ),
            )
            .toList();
        return [
          SliverToBoxAdapter(
            child: WeekSummaryCard(
              summary: yearSummary.asSummary,
              title: yearSummary.formattedTitle,
              dateRangeText: yearSummary.formattedRange,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: WeekNavigator(
              dateRangeText: '${yearSummary.year}',
              onPrevious: controller.previousPeriod,
              onNext: controller.nextPeriod,
              previousTooltip: 'Previous year',
              nextTooltip: 'Next year',
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: PeriodKpiStrip(
              items: [
                (
                  label: 'Active Days',
                  value: '${yearSummary.activeDays}',
                  hint: 'In ${yearSummary.year}',
                  icon: Icons.calendar_today_rounded,
                ),
                (
                  label: 'Active Months',
                  value: '${yearSummary.activeMonths}/12',
                  hint: 'Months with steps',
                  icon: Icons.date_range_rounded,
                ),
                (
                  label: 'Best Month',
                  value: yearSummary.bestMonthName,
                  hint: yearSummary.bestMonthSteps > 0
                      ? '${NumberFormat.compact().format(yearSummary.bestMonthSteps)} steps'
                      : 'No steps yet',
                  icon: Icons.emoji_events_rounded,
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: PeriodBarChartCard(
              title: 'Monthly Steps',
              subtitle: state.selectedMonth != null
                  ? 'Tap active month to clear'
                  : 'Tap month to filter',
              entries: entries,
              barWidth: isCompact ? 10 : 12,
              onBarTap: (idx) => controller.selectMonth(idx + 1),
              emptyHint: 'No monthly steps recorded in ${yearSummary.year} yet',
            ),
          ),
        ];

      case 'Week':
      default:
        return [
          SliverToBoxAdapter(
            child: WeekSummaryCard(
              summary: state.weekSummary,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: WeekNavigator(
              dateRangeText: state.weekSummary.formattedFullRange,
              onPrevious: controller.previousPeriod,
              onNext: controller.nextPeriod,
              previousTooltip: 'Previous week',
              nextTooltip: 'Next week',
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: DaySelector(
              days: state.days,
              selectedDate: state.selectedDay,
              onDaySelected: controller.selectDay,
            ),
          ),
        ];
    }
  }

  String _activitySectionTitle(ActivityState state) {
    switch (state.selectedPeriod) {
      case 'Day':
        return 'Day Workouts';
      case 'Month':
        if (state.selectedDay != null) {
          return DateFormat('EEE, MMM d').format(state.selectedDay!);
        }
        return 'Monthly Activities';
      case 'Year':
        if (state.selectedMonth != null) {
          final monthName = DateFormat('MMMM').format(
            DateTime(state.anchorDate.year, state.selectedMonth!, 1),
          );
          return '$monthName Activities';
        }
        return 'Yearly Activities';
      case 'Week':
      default:
        return 'Daily Activity';
    }
  }

  Widget _buildActiveSearchBanner({
    required AppColorsExtension colors,
    required String query,
    required VoidCallback onClear,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: colors.softGreenFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 16, color: colors.circleButtonIcon),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Filtering by "$query"',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  fontFamily: 'Inter',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: colors.circleButtonIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppColorsExtension colors, ActivityState state) {
    final String heading;
    final String hint;

    if (state.searchQuery.isNotEmpty) {
      heading = 'No matching walks found';
      hint = 'Clear search filter to view all recorded walks.';
    } else {
      switch (state.selectedPeriod) {
        case 'Day':
          heading = 'No walks recorded on this day';
          hint = 'Use the arrows above to browse other days.';
          break;
        case 'Month':
          heading = state.selectedDay != null
              ? 'No activities recorded for this date'
              : 'No activities recorded for this month';
          hint = 'Tap another day or switch months to inspect walks.';
          break;
        case 'Year':
          heading = 'No activities recorded for this year';
          hint = 'Use the year arrows or complete a walk to track yearly progress.';
          break;
        case 'Week':
        default:
          heading = 'No activities recorded for this date';
          hint = 'Tap any completed day chip above to view historical walks.';
          break;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.directions_walk_rounded,
              size: 48,
              color: colors.limeAccent.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              heading,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
                fontFamily: 'Outfit',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hint,
              style: TextStyle(
                fontSize: 13,
                color: colors.textSecondary,
                fontFamily: 'Inter',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchBottomSheet(BuildContext context) {
    final colors = context.appColors;
    final currentQuery = ref.read(activityControllerProvider).searchQuery;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ActivitySearchSheet(
        initialQuery: currentQuery,
        onQueryChanged: (value) {
          ref.read(activityControllerProvider.notifier).setSearchQuery(value);
        },
      ),
    );
  }

  void _showActivityDetailsModal(BuildContext context, dynamic activity) {
    final colors = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.textMuted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        activity.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.softGreenFill,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      activity.type,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colors.circleButtonIcon,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${activity.weekdayAbbr}, ${activity.dayNumber} ${activity.monthAbbr} • ${activity.time}',
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _modalStat('Steps', activity.formattedSteps, colors.statIconColor, colors),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _modalStat('Distance', '${activity.formattedKm} km', colors.statPinColor, colors),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _modalStat('Calories', '${activity.formattedKcal} kcal', colors.statCaloriesColor, colors),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _modalStat('Duration', activity.durationFullText, colors.statIconColor, colors),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _modalStat(String label, String value, Color iconColor, AppColorsExtension colors) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
            fontFamily: 'Outfit',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _ActivitySearchSheet extends StatefulWidget {
  final String initialQuery;
  final ValueChanged<String> onQueryChanged;

  const _ActivitySearchSheet({
    required this.initialQuery,
    required this.onQueryChanged,
  });

  @override
  State<_ActivitySearchSheet> createState() => _ActivitySearchSheetState();
}

class _ActivitySearchSheetState extends State<_ActivitySearchSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.textMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Search Activities',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                ),
              ),
              TextButton(
                onPressed: () {
                  _controller.clear();
                  widget.onQueryChanged('');
                  Navigator.pop(context);
                },
                child: Text(
                  'Reset',
                  style: TextStyle(color: colors.sortActionColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: widget.onQueryChanged,
            onSubmitted: (_) => Navigator.pop(context),
            decoration: InputDecoration(
              hintText: 'Search by title, month, or steps...',
              prefixIcon: Icon(Icons.search_rounded, color: colors.limeAccent),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check_rounded),
                onPressed: () => Navigator.pop(context),
              ),
              filled: true,
              fillColor: colors.softGreenFill.withValues(alpha: 0.4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
