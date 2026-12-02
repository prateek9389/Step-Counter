import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/features/profile/data/profile_local_repository.dart';
import 'package:stride_ai/features/profile/domain/models/profile_models.dart';
import 'package:stride_ai/features/profile/presentation/controllers/profile_controller.dart';
import 'package:stride_ai/providers/step_provider.dart' as sp;
import 'package:stride_ai/screens/dashboard/home_tab.dart';
import 'package:stride_ai/screens/home/step_tracker_home_screen.dart';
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
  final testSizes = [
    const Size(360, 800),
    const Size(375, 667),
    const Size(390, 844),
    const Size(412, 890),
    const Size(430, 932),
  ];

  final overrides = <Override>[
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
            overrides: overrides,
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: StepTrackerHomeScreen(key: UniqueKey()),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 1100));

        expect(find.text("Today's Steps"), findsOneWidget);
        expect(find.text("Prateek Kumar 👋"), findsOneWidget);
        expect(find.text("Premium"), findsNothing);

        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -600),
        );
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text("Weekly Progress"), findsOneWidget);
        expect(find.textContaining("Keep the Streak!"), findsOneWidget);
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
            overrides: overrides,
            child: MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: HomeTab(key: UniqueKey()),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 1100));

        expect(find.text("Today's Steps"), findsOneWidget);
        expect(find.text("Prateek Kumar 👋"), findsOneWidget);
        expect(find.text("Premium"), findsNothing);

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
