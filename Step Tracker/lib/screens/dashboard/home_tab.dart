import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../providers/dashboard_provider.dart';

/// Pixel-faithful Home Tab wrapper forwarding to the theme-driven HomeScreen.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    Widget child = Consumer(
      builder: (context, ref, _) {
        return HomeScreen(
          showBottomNav: false,
          onTabSelected: (index) {
            ref.read(dashboardTabIndexProvider.notifier).state = index;
          },
        );
      },
    );

    try {
      ProviderScope.containerOf(context, listen: false);
      return child;
    } catch (_) {
      return ProviderScope(child: child);
    }
  }
}
