import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_ai/screens/analytics/weekly_analytics_screen.dart';
import '../../models/mock_fitness_data.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/notification_provider.dart';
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
import '../ai_coach/ai_coach_screen.dart';
import 'notifications_screen.dart';

/// Pixel-faithful Home Tab for StepTracker
/// Built with Material 3, modular widgets, and pure local mock data.
/// Uses a floating quick-return SliverAppBar: scrolls out when scrolling down,
/// and reveals immediately when scrolling back up.
class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  final StepTrackerMockData _mockData = const StepTrackerMockData();

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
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
            offset: Offset(0, 18 * (1.0 - animation.value)),
            child: child,
          ),
        );
      },
    );
  }

  void _switchTab(int tabIndex) {
    ref.read(dashboardTabIndexProvider.notifier).state = tabIndex;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool hasUnreadNotification = _mockData.user.hasUnreadNotification;
    try {
      final notificationState = ref.watch(notificationProvider);
      hasUnreadNotification =
          notificationState.hasUnread || hasUnreadNotification;
    } catch (_) {
      // Local mock data mode when Firebase is not initialized
    }

    final now = DateTime.now();
    final greeting = _mockData.user.getGreeting(now);

    return Scaffold(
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
          child: CustomScrollView(
            // ClampingScrollPhysics removes bouncing overscroll gap
            physics: const ClampingScrollPhysics(),
            slivers: [
              // 1. Floating / Quick-Return SliverAppBar:
              // Scrolls out when scrolling up, reveals immediately upon scrolling back down!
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
                  hasUnreadNotification: hasUnreadNotification,
                  onNotificationTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
              ),

              // 2. Main Scrollable Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 68),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Greeting Hero (Prateek Kumar + Mountain Sunrise Hiker)
                      _buildAnimatedSection(
                        0,
                        GreetingHero(
                          greeting: greeting,
                          userName: _mockData.user.name,
                          motivationalSubtext: _mockData.user.motivationalSubtext,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 3. Today's Steps Hero Card (Teal gradient, animated ring & bar)
                      _buildAnimatedSection(
                        1,
                        TodayStepsCard(
                          currentSteps: _mockData.steps.currentSteps,
                          goalSteps: _mockData.steps.goalSteps,
                          onTap: () {},
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. KPI Stats Row (Calories, Distance, Active Time)
                      _buildAnimatedSection(
                        2,
                        KpiStatsRow(
                          calories: _mockData.stats.calories,
                          distanceKm: _mockData.stats.distanceKm,
                          activeTimeMin: _mockData.stats.activeTimeMin,
                          onCaloriesTap: () {},
                          onDistanceTap: () {},
                          onActiveTimeTap: () {},
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 5. Today's Activity Card (Walking • 4.8 km)
                      _buildAnimatedSection(
                        3,
                        TodayActivityCard(
                          title: _mockData.activity.title,
                          activityType: _mockData.activity.activityType,
                          distanceKm: _mockData.activity.distanceKm,
                          onTap: () => _switchTab(1), // Activity tab
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 6. Your Walk Route Card (Stylized map + stats strip)
                      _buildAnimatedSection(
                        4,
                        WalkRouteCard(
                          distanceKm: _mockData.route.distanceKm,
                          durationMin: _mockData.route.durationMin,
                          calories: _mockData.route.calories,
                          isGpsTracked: _mockData.route.isGpsTracked,
                          onTap: () => _switchTab(2), // Walk tab
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 7. Weekly Progress Card (7 Bars, Thursday tooltip, Goal & Best Day)
                      _buildAnimatedSection(
                        5,
                        WeeklyProgressCard(
                          days: _mockData.weekly.days,
                          goalSteps: _mockData.weekly.goalSteps,
                          bestDaySteps: _mockData.weekly.bestDaySteps,
                          onViewMoreTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WeeklyAnalyticsScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 8. Companion Cards Row (AI Coach + Next Challenge 57%)
                      _buildAnimatedSection(
                        6,
                        CompanionCardsRow(
                          challengeProgress: _mockData.challenge.progress,
                          challengeTitle: _mockData.challenge.title,
                          challengeSubtitle: _mockData.challenge.subtitle,
                          onAiCoachTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AiCoachScreen(),
                              ),
                            );
                          },
                          onNextChallengeTap: () => _switchTab(3), // Challenges tab
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 9. Keep the Streak! Banner (5 Day Streak)
                      _buildAnimatedSection(
                        7,
                        StreakBanner(
                          streakDays: _mockData.streak.streakDays,
                          onTap: () => _switchTab(1), // Activity tab
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
