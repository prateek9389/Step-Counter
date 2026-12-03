import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/features/home/presentation/home_screen.dart';
import 'package:stride_ai/features/home/presentation/widgets/ai_coach_card.dart';
import 'package:stride_ai/features/home/presentation/widgets/next_challenge_card.dart';
import 'package:stride_ai/features/profile/data/profile_local_repository.dart';
import 'package:stride_ai/features/profile/domain/models/profile_models.dart';
import 'package:stride_ai/features/profile/presentation/controllers/profile_controller.dart';
import 'package:stride_ai/providers/step_provider.dart' as sp;
import 'package:stride_ai/theme/app_theme.dart';

class _TestProfileRepo extends ProfileLocalRepository {
  final UserProfileData _profile;
  _TestProfileRepo(this._profile) : super();
  @override
  UserProfileData getProfile() => _profile;
}

class _FakeStepNotifier extends sp.StepNotifier {
  _FakeStepNotifier(sp.StepState initial) : super() {
    state = initial;
  }
}

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone Pro Max
  ];

  List<Override> populatedOverrides() => [
        profileLocalRepositoryProvider.overrideWithValue(
          _TestProfileRepo(
            const UserProfileData(
              name: 'Prateek Kumar',
              email: 'prateek@example.com',
              dailyStepGoal: 10000,
            ),
          ),
        ),
        sp.stepProvider.overrideWith(
          (ref) => _FakeStepNotifier(
            sp.StepState(
              todaySteps: 6842,
              todayDistanceKm: 4.8,
              todayCalories: 312,
              activeMinutes: 52,
              currentStreak: 5,
              currentPaceMinKm: 10.8,
              currentSpeedKmH: 5.5,
              weeklySteps: const [4200, 5800, 7100, 10248, 4900, 6100, 7800],
            ),
          ),
        ),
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
              overrides: populatedOverrides(),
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

          // Weekly Progress: all 7 days visible cleanly and "steps" below "10,000"
          expect(find.text('Weekly Progress'), findsOneWidget);
          expect(find.text('View More'), findsOneWidget);
          for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
            expect(find.text(day), findsOneWidget);
          }
          expect(find.text('10,000'), findsOneWidget);
          expect(find.text('10,248'), findsWidgets);
          expect(find.text('steps'), findsWidgets);
          final goalBottom = tester.getBottomLeft(find.text('10,000')).dy;
          final stepsLabels = find.text('steps');
          expect(
            tester.getTopLeft(stepsLabels.first).dy,
            greaterThanOrEqualTo(goalBottom - 2),
          );

          // AI Coach & Next Challenge match exact dimensions
          expect(find.text('AI Coach'), findsOneWidget);
          expect(find.text('Next Challenge'), findsOneWidget);
          final aiSize = tester.getSize(find.byType(AiCoachCard));
          final challengeSize = tester.getSize(find.byType(NextChallengeCard));
          expect(aiSize.height, equals(challengeSize.height));
          expect(aiSize.width, equals(challengeSize.width));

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
              overrides: populatedOverrides(),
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

          expect(find.text('Step'), findsOneWidget);
          expect(find.text('Tracker'), findsOneWidget);
          expect(find.text('Premium'), findsNothing);
          expect(find.text('Prateek Kumar 👋'), findsOneWidget);
          expect(find.text("Today's Steps"), findsOneWidget);
          expect(find.text('6,842'), findsOneWidget);
          expect(find.text('68%'), findsOneWidget);
          expect(find.text('Calories'), findsOneWidget);
          expect(find.text('312'), findsOneWidget);

          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -600),
          );
          await tester.pump(const Duration(milliseconds: 400));

          expect(tester.takeException(), isNull);
          expect(find.text('Weekly Progress'), findsOneWidget);
          for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
            expect(find.text(day), findsOneWidget);
          }
          expect(find.text('10,000'), findsOneWidget);
          expect(find.text('steps'), findsWidgets);
          expect(find.text('AI Coach'), findsOneWidget);
          expect(find.text('Next Challenge'), findsOneWidget);
          expect(find.text('Keep the Streak! 🔥'), findsOneWidget);
          expect(find.text('5 Day Streak'), findsOneWidget);
        },
      );
    }
  });

  group('HomeScreen Real Empty State & Interactivity', () {
    testWidgets('Shows neutral real zeroes without mock data when uninitialized',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(showBottomNav: true),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 1100));
      expect(tester.takeException(), isNull);

      expect(find.text('Runner 👋'), findsOneWidget);
      expect(find.text('Prateek Kumar 👋'), findsNothing);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('No Route Yet'), findsOneWidget);
      expect(find.text('6,842'), findsNothing);
    });

    testWidgets('Triggers tab selection callbacks when tapping cards',
        (WidgetTester tester) async {
      int? tappedTab;

      await tester.pumpWidget(
        ProviderScope(
          overrides: populatedOverrides(),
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

      await tester.ensureVisible(find.text("Today's Activity"));
      await tester.tap(find.text("Today's Activity"));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tappedTab, equals(1));

      final scrollableFinder = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('View More'),
        200,
        scrollable: scrollableFinder,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('View More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Week Progress'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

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

      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tappedTab, equals(4));
    });
  });
}
