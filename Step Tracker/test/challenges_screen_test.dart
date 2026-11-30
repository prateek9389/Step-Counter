import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_ai/theme/app_theme.dart';
import 'package:stride_ai/features/challenges/presentation/challenges_screen.dart';
import 'package:stride_ai/features/challenges/presentation/controllers/challenges_controller.dart';

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen (extra small)
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone 14 / 15 Pro Max
  ];

  group('ChallengesScreen Multi-Viewport & Layout Tests', () {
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
              home: const ChallengesScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Header verification
        expect(find.text('Challenges & Rewards'), findsOneWidget);
        expect(
          find.text('Complete challenges, earn rewards\nand unlock badges'),
          findsOneWidget,
        );

        // XP & Coins Card verification
        expect(find.text('Lvl'), findsOneWidget);
        expect(find.text('TOTAL XP'), findsOneWidget);
        expect(find.text('0 / 100 XP'), findsOneWidget);
        expect(find.text('TOTAL COINS'), findsOneWidget);
        expect(find.text('0'), findsWidgets); // coins and stats
        expect(find.text('0 Days'), findsOneWidget);
        expect(find.text('Streak'), findsOneWidget);
        expect(find.text('Badges'), findsOneWidget);
        expect(find.text('Challenges'), findsWidgets); // stat tile + bottom nav
        expect(find.text('Rewards'), findsOneWidget);

        // Tab pills
        expect(find.text('Live Challenges'), findsOneWidget);
        expect(find.text('Achievements'), findsOneWidget);
        expect(find.text('Recent Rewards'), findsOneWidget);

        // Daily Challenge card
        expect(find.text('Daily Challenge'), findsOneWidget);
        expect(find.text('Walk 5,000 steps today'), findsOneWidget);
        expect(find.text('0 / 5,000'), findsOneWidget);
        expect(find.text('+50'), findsOneWidget);

        // Scroll to reveal lower challenge items on compact viewports
        if (size.height <= 600) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -450),
          );
          await tester.pumpAndSettle();
        }

        // Challenge List Section
        expect(find.text('Challenge List'), findsOneWidget);
        expect(find.text('View All'), findsOneWidget);
        expect(find.text('Weekly Walker'), findsOneWidget);
        expect(find.text('Walk 35,000 steps in 7 days'), findsOneWidget);
        expect(find.text('0 / 35,000'), findsOneWidget);
        expect(find.text('+300'), findsOneWidget);
        expect(find.text('Consistency Pro'), findsOneWidget);
        expect(find.text('Maintain a 7-day walking streak'), findsOneWidget);
        expect(find.text('0 / 7 days'), findsOneWidget);
        expect(find.text('+200'), findsOneWidget);

        // Bottom nav
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Activity'), findsOneWidget);
      });

      testWidgets(
          'Renders cleanly without overflow in Dark mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const ChallengesScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Header verification
        expect(find.text('Challenges & Rewards'), findsOneWidget);
        expect(
          find.text('Complete challenges, earn rewards\nand unlock badges'),
          findsOneWidget,
        );

        // XP & Coins Card verification
        expect(find.text('Lvl'), findsOneWidget);
        expect(find.text('TOTAL XP'), findsOneWidget);
        expect(find.text('0 / 100 XP'), findsOneWidget);
        expect(find.text('TOTAL COINS'), findsOneWidget);

        // Daily Challenge card
        expect(find.text('Daily Challenge'), findsOneWidget);
        expect(find.text('Walk 5,000 steps today'), findsOneWidget);
        expect(find.text('0 / 5,000'), findsOneWidget);
        expect(find.text('+50'), findsOneWidget);

        // Scroll to reveal lower challenge items on compact viewports
        if (size.height <= 600) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -450),
          );
          await tester.pumpAndSettle();
        }

        // Challenge List Section
        expect(find.text('Challenge List'), findsOneWidget);
        expect(find.text('Weekly Walker'), findsOneWidget);
        expect(find.text('Consistency Pro'), findsOneWidget);
      });
    }
  });

  group('ChallengesScreen Interactivity & State Tests', () {
    testWidgets('Switches tabs between Live Challenges, Achievements, and Recent Rewards',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ChallengesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially on Live Challenges
      expect(find.text('Daily Challenge'), findsOneWidget);
      expect(find.text('Weekly Walker'), findsOneWidget);

      // Switch to Achievements tab
      await tester.tap(find.text('Achievements'));
      await tester.pumpAndSettle();

      expect(find.text('First Step'), findsOneWidget);
      expect(find.text('10K Champion'), findsOneWidget);
      expect(find.text('Daily Challenge'), findsNothing);

      // Switch to Recent Rewards tab
      await tester.tap(find.text('Recent Rewards'));
      await tester.pumpAndSettle();

      expect(find.text('No rewards yet'), findsOneWidget);
      expect(
        find.text('Complete a challenge to earn one!'),
        findsOneWidget,
      );

      // Switch back to Live Challenges
      await tester.tap(find.text('Explore Live Challenges'));
      await tester.pumpAndSettle();

      expect(find.text('Daily Challenge'), findsOneWidget);
    });

    testWidgets('Completing Daily Challenge updates coins, XP, and shows celebration dialog',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, child) {
              capturedRef = ref;
              return MaterialApp(
                theme: AppTheme.lightTheme,
                themeMode: ThemeMode.light,
                home: const ChallengesScreen(),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Trigger 5,000 steps synchronization to complete daily challenge
      capturedRef
          .read(challengesControllerProvider.notifier)
          .syncTodaySteps(5000);

      await tester.pumpAndSettle();

      // Celebration dialog should appear
      expect(find.text('Challenge Completed!'), findsOneWidget);
      expect(find.text('+50 Coins'), findsOneWidget);
      expect(find.text('+35 XP'), findsOneWidget);
      expect(find.text('Awesome!'), findsOneWidget);

      // Dismiss dialog
      await tester.tap(find.text('Awesome!'));
      await tester.pumpAndSettle();

      expect(find.text('Challenge Completed!'), findsNothing);

      // Coins should now be updated to 50
      expect(find.text('50'), findsOneWidget);
      // XP should be 35 / 100 XP
      expect(find.text('35 / 100 XP'), findsOneWidget);
    });

    testWidgets('Tapping Challenge List card opens bottom sheet with details',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ChallengesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap on Weekly Walker card
      await tester.tap(find.text('Weekly Walker'));
      await tester.pumpAndSettle();

      // Bottom sheet details should be visible
      expect(find.text('Walk 35,000 steps in 7 days'), findsWidgets);
      expect(find.text('Complete Challenge (Test Action)'), findsOneWidget);

      // Complete challenge from bottom sheet
      await tester.tap(find.text('Complete Challenge (Test Action)'));
      await tester.pumpAndSettle();

      // Celebration dialog triggers
      expect(find.text('Challenge Completed!'), findsOneWidget);
      expect(find.text('+300 Coins'), findsOneWidget);
      expect(find.text('+100 XP'), findsOneWidget);

      await tester.tap(find.text('Awesome!'));
      await tester.pumpAndSettle();

      // Coins should now be 300
      expect(find.text('300'), findsOneWidget);
    });
  });
}
