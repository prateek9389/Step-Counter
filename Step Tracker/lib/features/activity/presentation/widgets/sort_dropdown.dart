import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Section header for Activity list with a popup sort dropdown.
class SortDropdownHeader extends StatelessWidget {
  final String title;
  final String selectedSort;
  final ValueChanged<String> onSortChanged;

  static const List<String> sortOptions = [
    'Newest First',
    'Oldest First',
    'Most Steps',
  ];

  const SortDropdownHeader({
    super.key,
    this.title = 'Daily Activity',
    required this.selectedSort,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Section Title
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Sort Popup Menu Button
          PopupMenuButton<String>(
            initialValue: selectedSort,
            onSelected: onSortChanged,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: colors.cardBorder,
                width: colors.cardBorderWidth,
              ),
            ),
            color: colors.cardBackground,
            itemBuilder: (BuildContext context) {
              return sortOptions.map((String option) {
                final isCurrent = option == selectedSort;
                return PopupMenuItem<String>(
                  value: option,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        option,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                          color: isCurrent ? colors.sortActionColor : colors.textPrimary,
                          fontFamily: 'Inter',
                        ),
                      ),
                      if (isCurrent)
                        Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: colors.sortActionColor,
                        ),
                    ],
                  ),
                );
              }).toList();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedSort,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.sortActionColor,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: colors.sortActionColor,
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
