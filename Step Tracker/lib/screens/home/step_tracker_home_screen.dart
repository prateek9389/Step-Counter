import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/mock_fitness_data.dart';
import '../../theme/step_tracker_theme.dart';
import '../../widgets/home/home_header.dart';
import '../../widgets/home/greeting_hero.dart';
import '../../widgets/home/today_steps_card.dart';
import '../../widgets/home/kpi_stats_row.dart';
import '../../widgets/home/today_activity_card.dart';
import '../../widgets/home/walk_route_card.dart';
import '../../widgets/home/weekly_progress_card.dart';
import '../../widgets/home/companion_cards_row.dart';
import '../../widgets/home/streak_banner.dart';
import '../../widgets/home/home_bottom_nav.dart';
import '../../features/activity/presentation/activity_history_screen.dart';
import '../../features/challenges/presentation/challenges_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

/// Standalone, pixel-faithful recreation of the StepTracker fitness Home Screen.
/// Built with Flutter (Material 3), modular widgets, and pure local mock data.
/// Uses a floating quick-return SliverAppBar for immediate reveal when scrolling back.
class StepTrackerHomeScreen extends StatefulWidget {
  final StepTrackerMockData data;

  const StepTrackerHomeScreen({
    super.key,
    this.data = const StepTrackerMockData(),
  });

  @override
  State<StepTrackerHomeScreen> createState() => _StepTrackerHomeScreenState();
}

class _StepTrackerHomeScreenState extends State<StepTrackerHomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    // Staggered entrance animation controller
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
  }

  Widget _buildAnimatedSection(int index, Widget child) {
    final start = (index * 0.08).clamp(0.0, 0.7);
    final end = (start + 0.35).clamp(0.0, 1.0);

    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1.0 - animation.value)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = widget.data;
    final now = DateTime.now();
    final greeting = data.user.getGreeting(now);

    return ProviderScope(
      child: Scaffold(
        backgroundColor: isDark
            ? StepTrackerColors.darkBackgroundBottom
            : StepTrackerColors.backgroundLightTop,
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? StepTrackerTheme.darkPageBackgroundGradient
                : StepTrackerTheme.pageBackgroundGradient,
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                // ── Main Body with Floating Snap SliverAppBar ─────────────────
                _selectedTabIndex == 0
                    ? CustomScrollView(
                        // ClampingScrollPhysics prevents overscroll bouncing space on scroll up and down
                        physics: const ClampingScrollPhysics(),
                        slivers: [
                          // Quick-return floating header
                          SliverAppBar(
                            floating: true,
                            snap: true,
                            pinned: false,
                            elevation: 0,
                            scrolledUnderElevation: 0,
                            backgroundColor: isDark
                                ? StepTrackerColors.darkBackgroundTop
                                : StepTrackerColors.backgroundLightTop,
                            automaticallyImplyLeading: false,
                          toolbarHeight: 56,
                          titleSpacing: 0,
                          title: HomeHeader(
                            hasUnreadNotification: data.user.hasUnreadNotification,
                            onNotificationTap: () {},
                          ),
                        ),

                        // Content List
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 68),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 2. Greeting Hero section
                                _buildAnimatedSection(
                                  0,
                                  GreetingHero(
                                    greeting: greeting,
                                    userName: data.user.name,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // 3. Today's Steps Hero Card (Teal gradient, animated ring & bar)
                                _buildAnimatedSection(
                                  1,
                                  TodayStepsCard(
                                    currentSteps: data.steps.currentSteps,
                                    goalSteps: data.steps.goalSteps,
                                    onTap: () {},
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 4. Stats Row (Calories, Distance, Active Time)
                                _buildAnimatedSection(
                                  2,
                                  KpiStatsRow(
                                    calories: data.stats.calories,
                                    distanceKm: data.stats.distanceKm,
                                    activeTimeMin: data.stats.activeTimeMin,
                                    onCaloriesTap: () {},
                                    onDistanceTap: () {},
                                    onActiveTimeTap: () {},
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 5. Today's Activity Card
                                _buildAnimatedSection(
                                  3,
                                  TodayActivityCard(
                                    title: data.activity.title,
                                    activityType: data.activity.activityType,
                                    distanceKm: data.activity.distanceKm,
                                    onTap: () => _onTabSelected(1),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 6. Your Walk Route Card (Stylized map + stats strip)
                                _buildAnimatedSection(
                                  4,
                                  WalkRouteCard(
                                    distanceKm: data.route.distanceKm,
                                    durationMin: data.route.durationMin,
                                    calories: data.route.calories,
                                    isGpsTracked: data.route.isGpsTracked,
                                    onTap: () => _onTabSelected(2),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 7. Weekly Progress Card (7 Bars, Thursday tooltip, Goal & Best Day)
                                _buildAnimatedSection(
                                  5,
                                  WeeklyProgressCard(
                                    days: data.weekly.days,
                                    goalSteps: data.weekly.goalSteps,
                                    bestDaySteps: data.weekly.bestDaySteps,
                                    onViewMoreTap: () {},
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 8. Companion Row (AI Coach + Next Challenge)
                                _buildAnimatedSection(
                                  6,
                                  CompanionCardsRow(
                                    challengeProgress: data.challenge.progress,
                                    challengeTitle: data.challenge.title,
                                    challengeSubtitle: data.challenge.subtitle,
                                    onAiCoachTap: () {},
                                    onNextChallengeTap: () => _onTabSelected(3),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 9. Keep the Streak! Banner
                                _buildAnimatedSection(
                                  7,
                                  StreakBanner(
                                    streakDays: data.streak.streakDays,
                                    onTap: () => _onTabSelected(1),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : (_selectedTabIndex == 1
                      ? ActivityHistoryScreen(
                          showBottomNav: false,
                          onTabSelected: _onTabSelected,
                          onBackToHome: () => _onTabSelected(0),
                        )
                      : (_selectedTabIndex == 3
                          ? ChallengesScreen(
                              showBottomNav: false,
                              onTabSelected: _onTabSelected,
                              onBackToHome: () => _onTabSelected(0),
                            )
                          : (_selectedTabIndex == 4
                              ? ProfileScreen(
                                  showBottomNav: false,
                                  onTabSelected: _onTabSelected,
                                  onBackToHome: () => _onTabSelected(0),
                                )
                              : _buildPlaceholderTab(_selectedTabIndex)))),

              // ── 10. Fixed Floating Bottom Navigation Bar ──────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: HomeBottomNav(
                  selectedIndex: _selectedTabIndex,
                  onTabSelected: _onTabSelected,
                ),
              ),
            ],
          ),
        ),
      ),
    ),);
  }

  Widget _buildPlaceholderTab(int index) {
    final titles = ['Home', 'Activity', 'Walk', 'Challenges', 'Profile'];
    final name = (index >= 0 && index < titles.length) ? titles[index] : 'Screen';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            index == 1
                ? Icons.bar_chart_rounded
                : index == 2
                    ? Icons.directions_walk_rounded
                    : index == 3
                        ? Icons.emoji_events_rounded
                        : Icons.person_rounded,
            size: 64,
            color: StepTrackerColors.primaryTeal,
          ),
          const SizedBox(height: 16),
          Text(
            '$name Section',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: StepTrackerColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap Home in bottom bar to return',
            style: TextStyle(
              fontSize: 14,
              color: StepTrackerColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _onTabSelected(0),
            style: ElevatedButton.styleFrom(
              backgroundColor: StepTrackerColors.primaryTeal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }
}
