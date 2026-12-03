import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';
import '../../../../widgets/home/home_bottom_nav.dart';
import '../../../../screens/ai_coach/ai_coach_screen.dart';
import '../../../../screens/analytics/weekly_analytics_screen.dart';
import '../../../../screens/dashboard/notifications_screen.dart';
import '../../profile/presentation/controllers/profile_controller.dart';
import 'controllers/home_controller.dart';
import 'widgets/activity_card.dart';
import 'widgets/companion_cards_row.dart';
import 'widgets/greeting_hero.dart';
import 'widgets/home_header.dart';
import 'widgets/stat_card.dart';
import 'widgets/steps_card.dart';
import 'widgets/streak_banner.dart';
import 'widgets/walk_route_card.dart';
import 'widgets/weekly_progress_card.dart';

/// Pixel-faithful, theme-driven Step Tracker Home Screen.
/// Switches faithfully between Light Mode (#F4F8EF soft green tint)
/// and Dark Mode (#07130D -> #0B1F14 gradient) via AppColorsExtension.
class HomeScreen extends ConsumerStatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;

  const HomeScreen({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _navigateToTab(int tabIndex, String routeName) {
    if (widget.onTabSelected != null) {
      widget.onTabSelected!(tabIndex);
    } else {
      Navigator.pushNamed(context, routeName);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  Widget _buildStaggeredSection(int index, Widget child) {
    final start = (index * 0.06).clamp(0.0, 0.7);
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
            offset: Offset(0, 16 * (1.0 - animation.value)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dailyStats = ref.watch(dailyStatsProvider);
    final weeklyStats = ref.watch(weeklyStatsProvider);
    final challengeInfo = ref.watch(nextChallengeProvider);
    final streakInfo = ref.watch(homeStreakProvider);
    final profile = ref.watch(profileControllerProvider);

    final userName =
        profile.name.isNotEmpty ? profile.name : 'Runner';
    final greetingText = _getGreeting();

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
                // Scrollable Home content with floating/immediately-reappearing header
                FloatingScrollHeaderLayout(
                  headerHeight: 56,
                  header: HomeHeader(
                    hasUnreadNotification: true,
                    onNotificationTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                  bodyBuilder: (context, topInset) => CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    scrollCacheExtent: const ScrollCacheExtent.pixels(2500),
                    slivers: [
                      SliverToBoxAdapter(
                        child: SizedBox(height: topInset),
                      ),

                    // 2. Greeting Hero: Good Morning, Prateek Kumar 👋 + Hiker Header
                    SliverToBoxAdapter(
                      child: GreetingHero(
                        userName: userName,
                        greetingText: greetingText,
                      ),
                    ),

                    // 3. Today's Steps Hero Card (Radius 28, Dark Green gradient, Ring & Leaves)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        0,
                        StepsCard(stats: dailyStats),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 14),
                    ),

                    // 4. KPI Stat Cards Row (Calories, Distance, Active Time with wave graphics)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        1,
                        StatCardsRow(stats: dailyStats),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 14),
                    ),

                    // 5. Today's Activity Card (Walking • 4.8 km with Sneaker and chevron)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        2,
                        TodayActivityCard(
                          activityName: 'Walking',
                          distanceKm: dailyStats.distanceKm,
                          onTap: () => _navigateToTab(1, '/activity'),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 14),
                    ),

                    // 6. Your Walk Route Card (Stylized GPS map with glowing green route & stats strip)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        3,
                        WalkRouteCard(
                          stats: dailyStats,
                          onTap: () => _navigateToTab(2, '/live-tracking'),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 14),
                    ),

                    // 7. Weekly Progress Card (7 day bars, highlighted Thursday with tooltip, Best Day)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        4,
                        WeeklyProgressCard(
                          stats: weeklyStats,
                          onViewMore: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WeeklyAnalyticsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 14),
                    ),

                    // 8. Companion Cards Row (AI Coach + Next Challenge with progress bar)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        5,
                        CompanionCardsRow(
                          challengeInfo: challengeInfo,
                          onAiCoachTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AiCoachScreen(),
                              ),
                            );
                          },
                          onChallengeTap: () =>
                              _navigateToTab(3, '/challenges'),
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 14),
                    ),

                    // 9. Streak Banner (Keep the Streak! 🔥 + 5 Day Streak pill)
                    SliverToBoxAdapter(
                      child: _buildStaggeredSection(
                        6,
                        StreakBanner(
                          streakInfo: streakInfo,
                          onTap: () => _navigateToTab(3, '/challenges'),
                        ),
                      ),
                    ),

                    // Bottom padding for floating navigation bar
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

                // Floating Bottom Navigation Bar (when showBottomNav is true)
                if (widget.showBottomNav)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: HomeBottomNav(
                      selectedIndex: 0,
                      onTabSelected: (index) {
                        if (index == 0) return;
                        if (widget.onTabSelected != null) {
                          widget.onTabSelected!(index);
                        } else {
                          switch (index) {
                            case 1:
                              Navigator.pushNamed(context, '/activity');
                              break;
                            case 2:
                              Navigator.pushNamed(context, '/live-tracking');
                              break;
                            case 3:
                              Navigator.pushNamed(context, '/challenges');
                              break;
                            case 4:
                              Navigator.pushNamed(context, '/profile');
                              break;
                          }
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
}
