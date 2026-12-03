import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/features/activity/presentation/activity_history_screen.dart';
import 'package:stride_ai/features/challenges/presentation/challenges_screen.dart';
import 'package:stride_ai/features/home/presentation/home_screen.dart';
import 'package:stride_ai/features/profile/presentation/profile_screen.dart';
import 'package:stride_ai/features/profile/presentation/screens/bmi_calculator_screen.dart';
import 'package:stride_ai/features/profile/presentation/screens/health_reports_screen.dart';
import 'package:stride_ai/features/profile/presentation/screens/profile_settings_screen.dart';
import 'package:stride_ai/features/profile/presentation/screens/weight_history_screen.dart';
import 'package:stride_ai/models/walk_session.dart';
import 'package:stride_ai/screens/analytics/weekly_analytics_screen.dart';
import 'package:stride_ai/screens/dashboard/notifications_screen.dart';
import 'package:stride_ai/screens/dashboard/walk_tab.dart';
import 'package:stride_ai/screens/history/route_details_screen.dart';
import 'package:stride_ai/theme/app_theme.dart';

Future<void> _verifyFloatingHeaderScrollBehavior(
  WidgetTester tester, {
  required Widget screen,
  required Finder headerFinder,
  bool isDark = false,
}) async {
  tester.view.physicalSize = const Size(360, 580);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: screen,
      ),
    ),
  );

  await tester.pump(const Duration(milliseconds: 900));
  expect(tester.takeException(), isNull);

  // 1. Header is initially visible near the top.
  expect(headerFinder, findsOneWidget);
  final initialTop = tester.getTopLeft(headerFinder).dy;
  expect(initialTop, greaterThanOrEqualTo(0.0));
  expect(initialTop, lessThan(100.0));

  final scrollFinder = find.byType(CustomScrollView).first;

  // 1b. Pulling down while already at top should stay clamped with zero bounce gap.
  await tester.drag(scrollFinder, const Offset(0, 100));
  await tester.pump();
  expect(tester.getTopLeft(headerFinder).dy, closeTo(initialTop, 1.0));

  // 2. Partial scroll up (35px) keeps header flush with content (never leaving an empty gap).
  await tester.drag(scrollFinder, const Offset(0, -35));
  await tester.pump();
  final partialOffset = tester.getTopLeft(headerFinder).dy;
  expect(
    partialOffset,
    greaterThan(initialTop - 40.0),
    reason: 'Header should scroll 1:1 with content instead of jumping off prematurely',
  );

  // 3. Scroll content further up -> header scrolls completely out of view.
  await tester.drag(scrollFinder, const Offset(0, -300));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(tester.takeException(), isNull);

  if (headerFinder.evaluate().isNotEmpty) {
    final scrolledBottom = tester.getBottomLeft(headerFinder).dy;
    expect(
      scrolledBottom,
      lessThanOrEqualTo(1.0),
      reason: 'Header should scroll away when scrolling content up',
    );
  }

  // 4. Scroll slightly down -> header reappears immediately.
  await tester.drag(scrollFinder, const Offset(0, 70));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  expect(tester.takeException(), isNull);

  expect(headerFinder, findsOneWidget);
  final snappedTop = tester.getTopLeft(headerFinder).dy;
  expect(snappedTop, greaterThanOrEqualTo(0.0));
  expect(
    snappedTop,
    lessThan(100.0),
    reason: 'Header should snap back immediately when scrolling down',
  );
}

void main() {
  group('Floating & Snapping Headers on Scrollable Screens', () {
    testWidgets('HomeScreen header scrolls away on swipe up and snaps back on swipe down',
        (tester) async {
      await _verifyFloatingHeaderScrollBehavior(
        tester,
        screen: const HomeScreen(showBottomNav: true),
        headerFinder: find.text('Step'),
      );
    });

    testWidgets('ActivityHistoryScreen header scrolls away and snaps back cleanly',
        (tester) async {
      await _verifyFloatingHeaderScrollBehavior(
        tester,
        screen: const ActivityHistoryScreen(showBottomNav: true),
        headerFinder: find.text('Activity History'),
        isDark: true,
      );
    });

    testWidgets('WalkTab header scrolls away and snaps back cleanly',
        (tester) async {
      await _verifyFloatingHeaderScrollBehavior(
        tester,
        screen: const WalkTab(),
        headerFinder: find.text('Record Workout'),
      );
    });

    testWidgets('ChallengesScreen header scrolls away and snaps back cleanly',
        (tester) async {
      await _verifyFloatingHeaderScrollBehavior(
        tester,
        screen: const ChallengesScreen(showBottomNav: true),
        headerFinder: find.text('Challenges & Rewards'),
        isDark: true,
      );
    });

    testWidgets('ProfileScreen header scrolls away and snaps back cleanly',
        (tester) async {
      await _verifyFloatingHeaderScrollBehavior(
        tester,
        screen: const ProfileScreen(showBottomNav: true),
        headerFinder: find.text('Your Profile'),
      );
    });

    testWidgets('WeeklyAnalyticsScreen header scrolls away and snaps back cleanly',
        (tester) async {
      await _verifyFloatingHeaderScrollBehavior(
        tester,
        screen: const WeeklyAnalyticsScreen(),
        headerFinder: find.text('Week Progress'),
        isDark: true,
      );
    });
  });

  group('Sub-page Headers Render Cleanly in Light and Dark Mode', () {
    final sampleSession = WalkSession(
      id: 'route-1',
      uid: 'u1',
      trackingStatus: TrackingStatus.completed,
      startTime: DateTime(2026, 12, 2, 7, 30),
      steps: 4200,
      distanceKm: 3.1,
      calories: 210,
      durationSeconds: 1800,
      route: const [
        GeoPoint(28.6139, 77.2090),
        GeoPoint(28.6149, 77.2105),
      ],
    );

    for (final isDark in [false, true]) {
      testWidgets('Sub-pages render without overflow (${isDark ? "Dark" : "Light"})',
          (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final theme = isDark ? AppTheme.darkTheme : AppTheme.lightTheme;

        for (final entry in <String, Widget>{
          'Settings': const ProfileSettingsScreen(),
          'Weight History & BMI': const WeightHistoryScreen(),
          'BMI Calculator': const BmiCalculatorScreen(),
          'Weekly Health Reports': const HealthReportsScreen(),
          'Notifications': const NotificationsScreen(),
          'Workout Detail': RouteDetailsScreen(activity: sampleSession),
        }.entries) {
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: theme,
                home: entry.value,
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 600));
          expect(
            tester.takeException(),
            isNull,
            reason: 'No overflow on ${entry.key}',
          );
          expect(find.text(entry.key), findsOneWidget);
        }
      });
    }
  });
}
