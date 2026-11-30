import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/challenge_models.dart';

/// Grid view of achievement badges (unlocked and locked states).
class AchievementsTab extends StatelessWidget {
  final List<AchievementBadge> achievements;

  const AchievementsTab({
    super.key,
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemCount: achievements.length,
        itemBuilder: (context, index) {
          final item = achievements[index];
          return _buildBadgeCard(context, item, colors);
        },
      ),
    );
  }

  Widget _buildBadgeCard(
    BuildContext context,
    AchievementBadge item,
    AppColorsExtension colors,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Badge Icon with lock overlay if locked
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.isUnlocked
                      ? (isDark ? const Color(0xFF143823) : const Color(0xFFD7EFCB))
                      : (isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0)),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    item.icon,
                    size: 24,
                    color: item.isUnlocked
                        ? colors.limeAccent
                        : colors.textMuted,
                  ),
                ),
              ),
              if (!item.isUnlocked)
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: colors.cardBackground,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.cardBorder, width: 1),
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      size: 11,
                      color: colors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: item.isUnlocked ? colors.textPrimary : colors.textMuted,
                fontFamily: 'Outfit',
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.description,
            style: TextStyle(
              fontSize: 10.5,
              color: colors.textSecondary,
              fontFamily: 'Inter',
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
