import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/challenge_models.dart';
import 'coin_reward_chip.dart';

/// Reusable challenge list card item without background illustration.
class ChallengeListItem extends StatefulWidget {
  final ChallengeItem challenge;
  final VoidCallback? onTap;

  const ChallengeListItem({
    super.key,
    required this.challenge,
    this.onTap,
  });

  @override
  State<ChallengeListItem> createState() => _ChallengeListItemState();
}

class _ChallengeListItemState extends State<ChallengeListItem>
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
  void didUpdateWidget(covariant ChallengeListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.progress != widget.challenge.progress) {
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Widget _buildIcon(AppColorsExtension colors, bool isDark) {
    IconData icon;
    Color iconColor;
    Color bgTint;

    switch (widget.challenge.iconType) {
      case ChallengeIconType.calendar:
        icon = Icons.calendar_month_rounded;
        iconColor = colors.limeAccent;
        bgTint = isDark ? const Color(0xFF143823) : const Color(0xFFD7EFCB);
        break;
      case ChallengeIconType.flame:
        icon = Icons.local_fire_department_rounded;
        iconColor = const Color(0xFFEA580C);
        bgTint = isDark ? const Color(0xFF331A0F) : const Color(0xFFFFEDD5);
        break;
      case ChallengeIconType.bullseye:
        icon = Icons.track_changes_rounded;
        iconColor = colors.limeAccent;
        bgTint = isDark ? const Color(0xFF143823) : const Color(0xFFD7EFCB);
        break;
      case ChallengeIconType.trophy:
        icon = Icons.emoji_events_rounded;
        iconColor = const Color(0xFF8B5CF6);
        bgTint = isDark ? const Color(0xFF22173B) : const Color(0xFFEDE9FE);
        break;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bgTint,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          icon,
          size: 24,
          color: iconColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final item = widget.challenge;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.challengeCardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: colors.cardBorder,
                width: colors.cardBorderWidth,
              ),
              boxShadow: colors.cardShadow,
            ),
            child: Column(
              children: [
                // Top Row: Icon + Title/Subtitle + Reward Chip
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIcon(colors, isDark),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.description,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.textSecondary,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    CoinRewardChip(coins: item.rewardCoins),
                  ],
                ),

                const SizedBox(height: 12),

                // Bottom Row: Lime Progress Bar + Progress count
                Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          final fill =
                              item.progressFraction * _progressAnimation.value;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              height: 6,
                              color: colors.cardProgressBarBg,
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: fill.clamp(0.0, 1.0),
                                child: Container(
                                  color: colors.limeAccent,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          item.formattedProgress,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
