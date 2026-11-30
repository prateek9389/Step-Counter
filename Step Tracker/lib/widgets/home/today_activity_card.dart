import 'package:flutter/material.dart';
import '../../theme/step_tracker_theme.dart';
import 'step_tracker_logo_icon.dart';

/// 5. Today's Activity Card with Running Shoe Graphic and Chevron Action
class TodayActivityCard extends StatelessWidget {
  final String title;
  final String activityType;
  final double distanceKm;
  final VoidCallback? onTap;

  const TodayActivityCard({
    super.key,
    this.title = "Today's Activity",
    this.activityType = 'Walking',
    this.distanceKm = 4.8,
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
              color: isDark ? StepTrackerColors.darkCardSurface : StepTrackerColors.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: isDark
                  ? Border.all(color: StepTrackerColors.darkCardBorder, width: 1.0)
                  : null,
              boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
            ),
            child: Row(
              children: [
                // In Dark Mode: Show vertical electric lime pill accent on the left
                if (isDark) ...[
                  Container(
                    width: 4.5,
                    height: 36,
                    decoration: BoxDecoration(
                      color: StepTrackerColors.limeAccent,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 14),
                ] else ...[
                  // Running shoe image on the left in light mode
                  Image.asset(
                    'assets/images/sneaker_activity.png',
                    width: 72,
                    height: 48,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const StepTrackerLogoIcon(
                      width: 50,
                      height: 38,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Thin vertical subtle divider
                  Container(
                    width: 1,
                    height: 38,
                    color: const Color(0xFFE2E8F0),
                  ),
                  const SizedBox(width: 14),
                ],

                // Title + Activity subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$activityType  •  ${distanceKm.toStringAsFixed(1)} km',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? StepTrackerColors.darkTextSecondary
                              : StepTrackerColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // In Dark Mode: Sneaker graphic displayed alongside the arrow
                if (isDark) ...[
                  Image.asset(
                    'assets/images/sneaker_activity.png',
                    width: 60,
                    height: 42,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                ],

                // Chevron button (Dark circular pill with lime/white arrow in dark mode)
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B2922) : StepTrackerColors.primaryTeal,
                    shape: BoxShape.circle,
                    border: isDark
                        ? Border.all(color: const Color(0xFF283D31), width: 1.0)
                        : null,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: isDark ? StepTrackerColors.limeAccent : Colors.white,
                    size: 13,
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
