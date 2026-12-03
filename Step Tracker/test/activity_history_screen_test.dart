import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/features/activity/presentation/activity_history_screen.dart';
import 'package:stride_ai/features/activity/presentation/widgets/activity_card.dart';
import 'package:stride_ai/models/daily_stat.dart';
import 'package:stride_ai/models/walk_session.dart';
import 'package:stride_ai/providers/stats_provider.dart';
import 'package:stride_ai/providers/step_provider.dart' as sp;
import 'package:stride_ai/providers/walk_provider.dart';
import 'package:stride_ai/theme/app_theme.dart';

class _FakeStepNotifier extends sp.StepNotifier {
  _FakeStepNotifier(sp.StepState initial) : super() {
    state = initial;
  }
}

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen (extra small)
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone 14 / 15 Pro Max
  ];

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final monday = today.subtract(Duration(days: today.weekday - 1));

  List<Override> realDataOverrides() {
    final sampleStats = <DailyStat>[
      DailyStat(
        dateId: 'mon',
        uid: 'u1',
        date: monday,
        steps: 10000,
        distanceKm: 7.5,
        calories: 420,
        activeMinutes: 80,
        walkingTimeSeconds: 4800,
        goalCompleted: true,
      ),
      if (!today.isAtSameMomentAs(monday))
        DailyStat(
          dateId: 'today',
          uid: 'u1',
          date: today,
          steps: 6420,
          distanceKm: 4.9,
          calories: 280,
          activeMinutes: 52,
          walkingTimeSeconds: 3120,
          goalCompleted: false,
        ),
    ];

    final sampleWalks = <WalkSession>[
      WalkSession(
        id: 'walk_01',
        uid: 'u1',
        trackingStatus: TrackingStatus.completed,
        startTime: DateTime(today.year, today.month, today.day, 13, 28),
        steps: 8246,
        distanceKm: 6.2,
        calories: 412,
        durationSeconds: 4320,
        route: const [],
      ),
      WalkSession(
        id: 'walk_02',
        uid: 'u1',
        trackingStatus: TrackingStatus.completed,
        startTime: DateTime(monday.year, monday.month, monday.day, 7, 16),
        steps: 9540,
        distanceKm: 7.1,
        calories: 486,
        durationSeconds: 5280,
        route: const [],
      ),
    ];

    return [
      sp.stepProvider.overrideWith(
        (ref) => _FakeStepNotifier(
          sp.StepState(
            todaySteps: 6420,
            todayDistanceKm: 4.9,
            todayCalories: 280,
            activeMinutes: 52,
            currentStreak: 2,
            currentPaceMinKm: 10.5,
            currentSpeedKmH: 5.6,
            weeklySteps: [10000, 0, 0, 0, 0, 0, 0],
          ),
        ),
      ),
      allDailyStatsStreamProvider.overrideWith((ref) => Stream.value(sampleStats)),
      walkHistoryStreamProvider.overrideWith((ref) => Stream.value(sampleWalks)),
    ];
  }

  group('ActivityHistoryScreen UI & Multi-Viewport Tests', () {
    for (final size in viewports) {
      testWidgets(
          'Renders cleanly without overflow in Light mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: realDataOverrides(),
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              themeMode: ThemeMode.light,
              home: const ActivityHistoryScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        expect(find.text('Activity History'), findsOneWidget);
        expect(find.text('Your walking journey & progress'), findsOneWidget);
        expect(find.byTooltip('Filter'), findsNothing);
        expect(find.byIcon(Icons.tune_rounded), findsNothing);
        expect(find.byTooltip('Search'), findsOneWidget);
        expect(find.text('This Week'), findsOneWidget);
        expect(find.text('Mon'), findsWidgets);
        expect(find.text('Sun'), findsOneWidget);
        expect(find.text('Daily Activity'), findsOneWidget);
        expect(find.text('Newest First'), findsOneWidget);
        expect(find.text('Afternoon Walk'), findsOneWidget);
        final cardBgLight = find.descendant(
          of: find.byType(ActivityCard),
          matching: find.byType(Image),
        );
        expect(cardBgLight, findsWidgets);
        final lightAsset =
            tester.widget<Image>(cardBgLight.first).image as AssetImage;
        expect(lightAsset.assetName, 'assets/images/light/activity_card_bg.png');
        expect(find.text('Activity'), findsWidgets);
      });

      testWidgets(
          'Renders cleanly without overflow in Dark mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: realDataOverrides(),
            child: MaterialApp(
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const ActivityHistoryScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        expect(find.text('Activity History'), findsOneWidget);
        expect(find.text('This Week'), findsOneWidget);
        expect(find.text('Daily Activity'), findsOneWidget);
        expect(find.text('Afternoon Walk'), findsOneWidget);
        final cardBgDark = find.descendant(
          of: find.byType(ActivityCard),
          matching: find.byType(Image),
        );
        expect(cardBgDark, findsWidgets);
        final darkAsset =
            tester.widget<Image>(cardBgDark.first).image as AssetImage;
        expect(darkAsset.assetName, 'assets/images/dark/activity_card_bg.png');
      });
    }
  });

  group('ActivityHistoryScreen Empty Real State & Interactions', () {
    testWidgets('Shows 0 stats and empty state when user has no recorded walks',
        (tester) async {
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

      expect(tester.takeException(), isNull);
      expect(find.text('0.0 km'), findsOneWidget);
      expect(find.text('No activities recorded for this date'), findsOneWidget);
      expect(find.text('36,420'), findsNothing);
    });

    testWidgets(
        'Period selector renders Day, Month, and Year pages with real data',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: realDataOverrides(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Day view -> real day stats, hourly breakdown, and day workouts
      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Hourly Breakdown'), findsOneWidget);
      expect(find.text('Day Workouts'), findsOneWidget);
      expect(find.text('Afternoon Walk'), findsOneWidget);

      // Navigate Previous day -> resets cleanly with no crash
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Next day'), findsOneWidget);

      // Switch to Month view -> KPIs, calendar, and monthly real activities
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('This Month'), findsOneWidget);
      expect(find.text('Monthly Calendar'), findsOneWidget);
      expect(find.text('Active Days'), findsOneWidget);
      expect(find.text('Daily Avg'), findsOneWidget);
      expect(find.text('Best Day'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Monthly Activities'),
        150,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Monthly Activities'), findsOneWidget);

      // Scroll back to top before navigating Previous/Next month
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
      await tester.pumpAndSettle();

      // Navigate Previous month cleanly
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('This Month'), findsNothing);
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('This Month'), findsOneWidget);

      // Switch to Year view -> 12-month bars, yearly KPIs, and yearly activities
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('This Year'), findsOneWidget);
      expect(find.text('Monthly Steps'), findsOneWidget);
      expect(find.text('Active Months'), findsOneWidget);
      expect(find.text('Best Month'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Yearly Activities'),
        150,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Yearly Activities'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
      await tester.pumpAndSettle();

      // Navigate Previous year cleanly
      await tester.tap(find.byTooltip('Previous year'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('${now.year - 1}'), findsWidgets);
    });

    testWidgets(
        'Day, Month, and Year views render cleanly in Dark mode on compact 320px screen',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: realDataOverrides(),
          child: MaterialApp(
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final period in ['Day', 'Month', 'Year', 'Week']) {
        await tester.tap(find.text(period));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'No overflow on $period at 320x568 Dark mode',
        );
      }
    });

    testWidgets('Day selector chip selection and week navigator tap',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: realDataOverrides(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final prevBtn = find.byTooltip('Previous week');
      expect(prevBtn, findsOneWidget);
      await tester.tap(prevBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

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
          overrides: realDataOverrides(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Newest First'));
      await tester.pumpAndSettle();

      expect(find.text('Oldest First'), findsOneWidget);
      expect(find.text('Most Steps'), findsOneWidget);

      await tester.tap(find.text('Most Steps'));
      await tester.pumpAndSettle();

      expect(find.text('Most Steps'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tapping activity card opens details bottom modal',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: realDataOverrides(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActivityHistoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Afternoon Walk'));
      await tester.pumpAndSettle();

      expect(find.text('Afternoon Walk'), findsWidgets);
      expect(find.text('Walking'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
