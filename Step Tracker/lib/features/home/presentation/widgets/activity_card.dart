import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

class TodayActivityCard extends StatelessWidget {
  final VoidCallback? onTap;
  final String activityName;
  final double distanceKm;

  const TodayActivityCard({
    super.key,
    this.onTap,
    this.activityName = 'Walking',
    this.distanceKm = 4.8,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: colors.cardBackground,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
        ),
        elevation: isDark ? 0 : 2,
        shadowColor: const Color(0x0C0B2A17),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Activity icon on the left
                ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Image.asset(
                      'assets/images/today_activity_icon.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.directions_walk_rounded,
                        size: 28,
                        color: colors.limeAccent,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Thin vertical divider
                Container(
                  width: 1.0,
                  height: 28,
                  color: isDark ? const Color(0x28A3E635) : colors.verticalDividerColor,
                ),

                const SizedBox(width: 14),

                // Text column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Today's Activity",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit',
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$activityName • ${distanceKm.toStringAsFixed(1)} km',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Inter',
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Circular chevron button
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark ? colors.limeAccent : colors.primaryDarkGreenStart,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: isDark ? const Color(0xFF07130D) : Colors.white,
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
