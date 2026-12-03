import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../widgets/common/floating_page_header.dart';
import '../../../widgets/home/home_bottom_nav.dart';
import '../domain/models/challenge_models.dart';
import 'controllers/challenges_controller.dart';
import 'widgets/achievements_tab.dart';
import 'widgets/challenge_list_item.dart';
import 'widgets/challenge_tabs.dart';
import 'widgets/challenges_header.dart';
import 'widgets/coin_reward_chip.dart';
import 'widgets/daily_challenge_card.dart';
import 'widgets/recent_rewards_tab.dart';
import 'widgets/xp_coins_card.dart';

/// Single, pixel-faithful Challenges & Rewards screen driven entirely by theme tokens.
/// Recreates both Light and Dark modes faithfully from reference mockups.
class ChallengesScreen extends ConsumerStatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onBackToHome;
  final int? initialTodaySteps;

  const ChallengesScreen({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
    this.onBackToHome,
    this.initialTodaySteps,
  });

  @override
  ConsumerState<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends ConsumerState<ChallengesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.initialTodaySteps != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(challengesControllerProvider.notifier)
              .syncTodaySteps(widget.initialTodaySteps!);
        }
      });
    }
  }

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

  void _showCelebrationDialog(BuildContext context, ChallengeItem challenge) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: colors.limeAccent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.limeAccent.withValues(alpha: isDark ? 0.35 : 0.2),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration Icon with glowing circle
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colors.limeAccent.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.celebration_rounded,
                      size: 40,
                      color: colors.limeAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Congratulation Title
                Text(
                  'Challenge Completed!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                    fontFamily: 'Outfit',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Challenge title
                Text(
                  challenge.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.limeAccent,
                    fontFamily: 'Inter',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),

                // Description
                Text(
                  challenge.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                    fontFamily: 'Inter',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Rewards Earned Box
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.statTileBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colors.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GoldCoinIcon(size: 22),
                        const SizedBox(width: 8),
                        Text(
                          '+${challenge.rewardCoins} Coins',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                            fontFamily: 'Outfit',
                          ),
                        ),
                        const SizedBox(width: 18),
                        Container(
                          width: 1,
                          height: 20,
                          color: colors.cardBorder,
                        ),
                        const SizedBox(width: 18),
                        Icon(
                          Icons.bolt_rounded,
                          size: 22,
                          color: colors.limeAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '+${challenge.rewardXp} XP',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Claim Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ref
                          .read(challengesControllerProvider.notifier)
                          .clearCelebration();
                      Navigator.of(dialogCtx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.limeAccent,
                      foregroundColor: isDark ? const Color(0xFF07130D) : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Awesome!',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? const Color(0xFF07130D) : const Color(0xFF0B2A17),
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

  void _showViewAllBottomSheet(BuildContext context) {
    final colors = context.appColors;
    final state = ref.read(challengesControllerProvider);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (bottomSheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.textSecondary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All Challenges',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(bottomSheetCtx),
                        icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      children: [
                        // Daily challenge
                        DailyChallengeCard(
                          challenge: state.dailyChallenge,
                          onTap: () {
                            ref
                                .read(challengesControllerProvider.notifier)
                                .completeChallenge(state.dailyChallenge.id);
                            Navigator.pop(bottomSheetCtx);
                          },
                        ),
                        const SizedBox(height: 12),
                        // Challenge list items
                        ...state.challenges.map((challenge) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ChallengeListItem(
                              challenge: challenge,
                              onTap: () {
                                ref
                                    .read(challengesControllerProvider.notifier)
                                    .completeChallenge(challenge.id);
                                Navigator.pop(bottomSheetCtx);
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showChallengeDetails(BuildContext context, ChallengeItem challenge) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (bottomSheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        challenge.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                    CoinRewardChip(coins: challenge.rewardCoins),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  challenge.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.textSecondary,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 18),
                // Progress stats
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Text(
                        'Progress: ',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                          fontFamily: 'Inter',
                        ),
                      ),
                      Text(
                        challenge.formattedProgress,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.limeAccent,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      const SizedBox(width: 24),
                      Text(
                        '${(challenge.progressFraction * 100).toInt()}% completed',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (!challenge.isCompleted)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ref
                            .read(challengesControllerProvider.notifier)
                            .completeChallenge(challenge.id);
                        Navigator.pop(bottomSheetCtx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.limeAccent,
                        foregroundColor:
                            isDark ? const Color(0xFF07130D) : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Complete Challenge (Test Action)',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? const Color(0xFF07130D)
                              : const Color(0xFF0B2A17),
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: colors.softGreenFill,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: colors.primaryDarkGreenStart,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: colors.primaryDarkGreenStart,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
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

  Widget _buildChallengeListHeader(
    BuildContext context,
    AppColorsExtension colors,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Challenge List',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _showViewAllBottomSheet(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: colors.viewAllActionColor,
                        fontFamily: 'Outfit',
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: colors.viewAllActionColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final challengesState = ref.watch(challengesControllerProvider);
    final controller = ref.read(challengesControllerProvider.notifier);

    // Listen for celebration challenge triggers
    ref.listen<ChallengesState>(challengesControllerProvider, (prev, next) {
      if (next.celebrationChallenge != null &&
          prev?.celebrationChallenge != next.celebrationChallenge) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _showCelebrationDialog(context, next.celebrationChallenge!);
          }
        });
      }
    });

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
                  headerHeight: 86,
                  header: const ChallengesHeader(),
                  bodyBuilder: (context, topInset) => CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: topInset)),

                    // 2. XP & Coins Card (Level badge, XP progress bar, Coins, 4 stat tiles)
                    SliverToBoxAdapter(
                      child: XpCoinsCard(
                        userProgress: challengesState.userProgress,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 18)),

                    // 3. Tab Pills (Live Challenges, Achievements, Recent Rewards)
                    SliverToBoxAdapter(
                      child: ChallengeTabs(
                        selectedTab: challengesState.selectedTab,
                        onTabSelected: controller.selectTab,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    // 4. Tab Content
                    if (challengesState.selectedTab == 'Live Challenges') ...[
                      // Highlighted Daily Challenge Card
                      SliverToBoxAdapter(
                        child: DailyChallengeCard(
                          challenge: challengesState.dailyChallenge,
                          onTap: () {
                            _showChallengeDetails(
                              context,
                              challengesState.dailyChallenge,
                            );
                          },
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 18)),

                      // Challenge List Section Header
                      SliverToBoxAdapter(
                        child: _buildChallengeListHeader(context, colors),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 10)),

                      // Challenge List Items (Weekly Walker, Consistency Pro, etc.)
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final challenge = challengesState.challenges[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ChallengeListItem(
                                challenge: challenge,
                                onTap: () {
                                  _showChallengeDetails(context, challenge);
                                },
                              ),
                            );
                          },
                          childCount: challengesState.challenges.length,
                        ),
                      ),
                    ] else if (challengesState.selectedTab == 'Achievements') ...[
                      SliverToBoxAdapter(
                        child: AchievementsTab(
                          achievements: challengesState.achievements,
                        ),
                      ),
                    ] else if (challengesState.selectedTab == 'Recent Rewards') ...[
                      SliverToBoxAdapter(
                        child: RecentRewardsTab(
                          rewards: challengesState.rewards,
                          onGoToChallenges: () {
                            controller.selectTab('Live Challenges');
                          },
                        ),
                      ),
                    ],

                    // Bottom padding to clear floating navigation bar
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

                // Floating Bottom Nav Bar (when enabled)
                if (widget.showBottomNav)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: HomeBottomNav(
                      selectedIndex: 3, // Challenges tab is active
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
}
