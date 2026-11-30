import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Segmented period selector pill container (Day | Week | Month | Year).
/// Animates the active tab selection with AnimatedContainer.
class PeriodSelector extends StatelessWidget {
  final String selectedPeriod;
  final ValueChanged<String> onPeriodSelected;

  static const List<String> periods = ['Day', 'Week', 'Month', 'Year'];

  const PeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.periodSelectorBg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
        ),
        child: Row(
          children: periods.map((period) {
            final isSelected = period == selectedPeriod;

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onPeriodSelected(period),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeInOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? colors.periodSelectedBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors.periodSelectedBg.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      period,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected
                            ? colors.periodSelectedText
                            : colors.periodUnselectedText,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
