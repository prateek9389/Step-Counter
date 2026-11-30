import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_ai/theme/app_theme.dart';
import 'package:stride_ai/features/activity/presentation/activity_history_screen.dart';

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen (extra small)
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone 14 / 15 Pro Max
  ];

  group('ActivityHistoryScreen UI & Multi-Viewport Tests', () {
    for (final size in viewports) {
      testWidgets('Renders cleanly without overflow in Light mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              themeMode: ThemeMode.light,
              home: const ActivityHistoryScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Core elements verification
        expect(find.text('Activity History'), findsOneWidget);
        expect(find.text('Your walking journey & progress'), findsOneWidget);
        expect(find.text('This Week'), findsOneWidget);
        expect(find.text('36,420'), findsOneWidget);
        expect(find.text('steps'), findsWidgets);
        expect(find.text('72% of 50,000 steps'), findsOneWidget);
        expect(find.text('28.4 km'), findsOneWidget);
        expect(find.text('1,860 kcal'), findsOneWidget);
        expect(find.text('5 h 42 min'), findsOneWidget);

        // Weekdays chips
        expect(find.text('Mon'), findsOneWidget);
        expect(find.text('Thu'), findsWidgets); // chip + card date badge
        expect(find.text('Sun'), findsOneWidget);

        // Daily Activity
        expect(find.text('Daily Activity'), findsOneWidget);
        expect(find.text('Newest First'), findsOneWidget);
        expect(find.text('Afternoon Walk'), findsOneWidget);

        // Floating bottom nav
        expect(find.text('Activity'), findsWidgets);
      });

      testWidgets('Renders cleanly without overflow in Dark mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const ActivityHistoryScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Core elements verification
        expect(find.text('Activity History'), findsOneWidget);
        expect(find.text('This Week'), findsOneWidget);
        expect(find.text('36,420'), findsOneWidget);
        expect(find.text('Daily Activity'), findsOneWidget);
        expect(find.text('Afternoon Walk'), findsOneWidget);
      });
    }
  });

  group('ActivityHistoryScreen User Interactions', () {
    testWidgets('Period selector switches tabs smoothly', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Month'
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tap 'Day'
      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Day selector chip selection and week navigator tap', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap previous week button
      final prevBtn = find.byTooltip('Previous week');
      expect(prevBtn, findsOneWidget);
      await tester.tap(prevBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tap next week button
      final nextBtn = find.byTooltip('Next week');
      expect(nextBtn, findsOneWidget);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Sort dropdown menu opens and selects option', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap sort dropdown
      await tester.tap(find.text('Newest First'));
      await tester.pumpAndSettle();

      expect(find.text('Oldest First'), findsOneWidget);
      expect(find.text('Most Steps'), findsOneWidget);

      await tester.tap(find.text('Most Steps'));
      await tester.pumpAndSettle();

      expect(find.text('Most Steps'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tapping activity card opens details bottom modal', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Afternoon Walk'));
      await tester.pumpAndSettle();

      // Details modal appeared
      expect(find.text('Afternoon Walk'), findsWidgets);
      expect(find.text('Walking'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
