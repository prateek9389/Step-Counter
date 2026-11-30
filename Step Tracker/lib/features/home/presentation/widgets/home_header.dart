import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/home/step_tracker_logo_icon.dart';

class HomeHeader extends StatelessWidget {
  final bool hasUnreadNotification;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onPremiumTap;

  const HomeHeader({
    super.key,
    this.hasUnreadNotification = true,
    this.onNotificationTap,
    this.onProfileTap,
    this.onPremiumTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Logo + StepTracker + Premium
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StepTrackerLogoIcon(
                  width: 32,
                  height: 32,
                  borderRadius: 9,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Step',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Outfit',
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              'Tracker',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Outfit',
                                color: colors.homeWordmarkTracker,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: onPremiumTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: colors.homePremiumPillBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colors.homePremiumPillBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.workspace_premium_rounded,
                                  size: 13,
                                  color: colors.homePremiumPillText,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Premium',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Outfit',
                                    color: colors.homePremiumPillText,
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
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Right: Notification Bell & Profile Avatar Buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Notification Bell
              GestureDetector(
                onTap: onNotificationTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.homeHeaderBtnBg,
                    shape: BoxShape.circle,
                    border: isDark ? Border.all(color: colors.homeHeaderBtnBorder, width: 1.0) : null,
                    boxShadow: isDark ? null : colors.cardShadow,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.notifications_outlined,
                        size: 20,
                        color: colors.homeHeaderBtnIcon,
                      ),
                      if (hasUnreadNotification)
                        Positioned(
                          top: 9,
                          right: 10,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Profile Avatar Button
              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.homeHeaderBtnBg,
                    shape: BoxShape.circle,
                    border: isDark ? Border.all(color: colors.homeHeaderBtnBorder, width: 1.0) : null,
                    boxShadow: isDark ? null : colors.cardShadow,
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 20,
                    color: colors.homeHeaderBtnIcon,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
