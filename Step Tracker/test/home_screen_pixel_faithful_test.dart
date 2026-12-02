import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_ai/theme/app_theme.dart';
import 'package:stride_ai/features/home/presentation/home_screen.dart';

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone Pro Max
  ];

  group('HomeScreen Multi-Viewport Layout Tests (Light Mode)', () {
    for (final size in viewports) {
      testWidgets(
        'Renders cleanly without overflow in Light mode at ${size.width}x${size.height}',
        (WidgetTester tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                themeMode: ThemeMode.light,
                home: const HomeScreen(showBottomNav: true),
              ),
            ),
          );

          await tester.pump(const Duration(milliseconds: 1100));

          expect(tester.takeException(), isNull);

          // Header verification
          expect(find.text('Step'), findsOneWidget);
          expect(find.text('Tracker'), findsOneWidget);
          expect(find.text('Premium'), findsNothing);

          // Greeting verification
          expect(find.text('Prateek Kumar 👋'), findsOneWidget);
          expect(find.text('Stay active, stay healthy!'), findsOneWidget);

          // Steps Card verification
          expect(find.text("Today's Steps"), findsOneWidget);
          expect(find.text('6,842'), findsOneWidget);
          expect(find.text('68%'), findsOneWidget);
          expect(find.text('3,158 steps to reach your goal'), findsOneWidget);

          // KPI Stats
          expect(find.text('Calories'), findsOneWidget);
          expect(find.text('312'), findsOneWidget);
          expect(find.text('Distance'), findsOneWidget);
          expect(find.text('Active Time'), findsOneWidget);

          // Today's Activity
          expect(find.text("Today's Activity"), findsOneWidget);
          expect(find.text('Walking • 4.8 km'), findsOneWidget);

          // Bottom Navigation
          expect(find.text('Home'), findsOneWidget);
          expect(find.text('Activity'), findsOneWidget);
          expect(find.text('Challenges'), findsOneWidget);
          expect(find.text('Profile'), findsOneWidget);

          // Scroll down to verify remaining sections
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -600),
          );
          await tester.pump(const Duration(milliseconds: 400));

          expect(tester.takeException(), isNull);

          // Weekly Progress
          expect(find.text('Weekly Progress'), findsOneWidget);
          expect(find.text('View More'), findsOneWidget);
          expect(find.text('10,000 steps'), findsOneWidget);
          expect(find.text('12,346 steps'), findsOneWidget);

          // AI Coach & Next Challenge
          expect(find.text('AI Coach'), findsOneWidget);
          expect(find.text('Next Challenge'), findsOneWidget);
          expect(find.text('57%'), findsOneWidget);

          // Streak Banner
          expect(find.text('Keep the Streak! 🔥'), findsOneWidget);
          expect(find.text('5 Day Streak'), findsOneWidget);
        },
      );
    }
  });

  group('HomeScreen Multi-Viewport Layout Tests (Dark Mode)', () {
    for (final size in viewports) {
      testWidgets(
        'Renders cleanly without overflow in Dark mode at ${size.width}x${size.height}',
        (WidgetTester tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: ThemeMode.dark,
                home: const HomeScreen(showBottomNav: true),
              ),
            ),
          );

          await tester.pump(const Duration(milliseconds: 1100));

          expect(tester.takeException(), isNull);

          // Header
          expect(find.text('Step'), findsOneWidget);
          expect(find.text('Tracker'), findsOneWidget);
          expect(find.text('Premium'), findsNothing);

          // Greeting
          expect(find.text('Prateek Kumar 👋'), findsOneWidget);

          // Steps Card
          expect(find.text("Today's Steps"), findsOneWidget);
          expect(find.text('6,842'), findsOneWidget);
          expect(find.text('68%'), findsOneWidget);

          // KPI Stats
          expect(find.text('Calories'), findsOneWidget);
          expect(find.text('312'), findsOneWidget);
          expect(find.text('Distance'), findsOneWidget);
          expect(find.text('Active Time'), findsOneWidget);

          // Scroll down to verify remaining sections
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -600),
          );
          await tester.pump(const Duration(milliseconds: 400));

          expect(tester.takeException(), isNull);

          // Weekly Progress
          expect(find.text('Weekly Progress'), findsOneWidget);
          expect(find.text('10,000 steps'), findsOneWidget);

          // AI Coach & Challenge
          expect(find.text('AI Coach'), findsOneWidget);
          expect(find.text('Next Challenge'), findsOneWidget);
          expect(find.text('57%'), findsOneWidget);

          // Streak Banner
          expect(find.text('Keep the Streak! 🔥'), findsOneWidget);
          expect(find.text('5 Day Streak'), findsOneWidget);
        },
      );
    }
  });

  group('HomeScreen Interactivity & Navigation Callbacks', () {
    testWidgets('Triggers tab selection callbacks when tapping cards',
        (WidgetTester tester) async {
      int? tappedTab;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: HomeScreen(
              showBottomNav: true,
              onTabSelected: (index) {
                tappedTab = index;
              },
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 1100));

      // Tap Today's Activity card -> switches to Activity tab (index 1)
      await tester.ensureVisible(find.text("Today's Activity"));
      await tester.tap(find.text("Today's Activity"));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tappedTab, equals(1));

      // Scroll down to reveal Weekly Progress, Next Challenge & Streak
      final scrollableFinder = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('View More'),
        200,
        scrollable: scrollableFinder,
      );
      // Scroll past the floating bottom nav overlay so View More is unhindered
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 300));

      // Tap View More on Weekly Progress -> pushes WeeklyAnalyticsScreen
      await tester.tap(find.text('View More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Week Progress'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Tap Next Challenge card -> switches to Challenges tab (index 3)
      await tester.scrollUntilVisible(
        find.text('Next Challenge'),
        200,
        scrollable: scrollableFinder,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -160));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Next Challenge'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tappedTab, equals(3));

      // Tap Streak banner -> switches to Challenges tab (index 3)
      await tester.scrollUntilVisible(
        find.text('5 Day Streak'),
        200,
        scrollable: scrollableFinder,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -160));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('5 Day Streak'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tappedTab, equals(3));

      // Tap Profile bottom nav item -> switches to Profile tab (index 4)
      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tappedTab, equals(4));
    });
  });
}
