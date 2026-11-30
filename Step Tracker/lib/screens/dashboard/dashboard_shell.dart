import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/dashboard_provider.dart';
import '../../features/home/presentation/home_screen.dart';
import 'home_tab.dart';
import 'walk_tab.dart';
import '../../features/activity/presentation/activity_history_screen.dart';
import '../../features/challenges/presentation/challenges_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

class DashboardShell extends ConsumerStatefulWidget {
  const DashboardShell({super.key});

  @override
  ConsumerState<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends ConsumerState<DashboardShell> {
  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      HomeScreen(
        showBottomNav: false,
        onTabSelected: _onItemTapped,
      ),
      ActivityHistoryScreen(
        showBottomNav: false,
        onTabSelected: _onItemTapped,
        onBackToHome: () => _onItemTapped(0),
      ),
      const WalkTab(),
      ChallengesScreen(
        showBottomNav: false,
        onTabSelected: _onItemTapped,
      ),
      ProfileScreen(
        showBottomNav: false,
        onTabSelected: _onItemTapped,
      ),
    ];
  }

  void _onItemTapped(int index) {
    ref.read(dashboardTabIndexProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(dashboardTabIndexProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Navigation Bar matching mockup
          Container(
            height: 68,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0D1611) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: isDark
                  ? const Border(top: BorderSide(color: Color(0xFF1C2C23), width: 1.0))
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(selectedIndex, 0, Icons.home_rounded, 'Home'),
                _buildNavItem(selectedIndex, 1, Icons.bar_chart_rounded, 'Activity'),
                
                // Space placeholder for the floating action button
                const SizedBox(width: 58),

                _buildNavItem(selectedIndex, 3, Icons.emoji_events_outlined, 'Challenges'),
                _buildNavItem(selectedIndex, 4, Icons.person_outline_rounded, 'Profile'),
              ],
            ),
          ),

          // Floating Middle Walk Button
          Positioned(
            top: -24,
            child: GestureDetector(
              onTap: () => _onItemTapped(2),
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isDark
                      ? const LinearGradient(
                          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF00C9A7), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF4ADE80).withValues(alpha: 0.7)
                        : const Color(0xFF86EFAC).withValues(alpha: 0.6),
                    width: 3.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? const Color(0xFF22C55E) : const Color(0xFF00C9A7))
                          .withValues(alpha: 0.4),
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
      ),
    );
  }

  Widget _buildNavItem(int selectedIndex, int index, IconData icon, String label) {
    final isSelected = selectedIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? const Color(0xFF84CC16) : const Color(0xFF00C9A7);
    final inactiveColor = isDark ? const Color(0xFF5A6E63) : const Color(0xFF64748B);

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? activeColor : inactiveColor,
                size: 23,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 18 : 0,
                height: 2.5,
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
