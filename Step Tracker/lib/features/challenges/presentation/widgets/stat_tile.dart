import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Single stat tile inside the XP & Coins card bottom row.
/// Features a tinted circle with an accent icon on top, bold value, and label below.
class StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color tintBgColor;
  final String value;
  final String label;

  const StatTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.tintBgColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: colors.statTileBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tinted circular icon container
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: tintBgColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 16,
                color: iconColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Value (e.g. "0 Days" or "0")
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
                fontFamily: 'Outfit',
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          // Label (e.g. "Streak", "Badges")
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
                fontFamily: 'Inter',
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
