import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/home/step_tracker_logo_icon.dart';

class HomeHeader extends StatelessWidget {
  final bool hasUnreadNotification;
  final VoidCallback? onNotificationTap;

  const HomeHeader({
    super.key,
    this.hasUnreadNotification = true,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Runner Logo + StepTracker Wordmark
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StepTrackerLogoIcon(
                  width: 34,
                  height: 34,
                  borderRadius: 9,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Step',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Outfit',
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          'Tracker',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Outfit',
                            color: colors.homeWordmarkTracker,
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

          // Right: Notification Bell Button
          GestureDetector(
            onTap: onNotificationTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.homeHeaderBtnBg,
                shape: BoxShape.circle,
                border: isDark
                    ? Border.all(
                        color: colors.homeHeaderBtnBorder,
                        width: 1.0,
                      )
                    : null,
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
        ],
      ),
    );
  }
}
