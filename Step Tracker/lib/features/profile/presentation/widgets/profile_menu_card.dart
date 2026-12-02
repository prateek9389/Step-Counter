import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Reusable menu navigation card for Profile screen
/// (Weight History & BMI, Weekly Health Reports).
class ProfileMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconHolderColor;
  final Color iconColor;
  final VoidCallback onTap;
  final Color? titleColor;
  final Color? chevronColor;

  const ProfileMenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconHolderColor,
    required this.iconColor,
    required this.onTap,
    this.titleColor,
    this.chevronColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colors.cardBorder,
                width: colors.cardBorderWidth,
              ),
              boxShadow: colors.cardShadow,
            ),
            child: Row(
              children: [
                // Tinted Circular Icon Holder
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconHolderColor,
                    shape: BoxShape.circle,
                    border: isDark
                        ? Border.all(
                            color: iconColor.withValues(alpha: 0.35),
                            width: 1.0,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: 22,
                      color: iconColor,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Title and Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: titleColor ?? colors.textPrimary,
                            fontFamily: 'Outfit',
                          ),
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colors.textSecondary,
                            fontFamily: 'Inter',
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Chevron Indicator
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: chevronColor ?? colors.textSecondary.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
