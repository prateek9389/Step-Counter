import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/activity/presentation/activity_history_screen.dart';
import '../../features/challenges/presentation/challenges_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/home/home_bottom_nav.dart';
import 'walk_tab.dart';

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

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: HomeBottomNav(
        selectedIndex: selectedIndex,
        onTabSelected: _onItemTapped,
      ),
    );
  }
}
