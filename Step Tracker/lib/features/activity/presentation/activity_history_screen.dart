import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';
import '../../../../widgets/home/home_bottom_nav.dart';
import 'controllers/activity_controller.dart';
import 'widgets/activity_card.dart';
import 'widgets/activity_header.dart';
import 'widgets/day_selector.dart';
import 'widgets/period_selector.dart';
import 'widgets/sort_dropdown.dart';
import 'widgets/week_navigator.dart';
import 'widgets/week_summary_card.dart';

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
            bottom: !widget.showBottomNav,
            child: Stack(
              children: [
                // Scrollable content with floating header
                FloatingScrollHeaderLayout(
                  headerHeight: 100,
                  header: ActivityHeader(
                    onBack: _handleBack,
                    onSearch: () {
                      _showSearchBottomSheet(context);
                    },
                    onFilter: () {
                      _showFilterBottomSheet(context);
                    },
                  ),
                  bodyBuilder: (context, topInset) => CustomScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: topInset)),

                    const SliverToBoxAdapter(child: SizedBox(height: 4)),

                    // 2. Period Segmented Control (Day | Week | Month | Year)
                    SliverToBoxAdapter(
                      child: PeriodSelector(
                        selectedPeriod: activityState.selectedPeriod,
                        onPeriodSelected: controller.selectPeriod,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // 3. This Week Summary Hero Card
                    SliverToBoxAdapter(
                      child: WeekSummaryCard(
                        summary: activityState.weekSummary,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // 4. Week Navigator Row (Nov 23 - Nov 29, 2026)
                    SliverToBoxAdapter(
                      child: WeekNavigator(
                        dateRangeText: activityState.weekSummary.formattedFullRange,
                        onPrevious: controller.previousWeek,
                        onNext: controller.nextWeek,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 14)),

                    // 5. 7-Day Selector Strip (Mon 23 ... Sun 29)
                    SliverToBoxAdapter(
                      child: DaySelector(
                        days: activityState.days,
                        selectedDate: activityState.selectedDay,
                        onDaySelected: controller.selectDay,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 20)),

                    // 6. Daily Activity Section Header + Sort Dropdown
                    SliverToBoxAdapter(
                      child: SortDropdownHeader(
                        selectedSort: activityState.sortOrder,
                        onSortChanged: controller.setSortOrder,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 10)),

                    // 7. Activity Cards List
                    if (activityState.activities.isEmpty)
                      SliverToBoxAdapter(
                        child: _buildEmptyState(colors),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final activity = activityState.activities[index];
                            return TweenAnimationBuilder<double>(
                              key: ValueKey(activity.id),
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: Duration(milliseconds: 320 + index * 90),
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
                                  _showActivityDetailsModal(context, activity);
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
                        height: widget.showBottomNav ? 96 : 32,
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

  Widget _buildEmptyState(AppColorsExtension colors) {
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
              'No activities recorded for this date',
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
              'Tap any completed day chip above to view historical walks.',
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
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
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
              Text(
                'Search Activities',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search by title, time, or metrics...',
                  prefixIcon: Icon(Icons.search_rounded, color: colors.limeAccent),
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
      },
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final colors = context.appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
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
              Text(
                'Filter Activities',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChip('All Walks', true, colors),
                  _buildFilterChip('Outdoor GPS', false, colors),
                  _buildFilterChip('Morning Only', false, colors),
                  _buildFilterChip('> 5,000 steps', false, colors),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? colors.primaryDarkGreenStart : colors.softGreenFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? Colors.white : colors.textPrimary,
        ),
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
