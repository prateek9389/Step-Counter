import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/presentation/home_screen.dart';

/// Pixel-faithful Standalone Step Tracker Home Screen.
/// Powered by ThemeExtension tokens and clean Riverpod state management.
class StepTrackerHomeScreen extends StatelessWidget {
  final bool showBottomNav;

  const StepTrackerHomeScreen({
    super.key,
    this.showBottomNav = true,
  });

  @override
  Widget build(BuildContext context) {
    final screen = HomeScreen(
      showBottomNav: showBottomNav,
    );

    // Auto-wrap with ProviderScope if not already inside one (e.g. In raw widget tests)
    try {
      ProviderScope.containerOf(context, listen: false);
      return screen;
    } catch (_) {
      return ProviderScope(child: screen);
    }
  }
}
