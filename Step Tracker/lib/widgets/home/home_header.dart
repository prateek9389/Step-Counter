import 'package:flutter/material.dart';
import '../../theme/step_tracker_theme.dart';
import 'step_tracker_logo_icon.dart';

/// 1. Status area & Top Header Row
/// Displays brand logo + StepTracker + Premium pill on the left,
/// and notification bell + profile avatar on the right.
/// Designed for quick-return SliverAppBar integration.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Brand Logo + StepTracker + Premium Badge
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Step Tracker walking figure brand icon
                const StepTrackerLogoIcon(
                  width: 32,
                  height: 32,
                  borderRadius: 9,
                ),
                const SizedBox(width: 8),
                // Title and Premium badge wrapped in Flexible + FittedBox to prevent overflow across viewports
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Step ',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Outfit',
                                  color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                ),
                              ),
                              TextSpan(
                                text: 'Tracker',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Outfit',
                                  color: isDark ? Colors.white : const Color(0xFF0F766E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Premium Pill Badge
                        GestureDetector(
                          onTap: onPremiumTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1B281E) : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? const Color(0xFF334B38) : const Color(0xFFFDE68A),
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 13,
                                  color: isDark ? const Color(0xFFFACC15) : const Color(0xFFD97706),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Premium',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? const Color(0xFFFACC15) : const Color(0xFF92400E),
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
          const SizedBox(width: 8),

          // Right: Notification Bell Button & Profile Avatar Button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Notification Bell Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onNotificationTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF142018) : Colors.white,
                          shape: BoxShape.circle,
                          border: isDark
                              ? Border.all(color: const Color(0xFF1E2C23), width: 1.0)
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                          size: 20,
                        ),
                      ),
                      if (hasUnreadNotification)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 8.5,
                            height: 8.5,
                            decoration: BoxDecoration(
                              color: StepTrackerColors.redDotBadge,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? const Color(0xFF142018) : Colors.white,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Profile Avatar Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onProfileTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF142018) : Colors.white,
                      shape: BoxShape.circle,
                      border: isDark
                          ? Border.all(color: const Color(0xFF1E2C23), width: 1.0)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                      size: 20,
                    ),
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
