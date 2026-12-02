import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/screens/home/step_tracker_home_screen.dart';
import 'package:stride_ai/screens/dashboard/home_tab.dart';
import 'package:stride_ai/theme/app_theme.dart';

void main() {
  final testSizes = [
    const Size(360, 800),
    const Size(375, 667),
    const Size(390, 844),
    const Size(412, 890),
    const Size(430, 932),
  ];

  testWidgets(
      'StepTrackerHomeScreen renders without overflow across light and dark modes',
      (tester) async {
    for (final isDark in [false, true]) {
      for (final size in testSizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: StepTrackerHomeScreen(key: UniqueKey()),
            ),
          ),
        );

        // Advance past entrance animations without hanging on map pulse ticker
        await tester.pump(const Duration(milliseconds: 1100));

        // Verify top elements render
        expect(find.text("Today's Steps"), findsOneWidget);
        expect(find.text("Prateek Kumar 👋"), findsOneWidget);
        expect(find.text("Premium"), findsNothing);

        // Scroll to reveal lower sections
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -600),
        );
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text("Weekly Progress"), findsOneWidget);
        expect(find.textContaining("Keep the Streak!"), findsOneWidget);

        // Verify no overflow errors were thrown
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
      'HomeTab renders cleanly without overflow under ProviderScope in light and dark modes',
      (tester) async {
    for (final isDark in [false, true]) {
      for (final size in testSizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: HomeTab(key: UniqueKey()),
            ),
          ),
        );

        // Advance past entrance animations without hanging on map pulse ticker
        await tester.pump(const Duration(milliseconds: 1100));

        expect(find.text("Today's Steps"), findsOneWidget);
        expect(find.text("Prateek Kumar 👋"), findsOneWidget);
        expect(find.text("Premium"), findsNothing);

        // Scroll to reveal lower sections
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -600),
        );
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text("Weekly Progress"), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });
}
