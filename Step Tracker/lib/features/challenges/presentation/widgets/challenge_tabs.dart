import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Segmented tab pill selector for:
/// - Live Challenges
/// - Achievements
/// - Recent Rewards
class ChallengeTabs extends StatelessWidget {
  final String selectedTab;
  final ValueChanged<String> onTabSelected;

  static const List<String> tabs = [
    'Live Challenges',
    'Achievements',
    'Recent Rewards',
  ];

  const ChallengeTabs({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = tab == selectedTab;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTabSelected(tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.selectedChallengesTabBg
                        : colors.unselectedChallengesTabBg,
                    borderRadius: BorderRadius.circular(24),
                    border: isSelected
                        ? null
                        : Border.all(
                            color: colors.cardBorder,
                            width: colors.cardBorderWidth,
                          ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors.selectedChallengesTabBg
                                  .withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tab,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? colors.selectedChallengesTabText
                              : colors.unselectedChallengesTabText,
                          fontFamily: 'Inter',
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
