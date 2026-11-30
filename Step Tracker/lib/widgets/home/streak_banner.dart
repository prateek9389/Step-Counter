import 'package:flutter/material.dart';
import '../../theme/step_tracker_theme.dart';

/// 9. Keep the Streak! Banner with soft mint gradient and dark green calendar pill
class StreakBanner extends StatelessWidget {
  final int streakDays;
  final VoidCallback? onTap;

  const StreakBanner({
    super.key,
    this.streakDays = 5,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      colors: [
                        Color(0xFF0F2B1B),
                        Color(0xFF0A1F13),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [
                        Color(0xFFE6FAF3),
                        Color(0xFFF1FDF8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? const Color(0xFF1B4D31) : const Color(0xFFD1FAE5),
                width: 1.0,
              ),
              boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
            ),
            child: Row(
              children: [
                // 3D flame icon
                Image.asset(
                  'assets/images/flame_streak.png',
                  width: 42,
                  height: 42,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: StepTrackerColors.caloriesOrange.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: StepTrackerColors.caloriesOrange,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Streak description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Keep the Streak! 🔥',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "You've been active for $streakDays days in a row.",
                        style: TextStyle(
                          fontSize: 10.5,
                          color: isDark ? StepTrackerColors.darkTextSecondary : StepTrackerColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Green pill button with calendar icon (Electric lime with dark text in Dark Mode)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      gradient: isDark
                          ? const LinearGradient(
                              colors: [
                                StepTrackerColors.limeAccent,
                                StepTrackerColors.limeAccentLight,
                              ],
                            )
                          : const LinearGradient(
                              colors: [
                                Color(0xFF10B981),
                                Color(0xFF059669),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          color: isDark ? const Color(0xFF07190F) : Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$streakDays Day Streak',
                          style: TextStyle(
                            color: isDark ? const Color(0xFF07190F) : Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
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
      ),
    );
  }
}
