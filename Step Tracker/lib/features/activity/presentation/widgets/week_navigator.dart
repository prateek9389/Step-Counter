import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Period range navigator row with left & right circular chevron buttons
/// and centered date range text.
class WeekNavigator extends StatelessWidget {
  final String dateRangeText;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String previousTooltip;
  final String nextTooltip;

  const WeekNavigator({
    super.key,
    required this.dateRangeText,
    required this.onPrevious,
    required this.onNext,
    this.previousTooltip = 'Previous week',
    this.nextTooltip = 'Next week',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left chevron button
          _buildNavChevron(
            icon: Icons.chevron_left_rounded,
            onTap: onPrevious,
            colors: colors,
            tooltip: previousTooltip,
          ),

          // Center Date Range
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                dateRangeText,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),

          // Right chevron button
          _buildNavChevron(
            icon: Icons.chevron_right_rounded,
            onTap: onNext,
            colors: colors,
            tooltip: nextTooltip,
          ),
        ],
      ),
    );
  }

  Widget _buildNavChevron({
    required IconData icon,
    required VoidCallback onTap,
    required AppColorsExtension colors,
    required String tooltip,
  }) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.softGreenFill,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                size: 22,
                color: colors.circleButtonIcon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
