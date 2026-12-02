import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors_extension.dart';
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

  void _showPremiumSheet(BuildContext context, AppColorsExtension colors) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: Color(0xFFF59E0B),
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'StepTracker Premium',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Unlock unlimited AI coaching, GPS route history, advanced biomechanics metrics, and ad-free experience.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.limeAccent,
                      foregroundColor: const Color(0xFF0B2A17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: isDark ? 0 : 2,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Explore Plans',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
        profile.name.isNotEmpty ? profile.name : 'Prateek Kumar';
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
            bottom: !widget.showBottomNav,
            child: Stack(
              children: [
                // Scrollable Home content
                CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  cacheExtent: 2500,
                  slivers: [
                    // Top breathing space
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 10),
                    ),

                    // 1. Header: Logo + StepTracker + Premium pill + Bell & Profile
                    SliverToBoxAdapter(
                      child: HomeHeader(
                        hasUnreadNotification: true,
                        onPremiumTap: () => _showPremiumSheet(context, colors),
                        onNotificationTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
                        onProfileTap: () =>
                            _navigateToTab(4, '/profile'),
                      ),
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
                        height: widget.showBottomNav ? 96 : 32,
                      ),
                    ),
                  ],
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
