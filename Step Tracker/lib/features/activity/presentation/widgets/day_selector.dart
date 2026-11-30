import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/activity_entry.dart';

/// 7-day schedule strip (Mon - Sun).
/// Renders 3 distinct states per day:
/// - Completed (soft green fill + green check)
/// - Selected (strong brand fill + inverted check)
/// - Upcoming (outlined card + empty circle)
class DaySelector extends StatelessWidget {
  final List<DayScheduleEntry> days;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDaySelected;

  const DaySelector({
    super.key,
    required this.days,
    required this.selectedDate,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: days.map((day) {
          final isSelected = selectedDate != null &&
              selectedDate!.year == day.date.year &&
              selectedDate!.month == day.date.month &&
              selectedDate!.day == day.date.day;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _buildDayChip(
                context: context,
                day: day,
                isSelected: isSelected,
                colors: colors,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDayChip({
    required BuildContext context,
    required DayScheduleEntry day,
    required bool isSelected,
    required AppColorsExtension colors,
  }) {
    // Determine colors based on state
    Color chipBg;
    Color? borderColor;
    Color weekdayColor;
    Color dayNumberColor;
    Widget bottomIcon;

    if (isSelected) {
      // Selected State (Thu 26)
      chipBg = colors.dayChipSelectedBg;
      borderColor = null;
      weekdayColor = colors.dayChipSelectedText.withValues(alpha: 0.85);
      dayNumberColor = colors.dayChipSelectedText;
      bottomIcon = Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: colors.dayChipSelectedText,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            Icons.check_rounded,
            size: 11,
            color: colors.dayChipSelectedBg,
          ),
        ),
      );
    } else if (day.isCompleted) {
      // Completed State (Mon 23, Tue 24, Wed 25)
      chipBg = colors.dayChipCompletedBg;
      borderColor = null;
      weekdayColor = colors.textSecondary;
      dayNumberColor = colors.dayChipCompletedText;
      bottomIcon = Icon(
        Icons.check_circle_rounded,
        size: 15,
        color: colors.dayChipCompletedCheck,
      );
    } else {
      // Upcoming State (Fri 27, Sat 28, Sun 29)
      chipBg = colors.dayChipUpcomingBg;
      borderColor = colors.dayChipUpcomingBorder;
      weekdayColor = colors.textMuted;
      dayNumberColor = colors.dayChipUpcomingText;
      bottomIcon = Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: colors.dayChipUpcomingCircle,
            width: 1.5,
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onDaySelected(day.date),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: chipBg,
          borderRadius: BorderRadius.circular(16),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1.0)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.dayChipSelectedBg.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                day.weekday,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: weekdayColor,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${day.dayNumber}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: dayNumberColor,
                  fontFamily: 'Outfit',
                ),
              ),
              const SizedBox(height: 6),
              bottomIcon,
            ],
          ),
        ),
      ),
    );
  }
}
