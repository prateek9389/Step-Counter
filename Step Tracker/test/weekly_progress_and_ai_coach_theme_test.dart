import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/screens/ai_coach/ai_coach_screen.dart';
import 'package:stride_ai/screens/analytics/weekly_analytics_screen.dart';
import 'package:stride_ai/theme/app_theme.dart';

void _expectNoException(WidgetTester tester) {
  final err = tester.takeException();
  if (err != null) {
    fail(err.toString());
  }
}

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen
    Size(360, 800), // Standard Android
    Size(412, 915), // Pixel 7 / 8
  ];

  group('WeeklyAnalyticsScreen (Weekly Progress) Theme & Layout Tests', () {
    for (final size in viewports) {
      testWidgets(
        'Renders cleanly with green/lime theme in Light mode at ${size.width}x${size.height}',
        (WidgetTester tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                themeMode: ThemeMode.light,
                home: const WeeklyAnalyticsScreen(),
              ),
            ),
          );

          await tester.pumpAndSettle();

          _expectNoException(tester);
          expect(find.text('Week Progress'), findsOneWidget);
          expect(find.text('Day'), findsOneWidget);
          expect(find.text('Week'), findsOneWidget);
          expect(find.text('Month'), findsOneWidget);
          expect(find.text('Year'), findsOneWidget);
          expect(find.text('Total Steps'), findsOneWidget);
          expect(find.text('Steps Overview'), findsOneWidget);

          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.backgroundColor, AppColorsExtension.light.background);

          // Scroll down to check lower sections for overflows
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -600),
          );
          await tester.pumpAndSettle();
          _expectNoException(tester);
          expect(find.text('AI Coach'), findsOneWidget);
          expect(find.text('Weekly Challenges'), findsOneWidget);
          expect(find.text('Rewards Earned'), findsOneWidget);
        },
      );

      testWidgets(
        'Renders cleanly with dark forest/lime theme in Dark mode at ${size.width}x${size.height}',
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
                home: const WeeklyAnalyticsScreen(),
              ),
            ),
          );

          await tester.pumpAndSettle();

          _expectNoException(tester);
          expect(find.text('Week Progress'), findsOneWidget);

          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.backgroundColor, AppColorsExtension.dark.background);

          // Switch period tab to Month and verify title updates
          await tester.tap(find.text('Month'));
          await tester.pumpAndSettle();
          _expectNoException(tester);
          expect(find.text('Month Progress'), findsOneWidget);
        },
      );
    }
  });

  group('AiCoachScreen Theme & Layout Tests', () {
    for (final size in viewports) {
      testWidgets(
        'Renders cleanly with Light theme tokens at ${size.width}x${size.height}',
        (WidgetTester tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                themeMode: ThemeMode.light,
                home: const AiCoachScreen(),
              ),
            ),
          );

          await tester.pumpAndSettle();

          _expectNoException(tester);
          expect(find.text('Step Tracker Coach'), findsOneWidget);
          expect(find.text('Online'), findsOneWidget);
          expect(find.text('Ask your AI coach...'), findsOneWidget);

          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.backgroundColor, AppColorsExtension.light.background);
        },
      );

      testWidgets(
        'Renders cleanly with Dark theme tokens at ${size.width}x${size.height}',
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
                home: const AiCoachScreen(),
              ),
            ),
          );

          await tester.pumpAndSettle();

          _expectNoException(tester);
          expect(find.text('Step Tracker Coach'), findsOneWidget);
          expect(find.text('Online'), findsOneWidget);

          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.backgroundColor, AppColorsExtension.dark.background);
        },
      );
    }
  });
}
