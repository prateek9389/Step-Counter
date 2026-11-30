import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/challenge_models.dart';
import 'coin_reward_chip.dart';
import 'level_badge.dart';
import 'stat_tile.dart';

/// Top overview card highlighting XP, Level, Coins, and 4 quick stat tiles.
class XpCoinsCard extends StatefulWidget {
  final UserProgress userProgress;

  const XpCoinsCard({
    super.key,
    required this.userProgress,
  });

  @override
  State<XpCoinsCard> createState() => _XpCoinsCardState();
}

class _XpCoinsCardState extends State<XpCoinsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    );
    _progressController.forward();
  }

  @override
  void didUpdateWidget(covariant XpCoinsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userProgress.currentXp != widget.userProgress.currentXp) {
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final progress = widget.userProgress;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.xpCardBg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: colors.xpCardBorder,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Section: Level Badge + XP Progress + Divider + Total Coins
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Hexagonal Level Badge
                LevelBadge(level: progress.level),

                const SizedBox(width: 12),

                // Middle: Total XP + Progress Bar
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL XP',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                          fontFamily: 'Inter',
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${progress.currentXp} / ${progress.targetXp} XP',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // XP Progress bar
                      AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          final animatedWidth =
                              progress.xpProgressFraction * _progressAnimation.value;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              height: 5,
                              width: double.infinity,
                              color: colors.cardProgressBarBg,
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: animatedWidth.clamp(0.0, 1.0),
                                child: Container(
                                  color: colors.limeAccent,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Vertical Divider
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    width: 1,
                    height: 42,
                    color: colors.verticalDividerColor,
                  ),
                ),

                // Right: Total Coins
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL COINS',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                          fontFamily: 'Inter',
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const GoldCoinIcon(size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${progress.totalCoins}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                  fontFamily: 'Outfit',
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Bottom Section: 4 Stat Tiles Row
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFEA580C),
                    tintBgColor: colors.statTileStreakTint,
                    value: '${progress.streakDays} Days',
                    label: 'Streak',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: StatTile(
                    icon: Icons.star_rounded,
                    iconColor: const Color(0xFFD97706),
                    tintBgColor: colors.statTileBadgesTint,
                    value: '${progress.badgesCount}',
                    label: 'Badges',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: StatTile(
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFF8B5CF6),
                    tintBgColor: colors.statTileChallengesTint,
                    value: '${progress.completedChallengesCount}',
                    label: 'Challenges',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: StatTile(
                    icon: Icons.card_giftcard_rounded,
                    iconColor: const Color(0xFF2563EB),
                    tintBgColor: colors.statTileRewardsTint,
                    value: '${progress.rewardsCount}',
                    label: 'Rewards',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
