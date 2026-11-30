import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Top header bar for Your Profile screen.
/// Displays large bold title and circular settings button.
class ProfileHeader extends StatelessWidget {
  final VoidCallback onSettingsTap;

  const ProfileHeader({
    super.key,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Your Profile',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                  letterSpacing: -0.3,
                ),
                maxLines: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Circular Settings Button
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSettingsTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.profileSettingsBtnBg,
                shape: BoxShape.circle,
                boxShadow: isDark
                    ? [
                        BoxShadow(
                          color: colors.limeAccent.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  Icons.settings_rounded,
                  size: 22,
                  color: colors.profileSettingsBtnIcon,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
