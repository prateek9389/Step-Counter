import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/models/reward_history.dart';
import 'package:stride_ai/providers/reward_provider.dart';
import 'package:stride_ai/providers/stats_provider.dart';

class ChallengesAndRewardsRow extends ConsumerWidget {
  const ChallengesAndRewardsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
          return Column(
            children: [
              _buildChallengesCard(context, ref),
              const SizedBox(height: 16),
              _buildRewardsCard(context, ref),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildChallengesCard(context, ref)),
            const SizedBox(width: 16),
            Expanded(child: _buildRewardsCard(context, ref)),
          ],
        );
      },
    );
  }

  Widget _buildChallengesCard(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;
    final trackColor =
        isDark ? colors.homeStepsProgressBarTrack : const Color(0xFFE2E8F0);

    final statsAsync = ref.watch(allDailyStatsStreamProvider);
    double weeklyDist = 0.0;

    if (statsAsync.hasValue && statsAsync.value != null) {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      for (final stat in statsAsync.value!) {
        if (stat.date.isAfter(weekAgo) || stat.date.isAtSameMomentAs(weekAgo)) {
          weeklyDist += stat.distanceKm;
        }
      }
    }

    final double progress = (weeklyDist / 50.0).clamp(0.0, 1.0);
    final int progressPercent = (progress * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.statTileChallengesTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.track_changes_rounded,
                  color: accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Weekly Challenges',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.challengeDailyCardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colors.cardBorder,
                width: colors.cardBorderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('👑', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(
                      'Walk 50 km',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit',
                        ),
                        children: [
                          TextSpan(
                            text: '${weeklyDist.toStringAsFixed(1)} ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                          TextSpan(
                            text: '/ 50 km',
                            style: TextStyle(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$progressPercent%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: trackColor,
                    valueColor: AlwaysStoppedAnimation(colors.limeAccent),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Reward: ',
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Inter',
                        color: colors.textSecondary,
                      ),
                    ),
                    Icon(
                      Icons.stars_rounded,
                      color: colors.coinGold,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '300 Coins',
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Outfit',
                        color: colors.coinGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsCard(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    final historyAsync = ref.watch(rewardHistoryStreamProvider);
    int weekCoins = 0;
    int weekXp = 0;
    String? latestBadgeTitle;

    if (historyAsync.hasValue && historyAsync.value != null) {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      for (final h in historyAsync.value!) {
        if (h.timestamp.isAfter(weekAgo)) {
          weekCoins += h.coinsEarned.toInt();
          weekXp += h.xpEarned.toInt();
          if (h.type == RewardHistoryType.badgeEarned &&
              latestBadgeTitle == null) {
            latestBadgeTitle = h.title
                .replaceAll('Badge Unlocked: ', '')
                .replaceAll('Achievement: ', '');
          }
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.statTileRewardsTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: colors.profileMenuReportsAccent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Rewards Earned (This Week)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildRewardItem(
                  '+$weekCoins',
                  'Coins',
                  Icons.stars_rounded,
                  colors.coinGold,
                  colors,
                ),
                _buildRewardItem(
                  '+$weekXp',
                  'XP',
                  Icons.military_tech_rounded,
                  accent,
                  colors,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      latestBadgeTitle ?? 'No Badge',
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'Inter',
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.periodSelectedBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.directions_walk_rounded,
                        color: colors.periodSelectedText,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Latest Badge',
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'Inter',
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardItem(
    String value,
    String label,
    IconData icon,
    Color color,
    AppColorsExtension colors,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Outfit',
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'Inter',
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
