import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';

/// Top header for Activity History screen.
/// Clean, balanced row with circular back button, title, subtitle, and search/filter actions.
class ActivityHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSearch;
  final VoidCallback? onFilter;

  const ActivityHeader({
    super.key,
    this.onBack,
    this.onSearch,
    this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          HeaderCircleButton(
            icon: Icons.arrow_back_rounded,
            onTap: onBack ?? () => Navigator.maybePop(context),
            tooltip: 'Back',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Activity History',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                      letterSpacing: -0.3,
                    ),
                    maxLines: 1,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Your walking journey & progress',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                      fontFamily: 'Inter',
                    ),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          HeaderCircleButton(
            icon: Icons.search_rounded,
            onTap: onSearch ?? () {},
            backgroundColor: colors.homeHeaderBtnBg,
            iconColor: colors.homeHeaderBtnIcon,
            borderColor: colors.homeHeaderBtnBorder,
            tooltip: 'Search',
          ),
          const SizedBox(width: 8),
          HeaderCircleButton(
            icon: Icons.tune_rounded,
            onTap: onFilter ?? () {},
            backgroundColor: colors.homeHeaderBtnBg,
            iconColor: colors.homeHeaderBtnIcon,
            borderColor: colors.homeHeaderBtnBorder,
            tooltip: 'Filter',
          ),
        ],
      ),
    );
  }
}
