import 'package:flutter/material.dart';
import '../../core/theme/app_colors_extension.dart';

/// Floating Bottom Navigation Bar with Center Protruding Walk Button
/// and theme-driven active pill highlights.
class HomeBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const HomeBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Navigation Bar Surface
        Container(
          height: 72,
          decoration: BoxDecoration(
            color: colors.bottomNavBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(
                color: colors.bottomNavBorder,
                width: 1.0,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                0,
                selectedIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                'Home',
                colors,
              ),
              _buildNavItem(
                context,
                1,
                Icons.bar_chart_rounded,
                'Activity',
                colors,
              ),

              // Center space placeholder for protruding Walk FAB
              const SizedBox(width: 58),

              _buildNavItem(
                context,
                3,
                selectedIndex == 3
                    ? Icons.emoji_events_rounded
                    : Icons.emoji_events_outlined,
                'Challenges',
                colors,
              ),
              _buildNavItem(
                context,
                4,
                selectedIndex == 4
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
                'Profile',
                colors,
              ),
            ],
          ),
        ),

        // Floating Protruding Center Walk Button
        Positioned(
          top: -24,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTabSelected(2),
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF22C55E),
                    Color(0xFF16A34A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: (isDark ? const Color(0xFF4ADE80) : const Color(0xFF86EFAC))
                      .withValues(alpha: 0.7),
                  width: 3.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.directions_walk_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
    AppColorsExtension colors,
  ) {
    final isSelected = selectedIndex == index;
    final activeColor = colors.bottomNavActiveItemColor;
    final inactiveColor = colors.bottomNavInactiveItemColor;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTabSelected(index),
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 10 : 6,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: isSelected ? colors.bottomNavActivePillBg : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: isSelected ? activeColor : inactiveColor,
                    size: 20,
                  ),
                  const SizedBox(height: 1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? activeColor : inactiveColor,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(height: 2),
                    Container(
                      width: 14,
                      height: 2,
                      decoration: BoxDecoration(
                        color: activeColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
